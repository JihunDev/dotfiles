# Aliases. Tools that may be missing are guarded so the shell still starts without them.

# ── Navigation ───────────────────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias -- -='cd -'
alias ws='cd ~/WorkSpace'
alias dl='cd ~/Downloads'
alias dotfiles='cd "$DOTFILES"'

# ── Listing (eza if installed) ───────────────────────────────────────────────
if command -v eza >/dev/null; then
  alias ls='eza --group-directories-first'
  alias ll='eza -l --git --group-directories-first --time-style=long-iso'
  alias la='eza -la --git --group-directories-first --time-style=long-iso'
  alias lt='eza --tree --level=2 --git-ignore'
else
  alias ls='ls -G'
  alias ll='ls -lhG'
  alias la='ls -lahG'
fi

# ── Shortcuts ────────────────────────────────────────────────────────────────
alias g='git'
alias reload='exec zsh'
alias path='print -l $path'          # PATH one entry per line
alias update='dot'                   # sync this Mac with the dotfiles repo

# ── macOS ────────────────────────────────────────────────────────────────────
alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder'
alias ip='curl -s https://ipinfo.io/ip; echo'
alias localip='ipconfig getifaddr en0'
alias cleanup='find . -type f -name "*.DS_Store" -ls -delete'
alias showhidden='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'
alias hidehidden='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
alias afk='pmset displaysleepnow'    # lock the screen
