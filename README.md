# dotfiles

새 Mac을 지금 환경과 같게 만드는 설정 모음. [holman/dotfiles](https://github.com/holman/dotfiles)의 주제별 폴더 방식을 바탕으로 [mathiasbynens/dotfiles](https://github.com/mathiasbynens/dotfiles)의 macOS 설정 스크립트, [thoughtbot/dotfiles](https://github.com/thoughtbot/dotfiles)의 `*.local` 개인 설정 방식을 가져왔습니다.

## 새 Mac에서

```sh
xcode-select --install          # git 사용을 위해 먼저 설치
git clone https://github.com/<you>/dotfiles ~/.dotfiles
cd ~/.dotfiles && ./install.sh
```

시작 전에 App Store에 로그인해 두세요(`mas` 앱 설치에 필요). 저장소는 어디에 받아도 됩니다. `.zshrc`가 심볼릭 링크를 따라가 저장소 위치를 알아냅니다.

`install.sh` 순서: Command Line Tools → Homebrew와 `Brewfile` → `script/bootstrap`(링크, git 이름과 이메일) → `script/install`(주제별 `install.sh`) → `macos/set-defaults.sh`

## 평소 관리: `dot` 하나로

| 명령 | 하는 일 |
|---|---|
| `dot` (`dot update`) | git pull → brew bundle → 링크 → 주제별 install.sh → zsh/vim 플러그인 업데이트. `--macos`를 붙이면 macOS 설정도 다시 적용 |
| `dot add <파일> [주제]` | 설정 파일을 저장소로 옮기고 원래 위치에 링크. `~/.tmux.conf` → `tmux/tmux.conf.symlink`, `~/.config/ghostty/config` → `ghostty/config` + `ghostty/install.sh`에 링크 줄 추가 |
| `dot install <이름>` | 설치하고 Brewfile의 알맞은 섹션에 기록. formula와 cask는 자동 판별. `--mas <id>`, `--vscode <id>`, `--tap`. 이미 설치된 앱은 `--record-only` |
| `dot uninstall <이름>` | 삭제하고 Brewfile에서도 제거 (`--record-only`면 Brewfile만) |
| `dot doctor` | 링크, Brewfile과 실제 설치 차이, 저장소 상태(커밋·push), 개인정보, 셸·도구 상태 점검. 아무것도 바꾸지 않음 |
| `dot status` | 커밋 안 한 변경과 push 안 한 커밋 |
| `dot macos-watch` | 설정을 바꾸기 전후의 `~/Library/Preferences`를 비교해 그 변경에 해당하는 `defaults write` 명령을 출력. 남길 것을 `macos/set-defaults.sh`에 붙여 넣기 |
| `dot secret set\|get\|rm\|list <이름>` | API 키 같은 비밀 값을 macOS 키체인에 저장. 새 셸이 환경 변수로 내보냄 |
| `dot macos` / `dot edit` / `dot help` | macOS 설정 적용 / 저장소 열기 / 도움말 |

`dot`은 탭 자동완성을 지원합니다.

**자동으로 막아 주는 것**
- `dot add`는 `~/Library/Preferences`의 plist(링크하면 macOS가 무시함)와 키·토큰처럼 보이는 파일(`id_*`, `*.pem`, `.env`, `*token*` 등)을 거부합니다.
- 새 터미널을 열 때 저장소에 커밋·push 안 한 변경이 있으면 한 줄로 알려 줍니다. 링크된 파일(`~/.zshrc` 등)을 고친 뒤 커밋을 잊지 않게 하려는 것입니다.
- 커밋할 때 pre-commit 훅(`script/pre-commit`)이 개인정보 검사, ShellCheck, `zsh -n` 문법 검사, actionlint(워크플로)를 실행하고 실패하면 커밋을 막습니다. 한 번만 건너뛰려면 `git commit --no-verify`.
- GitHub에 push하면 CI(`.github/workflows/ci.yml`)가 같은 검사를 Linux에서 돌리고, macOS에서 빈 홈 폴더에 셸 도구·zsh·vim·git·starship·mise를 **두 번** 설치합니다. 두 번째 실행에서 아무것도 바뀌지 않는지, zsh와 vim이 오류 없이 뜨는지 확인합니다. App Store 앱과 SSH 키 생성은 제외합니다.

**일상 흐름**: 설정을 바꾸거나 `dot add`/`dot install` → 새 터미널의 알림 확인 → 커밋. 가끔 `dot doctor`.

## 구조: 주제별 폴더

```
install.sh              처음 설치할 때 쓰는 진입점
Brewfile                개발 도구만 (셸 도구, CLI, 개발 앱, Xcode, VS Code 확장). 개인 앱은 Brewfile.local
bin/dot                 평소 동기화 명령 (bin/은 PATH에 포함)
script/                 bootstrap(링크) · install(주제별 install.sh, `script/install zsh vim`처럼 골라서도 가능)
                        pre-commit(훅) · check-private(개인정보 검사) · lib.sh
script/dot/             dot 하위 명령 구현 (update, add, package, doctor, macos-watch, secret, brewfile.py, plistdiff.py)
.github/workflows/      CI
```

| 폴더 | 들어 있는 것 | 참고한 곳 |
|---|---|---|
| `zsh/` | `.zshrc`(로더), `.zprofile`, 셸 옵션과 히스토리, 키 바인딩, 프롬프트, 자동완성, alias, 함수, **플러그인 목록 `plugins.txt`(antidote)** | holman, mathiasbynens, antidote, oh-my-zsh 없는 순수 zsh 구성 |
| `system/` | PATH, 환경 변수, `.hushlogin` | mathiasbynens `.exports` |
| `git/` | `.gitconfig`(git 코어 개발자 권장 설정, alias, delta), 전역 gitignore, `.gitconfig.local` 템플릿 | GitButler 글, jvns, thoughtbot |
| `ssh/` | `~/.ssh/config`(키체인, `config.local` include), 키 생성 | GitHub 문서, thoughtbot |
| `vim/` | `.vimrc`, **플러그인 목록 `plugins.vim`(vim-plug)**, Vim 9.1 내장 패키지(editorconfig, comment, matchit) | mathiasbynens, vim-plug |
| `editorconfig/` | 전역 `.editorconfig` | |
| `starship/` | 프롬프트 설정 | |
| `fzf/` `zoxide/` | 퍼지 검색(Ctrl+R, Ctrl+T, Alt+C), `z` 디렉터리 이동 | |
| `vscode/` | `settings.json` (확장은 Brewfile) | |
| `mise/` | 언어 버전(python 3.11·3.14 전역, ruby 3.3.0은 설치만). pyenv와 rbenv 대체 | mise |
| `docker/` | Docker 자동완성 | |
| `macos/` | `set-defaults.sh` | mathiasbynens `.macos` |
| `homebrew/` | Homebrew 설치 | |

### 파일 이름 규칙

| 이름 | 동작 |
|---|---|
| `*.symlink` | `~/.<이름>`으로 링크 (`zsh/zshrc.symlink` → `~/.zshrc`) |
| `*/path.zsh` | 셸이 가장 먼저 불러옴 (PATH, fpath) |
| `*/*.zsh` | 그다음 불러옴 (설정, alias) |
| `*/completion.zsh` | `compinit` 다음에 불러옴 (fzf, zoxide, zsh 플러그인처럼 compinit 이후에 와야 하는 것). `zsh/`가 알파벳순 마지막이라 syntax-highlighting이 맨 마지막에 로드됨 |
| `*/install.sh` | `script/install`과 `dot`이 실행. 다시 실행해도 안전하게 작성 |

새 도구를 추가하려면 폴더를 하나 만들고 위 규칙에 맞는 파일을 넣으면 됩니다. 다른 스크립트는 고칠 필요가 없습니다.

## zsh와 vim 설정 관리

설정과 플러그인 목록이 모두 저장소에 있고 `~/.zshrc`와 `~/.vimrc`는 저장소를 가리키는 링크입니다. 파일을 고치면 바로 적용됩니다.

| 하고 싶은 일 | 방법 |
|---|---|
| zsh 플러그인 추가/삭제 | `zsh/plugins.txt`에 `user/repo` 한 줄 추가·삭제 → 새 터미널 (antidote가 자동으로 다시 빌드) |
| vim 플러그인 추가/삭제 | `vim/plugins.vim`에 `Plug 'user/repo'` 추가·삭제 → `script/install vim` |
| 플러그인 업데이트 | `dot` (antidote update + PlugUpdate) |
| zsh와 vim만 설정·재설치 | `script/install zsh vim` |
| 이 기기에서만 다르게 | `~/.zshrc.local`, `~/.vimrc.local` (저장소에 넣지 않음) |

zsh 플러그인: zsh-completions(추가 자동완성), zsh-autosuggestions(히스토리 기반 회색 제안), fast-syntax-highlighting. 자동완성 정의는 compinit 전에 넣고, 나머지 둘은 프롬프트가 뜬 직후에 불러와서(`kind:defer`) 셸이 빨리 뜹니다.

vim 플러그인: gruvbox, lightline, vim-sensible, vim-surround, vim-repeat, vim-fugitive, vim-gitgutter, fzf.vim.

## 자주 쓰는 것

| 입력 | 동작 |
|---|---|
| Ctrl+R / Ctrl+T / Alt+C | 히스토리 / 파일 / 디렉터리 퍼지 검색 |
| ↑ ↓ | 입력한 글자로 시작하는 명령만 히스토리에서 찾기 |
| `z 이름` | 자주 가는 디렉터리로 이동 |
| `ll` `la` `lt` | eza 목록 보기 (git 상태 포함), 트리 |
| `mkd` `o` `fs` `extract` `port 3000` | 디렉터리 만들고 이동, Finder에서 열기, 용량 보기, 압축 풀기, 포트 사용 확인 |
| `g s` `g lg` `g amend` `g undo` `g gone` | git 상태, 그래프 로그, 마지막 커밋 수정, 마지막 커밋 취소, 원격에서 지운 브랜치 정리 |
| `flushdns` `localip` `ip` `cleanup` | DNS 캐시 비우기, IP 보기, .DS_Store 삭제 |
| 명령 앞에 공백 | 히스토리에 남기지 않음 (토큰 입력할 때) |
| vim `Space f` / `Space b` / `Space /` / `Space g` | 파일 찾기, 버퍼 목록, 프로젝트 안에서 검색(rg), git 상태 |
| vim `Space w` / `Space q` / `gcc` / `cs"'` | 저장, 닫기, 주석 토글, 감싼 따옴표 바꾸기 |
| vim `Ctrl+h/j/k/l` | 분할 창 사이 이동 |

## 언어 버전: mise

pyenv와 rbenv 대신 [mise](https://mise.jdx.dev) 하나로 관리합니다. 전역 버전은 `mise/config.toml`(→ `~/.config/mise/config.toml`)에 있습니다.

| 하고 싶은 일 | 방법 |
|---|---|
| 전역 버전 바꾸기 | `mise use -g python@3.13` (링크를 통해 저장소 파일이 바뀌므로 커밋) |
| 프로젝트별 버전 | 프로젝트에서 `mise use python@3.12` → `mise.toml` 생성. 기존 `.python-version`, `.ruby-version`도 그대로 인식 |
| 설치·확인 | `script/install mise`, `mise ls` |

`script/install mise`는 `~/.pyenv`, `~/.rbenv`에 이미 빌드된 버전이 있으면 다시 받지 않고 링크해서 씁니다. 그래서 이 Mac에서는 3.11.9가 그대로 쓰이고, 새 Mac에서는 서명이 확인된 최신 3.11.x를 받습니다. `~/.pyenv`, `~/.rbenv`를 지우려면 먼저 `~/.local/share/mise/installs/{python,ruby}/` 안의 해당 링크를 지우고 `script/install mise`로 다시 받으세요(링크가 그 폴더를 가리킴).

## 비밀 값: `dot secret`

```sh
dot secret set OPENAI_API_KEY    # 값은 security 명령이 직접 숨김 입력으로 받음 (ps, 히스토리에 안 남음)
dot secret list                  # 이름만
dot secret rm OPENAI_API_KEY
```

값은 로그인 키체인(서비스 이름 `dotfiles`)에만 저장되고 디스크나 git에는 남지 않습니다. 이름 목록만 `~/.config/dotfiles/secrets`에 있으며, 새 셸이 그 목록대로 키체인에서 읽어 `export`합니다(하나에 약 20 ms). 로그인 키체인은 iCloud로 동기화되지 않으므로 새 Mac에서는 다시 입력해야 합니다.

## 저장소에 넣지 않는 것

- `~/.gitconfig.local`: git 이름과 이메일 (`bootstrap`이 물어보고 생성)
- `~/.zshrc.local`: 이 기기 전용 설정 (토큰은 `dot secret` 권장)
- `~/.ssh/config.local`: 서버 같은 기기별 SSH 호스트
- `~/.ssh` 키: 기기마다 새로 생성

기존 파일은 덮어쓰지 않고 `~/.dotfiles-backup/<시각>/`으로 옮깁니다.

`script/check-private`가 pre-commit 훅에서 실행됩니다(`bootstrap`이 설치). 커밋하기 전에 홈 경로, 사용자 이름, 컴퓨터 이름, git 이름과 이메일, 개인 키, 흔한 토큰 형식이 들어 있는지 검사하고, 발견하면 커밋을 막습니다. 직접 실행할 수도 있습니다.

## 주의

- `git config --global …`로 바꾸면 이 저장소의 `git/gitconfig.symlink`가 바뀝니다. 이 기기에만 필요한 설정은 `git config -f ~/.gitconfig.local …`로 바꾸세요.
- `dot macos-watch`는 App Store 샌드박스 앱의 설정(`~/Library/Containers`)과 개인정보 권한이 걸린 파일(Music, TV 등)은 보지 못합니다. 창 위치·시각 같은 잡음은 걸러 냅니다.
- `.gitconfig`는 diff를 보여줄 때 `delta`를 쓰므로 링크하기 전에 `brew bundle`부터 실행해야 합니다. `install.sh`는 이 순서대로 진행합니다.
- Brewfile은 `dot install`/`dot uninstall`로 고치세요. `brew bundle dump`는 섹션과 주석을 덮어쓰니 쓰지 마세요.

## 개인 앱: Brewfile.local

저장소가 공개이므로 `Brewfile`에는 개발 도구만 둡니다. 메신저, 오피스, 유틸리티 같은 개인 앱과 Homebrew로 설치할 수 없는 앱 목록은 `Brewfile.local`(git에서 제외)에 둡니다. 새 Mac에는 이 파일을 따로 옮겨서 `brew bundle --file=Brewfile.local`로 설치하세요.
