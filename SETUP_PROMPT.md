# AI Agent Bootstrap Instructions

Follow these steps to set up `chris-linux-env` on a new Linux machine.

## 1. Clone or update the repository

```bash
TARGET_DIR="$HOME/.local/share/chris-linux-env"
if [ -d "$TARGET_DIR/.git" ]; then
  git -C "$TARGET_DIR" pull --ff-only
else
  git clone https://github.com/cpuz158/chris-linux-env.git "$TARGET_DIR"
fi
cd "$TARGET_DIR"
```

## 2. Run the installer

- Default (`core` profile): `./install.sh`
- If the user requested GCP / cloud tools: `./install.sh --cloud`
- To force-refresh existing binaries and Helix grammars: append `--force`

## 3. Handle distro differences if needed

The scripts target Ubuntu/Debian (`apt-get`) and auto-detect `x86_64` vs `aarch64`.

- If `apt-get` is unavailable (Fedora, Arch, Alpine, etc.), install the equivalent packages from `scripts/01-apt.sh` using the system package manager, then run `scripts/02-binaries.sh` through `scripts/05-link-dotfiles.sh`.
- On older Ubuntu LTS releases where `lsd`, `duf`, `tealdeer`, or `glow` are missing from `apt`, install them from their GitHub releases if the user needs them.
- If the default shell is not `zsh`, offer to run `chsh -s "$(command -v zsh)"`.

## 4. Verify and report

Run the verification script and report actual output:

```bash
./scripts/verify.sh          # or ./scripts/verify.sh --cloud
```

Do not declare done until `verify.sh` exits with code 0.
