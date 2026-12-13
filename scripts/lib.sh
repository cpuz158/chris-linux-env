#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

log()  { printf '[chris-linux-env] %s\n' "$*"; }
warn() { printf '[chris-linux-env] WARN: %s\n' "$*" >&2; }
die()  { printf '[chris-linux-env] ERROR: %s\n' "$*" >&2; exit 1; }

need_sudo() {
  if [ "${EUID:-$(id -u)}" -eq 0 ]; then
    echo ""
  elif command -v sudo >/dev/null 2>&1; then
    echo "sudo"
  else
    die "root privileges or sudo required"
  fi
}

detect_arch() {
  case "$(uname -m)" in
    x86_64|amd64)   echo "x86_64" ;;
    aarch64|arm64)  echo "aarch64" ;;
    *)              die "Unsupported architecture: $(uname -m)" ;;
  esac
}

detect_deb_arch() {
  case "$(detect_arch)" in
    x86_64)  echo "amd64" ;;
    aarch64) echo "arm64" ;;
  esac
}

is_wsl() {
  grep -qiE '(microsoft|wsl)' /proc/version 2>/dev/null
}

gh_latest_tag() {
  local repo="$1"
  curl -fsSL "https://api.github.com/repos/${repo}/releases/latest" \
    | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' \
    | head -n 1
}

link_file() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
    log "link ok: $dst"
    return 0
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local backup="${dst}.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dst" "$backup"
    log "backed up: $dst -> $backup"
  fi
  ln -s "$src" "$dst"
  log "linked: $dst -> $src"
}
