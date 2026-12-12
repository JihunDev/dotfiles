#!/usr/bin/env bash
# dot doctor: check that this Mac matches the repo. Changes nothing.
# Exit status 1 if anything is broken (✗); warnings (!) alone exit 0.
set -uo pipefail
source "$DOTFILES/script/lib.sh"
load_brew

errors=0 warnings=0
bad()  { err "$*"; errors=$((errors + 1)); }
meh()  { warn "$*"; warnings=$((warnings + 1)); }
section() { printf '\n\033[1m%s\033[0m\n' "$*"; }
# check <bad|meh> <message on success> <message on failure> <command…>
check() {
  local level="$1" good="$2" fail="$3"; shift 3
  if "$@"; then ok "$good"; else "$level" "$fail"; fi
}
hook_ok() { [[ -L "$1" && "$(readlink "$1")" == "$DOTFILES/script/pre-commit" ]]; }

# ── Links ────────────────────────────────────────────────────────────────────
section "Links"
check_link() {
  local dest="$1" src="$2"
  if [[ ! -L "$dest" ]]; then
    if [[ -e "$dest" ]]; then bad "$(tilde "$dest") is a real file, not a link (run script/bootstrap)"
    else bad "$(tilde "$dest") is missing (run script/bootstrap or script/install)"; fi
  elif [[ "$(readlink "$dest")" != "$src" ]]; then
    bad "$(tilde "$dest") points to $(readlink "$dest"), expected ${src#"$DOTFILES"/}"
  elif [[ ! -e "$dest" ]]; then
    bad "$(tilde "$dest") → ${src#"$DOTFILES"/} is broken (file deleted from repo?)"
  else
    return 0
  fi
  return 1
}
n=0 broken=0
# Every *.symlink must be linked to ~/.<name>
while IFS= read -r src; do
  n=$((n + 1)); name="$(basename "${src%.symlink}")"
  check_link "$HOME/.$name" "$src" || broken=$((broken + 1))
done < <(find "$DOTFILES" -mindepth 2 -maxdepth 2 -name '*.symlink' -not -path '*/.git/*')
# Every link recorded by link() (topic install.sh files) must still hold
if [[ -f "$LINKS_STATE" ]]; then
  while IFS=$'\t' read -r dest src; do
    [[ "$src" == *.symlink ]] && continue
    n=$((n + 1))
    if [[ ! -e "$src" ]]; then
      meh "$(tilde "$dest"): source ${src#"$DOTFILES"/} no longer in the repo (remove the link, then: dot doctor)"
      continue
    fi
    check_link "$dest" "$src" || broken=$((broken + 1))
  done < "$LINKS_STATE"
fi
if ((broken == 0)); then ok "$n links in place"; fi

# ── Packages ─────────────────────────────────────────────────────────────────
section "Packages (Brewfile)"
if ! command -v brew >/dev/null; then
  bad "Homebrew is not installed"
else
  # brew prints the missing list on stderr
  check_out="$(brew bundle check --file="$BREWFILE" --verbose --no-upgrade 2>&1)"; check_status=$?
  missing="$(printf '%s\n' "$check_out" | grep -E '^→' || true)"
  if ((check_status != 0)) && [[ -z "$missing" ]]; then
    bad "brew bundle check failed:"; printf '%s\n' "$check_out" | sed 's/^/     /'
  elif [[ -n "$missing" ]]; then
    meh "in the Brewfile but not installed (dot update installs them; apps installed by hand: brew install --cask --adopt <name>):"
    printf '%s\n' "$missing" | sed 's/^/     /'
  else
    ok "everything in the Brewfile is installed"
  fi
  # Only the "Would uninstall …:" lists; the rest of the output is cache cleanup
  extra="$(brew bundle cleanup --file="$BREWFILE" 2>/dev/null \
    | awk '/^Would uninstall .*:$/ { f = 1; next } /^(Would|Run)/ { f = 0 } f && NF' || true)"
  if [[ -n "$extra" ]]; then
    meh "installed but not in the Brewfile (record: dot install <name> --record-only, or uninstall):"
    printf '%s\n' "$extra" | sed 's/^/     /'
  else
    ok "nothing installed outside the Brewfile"
  fi
fi

# ── Repo ─────────────────────────────────────────────────────────────────────
section "Repo"
changes="$(git -C "$DOTFILES" status --porcelain | wc -l | tr -d ' ')"
check meh "working tree clean" "$changes uncommitted change(s) (dot status)" test "$changes" -eq 0
if git -C "$DOTFILES" rev-parse '@{u}' >/dev/null 2>&1; then
  ahead="$(git -C "$DOTFILES" rev-list --count '@{u}..HEAD')"
  check meh "in sync with $(git -C "$DOTFILES" rev-parse --abbrev-ref '@{u}')" "$ahead commit(s) not pushed" test "$ahead" -eq 0
else
  meh "no upstream branch: the repo is not backed up anywhere (add a GitHub remote and push)"
fi
hook="$DOTFILES/.git/hooks/pre-commit"
check bad "pre-commit hook installed" "pre-commit hook missing (run script/bootstrap)" hook_ok "$hook"
if "$DOTFILES/script/check-private" >/dev/null 2>&1; then ok "no personal or machine data in the repo"
else bad "personal or machine data found (run script/check-private)"; fi

# ── Environment ──────────────────────────────────────────────────────────────
section "Environment"
shell="$(dscl . -read "/Users/$(id -un)" UserShell 2>/dev/null | awk '{print $2}')"
check bad "login shell is zsh" "login shell is $shell (script/install zsh)" test "$shell" = /bin/zsh
if [[ -n "$(git config --file "$HOME/.gitconfig.local" user.email 2>/dev/null)" ]]; then ok "git identity set in ~/.gitconfig.local"
else bad "git identity missing (run script/bootstrap)"; fi
check meh "SSH key present" "no SSH key (script/install ssh)" test -f "$HOME/.ssh/id_ed25519"
for tool in antidote:/opt/homebrew/opt/antidote vim-plug:"$HOME/.vim/autoload/plug.vim"; do
  label="${tool%%:*}" path="${tool#*:}"
  check meh "$label installed" "$label missing (dot update)" test -e "$path"
done
for cmd in starship fzf zoxide eza bat delta shellcheck mise; do
  command -v "$cmd" >/dev/null || missing_tools="${missing_tools:-} $cmd"
done
check meh "shell tools installed" "shell tools missing:${missing_tools:-} (dot update)" test -z "${missing_tools:-}"
if command -v mise >/dev/null; then
  mise_missing="$(mise ls --missing --no-header 2>/dev/null | awk '{print $1 "@" $2}' | tr '\n' ' ')"
  check meh "mise language versions installed" "mise versions missing: ${mise_missing}(script/install mise)" test -z "$mise_missing"
fi
secrets_list="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/secrets"
if [[ -s "$secrets_list" ]]; then
  while IFS= read -r name; do
    [[ -z "$name" ]] && continue
    security find-generic-password -s dotfiles -a "$name" >/dev/null 2>&1 || lost="${lost:-} $name"
  done < "$secrets_list"
  check meh "secrets in the Keychain" "listed but not in the Keychain:${lost:-} (dot secret set NAME)" test -z "${lost:-}"
fi

# ── Summary ──────────────────────────────────────────────────────────────────
echo
if ((errors)); then err "$errors problem(s), $warnings warning(s)"; exit 1
elif ((warnings)); then warn "no problems, $warnings warning(s)"
else ok "all good"; fi
