#!/usr/bin/env bash
set -euo pipefail

INCLUDE_CLOUD=0
for arg in "$@"; do
  case "$arg" in
    --cloud) INCLUDE_CLOUD=1 ;;
    *) printf 'Unknown option: %s\n' "$arg" >&2; exit 2 ;;
  esac
done

export PATH="$HOME/.local/bin:$PATH"

FAIL=0
pass() { printf '  [ok] %s\n' "$*"; }
fail() { printf '  [FAIL] %s\n' "$*" >&2; FAIL=1; }

check_cmd() {
  local cmd="$1"
  if command -v "$cmd" >/dev/null 2>&1; then
    pass "$cmd ($(command -v "$cmd"))"
  else
    fail "$cmd not found in PATH"
  fi
}

check_file() {
  local path="$1"
  if [ -e "$path" ]; then
    pass "file $path"
  else
    fail "missing $path"
  fi
}

printf '=== Core binaries ===\n'
for cmd in zsh vim hx yazi ya btop mc ncdu lnav tmux lazygit lazydocker uv ruff pylsp vd; do
  check_cmd "$cmd"
done

printf '=== Optional repo CLI ===\n'
for cmd in lsd duf tldr glow; do
  if command -v "$cmd" >/dev/null 2>&1; then
    pass "$cmd ($(command -v "$cmd"))"
  else
    printf '  [--] %s (optional)\n' "$cmd"
  fi
done

if [ "$INCLUDE_CLOUD" = "1" ]; then
  printf '=== Cloud profile ===\n'
  for cmd in gcloud gauth; do
    check_cmd "$cmd"
  done
fi

printf '=== Config files & shell syntax ===\n'
for f in \
  "$HOME/.zshrc" \
  "$HOME/.vimrc" \
  "$HOME/.config/yazi/theme.toml" \
  "$HOME/.config/yazi/init.lua" \
  "$HOME/.config/helix/config.toml" \
  "$HOME/.config/helix/languages.toml" \
  "$HOME/.oh-my-zsh/oh-my-zsh.sh" \
  "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions" \
  "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"; do
  check_file "$f"
done

if command -v zsh >/dev/null 2>&1 && [ -f "$HOME/.zshrc" ]; then
  if zsh -n "$HOME/.zshrc" 2>/dev/null; then
    pass "zsh -n ~/.zshrc"
  else
    fail "zsh syntax error in ~/.zshrc"
  fi
fi

printf '=== Helix health ===\n'
if command -v hx >/dev/null 2>&1; then
  strip_ansi() { sed 's/\x1b\[[0-9;]*m//g'; }
  py_health="$(hx --health python 2>&1 | strip_ansi || true)"
  echo "$py_health" | grep -q '✓ ruff:'  && pass "hx python LSP: ruff"  || fail "hx python LSP: ruff missing"
  echo "$py_health" | grep -q '✓ pylsp:' && pass "hx python LSP: pylsp" || fail "hx python LSP: pylsp missing"
  echo "$py_health" | grep -q 'Tree-sitter parser: ✓' && pass "hx python tree-sitter" || fail "hx python tree-sitter missing"

  gotmpl_health="$(hx --health gotmpl 2>&1 | strip_ansi || true)"
  echo "$gotmpl_health" | grep -q 'Tree-sitter parser: ✓' && pass "hx gotmpl tree-sitter" || fail "hx gotmpl tree-sitter missing"
fi

if [ "$FAIL" -ne 0 ]; then
  printf '\nVerification FAILED.\n' >&2
  exit 1
fi

printf '\nVerification PASSED.\n'
