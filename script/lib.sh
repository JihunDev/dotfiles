#!/usr/bin/env bash
# Shared helpers. Source this from any script. Written for the bash 3.2 that ships with macOS.
DOTFILES="${DOTFILES:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
export DOTFILES
BREWFILE="$DOTFILES/Brewfile"
export BREWFILE
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
# Every link made by link() is recorded here, so `dot doctor` can verify them later.
LINKS_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/links"

info() { printf '\033[34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[32m ✓\033[0m %s\n' "$*"; }
warn() { printf '\033[33m !\033[0m %s\n' "$*"; }
err()  { printf '\033[31m ✗\033[0m %s\n' "$*" >&2; }
die()  { err "$*"; exit 1; }

# Show a path with ~ instead of the home directory
tilde() { printf '%s' "${1/#$HOME/~}"; }

record_link() {
  local src="$1" dest="$2" line
  line="$(printf '%s\t%s' "$dest" "$src")"
  mkdir -p "$(dirname "$LINKS_STATE")"
  grep -qxF "$line" "$LINKS_STATE" 2>/dev/null || printf '%s\n' "$line" >> "$LINKS_STATE"
}

# link SRC DEST: symlink, moving any existing file at DEST to the backup folder first.
# (GNU Stow refuses to overwrite files a fresh Mac already has, such as ~/.zprofile; this backs them up instead.)
link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  record_link "$src" "$dest"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    ok "already linked: $(tilde "$dest")"; return
  fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dest" "$BACKUP_DIR/"
    warn "backed up $(tilde "$dest") → $(tilde "$BACKUP_DIR")/"
  fi
  ln -s "$src" "$dest"
  ok "linked $(tilde "$dest")"
}

load_brew() {
  [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
  return 0
}
