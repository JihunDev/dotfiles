# When a new terminal opens, say so if the dotfiles repo has work that is not committed or pushed,
# so edits made through the symlinks (~/.zshrc, ~/.vimrc, …) don't get lost. Costs one `git status`.
[[ -o interactive && -d "$DOTFILES/.git" ]] || return 0

() {
  local changes ahead
  changes=$(git -C "$DOTFILES" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  ahead=$(git -C "$DOTFILES" rev-list --count '@{u}..HEAD' 2>/dev/null) || ahead=0
  (( changes )) && print -P "%F{yellow}dotfiles:%f ${changes} uncommitted change(s): %Bdot status%b"
  (( ahead ))   && print -P "%F{yellow}dotfiles:%f ${ahead} commit(s) not pushed: %Bgit -C \$DOTFILES push%b"
  return 0
}
