#!/usr/bin/env bash
# dot secret: API keys and tokens as environment variables, stored in the macOS Keychain.
#   dot secret set NAME     ask for the value (hidden) and store it; new shells export $NAME
#   dot secret get NAME     print the value
#   dot secret rm NAME      delete it
#   dot secret list         names only
# Values live only in the login Keychain (service "dotfiles"). The list of names is kept in
# ~/.config/dotfiles/secrets on this Mac (not in git); zsh/secrets.zsh exports them at startup.
set -euo pipefail
source "$DOTFILES/script/lib.sh"

SERVICE=dotfiles
LIST="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/secrets"

usage() { sed -n '2,8s/^# \{0,1\}//p' "$0"; }

valid_name() {
  [[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || die "not a valid variable name: $1"
}

list_names() { [[ -f "$LIST" ]] && grep -v '^[[:space:]]*$' "$LIST" || true; }

forget_name() {
  [[ -f "$LIST" ]] || return 0
  grep -vx -- "$1" "$LIST" > "$LIST.tmp" || true
  mv "$LIST.tmp" "$LIST"
}

cmd="${1:-list}"; [[ $# -gt 0 ]] && shift
case "$cmd" in
  set)
    [[ $# -eq 1 ]] || die "usage: dot secret set NAME"
    valid_name "$1"
    # A bare -w (last) makes `security` prompt for the value itself, hidden and twice,
    # so it never appears in `ps` or shell history. -U replaces an existing value.
    echo "  enter the value for $1 (hidden, asked twice):"
    security add-generic-password -U -s "$SERVICE" -a "$1" -w \
      || die "not stored"
    mkdir -p "$(dirname "$LIST")"
    grep -qx -- "$1" "$LIST" 2>/dev/null || echo "$1" >> "$LIST"
    ok "stored $1 in the Keychain; new shells export it (this one: exec zsh)" ;;
  get)
    [[ $# -eq 1 ]] || die "usage: dot secret get NAME"
    valid_name "$1"
    security find-generic-password -s "$SERVICE" -a "$1" -w 2>/dev/null \
      || die "no secret named $1" ;;
  rm)
    [[ $# -eq 1 ]] || die "usage: dot secret rm NAME"
    valid_name "$1"
    if security delete-generic-password -s "$SERVICE" -a "$1" >/dev/null 2>&1; then
      ok "deleted $1"
    else
      warn "$1 was not in the Keychain"
    fi
    forget_name "$1" ;;
  list)  list_names ;;
  help|-h|--help) usage ;;
  *) usage >&2; exit 1 ;;
esac
