#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

if command -v gcloud >/dev/null 2>&1; then
  log "gcloud already installed: $(gcloud --version | head -n 1)"
  exit 0
fi

if ! command -v apt-get >/dev/null 2>&1; then
  warn "apt-get not found; install Google Cloud CLI manually from https://cloud.google.com/sdk/docs/install"
  exit 0
fi

SUDO="$(need_sudo)"

log "Adding Google Cloud apt repository..."
DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y apt-transport-https ca-certificates gnupg curl

$SUDO mkdir -p /usr/share/keyrings
curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
  | $SUDO gpg --dearmor --yes -o /usr/share/keyrings/cloud.google.gpg

echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" \
  | $SUDO tee /etc/apt/sources.list.d/google-cloud-sdk.list >/dev/null

$SUDO apt-get update -y
DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y \
  google-cloud-cli \
  google-cloud-cli-cloud-run-proxy

log "Google Cloud CLI ready."
