# Troubleshooting

Start with `dot doctor`. It lists most problems along with the command that fixes them.

## Install

**`install.sh` stops right after it starts.**
The Command Line Tools installer opened a dialog. Finish it, then run `./install.sh` again.

**`brew bundle` reports failed entries.**
- **App Store apps:** these need you to be signed in to the App Store.
- **Apps you installed by hand:** let Homebrew take them over with `brew install --cask --adopt <name>`.
- **Everything else:** fix the entry, then rerun. `install.sh` and `dot` are safe to run again.

**The script asks for my git name and email, or skips that step.**
`script/bootstrap` writes them to `~/.gitconfig.local` the first time. Without a terminal (CI, scripts), it reads `GIT_AUTHOR_NAME` and `GIT_AUTHOR_EMAIL` instead. If those are not set either, it skips this step and prints a warning.

**`mise` warns that a config file is not trusted.**
Run `script/install mise`. It runs `mise trust` on the linked config.

**A Python version fails to install with "No GitHub artifact attestations".**
mise can verify only some older patch releases. Pin a minor version (`"3.11"`) instead of an exact patch (`"3.11.9"`) in `mise/config.toml`.

## Shell

**The shell feels slow.**
Measure it first:

```sh
for i in 1 2 3; do /usr/bin/time zsh -i -c exit; done
```

To see what is slow, add `zmodload zsh/zprof` at the top of `~/.zshrc` and `zprof` at the bottom, then open a new terminal. Plugins that are slow to load belong under `kind:defer` in `zsh/plugins.txt`.

**`can't change option: zle` appears when zsh runs without a terminal.**
fzf's key bindings need a terminal, so `fzf/completion.zsh` loads them only when there is one. If you add other widgets, guard them with `[[ -t 0 ]]` in the same way.

**A command or alias is missing.**
Tools are guarded with `command -v`, so a missing package fails silently. Run `dot doctor`, or `brew bundle --file="$DOTFILES/Brewfile"`.

**`git diff` fails, complaining about `delta`.**
`.gitconfig` uses delta as its pager. Install the `Brewfile` packages (`brew bundle`) before linking. `install.sh` already runs them in that order.

## Committing

**The pre-commit hook blocks my commit.**
It prints the file and line that matched. Usually that is a home path, your name or email, or a token. Remove the match, then commit again.
If the match is intended (for example a test address), commit once with `git commit --no-verify`.

**`dot doctor` says the Brewfile and the installed packages differ.**
- **Installed, but not in the Brewfile:** record it with `dot install <name> --record-only`, or uninstall it.
- **In the Brewfile, but not installed:** run `dot`.

## macOS settings

**`dot macos-watch` doesn't see a change I made.**
It cannot read:
- settings of App Store (sandboxed) apps, which live in `~/Library/Containers`
- preferences that macOS protects (Music, TV, Podcasts, Mail)

Look those keys up by hand with `defaults read`.

**macOS asks for permission while `dot macos-watch` runs.**
Some preference files are behind privacy permissions. You can click **Don't Allow**: it skips the protected domains anyway.

**A setting from `set-defaults.sh` doesn't take effect.**
Some settings need the app to restart, or a logout. The script restarts Dock and Finder; for anything else, log out and back in.

## Undo everything

Every link is recorded in `~/.local/state/dotfiles/links`. To remove the links and restore your old files:

```sh
# 1. Remove the symlinks the dotfiles created
while IFS=$'\t' read -r dest src; do
  [ -L "$dest" ] && rm "$dest"
done < ~/.local/state/dotfiles/links

# 2. Restore what was there before (pick the oldest backup)
ls ~/.dotfiles-backup/
cp -a ~/.dotfiles-backup/<time>/. ~/
```

Backups keep only the file name. A file backed up from a subfolder (such as `~/.config/starship.toml`) has to be moved back to that folder by hand.

Installed packages stay installed. Remove any you no longer want with `brew uninstall <name>`.
Do not use `brew bundle cleanup` for this: it uninstalls everything that is *not* in the Brewfile, which is the opposite of what you want here.
