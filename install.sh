#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$REPO_ROOT/scripts/lib.sh"

INCLUDE_CLOUD=0
FORCE_UPDATE=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Options:
  --cloud    Also install Google Cloud CLI and chris-gauth-tui (gauth)
  --force    Re-download binaries and rebuild Helix grammars even if present
  -h, --help Show this help message
EOF
}

for arg in "$@"; do
  case "$arg" in
    --cloud)   INCLUDE_CLOUD=1 ;;
    --force)   FORCE_UPDATE=1 ;;
    -h|--help) usage; exit 0 ;;
    *)         die "Unknown option: $arg (use --help)" ;;
  esac
done

export FORCE_UPDATE

log "Starting chris-linux-env setup (arch=$(detect_arch), cloud=${INCLUDE_CLOUD}, wsl=$(is_wsl && echo yes || echo no))"

bash "$REPO_ROOT/scripts/01-apt.sh"
bash "$REPO_ROOT/scripts/02-binaries.sh"
bash "$REPO_ROOT/scripts/03-uv-tools.sh" "$INCLUDE_CLOUD"
bash "$REPO_ROOT/scripts/04-zsh-omz.sh"
bash "$REPO_ROOT/scripts/05-link-dotfiles.sh"

if [ "$INCLUDE_CLOUD" = "1" ]; then
  bash "$REPO_ROOT/scripts/06-cloud.sh"
fi

if [ "$INCLUDE_CLOUD" = "1" ]; then
  bash "$REPO_ROOT/scripts/verify.sh" --cloud
else
  bash "$REPO_ROOT/scripts/verify.sh"
fi
