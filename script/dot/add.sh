#!/usr/bin/env bash
# dot add <file> [topic]: move a config file into the repo and symlink it back to where it was.
#   ~/.name              → <topic>/name.symlink        (linked by script/bootstrap)
#   ~/any/other/path     → <topic>/<file name> + a link line appended to <topic>/install.sh
# topic defaults to the tool name: ~/.tmux.conf → tmux, ~/.config/ghostty/config → ghostty
set -euo pipefail
source "$DOTFILES/script/lib.sh"

[[ $# -ge 1 ]] || die "usage: dot add <file> [topic]"
path="$1"
[[ -e "$path" ]] || die "no such file: $path"
[[ -L "$path" ]] && die "$path is already a symlink (managed already?)"
[[ -f "$path" ]] || die "only regular files can be added (not directories): $path"

abs="$(cd "$(dirname "$path")" && pwd)/$(basename "$path")"
case "$abs" in
  "$DOTFILES"/*) die "already inside the dotfiles repo" ;;
  "$HOME"/Library/Preferences/*)
    die "macOS ignores symlinked preference plists; add a \`defaults write\` line to macos/set-defaults.sh instead" ;;
  "$HOME"/*) ;;
  *) die "only files under your home folder can be added" ;;
esac
rel="${abs#"$HOME"/}"
name="$(basename "$rel")"

# Never pull keys or credentials into git
case "$name" in
  id_*|*.pem|*.key|*.p12|.netrc|credentials*|*.env|.env*|*token*|*secret*)
    die "$name looks like a secret; keep it out of the repo (use ~/.zshrc.local or the Keychain)" ;;
esac

# Default topic: ~/.config/<tool>/… → tool, ~/.<tool>rc / ~/.<tool>.conf → tool
if [[ -n "${2:-}" ]]; then
  topic="$2"
elif [[ "$rel" == .config/*/* ]]; then
  topic="${rel#.config/}"; topic="${topic%%/*}"
else
  topic="${rel%%/*}"; topic="${topic#.}"; topic="${topic%%.*}"; topic="${topic%rc}"
fi
topic="$(printf '%s' "$topic" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9_-' '-')"
topic="${topic%-}"
[[ -n "$topic" ]] || die "could not pick a topic; pass one: dot add $path <topic>"
mkdir -p "$DOTFILES/$topic"

if [[ "$rel" != */* && "$rel" == .* ]]; then
  # Top-level dotfile: use the *.symlink convention
  src="$DOTFILES/$topic/${rel#.}.symlink"
  [[ -e "$src" ]] && die "$(tilde "$src") already exists"
  mv "$abs" "$src"
  link "$src" "$abs"
else
  # Anywhere else: keep the file in the topic folder and record the link in its install.sh
  src="$DOTFILES/$topic/$name"
  [[ -e "$src" ]] && die "$(tilde "$src") already exists; pass a different topic"
  installer="$DOTFILES/$topic/install.sh"
  if [[ ! -f "$installer" ]]; then
    cat > "$installer" <<'EOF'
#!/usr/bin/env bash
# Links for this topic (lines added by `dot add`).
set -euo pipefail
source "$DOTFILES/script/lib.sh"
EOF
    chmod +x "$installer"
  fi
  mv "$abs" "$src"
  # shellcheck disable=SC2016  # $DOTFILES/$HOME are written literally on purpose
  printf 'link "$DOTFILES/%s/%s" "$HOME"/%s\n' "$topic" "$name" "$(printf '%q' "$rel")" >> "$installer"
  link "$src" "$abs"
fi

ok "added $(tilde "$abs") → ${src#"$DOTFILES"/}"
"$DOTFILES/script/check-private" >/dev/null || warn "personal or machine data found; run script/check-private before committing"
echo "   next: git -C \"\$DOTFILES\" add $topic && git -C \"\$DOTFILES\" commit -m \"Add $topic config\""
