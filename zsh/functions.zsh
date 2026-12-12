# Small shell functions.

# mkd DIR: create a directory and cd into it
mkd() { mkdir -p -- "$1" && cd -- "$1"; }

# o [PATH]: open in Finder / default app (current directory by default)
o() { open "${1:-.}"; }

# fs [PATH…]: size of files or directories
fs() {
  if (($#)); then du -sh -- "$@"; else du -sh -- .[^.]* * 2>/dev/null; fi
}

# extract FILE: unpack any common archive
extract() {
  [[ -f $1 ]] || { echo "extract: '$1' is not a file" >&2; return 1; }
  case $1 in
    *.tar.gz|*.tgz)   tar xzf "$1" ;;
    *.tar.bz2|*.tbz2) tar xjf "$1" ;;
    *.tar.xz)         tar xJf "$1" ;;
    *.tar)            tar xf "$1" ;;
    *.zip)            unzip "$1" ;;
    *.gz)             gunzip "$1" ;;
    *.bz2)            bunzip2 "$1" ;;
    *.7z)             7z x "$1" ;;
    *) echo "extract: unknown archive '$1'" >&2; return 1 ;;
  esac
}

# port N: what is listening on a TCP port
port() { lsof -nP -iTCP:"$1" -sTCP:LISTEN; }
