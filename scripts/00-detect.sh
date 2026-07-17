#!/usr/bin/env bash
# 00-detect.sh — Détecte OS, shell et runtimes. N'installe rien.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

log_step "00" "Détection du système"

OS="$(uname -s)"
log_info "OS      : $OS ($(uname -m))"
log_info "Shell   : ${SHELL:-inconnu}"

for tool in node npm npx git jq claude gh; do
  if command -v "$tool" >/dev/null 2>&1; then
    log_ok "$tool $(command -v "$tool")"
  else
    log_warn "$tool absent"
  fi
done

if ! command -v node >/dev/null 2>&1; then
  log_err "Node.js est requis (pour npx et les MCP servers). Installe-le : https://nodejs.org"
  exit 1
fi
log_ok "Système compatible"
