# dotfiles

[![ci](https://github.com/JihunDev/dotfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/JihunDev/dotfiles/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

[English](README.md) | **한국어**

새 Mac을 명령 하나로 설정하고, 이후에도 명령 하나로 같은 상태를 유지합니다.
셸(zsh), 편집기(vim), git, SSH, 언어 버전(mise), 앱, macOS 설정을 다룹니다.
평소 관리는 `dot` 명령 하나로 합니다.

잘 알려진 세 dotfiles의 방식을 바탕으로 합니다.
- [holman/dotfiles](https://github.com/holman/dotfiles)의 주제별 폴더
- [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles)의 macOS 설정 스크립트
- [thoughtbot/dotfiles](https://github.com/thoughtbot/dotfiles)의 `*.local` 개인 설정 파일

## 특징

- **한 번에 설치:** `./install.sh` 하나로 새 Mac에 Command Line Tools, Homebrew, `Brewfile`의 모든 패키지, 링크, 주제별 설치, macOS 설정을 진행합니다. 여러 번 실행해도 안전합니다.
- **이후에는 명령 하나:** `dot`이 pull, 설치, 링크, 플러그인 업데이트를 합니다. `dot doctor`는 달라진 부분을 보여 줍니다.
- **프레임워크 없는 빠른 zsh:** 플러그인은 antidote, 프롬프트는 starship이고, fzf, zoxide, eza, bat, ripgrep을 씁니다. 셸이 약 0.25초 만에 뜹니다.
- **기본기가 갖춰진 vim:** vim-plug와 Vim 9.1 내장 패키지를 씁니다.
- **[mise](https://mise.jdx.dev)로 언어 버전 관리:** Python과 Ruby 버전을 mise가 관리하고, pyenv나 rbenv로 빌드해 둔 버전이 있으면 그대로 재사용합니다.
- **git에 개인정보가 들어가지 않음:**
  - 커밋할 때 홈 경로, 사용자·컴퓨터 이름, git 이름과 이메일, 개인 키, 토큰을 검사해서 발견하면 커밋을 막습니다.
  - 기기별 설정은 git에서 제외되는 `*.local` 파일에 둡니다.
  - 비밀 값은 macOS 키체인에 둡니다(`dot secret`).
- **기존 파일을 잃지 않음:** 링크로 덮일 파일은 먼저 `~/.dotfiles-backup/<시각>/`으로 옮깁니다.
- **CI로 검증:**
  - push할 때마다 ShellCheck, zsh 문법 검사, actionlint를 실행합니다.
  - macOS에서 빈 홈 폴더에 두 번 설치해 보고, 두 번째 실행에서 아무것도 바뀌지 않는지 확인합니다.

## 요구 사항

- **Mac:** Apple Silicon Mac. Homebrew가 `/opt/homebrew`에 있다고 가정합니다. GitHub Actions의 최신 macOS에서 테스트합니다.
- **App Store 로그인:** `Brewfile`에 `mas`(App Store 앱) 항목을 둔다면 App Store에 Apple ID로 로그인해 두어야 합니다.

## 빠른 시작

> **먼저 fork하세요.** 어떤 앱을 깔고 macOS를 어떻게 설정할지는 한 사람의 선택입니다. fork한 뒤 [docs/customizing.md](docs/customizing.md)를 따라 내 것으로 바꾸고 나서 실제 Mac에 적용하세요.

```sh
xcode-select --install                                  # git, 컴파일러
git clone https://github.com/<you>/dotfiles ~/.dotfiles # 어느 폴더든 됩니다
cd ~/.dotfiles && ./install.sh
```

`install.sh`는 다음 순서로 진행합니다.
1. Command Line Tools
2. Homebrew와 `Brewfile`
3. `script/bootstrap`: 링크를 만들고 git 이름과 이메일을 물어봄
4. `script/install`: 주제별 `install.sh` 실행
5. `macos/set-defaults.sh`

끝나면 새 터미널을 여세요.

일부만 써 보고 싶다면 링크를 만든 뒤 원하는 주제만 설치합니다.

```sh
script/bootstrap
script/install zsh vim git
```

## 평소 사용

| 명령 | 하는 일 |
|---|---|
| `dot` | 저장소 pull, `brew bundle`, 링크, 주제별 설치, zsh·vim 플러그인 업데이트 |
| `dot add <파일>` | 설정 파일을 저장소로 옮기고 원래 자리에 링크 |
| `dot install <이름>` | formula, cask, App Store 앱, VS Code 확장을 설치하고 `Brewfile`에 기록 |
| `dot uninstall <이름>` | 삭제하고 `Brewfile`에서도 제거 |
| `dot doctor` | 링크, Brewfile과 실제 설치 차이, 저장소 상태, 개인정보, 도구 점검. 아무것도 바꾸지 않음 |
| `dot macos-watch` | 시스템 설정에서 바꾼 설정에 해당하는 `defaults write` 명령을 출력 |
| `dot secret set <이름>` | API 키를 키체인에 저장하면 새 셸이 `$이름`으로 내보냄 |

`dot help`로 전체 목록을 볼 수 있고, `dot`은 탭 자동완성을 지원합니다. 셸 alias와 vim 단축키까지 포함한 전체 설명은 [docs/commands.md](docs/commands.md)에 있습니다.

## 구성

```
install.sh            처음 설치
Brewfile              개발 도구: 셸 도구, CLI, 앱, App Store, VS Code 확장
bin/dot               평소 쓰는 명령 (bin/은 PATH에 포함)
script/               bootstrap, install, pre-commit, check-private, 공용 함수
script/dot/           dot 하위 명령
<주제>/               도구별 폴더: zsh, vim, git, ssh, mise, starship, fzf, …
docs/                 문서
```

파일 이름으로 동작이 정해지기 때문에, 도구를 추가할 때는 폴더만 하나 만들면 됩니다. 스크립트는 고칠 필요가 없습니다.

| 파일 이름 | 동작 |
|---|---|
| `<주제>/*.symlink` | `~/.<이름>`으로 링크 (예: `zsh/zshrc.symlink` → `~/.zshrc`) |
| `<주제>/path.zsh` | zsh가 가장 먼저 불러옴 (PATH, fpath) |
| `<주제>/*.zsh` | 그다음 불러옴 (옵션, alias, 함수) |
| `<주제>/completion.zsh` | `compinit` 다음에 불러옴 |
| `<주제>/install.sh` | `script/install`과 `dot`이 실행. 다시 실행해도 안전해야 함 |

각 부분이 어떻게 맞물리는지는 [docs/architecture.md](docs/architecture.md)에 있습니다.

## 저장소에 넣지 않는 것

| 파일 | 내용 |
|---|---|
| `~/.gitconfig.local` | git 이름과 이메일 (`script/bootstrap`이 생성) |
| `~/.zshrc.local`, `~/.vimrc.local` | 이 기기에서만 쓰는 설정 |
| `~/.ssh/config.local` | 기기별 SSH 호스트 |
| `Brewfile.local` | 개인 앱 (git 제외). `brew bundle --file=Brewfile.local`로 설치 |
| 키체인 (`dot secret`) | API 키와 토큰 |

## 문서

문서는 영어로 작성되어 있습니다.

- [Customizing](docs/customizing.md): fork 후 바꿀 것, Brewfile, 플러그인, 언어 버전, macOS 설정, 주제 추가
- [Commands](docs/commands.md): `dot`, 셸 alias와 함수, git alias, vim 단축키
- [Architecture](docs/architecture.md): 불러오는 순서, 링크와 백업, 스크립트, CI
- [Troubleshooting](docs/troubleshooting.md): 자주 겪는 문제, 전부 되돌리는 방법

## 기여

버그 제보, 수정, 아이디어 모두 환영합니다. [CONTRIBUTING.md](CONTRIBUTING.md)를 먼저 읽어 주세요. 이 프로젝트는 [행동 강령](CODE_OF_CONDUCT.md)을 따릅니다.
보안 문제는 공개 이슈로 올리지 말고 [SECURITY.md](SECURITY.md)의 방법으로 알려 주세요.

## 라이선스

[MIT](LICENSE). 자유롭게 fork하고, 고치고, 공유하세요.

## 감사의 말

[holman/dotfiles](https://github.com/holman/dotfiles), [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles), [thoughtbot/dotfiles](https://github.com/thoughtbot/dotfiles), [antidote](https://antidote.sh), [starship](https://starship.rs), [mise](https://mise.jdx.dev), [vim-plug](https://github.com/junegunn/vim-plug), 그리고 `Brewfile`에 있는 모든 도구의 제작자들께 감사드립니다.
