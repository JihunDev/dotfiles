#!/usr/bin/env bash
# SSH config is linked; keys never go in the repo. Generate one per machine and register it with GitHub.
set -euo pipefail
source "$DOTFILES/script/lib.sh"

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
link "$DOTFILES/ssh/config" "$HOME/.ssh/config"
[[ -f "$HOME/.ssh/config.local" ]] || { touch "$HOME/.ssh/config.local"; chmod 600 "$HOME/.ssh/config.local"; }

KEY="$HOME/.ssh/id_ed25519"
[[ -f "$KEY" ]] && { ok "SSH key exists"; exit 0; }

read -rp "  comment for the new SSH key (e.g. your email): " comment
ssh-keygen -t ed25519 -C "$comment" -f "$KEY"
ssh-add --apple-use-keychain "$KEY"

if command -v gh >/dev/null; then
  gh auth status >/dev/null 2>&1 || gh auth login
  gh ssh-key add "$KEY.pub" --title "$(scutil --get ComputerName)"
else
  warn "add $KEY.pub to GitHub by hand"
fi
