# Changelog

Notable changes to this project. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
The project is not versioned: changes are listed by date, newest first.

## Unreleased

### Added
- English README, plus a Korean translation (`README.ko.md`).
- Documentation in `docs/`: customizing, commands, architecture, troubleshooting.
- Open-source project files:
  - `LICENSE` (MIT)
  - `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`
  - issue and pull request templates
  - Dependabot for GitHub Actions

### Changed
- CI uses `actions/checkout@v7` (Node 24; the old v4 ran on deprecated Node 20).

## 2026-12-14

### Added
- Tools for embedded C/C++ and Python: uv, ruff, ninja, ccache, cppcheck, bear, tio, plus the VS Code Ruff, Serial Monitor and Hex Editor extensions.
- Homebrew llvm on `PATH`, after Apple's tools: `clang-format` and `clang-tidy` are found, and Apple clang still compiles.

### Removed
- swiftlint and xcodegen.
- The VS Code extensions isort, CMake (twxs), code-stats and chat-customizations-evaluations.

### Fixed
- fzf key bindings load only in a terminal. Without one, zsh printed `can't change option: zle`.

## 2026-12-12

### Added
- First release:
  - topic layout and `install.sh`
  - the `dot` command: update, add, install, uninstall, doctor, status, macos, macos-watch, secret
  - zsh with antidote and starship
  - vim with vim-plug
  - mise for language versions
  - the pre-commit privacy check
  - CI on Linux and macOS
