# Load the plugins in zsh/plugins.txt through antidote.
# Runs before compinit, so completion plugins are already on fpath.
# antidote compiles the list into a static file in ~/.cache, rebuilt only when plugins.txt changes.

for _antidote in \
  "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/antidote/share/antidote/antidote.zsh" \
  "$HOME/.antidote/antidote.zsh"; do
  [[ -f $_antidote ]] && break
done

if [[ -f $_antidote ]]; then
  source "$_antidote"
  antidote load "$DOTFILES/zsh/plugins.txt" "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/plugins.zsh"
fi
unset _antidote
