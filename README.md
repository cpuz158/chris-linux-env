# chris-linux-env

Portable Linux CLI/TUI environment for Ubuntu/Debian (WSL2, desktop, and headless servers).

Design choices:
- No Nerd Font dependency (`lsd --icon=never`, iconless `yazi`)
- Consistent Dracula + TrueColor (`hx`, `mc`, `btop`)
- Terminal-native clipboard (`hx` OSC 52 `termcode`, `pbcopy` auto-detects Wayland, X11, or OSC 52)
- `hx` as default editor (`EDITOR=hx`), lightweight `vim` fallback
- `uv` for Python CLI tools and LSPs

## Quick start

### Option 1. Bootstrap with an AI agent prompt

Copy and paste this into an AI coding agent on a new Linux machine:

```text
https://github.com/cpuz158/chris-linux-env 를 클론하고 SETUP_PROMPT.md 지침대로 환경을 셋팅한 뒤 scripts/verify.sh 로 검증해줘. (GCP가 필요하면 --cloud 포함)
```

### Option 2. Run directly

```bash
git clone https://github.com/cpuz158/chris-linux-env.git ~/.local/share/chris-linux-env
cd ~/.local/share/chris-linux-env

# Core environment
./install.sh

# Core + Google Cloud CLI & gauth
./install.sh --cloud
```

All scripts are idempotent and back up existing dotfiles before linking.

## What is included

| Group | Tools & Config |
| :--- | :--- |
| Shell | `zsh`, Oh My Zsh (`robbyrussell`), `git`, `zsh-autosuggestions`, `zsh-syntax-highlighting` |
| Editors | `hx` (`dracula`, `true-color`, `termcode`, Python `ruff` formatter, `gotmpl` grammar), `vim` (`~/.vimrc`) |
| File & TUI | `yazi` / `ya` (no-icon theme + `y` cwd wrapper), `mc` (`dracula256`), `btop`, `lsd`, `duf`, `ncdu`, `lnav`, `glow`, `tealdeer`, `tmux`, `lazygit`, `lazydocker` |
| Python (`uv`) | `uv`, `ruff`, `python-lsp-server` (`pylsp`), `visidata` (`vd`) |
| Cloud (`--cloud`) | `google-cloud-cli`, `google-cloud-cli-cloud-run-proxy`, `chris-gauth-tui` (`gauth`) |

Auto-detected at install or runtime:
- CPU architecture (`x86_64`, `aarch64`) for GitHub Release binaries
- Clipboard backend (`wl-copy` on Wayland, `xclip` on X11, OSC 52 over SSH)
- WSL detection (`/proc/version`)

## Layout

```text
chris-linux-env/
├── install.sh           # Entrypoint (--cloud, --force)
├── SETUP_PROMPT.md      # Instructions for AI agent bootstrap
├── config/              # Tracked dotfiles (zsh, vim, yazi, helix, mc)
└── scripts/             # Modular idempotent installers and verify.sh
```

## Machine-local overrides

Put private aliases, workstation shortcuts, and credentials in `~/.zshrc.local` (sourced automatically at the end of `~/.zshrc`). Never commit secrets or host-specific paths to this repo.
