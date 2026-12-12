#!/usr/bin/env bash
# dot update: bring this Mac in line with the repo.
set -euo pipefail
source "$DOTFILES/script/lib.sh"

info "git pull"
git -C "$DOTFILES" pull --ff-only || warn "pull skipped (local changes or no remote)"

load_brew
info "brew update / bundle"
brew update
brew bundle --file="$BREWFILE" || warn "some Brewfile entries failed (see above)"

"$DOTFILES/script/bootstrap"
"$DOTFILES/script/install"

info "Updating shell and editor plugins"
if [[ -f /opt/homebrew/opt/antidote/share/antidote/antidote.zsh ]]; then
  zsh -c 'source /opt/homebrew/opt/antidote/share/antidote/antidote.zsh && antidote update' || warn "antidote update failed"
fi
if [[ -f "$HOME/.vim/autoload/plug.vim" ]]; then
  vim -Es -u "$HOME/.vimrc" -i NONE -c 'PlugUpgrade' -c 'PlugUpdate --sync' -c 'qa' || true
  ok "vim plugins updated"
fi

[[ "${1:-}" == --macos ]] && bash "$DOTFILES/macos/set-defaults.sh"
ok "up to date (run \`dot doctor\` for a full check)"
