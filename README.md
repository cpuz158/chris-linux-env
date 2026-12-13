# chris-linux-env

WSL2, 데스크톱, 헤드리스 서버 등 Ubuntu/Debian 계열 Linux 어디서나 동일하게 재현하는 CLI/TUI 개발 환경입니다.

![chris-linux-env 아키텍처](./docs/architecture.jpg)

## 설계 원칙

- **Nerd Font 비의존**: `lsd --icon=never`, 무아이콘 `yazi` 구성으로 어떤 터미널 폰트에서도 글리프가 깨지지 않습니다.
- **Dracula + TrueColor 통일**: `hx`, `mc`, `btop`의 색상 톤을 일관되게 맞춥니다.
- **환경 무관 클립보드**: `hx`는 OSC 52(`termcode`)를 사용하고, `pbcopy`는 Wayland(`wl-copy`), X11(`xclip`), SSH(OSC 52)를 자동 감지합니다.
- **Helix 중심 편집**: 기본 편집기를 `hx`(`EDITOR=hx`)로 두고, `vim`은 경량 보조 설정으로 유지합니다.
- **`uv` 기반 Python 툴체인**: Python LSP와 CLI 유틸리티를 시스템 Python과 격리해 관리합니다.

## 빠른 시작

### 1. AI 에이전트 프롬프트로 일괄 셋팅

새 Linux 환경에서 AI 코딩 에이전트에게 아래 한 줄을 전달하면 됩니다.

```text
https://github.com/cpuz158/chris-linux-env 를 클론하고 SETUP_PROMPT.md 지침대로 환경을 셋팅한 뒤 scripts/verify.sh 로 검증해줘. (GCP가 필요하면 --cloud 포함)
```

### 2. 직접 실행

```bash
git clone https://github.com/cpuz158/chris-linux-env.git ~/.local/share/chris-linux-env
cd ~/.local/share/chris-linux-env

# 기본 환경 (core)
./install.sh

# 기본 환경 + Google Cloud CLI & gauth
./install.sh --cloud
```

모든 스크립트는 멱등(idempotent)하게 동작하며, 기존 설정 파일이 있으면 타임스탬프 백업 후 심볼릭 링크를 연결합니다.

## 포함 구성

| 구분 | 도구 및 설정 |
| :--- | :--- |
| 셸 | `zsh`, Oh My Zsh(`robbyrussell`), `git`, `zsh-autosuggestions`, `zsh-syntax-highlighting` |
| 에디터 | `hx`(`dracula`, `true-color`, `termcode`, Python `ruff` 포매터, `gotmpl` 문법), `vim`(`~/.vimrc`) |
| 파일 및 TUI | `yazi`/`ya`(무아이콘 테마, `y` 경로 이동 래퍼), `mc`(`dracula256`), `btop`, `lsd`, `duf`, `ncdu`, `lnav`, `glow`, `tealdeer`, `tmux`, `lazygit`, `lazydocker` |
| Python (`uv`) | `uv`, `ruff`, `python-lsp-server`(`pylsp`), `visidata`(`vd`) |
| 클라우드 (`--cloud`) | `google-cloud-cli`, `google-cloud-cli-cloud-run-proxy`, `chris-gauth-tui`(`gauth`) |

설치 또는 실행 시 자동 감지하는 항목:
- CPU 아키텍처(`x86_64`, `aarch64`)에 맞는 GitHub Release 바이너리 선택
- 클립보드 백엔드(Wayland -> `wl-copy`, X11 -> `xclip`, SSH -> OSC 52)
- WSL 환경 여부(`/proc/version`)

## 저장소 구조

```text
chris-linux-env/
├── install.sh           # 메인 설치 진입점 (--cloud, --force)
├── SETUP_PROMPT.md      # AI 에이전트용 부트스트랩 지침
├── docs/                # 아키텍처 다이어그램
├── config/              # dotfiles (zsh, vim, yazi, helix, mc)
└── scripts/             # 단계별 설치 스크립트 및 verify.sh
```

## 머신 전용 설정 분리

특정 워크스테이션 별칭이나 비공개 환경 변수는 `~/.zshrc.local`에 작성합니다(`~/.zshrc` 마지막에서 자동 로드). 민감 정보와 호스트 종속 경로는 이 저장소에 커밋하지 않습니다.
