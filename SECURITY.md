# Security policy

## Supported versions

Only the latest commit on `main` is supported. Run `dot` to update.

## Reporting a vulnerability

Please **do not open a public issue**. Use GitHub's private reporting form instead:

**[Report a vulnerability](../../security/advisories/new)** (Security tab → *Report a vulnerability*)

Include:
- what is affected (a file or command)
- how to reproduce it
- what an attacker could do with it

You should get a reply within a week. A fix is released as soon as it is ready, and you are credited unless you would rather not be.

## What counts

These are in scope:
- **Leaks:** a script that writes, logs or commits secrets or private data, or a privacy check (`script/check-private`, `dot add`'s secret filter) that misses something it should catch
- **Insecure defaults:** for example in `ssh/config` or `git/gitconfig.symlink`
- **Unsafe shell code:** command injection or unsafe quoting in the scripts
- **Supply chain:** risks in how tools and plugins are fetched

These are out of scope:
- bugs in Homebrew, zsh, vim or other upstream tools; report those to their projects
- the contents of your own fork

## Keeping your own setup safe

- Keep tokens in the Keychain with `dot secret`, not in `~/.zshrc.local` or any file in the repo.
- Keep the pre-commit hook installed (`dot doctor` checks it). Bypass it with `--no-verify` only when you know why.
- Before you make a fork public, run `script/check-private` and review `git log -p`.
