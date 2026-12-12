#!/usr/bin/env bash
# First-time setup on a new Mac. Safe to rerun.
# After this, use `dot` to keep the machine up to date.
set -euo pipefail
cd "$(dirname "$0")"
source script/lib.sh

# 1. Xcode Command Line Tools (git, compilers)
if ! xcode-select -p >/dev/null 2>&1; then
  info "Installing Xcode Command Line Tools: finish the dialog, then rerun ./install.sh"
  xcode-select --install
  exit 0
fi

# 2. Homebrew and every package in the Brewfile
bash homebrew/install.sh
load_brew
info "brew bundle (sign in to the App Store first, for mas apps)"
brew bundle --file="$DOTFILES/Brewfile" || warn "some Brewfile entries failed; fix and rerun"

# 3. Symlinks and git identity
script/bootstrap

# 4. Each topic's install.sh (languages, VS Code, SSH key, …)
script/install

# 5. macOS preferences
bash macos/set-defaults.sh

info "Done. Open a new terminal."
