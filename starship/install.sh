#!/usr/bin/env bash
set -euo pipefail
source "$DOTFILES/script/lib.sh"
link "$DOTFILES/starship/starship.toml" "$HOME/.config/starship.toml"
