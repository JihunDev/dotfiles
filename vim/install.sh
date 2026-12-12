#!/usr/bin/env bash
# Vim: directories, vim-plug, and the plugins listed in vim/plugins.vim.
set -euo pipefail

mkdir -p "$HOME/.vim/backups" "$HOME/.vim/swaps" "$HOME/.vim/undo"

PLUG="$HOME/.vim/autoload/plug.vim"
if [[ ! -f "$PLUG" ]]; then
  curl -fsSLo "$PLUG" --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  echo " ✓ vim-plug installed"
fi

# Install missing plugins and remove ones no longer listed, without opening a window
vim -Es -u "$HOME/.vimrc" -i NONE -c 'PlugInstall --sync' -c 'PlugClean!' -c 'qa' || true
echo " ✓ vim plugins: $(find "$HOME/.vim/plugged" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ') installed"
