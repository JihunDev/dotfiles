# zoxide: `z foo` jumps to the most-used directory matching "foo"; `zi` picks with fzf.
# zoxide asks to be initialised after compinit, so it lives in completion.zsh.
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
