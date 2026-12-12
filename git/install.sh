#!/usr/bin/env bash
# Global gitignore lives in ~/.config/git/ignore (git reads it there by default).
set -euo pipefail
source "$DOTFILES/script/lib.sh"
link "$DOTFILES/git/ignore" "$HOME/.config/git/ignore"
