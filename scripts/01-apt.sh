#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

if ! command -v apt-get >/dev/null 2>&1; then
  warn "apt-get not found; install core packages using your distro package manager"
  exit 0
fi

SUDO="$(need_sudo)"

CORE_PKGS=(
  ca-certificates
  curl
  file
  git
  build-essential
  unzip
  zsh
  vim
  tmux
  btop
  mc
  ncdu
  lnav
  lftp
  cmatrix
  xclip
  python3-pip
  python3-venv
  xz-utils
)

# Available in newer Ubuntu/Debian repos; skip gracefully if absent on older LTS
OPTIONAL_APT_PKGS=(
  lsd
  duf
  tealdeer
  glow
  wl-clipboard
)

log "Updating apt package index..."
$SUDO apt-get update -y

log "Installing core apt packages..."
DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y "${CORE_PKGS[@]}"

for pkg in "${OPTIONAL_APT_PKGS[@]}"; do
  if apt-cache show "$pkg" >/dev/null 2>&1; then
    DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y "$pkg"
  else
    warn "apt package '$pkg' not available in this distro repo; install via GitHub release if needed"
  fi
done

log "Core apt packages ready."
