# Commands

Everything you can type once the dotfiles are installed.

- [`dot`](#dot)
- [Shell aliases and functions](#shell-aliases-and-functions)
- [Keys in the shell](#keys-in-the-shell)
- [git aliases](#git-aliases)
- [vim keys](#vim-keys)

## dot

`dot` lives in `bin/`, which is on your `PATH`. Each subcommand is a script in `script/dot/`. Press Tab after `dot` to complete subcommands and options.

### `dot` / `dot update [--macos]`

Brings this Mac in line with the repo:

1. `git pull --ff-only`. This step is skipped if you have local changes.
2. `brew update` and `brew bundle` (installs anything new in the `Brewfile`)
3. `script/bootstrap` (relinks `*.symlink` files)
4. `script/install` (runs every topic's `install.sh`)
5. `antidote update` and vim-plug `PlugUpdate`

`--macos` also reapplies `macos/set-defaults.sh`.

### `dot add <file> [topic]`

Moves a config file into the repo and puts a symlink in its place.

```sh
dot add ~/.tmux.conf                 # → tmux/tmux.conf.symlink (linked by bootstrap)
dot add ~/.config/ghostty/config     # → ghostty/config, plus a link line in ghostty/install.sh
dot add ~/.config/foo/bar.toml mytool  # choose the topic name yourself
```

What it refuses to add:
- **Preference plists** in `~/Library/Preferences`, because macOS ignores symlinked plists. Use `dot macos-watch` instead.
- **Files that look like secrets:** `id_*`, `*.pem`, `*.key`, `.env*`, `*token*`, `*secret*` and similar.

### `dot install <name> [type] [--record-only]`
### `dot uninstall <name> [type] [--record-only]`

Installs or removes a package and edits the `Brewfile` to match. Entries keep their section and comments.

| Type flag | For |
|---|---|
| *(none)* | Formula or cask, detected automatically |
| `--formula`, `--cask` | Force one kind (some names are both) |
| `--mas <id>` | App Store app by id (`mas search <name>` finds it) |
| `--vscode <publisher.ext>` | VS Code extension |
| `--tap <user/repo>` | Homebrew tap |

`--record-only` edits the `Brewfile` without installing or uninstalling. Use it to adopt something that is already installed, or to stop tracking an app without removing it.

> Do not run `brew bundle dump`. It rewrites the `Brewfile` and drops its sections and comments.

### `dot doctor`

A read-only health check. It reports:
- **Links:** missing or broken links (from the link record, see [architecture](architecture.md#linking-and-backups))
- **Brewfile:** packages in the `Brewfile` but not installed, and the other way round
- **Repo:** uncommitted changes, unpushed commits, the pre-commit hook
- **Privacy:** private data in the repo (runs `script/check-private`)
- **Machine:** login shell, git identity, SSH key, antidote, vim-plug, the shell tools
- **mise and secrets:** missing language versions, and Keychain entries listed but absent

### `dot status`

Uncommitted and unpushed changes in the repo.

### `dot macos` / `dot macos-watch`

`dot macos` reapplies `macos/set-defaults.sh`.

`dot macos-watch` finds the `defaults` command for a setting you change by hand. See [Customizing → macOS settings](customizing.md#macos-settings).

### `dot secret set|get|rm|list [NAME]`

Keeps API keys and tokens in the login Keychain (service `dotfiles`), never on disk.

```sh
dot secret set OPENAI_API_KEY   # prompts twice, input hidden; not visible in ps or history
dot secret list                 # names only
dot secret get OPENAI_API_KEY
dot secret rm OPENAI_API_KEY
```

The names (not the values) are listed in `~/.config/dotfiles/secrets`. On startup, each new shell reads every listed value from the Keychain and exports it. This takes about 20 ms per key.
The login Keychain does not sync through iCloud, so enter the keys again on a new Mac.

### `dot edit` / `dot help`

`dot edit` opens the repo in `$VISUAL` or `$EDITOR` (vim by default). `dot help` prints the command list.

## Shell aliases and functions

Defined in `zsh/aliases.zsh` and `zsh/functions.zsh`.

| Command | Does |
|---|---|
| `..` `...` `....` `-` | Up one, two or three folders; back to the previous folder |
| `dotfiles` | `cd` into the repo |
| `ls` `ll` `la` `lt` | eza listing: long with git status, with hidden files, tree |
| `g` | `git` |
| `reload` | Restart the shell |
| `path` | Print `PATH`, one entry per line |
| `update` | Same as `dot` |
| `z <part>` / `zi` | Jump to a frequently used folder / pick one with fzf (zoxide) |
| `mkd <dir>` | Create a folder and `cd` into it |
| `o [path]` | Open in Finder or the default app |
| `fs [path…]` | Size of files or folders |
| `extract <file>` | Unpack any common archive |
| `port <n>` | Show what is listening on a TCP port |
| `flushdns` | Flush the DNS cache |
| `ip` / `localip` | Public IP / local IP |
| `cleanup` | Delete `.DS_Store` files below the current folder |
| `showhidden` / `hidehidden` | Show or hide hidden files in Finder |
| `afk` | Turn the display off (locks the screen) |

## Keys in the shell

| Keys | Does |
|---|---|
| Ctrl+R | Search history with fzf |
| Ctrl+T | Pick a file with fzf (preview with bat) |
| Alt+C | `cd` into a folder picked with fzf |
| `**` Tab | fzf completion, e.g. `vim **<Tab>` |
| ↑ / ↓ | History entries that start with what you have typed |
| → | Accept the grey autosuggestion |
| Ctrl+X Ctrl+E | Edit the current command in `$EDITOR` |
| Leading space | Keep the command out of history (for tokens) |

## git aliases

From `git/gitconfig.symlink`. Run `git aliases` to list them.

| Alias | Runs |
|---|---|
| `git s` | `status -sb` |
| `git co` / `sw` / `br` / `ci` | `checkout` / `switch` / `branch` / `commit` |
| `git amend` | Add staged changes to the last commit, same message |
| `git undo` | Undo the last commit, keep its changes staged |
| `git unstage <file>` | `restore --staged` |
| `git lg` | One-line graph log |
| `git last` | The last commit with its files |
| `git merged` | Branches already merged into the current one |
| `git gone` | Delete local branches whose remote branch is gone |

Diffs are shown with [delta](https://github.com/dandavison/delta).

## vim keys

Leader is Space.

| Keys | Does |
|---|---|
| `Space f` / `Space b` | Find a file / switch buffer (fzf.vim) |
| `Space /` | Search the project (ripgrep) |
| `Space g` | git status (fugitive) |
| `Space w` / `Space q` | Save / quit |
| `Space Space` | Clear search highlight |
| `Ctrl+h/j/k/l` | Move between splits |
| `gcc` / `gc{motion}` | Toggle comments |
| `cs"'` / `ysiw)` | Change surrounding quotes / wrap a word (surround) |
| `%` | Jump between matching pairs, if/else/end (matchit) |
| `<` / `>` in Visual mode | Indent and keep the selection |
