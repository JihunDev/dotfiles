# Customizing

These dotfiles are meant to be forked. This page lists what to change to make them yours, and how to keep adding to them later.

## Fork checklist

Before you run `./install.sh` on a machine you care about:

1. **Fork and clone** the repo. Put the clone anywhere; `~/.dotfiles` is a common choice.
2. **`Brewfile`:** remove the apps, App Store apps and VS Code extensions you don't want. Then add your own, with `dot install` or by hand. See [Packages](#packages).
3. **`macos/set-defaults.sh`:** the defaults set dark mode, Dock auto-hide with large icons, and Finder column view. Keep, change or delete each line.
4. **`mise/config.toml` and `mise/install.sh`:** set the global language versions, plus the `EXTRA` versions that are installed but not made global.
5. **`vscode/settings.json`:** replace it with your own settings, or delete the `vscode/` folder.
6. **`zsh/aliases.zsh`:** the folder shortcuts (`ws`, `dl`) assume particular folders exist. Change them to yours.
7. **README badges:** point the CI badge URLs at your fork.

You don't need to touch your git name and email. `script/bootstrap` asks for them and writes them to `~/.gitconfig.local`, which is never committed.

To try the result without touching your real home folder:

```sh
HOME=$(mktemp -d) GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com \
  bash -c 'script/bootstrap && script/install zsh vim git starship'
```

## Packages

The `Brewfile` has sections: Taps, Shell, Command-line tools, Apps, Mac App Store and VS Code extensions. `dot install` and `dot uninstall` put each entry in the right section and keep the comments:

```sh
dot install ripgrep                       # formula
dot install visual-studio-code            # cask (detected)
dot install --mas 497799835               # App Store app by id
dot install --vscode ms-python.python     # VS Code extension
dot install raycast --record-only         # already installed: only record it
dot uninstall some-app --record-only      # stop tracking without uninstalling
```

**Personal apps** don't have to be public. Put them in `Brewfile.local` (git-ignored) and install them with:

```sh
brew bundle --file=Brewfile.local
```

Copy `Brewfile.local` to a new Mac yourself, for example through a password manager or cloud drive.

## Per-machine settings

Every main config includes a local file that is not tracked:

| Config | Local file | Use it for |
|---|---|---|
| zsh | `~/.zshrc.local` | Machine-only aliases, env vars |
| vim | `~/.vimrc.local` | Machine-only options |
| git | `~/.gitconfig.local` | Name, email, signing key, work identity (`includeIf`) |
| SSH | `~/.ssh/config.local` | Servers and work hosts |

> `git config --global …` writes into `git/gitconfig.symlink`, which means into the repo. For a machine-only change, use `git config -f ~/.gitconfig.local …`.

**Secrets** (API keys, tokens) go in the Keychain, never in a file:

```sh
dot secret set GITHUB_TOKEN
```

## zsh and vim plugins

| To | Do |
|---|---|
| Add or remove a zsh plugin | Edit `zsh/plugins.txt` (`user/repo`, one per line), then open a new terminal |
| Add or remove a vim plugin | Edit `vim/plugins.vim` (`Plug 'user/repo'`), then `script/install vim` |
| Update all plugins | `dot` |

In `plugins.txt`, mark plugins that are slow to load with `kind:defer`. Plugins that only add completions get `kind:fpath`.

## Language versions

[mise](https://mise.jdx.dev) manages Python and Ruby (and can manage Node, Go, Rust and others).

```sh
mise use -g python@3.13     # change the global version; this edits mise/config.toml, so commit it
mise use python@3.12        # inside a project: writes mise.toml there
mise ls                     # what is installed
```

Projects with `.python-version` or `.ruby-version` files work as they are.

If you are coming from pyenv or rbenv, `script/install mise` links their existing builds instead of downloading them again.

## macOS settings

`macos/set-defaults.sh` is a list of `defaults write` commands, grouped by area. To find the command for a setting:

```sh
dot macos-watch
```

1. It takes a snapshot of your preferences.
2. Change the setting in System Settings or in an app.
3. Press Enter.
4. It prints the matching `defaults write` lines, with the old values as comments.
5. Paste the lines you want into `macos/set-defaults.sh`.

It skips noise such as window positions and timestamps. Apps from the App Store store their settings in `~/Library/Containers`, and macOS protects some apps' preferences (Music, TV, Mail). Neither shows up, so for those, look up the key by hand.

Apply your changes with `dot macos`.

## Adding a topic

Say you want to manage tmux:

```sh
dot add ~/.tmux.conf          # moves it to tmux/tmux.conf.symlink and links it back
```

Or build a topic by hand:

```
tmux/
  tmux.conf.symlink   → ~/.tmux.conf
  path.zsh            PATH additions (optional)
  aliases.zsh         shell setup (optional)
  completion.zsh      needs compinit (optional)
  install.sh          anything else, e.g. links outside ~ (optional)
```

An `install.sh` looks like this:

```bash
#!/usr/bin/env bash
set -euo pipefail
source "$DOTFILES/script/lib.sh"
link "$DOTFILES/tmux/theme.conf" "$HOME/.config/tmux/theme.conf"
```

Make it safe to run again. Then run `script/install tmux`, check `dot doctor`, and commit. The pre-commit hook checks your shell scripts with ShellCheck.
