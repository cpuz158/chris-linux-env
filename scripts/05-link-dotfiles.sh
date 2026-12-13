#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

link_file "$REPO_ROOT/config/zsh/zshrc"                 "$HOME/.zshrc"
link_file "$REPO_ROOT/config/vim/vimrc"                 "$HOME/.vimrc"
link_file "$REPO_ROOT/config/yazi/theme.toml"           "$HOME/.config/yazi/theme.toml"
link_file "$REPO_ROOT/config/yazi/init.lua"             "$HOME/.config/yazi/init.lua"
link_file "$REPO_ROOT/config/helix/config.toml"         "$HOME/.config/helix/config.toml"
link_file "$REPO_ROOT/config/helix/languages.toml"      "$HOME/.config/helix/languages.toml"

# Apply Midnight Commander overrides idempotently without clobbering existing settings
apply_mc_overrides() {
  local mc_ini="$HOME/.config/mc/ini"
  mkdir -p "$(dirname "$mc_ini")"
  if [ ! -f "$mc_ini" ]; then
    printf '[Midnight-Commander]\n' > "$mc_ini"
  fi
  while IFS='=' read -r key val; do
    [ -n "$key" ] || continue
    if grep -qE "^${key}=" "$mc_ini"; then
      sed -i "s|^${key}=.*|${key}=${val}|" "$mc_ini"
    else
      printf '%s=%s\n' "$key" "$val" >> "$mc_ini"
    fi
  done < "$REPO_ROOT/config/mc/ini.overrides"
  log "Applied mc overrides to $mc_ini"
}

apply_mc_overrides

# Build custom Helix grammars (gotmpl) if missing
if command -v hx >/dev/null 2>&1; then
  if [ "${FORCE_UPDATE:-0}" = "1" ] || [ ! -f "$HOME/.config/helix/runtime/grammars/gotmpl.so" ]; then
    log "Fetching and building Helix grammars (gotmpl)..."
    hx --grammar fetch
    hx --grammar build
  else
    log "Helix gotmpl grammar already built."
  fi
fi

if is_wsl; then
  log "WSL detected. Ensure /etc/wsl.conf enables systemd=true if needed."
fi

log "Dotfiles linked and configured."
