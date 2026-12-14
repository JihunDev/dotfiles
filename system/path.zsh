# User-installed binaries (~/.local/bin) and this repo's bin/ (the `dot` command)
path=("$HOME/.local/bin" "$DOTFILES/bin" $path)
export PATH

# Homebrew llvm is keg-only. Append it (last place) so clang-format, clang-tidy
# and clangd are found, while /usr/bin/clang (Apple's) still compiles.
[[ -n "$HOMEBREW_PREFIX" && -d "$HOMEBREW_PREFIX/opt/llvm/bin" ]] && path+=("$HOMEBREW_PREFIX/opt/llvm/bin")
