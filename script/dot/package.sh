#!/usr/bin/env bash
# dot install|uninstall <name> [--formula|--cask|--mas|--vscode|--tap] [--record-only]
# Installs (or removes) a package and keeps the Brewfile in step, in the right section.
#   dot install fd                      formula or cask, detected automatically
#   dot install --mas 497799835         App Store app by id (name is looked up)
#   dot install --vscode ms-python.python
#   dot install notion --record-only    already installed: just add it to the Brewfile
set -euo pipefail
source "$DOTFILES/script/lib.sh"
load_brew

action="$1"; shift
kind="" name="" record_only=0
for arg in "$@"; do
  case "$arg" in
    --formula|--brew) kind=brew ;;
    --cask)           kind=cask ;;
    --mas)            kind=mas ;;
    --vscode)         kind=vscode ;;
    --tap)            kind=tap ;;
    --record-only)    record_only=1 ;;
    -*)               die "unknown option: $arg" ;;
    *)                name="$arg" ;;
  esac
done
[[ -n "$name" ]] || die "usage: dot $action <name> [--formula|--cask|--mas|--vscode|--tap] [--record-only]"

brewfile() { /usr/bin/python3 -I "$DOTFILES/script/dot/brewfile.py" "$@"; }

# Work out formula vs cask when not given
if [[ -z "$kind" ]]; then
  if [[ "$action" == uninstall ]]; then
    for k in brew cask; do brewfile has "$BREWFILE" "$k" "$name" && { kind=$k; break; }; done
  fi
  if [[ -z "$kind" ]]; then
    is_formula=0 is_cask=0
    brew info --formula "$name" >/dev/null 2>&1 && is_formula=1
    brew info --cask "$name" >/dev/null 2>&1 && is_cask=1
    if ((is_formula && is_cask)); then
      warn "'$name' is both a formula and a cask; using the formula (pass --cask for the app)"; kind=brew
    elif ((is_formula)); then kind=brew
    elif ((is_cask)); then kind=cask
    else die "'$name' is not a Homebrew formula or cask (App Store app? use --mas <id>)"
    fi
  fi
fi

mas_name() { mas list 2>/dev/null | awk -v id="$1" '$1 == id { $1 = ""; sub(/^ +/, ""); sub(/ +\([^)]*\)$/, ""); print; exit }'; }

if [[ "$action" == install ]]; then
  if ((!record_only)); then
    case "$kind" in
      brew)   brew install "$name" ;;
      cask)   brew install --cask "$name" ;;
      tap)    brew tap "$name" ;;
      mas)    mas install "$name" ;;
      vscode) code --install-extension "$name" ;;
    esac
  fi
  if [[ "$kind" == mas ]]; then
    app="$(mas_name "$name")"
    [[ -n "$app" ]] || die "App Store app $name is not installed, so its name is unknown"
    if brewfile add "$BREWFILE" mas "$app" "$name"; then ok "Brewfile: added mas \"$app\""
    else ok "Brewfile: already has $app"; fi
  else
    if brewfile add "$BREWFILE" "$kind" "$name"; then ok "Brewfile: added $kind \"$name\""
    else ok "Brewfile: already has $name"; fi
  fi
else
  if ((!record_only)); then
    case "$kind" in
      brew)   brew uninstall "$name" ;;
      cask)   brew uninstall --cask "$name" ;;
      tap)    brew untap "$name" ;;
      mas)    sudo mas uninstall "$name" ;;
      vscode) code --uninstall-extension "$name" ;;
    esac
  fi
  if brewfile remove "$BREWFILE" "$kind" "$name"; then ok "Brewfile: removed $kind \"$name\""
  else warn "Brewfile had no $kind \"$name\""; fi
fi
echo "   next: git -C \"\$DOTFILES\" commit -am \"Brewfile: $action $name\""
