# Architecture

How the repo is put together, for anyone changing it.

## Topics

Each top-level folder is a *topic*: one tool or area, such as `zsh/`, `git/` or `mise/`. Scripts discover files by name, so a new topic needs no changes anywhere else.

| File | Picked up by | Effect |
|---|---|---|
| `<topic>/<name>.symlink` | `script/bootstrap` | Linked to `~/.<name>` |
| `<topic>/path.zsh` | `~/.zshrc` | Sourced first |
| `<topic>/*.zsh` | `~/.zshrc` | Sourced second |
| `<topic>/completion.zsh` | `~/.zshrc` | Sourced after `compinit` |
| `<topic>/install.sh` | `script/install`, `dot` | Run with `bash`, `$DOTFILES` set |

Files that live somewhere other than `~/.<name>` are linked from the topic's `install.sh` with the `link` helper. For example, `starship/install.sh` links `~/.config/starship.toml`.

## Shell startup

`~/.zprofile` (login shells) puts Homebrew on `PATH` with `brew shellenv`.

`~/.zshrc` is a link to `zsh/zshrc.symlink`. It finds the repo by resolving its own symlink, so the repo can be cloned anywhere, and exports that path as `$DOTFILES`. Then it sources:

1. every `*/path.zsh`, in alphabetical order of topic
2. every other `*/*.zsh`, except `completion.zsh`
3. `compinit`
4. every `*/completion.zsh`. `zsh/` sorts last, so syntax highlighting loads after everything else.
5. `~/.zshrc.local`, if it exists

A few rules keep startup fast (about 0.25 s):
- **Plugins:** antidote compiles `zsh/plugins.txt` into a static file in `~/.cache/zsh`, and rebuilds it only when the list changes. Slow plugins are marked `kind:defer`, so they load after the first prompt.
- **Missing tools:** every tool is guarded with `command -v`, so a missing tool never breaks the shell.
- **New-terminal notice:** `zsh/notice.zsh` runs one `git status` to warn about uncommitted or unpushed changes in the repo.
- **Secrets:** `zsh/secrets.zsh` exports the Keychain entries listed in `~/.config/dotfiles/secrets`.

## Linking and backups

All links are made by `link SRC DEST` in `script/lib.sh`:

- If `DEST` already points at `SRC`, nothing happens.
- If something else is at `DEST`, it is moved to `~/.dotfiles-backup/<YYYYmmdd-HHMMSS>/` first. Nothing is overwritten or deleted.
- Every link is recorded as `DEST<TAB>SRC` in `~/.local/state/dotfiles/links`. `dot doctor` checks each recorded link, and [Troubleshooting](troubleshooting.md#undo-everything) uses the list to undo them.

This is why the repo does not use GNU Stow: Stow refuses to replace files a fresh Mac already has, such as `~/.zprofile`.

## Scripts

| Script | Role |
|---|---|
| `install.sh` | First run: Command Line Tools → Homebrew → `brew bundle` → bootstrap → install → macOS defaults |
| `script/bootstrap` | Links `*.symlink` files, writes `~/.gitconfig.local`, installs the pre-commit hook |
| `script/install [topic…]` | Runs topic installers (all, or the ones named) |
| `script/lib.sh` | Output helpers (`info`, `ok`, `warn`, `err`, `die`), `link`, `load_brew` |
| `script/pre-commit` | The git hook: `check-private`, ShellCheck, `zsh -n`, actionlint |
| `script/check-private` | Searches tracked and new files for private data |
| `bin/dot` | Dispatches to `script/dot/*.sh` |
| `script/dot/brewfile.py` | Adds and removes `Brewfile` entries without disturbing sections |
| `script/dot/plistdiff.py` | Snapshots and diffs `~/Library/Preferences` for `dot macos-watch` |

Shell scripts are written for the bash 3.2 that ships with macOS. That means no associative arrays and no `mapfile`, and empty arrays are expanded as `${arr[@]+"${arr[@]}"}`. The Python helpers use only the standard library and run with `/usr/bin/python3`.

Every `install.sh` must be **idempotent**: running it a second time changes nothing and prints no "backed up" lines. CI checks this.

## Privacy checks

`script/check-private` builds its patterns from the machine it runs on:
- your home path and user name
- the computer name and local host name
- your git `user.name` and `user.email`
- common private key and token formats

It searches every tracked or new file for them. A match fails the pre-commit hook and shows up in `dot doctor`. Values shorter than four characters are skipped, because they would match everywhere.

## CI

`.github/workflows/ci.yml` runs on every push and pull request. Changes to Markdown files alone skip it.

| Job | Runner | Checks |
|---|---|---|
| `lint` | Ubuntu | `script/pre-commit`: privacy, ShellCheck, `zsh -n`, actionlint |
| `install` | macOS | Steps below |

The `install` job:
1. Checks that the `Brewfile` parses.
2. Installs the shell tools section and mise.
3. Runs `script/bootstrap` and `script/install zsh vim git starship mise` twice, in an empty `$HOME`. The second run must not back up anything or fail.
4. Starts zsh and vim and requires empty stderr.
5. Prints `dot doctor`, as a report only.

App Store apps, casks and SSH key generation are not exercised in CI.
