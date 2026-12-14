# Contributing

Thanks for taking the time to help. Bug reports, fixes, docs and ideas are all welcome.

This is a personal dotfiles repo that others fork. Changes that help everyone are the best fit: fixes, safety, speed, docs and conventions. Taste is a poor fit. A different theme, a different set of apps or your favourite aliases belong in your fork.

## Reporting a bug

[Open an issue](../../issues/new/choose) and include:
- your macOS version and chip (`sw_vers`, `uname -m`)
- the command you ran and its full output
- the output of `dot doctor`, if the dotfiles are installed

Remove anything private from the output before you post it.

Security problems are different: please follow [SECURITY.md](SECURITY.md) instead of opening an issue.

## Making a change

1. Fork the repo and create a branch.
2. Run `script/bootstrap` once in your clone. It installs the pre-commit hook.
3. Make the change. Keep to the conventions below.
4. Test it without touching your real home folder:
   ```sh
   HOME=$(mktemp -d) GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com \
     bash -c 'script/bootstrap && script/install zsh vim git starship && script/install zsh vim git starship'
   ```
   The second run must print no "backed up" or "failed" lines.
5. Commit. The hook runs the same checks as CI: private data, ShellCheck, `zsh -n` and actionlint. To run them by hand, use `script/pre-commit`.
6. Open a pull request and fill in the template.

## Conventions

- **Topics:** follow the naming rules in [docs/architecture.md](docs/architecture.md#topics). A new tool gets its own folder; avoid editing shared scripts for it.
- **Idempotence:** every `install.sh` must be safe to run again and must change nothing on the second run.
- **bash 3.2:** scripts run on the bash that ships with macOS. Avoid associative arrays and `mapfile`.
- **Guard optional tools:** use `command -v tool >/dev/null && …` so a missing tool never breaks the shell.
- **Startup time:** don't add work to shell startup without measuring it. See [Troubleshooting](docs/troubleshooting.md#shell).
- **No private data:** no home paths, names, emails, hostnames or tokens. Use `$HOME`, `$DOTFILES` and the `*.local` files.
- **Comments:** say *why*, briefly, in English.
- **Docs:** update the README, the `docs/` pages and `CHANGELOG.md` when behaviour changes.

## Commit messages

- Start with a short summary in the imperative, such as "Add tmux topic" or "fzf: load key bindings only in a terminal".
- Add a body that explains why, when that isn't obvious.
- Put one logical change in each commit.
