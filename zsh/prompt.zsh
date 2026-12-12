# Prompt: Starship (shows git branch/status, language versions, command duration).
# Config: starship/starship.toml → ~/.config/starship.toml
if command -v starship >/dev/null; then
  eval "$(starship init zsh)"
else
  PROMPT='%F{blue}%~%f %# '
fi
