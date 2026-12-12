# Environment variables (mathiasbynens/.exports style).

export LANG='en_US.UTF-8'
export EDITOR='vim'
export VISUAL="$EDITOR"

# Coloured man pages via bat, if installed
if command -v bat >/dev/null; then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT='-c'
fi

# less: keep output on screen after quitting, handle colours, case-insensitive search
export LESS='-FRXi'
export LESSHISTFILE=-      # no ~/.lesshst

export HOMEBREW_NO_ENV_HINTS=1
