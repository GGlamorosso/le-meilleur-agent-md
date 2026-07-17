#!/usr/bin/env bash
# 01-clis.sh — Installe les CLIs manquants (claude, gh, jq). Idempotent.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

log_step "01" "CLIs essentiels"

install_pkg() {
  local pkg="$1"
  if command -v brew >/dev/null 2>&1; then brew install "$pkg"
  elif command -v apt-get >/dev/null 2>&1; then sudo apt-get install -y "$pkg"
  elif command -v winget >/dev/null 2>&1; then winget install "$pkg"
  else log_err "Aucun package manager trouvé pour installer $pkg"; return 1; fi
}

# Claude Code
if command -v claude >/dev/null 2>&1; then
  log_skip "claude ($(claude --version 2>/dev/null | head -1 || echo installé))"
else
  if ask_yes_no "Installer Claude Code ?" "y"; then
    npm install -g @anthropic-ai/claude-code
    log_ok "Claude Code installé"
  fi
fi

# jq (requis pour merger la config MCP sans rien écraser)
if command -v jq >/dev/null 2>&1; then log_skip "jq"; else
  if ask_yes_no "Installer jq (requis pour la config MCP) ?" "y"; then
    install_pkg jq && log_ok "jq installé"
  fi
fi

# GitHub CLI
if command -v gh >/dev/null 2>&1; then log_skip "gh"; else
  if ask_yes_no "Installer GitHub CLI (gh) ?" "y"; then
    if command -v brew >/dev/null 2>&1; then brew install gh; else install_pkg gh; fi
    log_ok "gh installé — pense à lancer : gh auth login"
  fi
fi
