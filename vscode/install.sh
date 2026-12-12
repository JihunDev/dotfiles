#!/usr/bin/env bash
# VS Code settings. Extensions are installed from the Brewfile (`vscode "…"` lines).
set -euo pipefail
source "$DOTFILES/script/lib.sh"
link "$DOTFILES/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"
