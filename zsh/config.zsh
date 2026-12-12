# Shell options, history, and key bindings: plain zsh, no framework (no oh-my-zsh).

# ── History ──────────────────────────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt EXTENDED_HISTORY        # save timestamps and durations
setopt SHARE_HISTORY           # share history across open terminals (implies incremental append)
setopt HIST_IGNORE_ALL_DUPS    # drop older duplicates of a command
setopt HIST_IGNORE_SPACE       # a leading space keeps a command out of history (for secrets)
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY             # !! expands into the prompt instead of running at once

# ── Directories ──────────────────────────────────────────────────────────────
setopt AUTO_CD                 # type a directory name to cd into it
setopt AUTO_PUSHD              # cd keeps a stack: `cd -<TAB>` to go back
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT

# ── Misc ─────────────────────────────────────────────────────────────────────
setopt INTERACTIVE_COMMENTS    # allow # comments in the interactive shell
setopt NO_BEEP

# ── Key bindings (emacs style) ───────────────────────────────────────────────
bindkey -e
# ↑/↓ search history for commands starting with what is already typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
# Option+←/→ move by word
bindkey '^[b' backward-word
bindkey '^[f' forward-word
# Ctrl+X Ctrl+E: edit the current command in $EDITOR
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line
