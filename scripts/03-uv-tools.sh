#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

INCLUDE_CLOUD="${1:-0}"

export PATH="$HOME/.local/bin:$PATH"

if ! command -v uv >/dev/null 2>&1; then
  log "Installing uv..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
else
  log "uv already installed: $(uv --version)"
fi

UV_TOOLS=(
  ruff
  python-lsp-server
  visidata
)

for tool in "${UV_TOOLS[@]}"; do
  log "Ensuring uv tool: ${tool}"
  uv tool install --upgrade "$tool"
done

if [ "$INCLUDE_CLOUD" = "1" ]; then
  log "Ensuring cloud uv tool: chris-gauth-tui (gauth)"
  uv tool install --upgrade "git+https://github.com/cpuz158/chris-gauth-tui"
fi

log "uv toolchain ready."
