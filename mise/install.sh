#!/usr/bin/env bash
# mise: link the global config, reuse versions pyenv/rbenv already built, install the rest.
set -euo pipefail
source "$DOTFILES/script/lib.sh"

# Installed but not on PATH by default: for projects that pin them in .ruby-version or mise.toml
EXTRA=(ruby@3.3.0)

link "$DOTFILES/mise/config.toml" "${XDG_CONFIG_HOME:-$HOME/.config}/mise/config.toml"
command -v mise >/dev/null || { warn "mise not installed; run brew bundle first"; exit 1; }
# The link resolves into the repo, which mise does not trust on its own
mise trust --quiet "$DOTFILES/mise/config.toml"

# Moving from pyenv / rbenv: link their builds into mise instead of downloading again
if [[ -d "$HOME/.pyenv/versions" ]]; then
  mise sync python --pyenv >/dev/null && ok "linked pyenv's python builds"
fi
if [[ -d "$HOME/.rbenv/versions" ]]; then
  installs="${MISE_DATA_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/mise}/installs/ruby"
  mkdir -p "$installs"
  for v in "$HOME"/.rbenv/versions/*/; do
    v="${v%/}"
    [[ -e "$installs/${v##*/}" ]] || ln -s "$v" "$installs/${v##*/}"
  done
  ok "linked rbenv's ruby builds"
fi

mise install --yes
mise install --yes --quiet "${EXTRA[@]}"
ok "mise ready: $(mise ls --installed 2>/dev/null | wc -l | tr -d " ") versions installed"
