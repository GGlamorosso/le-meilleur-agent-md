#!/usr/bin/env bash
# 04-keys.sh — Keystore centralisé pour les clés API (chmod 600). Ne redemande jamais une clé présente.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

log_step "04" "Keystore API (optionnel)"

KEYSTORE="$HOME/.claude-keystore.env"

touch "$KEYSTORE" && chmod 600 "$KEYSTORE"

collect_key() {
  local var="$1" label="$2"
  if grep -q "^${var}=" "$KEYSTORE" 2>/dev/null; then log_skip "$var"; return; fi
  if [ -n "${!var:-}" ]; then
    printf '%s=%s\n' "$var" "${!var}" >> "$KEYSTORE"
    log_ok "$var récupéré depuis l'environnement"
    return
  fi
  if [ "${AUTO_YES:-0}" = "1" ]; then log_info "$var non fourni (mode auto)"; return; fi
  printf "%s (Entrée pour skip) : " "$label"
  local val; read -rs val </dev/tty || val=""; echo
  if [ -n "$val" ]; then
    printf '%s=%s\n' "$var" "$val" >> "$KEYSTORE"
    log_ok "$var stocké"
  else
    log_info "$var skippé"
  fi
}

collect_key GITHUB_PAT "GitHub Personal Access Token (pour le GitHub MCP)"
collect_key FIRECRAWL_API_KEY "Clé Firecrawl (pour le Firecrawl MCP)"

RC="$HOME/.zshrc"; [ -n "${BASH_VERSION:-}" ] && [ ! -f "$RC" ] && RC="$HOME/.bashrc"
LINE='[ -f "$HOME/.claude-keystore.env" ] && set -a && source "$HOME/.claude-keystore.env" && set +a'
if ! grep -qF ".claude-keystore.env" "$RC" 2>/dev/null; then
  printf '\n# Claude keystore (le-meilleur-agent-md)\n%s\n' "$LINE" >> "$RC"
  log_ok "Keystore sourcé dans $RC"
else
  log_skip "sourcing du keystore dans $RC"
fi

log_warn "RÈGLE : aucune clé ne va jamais dans un fichier de code, un commit ou un log."
