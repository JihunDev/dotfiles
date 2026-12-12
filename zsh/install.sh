#!/usr/bin/env bash
# zsh: make it the login shell and download the plugins in zsh/plugins.txt ahead of the first terminal.
set -euo pipefail
source "$DOTFILES/script/lib.sh"

if [[ "$(dscl . -read "/Users/$(id -un)" UserShell | awk '{print $2}')" != /bin/zsh ]]; then
  if [[ -t 0 ]]; then
    info "Setting the login shell to /bin/zsh"
    chsh -s /bin/zsh
  else
    warn "login shell is not zsh; run chsh -s /bin/zsh in a terminal"   # chsh asks for a password
  fi
fi

# Building the static plugin file clones every plugin
if [[ -f /opt/homebrew/opt/antidote/share/antidote/antidote.zsh || -f "$HOME/.antidote/antidote.zsh" ]]; then
  DOTFILES="$DOTFILES" zsh -c 'source "$DOTFILES/zsh/plugins.zsh"'
  ok "zsh plugins ready ($(grep -cvE '^[[:space:]]*(#|$)' "$DOTFILES/zsh/plugins.txt") listed)"
else
  warn "antidote not installed; run brew bundle first"
fi
