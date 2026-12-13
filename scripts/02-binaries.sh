#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

ARCH="$(detect_arch)"
DEB_ARCH="$(detect_deb_arch)"
SUDO="$(need_sudo)"
FORCE="${FORCE_UPDATE:-0}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

install_yazi() {
  if [ "$FORCE" != "1" ] && command -v yazi >/dev/null 2>&1 && command -v ya >/dev/null 2>&1; then
    log "yazi already installed: $(yazi --version | tr '\n' ' ')"
    return 0
  fi
  local tag url dir
  tag="$(gh_latest_tag sxyazi/yazi)"
  [ -n "$tag" ] || die "Failed to resolve latest yazi release tag"
  url="https://github.com/sxyazi/yazi/releases/download/${tag}/yazi-${ARCH}-unknown-linux-gnu.zip"
  log "Installing yazi ${tag} (${ARCH})..."
  curl -fsSL "$url" -o "$TMP_DIR/yazi.zip"
  unzip -q "$TMP_DIR/yazi.zip" -d "$TMP_DIR/yazi"
  dir="$(find "$TMP_DIR/yazi" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  $SUDO install -m 0755 "$dir/yazi" /usr/local/bin/yazi
  $SUDO install -m 0755 "$dir/ya" /usr/local/bin/ya
}

install_helix() {
  if [ "$FORCE" != "1" ] && command -v hx >/dev/null 2>&1; then
    log "hx already installed: $(hx --version)"
    return 0
  fi
  local tag deb_url tar_url dir
  tag="$(gh_latest_tag helix-editor/helix)"
  [ -n "$tag" ] || die "Failed to resolve latest helix release tag"

  # Prefer official .deb on Debian/Ubuntu amd64 when available; fall back to .tar.xz
  deb_url="https://github.com/helix-editor/helix/releases/download/${tag}/helix_${tag}-1_${DEB_ARCH}.deb"
  if command -v dpkg >/dev/null 2>&1 && curl -fsSLI "$deb_url" >/dev/null 2>&1; then
    log "Installing helix ${tag} (.deb ${DEB_ARCH})..."
    curl -fsSL "$deb_url" -o "$TMP_DIR/helix.deb"
    $SUDO dpkg -i "$TMP_DIR/helix.deb" || $SUDO apt-get install -f -y
    return 0
  fi

  tar_url="https://github.com/helix-editor/helix/releases/download/${tag}/helix-${tag}-${ARCH}-linux.tar.xz"
  log "Installing helix ${tag} (tar.xz ${ARCH})..."
  curl -fsSL "$tar_url" -o "$TMP_DIR/helix.tar.xz"
  mkdir -p "$TMP_DIR/helix"
  tar -xf "$TMP_DIR/helix.tar.xz" -C "$TMP_DIR/helix"
  dir="$(find "$TMP_DIR/helix" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  $SUDO install -m 0755 "$dir/hx" /usr/local/bin/hx
  mkdir -p "$HOME/.config/helix"
  cp -r "$dir/runtime" "$HOME/.config/helix/"
}

install_lazygit() {
  if [ "$FORCE" != "1" ] && command -v lazygit >/dev/null 2>&1; then
    log "lazygit already installed: $(lazygit --version | head -n 1)"
    return 0
  fi
  local tag ver lg_arch url
  tag="$(gh_latest_tag jesseduffield/lazygit)"
  ver="${tag#v}"
  lg_arch="$( [ "$ARCH" = "aarch64" ] && echo "arm64" || echo "x86_64" )"
  url="https://github.com/jesseduffield/lazygit/releases/download/${tag}/lazygit_${ver}_Linux_${lg_arch}.tar.gz"
  log "Installing lazygit ${tag} (${lg_arch})..."
  curl -fsSL "$url" -o "$TMP_DIR/lazygit.tar.gz"
  tar -xzf "$TMP_DIR/lazygit.tar.gz" -C "$TMP_DIR" lazygit
  $SUDO install -m 0755 "$TMP_DIR/lazygit" /usr/local/bin/lazygit
}

install_lazydocker() {
  if [ "$FORCE" != "1" ] && command -v lazydocker >/dev/null 2>&1; then
    log "lazydocker already installed: $(lazydocker --version | head -n 1)"
    return 0
  fi
  local tag ver ld_arch url
  tag="$(gh_latest_tag jesseduffield/lazydocker)"
  ver="${tag#v}"
  ld_arch="$( [ "$ARCH" = "aarch64" ] && echo "arm64" || echo "x86_64" )"
  url="https://github.com/jesseduffield/lazydocker/releases/download/${tag}/lazydocker_${ver}_Linux_${ld_arch}.tar.gz"
  log "Installing lazydocker ${tag} (${ld_arch})..."
  curl -fsSL "$url" -o "$TMP_DIR/lazydocker.tar.gz"
  tar -xzf "$TMP_DIR/lazydocker.tar.gz" -C "$TMP_DIR" lazydocker
  mkdir -p "$HOME/.local/bin"
  install -m 0755 "$TMP_DIR/lazydocker" "$HOME/.local/bin/lazydocker"
}

install_yazi
install_helix
install_lazygit
install_lazydocker

log "GitHub release binaries ready."
