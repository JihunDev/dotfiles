# Export secrets kept in the macOS Keychain (`dot secret set NAME`).
# Names come from ~/.config/dotfiles/secrets (this Mac only); values never touch disk or git.
# Costs one `security` call (~20 ms) per secret at shell start.
() {
  local list="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/secrets" name value
  [[ -r $list ]] || return 0
  for name in ${(f)"$(<$list)"}; do
    [[ $name =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || continue
    value="$(security find-generic-password -s dotfiles -a "$name" -w 2>/dev/null)" \
      && export "$name=$value"
  done
}
