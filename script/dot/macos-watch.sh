#!/usr/bin/env bash
# dot macos-watch: find the `defaults write` commands behind a System Settings change.
#   1. snapshot ~/Library/Preferences   2. you change settings   3. snapshot again and diff
# Paste what you want to keep into macos/set-defaults.sh.
# Limits: apps in the App Store sandbox keep their settings elsewhere and are not seen.
set -euo pipefail
source "$DOTFILES/script/lib.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
diff_py=(/usr/bin/python3 -I "$DOTFILES/script/dot/plistdiff.py")

n="$("${diff_py[@]}" snapshot "$work/before")"
ok "snapshot of $n preference domains"
echo
echo "  Now change the settings you want to capture (System Settings, Finder, Dock, …)."
read -rp "  Press Enter when done. " _
sleep 2   # give cfprefsd a moment to write the last change to disk
echo
"${diff_py[@]}" snapshot "$work/after" >/dev/null
"${diff_py[@]}" diff "$work/before" "$work/after"
