# Runs after compinit.
zstyle ':completion:*' menu select                                 # arrow keys in the completion menu
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'  # case-insensitive, then partial
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"

# Tab completion for the `dot` command
_dot() {
  local -a cmds types
  cmds=(
    'update:sync this Mac with the repo'
    'add:move a config file into the repo and link it'
    'install:install a package and record it in the Brewfile'
    'uninstall:uninstall a package and drop it from the Brewfile'
    'doctor:check links, packages, repo, environment'
    'status:uncommitted and unpushed changes'
    'macos:re-apply macOS defaults'
    'macos-watch:turn a settings change into defaults commands'
    'secret:API keys kept in the Keychain'
    'edit:open the repo in your editor'
    'help:list commands'
  )
  types=(--formula --cask --mas --vscode --tap --record-only)
  if (( CURRENT == 2 )); then
    _describe 'dot command' cmds
  else
    case $words[2] in
      add)               _files ;;
      update)            compadd -- --macos ;;
      install|uninstall) compadd -- $types ;;
      secret)
        if (( CURRENT == 3 )); then
          compadd -- set get rm list
        elif [[ $words[3] == (get|rm) ]]; then
          compadd -- ${(f)"$(dot secret list 2>/dev/null)"}
        fi ;;
    esac
  fi
}
compdef _dot dot
