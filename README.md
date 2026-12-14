# dotfiles

[![ci](https://github.com/JihunDev/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/JihunDev/dotfiles/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**English** | [한국어](README.ko.md)

Set up a new Mac in one command, and keep it in step with one more.
These dotfiles cover the shell (zsh), the editor (vim), git, SSH, language versions (mise), apps and macOS preferences.
A single `dot` command handles everyday upkeep.

It builds on three well-known setups:
- the topic folders of [holman/dotfiles](https://github.com/holman/dotfiles)
- the macOS defaults script of [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles)
- the `*.local` override files of [thoughtbot/dotfiles](https://github.com/thoughtbot/dotfiles)

## Features

- **One-step install.** `./install.sh` sets up a fresh Mac: Command Line Tools, Homebrew, every package in the `Brewfile`, symlinks, topic installers and macOS preferences. It is safe to run again.
- **One command afterwards.** Run `dot` to pull, install, relink and update plugins. `dot doctor` reports what has drifted.
- **Fast zsh without a framework.** antidote for plugins, starship for the prompt, plus fzf, zoxide, eza, bat and ripgrep. The shell starts in about 0.25 s.
- **Vim with sensible defaults.** vim-plug and Vim 9.1's built-in packages.
- **Language versions with [mise](https://mise.jdx.dev).** Python and Ruby versions come from mise, and it reuses builds from pyenv or rbenv if you have them.
- **Nothing private in git:**
  - A pre-commit hook blocks home paths, user and host names, your git identity, private keys and tokens.
  - Per-machine settings live in git-ignored `*.local` files.
  - Secrets live in the macOS Keychain (`dot secret`).
- **Existing files are never lost.** Anything a link would replace is moved to `~/.dotfiles-backup/<time>/` first.
- **Tested in CI.** Every push runs ShellCheck, a zsh syntax check and actionlint. A macOS runner also installs the dotfiles into an empty home folder twice: the second run must change nothing.

## Requirements

- macOS on Apple Silicon. Homebrew is expected at `/opt/homebrew`. Tested on the latest macOS that GitHub Actions offers.
- An Apple ID signed in to the App Store, if you keep `mas` entries in the `Brewfile`.

## Quick start

> **Fork first.** These files reflect one person's choices: which apps, which macOS settings. Fork the repo, then follow [docs/customizing.md](docs/customizing.md) to make it yours before running it on a machine you care about.

```sh
xcode-select --install                                  # git, compilers
git clone https://github.com/<you>/dotfiles ~/.dotfiles # any folder works
cd ~/.dotfiles && ./install.sh
```

`install.sh` runs these steps in order:
1. Command Line Tools
2. Homebrew and the `Brewfile`
3. `script/bootstrap`: creates the links and asks for your git name and email
4. `script/install`: runs each topic's `install.sh`
5. `macos/set-defaults.sh`

Open a new terminal when it finishes.

To try only part of it, run the topics you want after `script/bootstrap`:

```sh
script/bootstrap
script/install zsh vim git
```

## Everyday use

| Command | What it does |
|---|---|
| `dot` | Pull the repo, `brew bundle`, relink, run topic installers, update zsh and vim plugins |
| `dot add <file>` | Move a config file into the repo and link it back |
| `dot install <name>` | Install a formula, cask, App Store app or VS Code extension, and record it in the `Brewfile` |
| `dot uninstall <name>` | Uninstall it and remove it from the `Brewfile` |
| `dot doctor` | Check links, Brewfile drift, repo state, private data and tools. It changes nothing. |
| `dot macos-watch` | Change a setting in System Settings and get the `defaults write` command for it |
| `dot secret set <NAME>` | Store an API key in the Keychain; new shells export it as `$NAME` |

`dot help` lists everything, and `dot` has tab completion. The full reference, including shell aliases and vim keys, is in [docs/commands.md](docs/commands.md).

## What's inside

```
install.sh            first-time setup
Brewfile              development tools: shell tools, CLIs, apps, App Store, VS Code extensions
bin/dot               everyday command (bin/ is on PATH)
script/               bootstrap, install, pre-commit, check-private, shared helpers
script/dot/           the dot subcommands
<topic>/              one folder per tool: zsh, vim, git, ssh, mise, starship, fzf, …
docs/                 documentation
```

Files are wired up by name, so adding a tool means adding a folder. You do not need to edit any script.

| File name | Effect |
|---|---|
| `<topic>/*.symlink` | Linked to `~/.<name>`, e.g. `zsh/zshrc.symlink` → `~/.zshrc` |
| `<topic>/path.zsh` | Loaded first by zsh (PATH, fpath) |
| `<topic>/*.zsh` | Loaded next (options, aliases, functions) |
| `<topic>/completion.zsh` | Loaded after `compinit` |
| `<topic>/install.sh` | Run by `script/install` and `dot`; must be safe to rerun |

How the pieces fit together is in [docs/architecture.md](docs/architecture.md).

## Kept out of the repo

| File | Holds |
|---|---|
| `~/.gitconfig.local` | Your git name and email (created by `script/bootstrap`) |
| `~/.zshrc.local`, `~/.vimrc.local` | Settings for this machine only |
| `~/.ssh/config.local` | Per-machine SSH hosts |
| `Brewfile.local` | Personal apps (git-ignored); install with `brew bundle --file=Brewfile.local` |
| Keychain (`dot secret`) | API keys and tokens |

## Documentation

- [Customizing](docs/customizing.md): fork checklist, Brewfile, plugins, language versions, macOS settings, adding a topic
- [Commands](docs/commands.md): `dot`, shell aliases and functions, git aliases, vim keys
- [Architecture](docs/architecture.md): load order, linking and backups, scripts, CI
- [Troubleshooting](docs/troubleshooting.md): common problems, and how to undo everything

## Contributing

Bug reports, fixes and ideas are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) first. This project follows a [Code of Conduct](CODE_OF_CONDUCT.md).
To report a security problem, see [SECURITY.md](SECURITY.md) and do not open a public issue.

## License

[MIT](LICENSE). Fork it, change it, share it.

## Acknowledgements

[holman/dotfiles](https://github.com/holman/dotfiles), [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles), [thoughtbot/dotfiles](https://github.com/thoughtbot/dotfiles), [antidote](https://antidote.sh), [starship](https://starship.rs), [mise](https://mise.jdx.dev), [vim-plug](https://github.com/junegunn/vim-plug) and the authors of every tool in the `Brewfile`.
