#!/usr/bin/env bash
# 03-mcp.sh — Configure les MCP servers dans ~/.claude.json.
# Merge via jq : ne touche JAMAIS aux serveurs déjà configurés. Backup avant écriture.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
source "$SCRIPT_DIR/lib.sh"

log_step "03" "MCP servers"

CONFIG="$HOME/.claude.json"

if ! command -v jq >/dev/null 2>&1; then
  log_err "jq requis pour merger la config en sécurité. Relance scripts/01-clis.sh d'abord."
  exit 1
fi

[ -f "$CONFIG" ] || echo '{}' > "$CONFIG"
cp "$CONFIG" "$CONFIG.bak.$(date +%s)"
log_info "Backup de ~/.claude.json créé"

add_server() {
  local name="$1" json="$2" label="$3" def="${4:-y}"
  if jq -e ".mcpServers.\"$name\"" "$CONFIG" >/dev/null 2>&1; then
    log_skip "$name"; return
  fi
  if ask_yes_no "Ajouter $label ?" "$def"; then
    local tmp; tmp="$(mktemp)"
    jq ".mcpServers = (.mcpServers // {}) | .mcpServers.\"$name\" = $json" "$CONFIG" > "$tmp" && mv "$tmp" "$CONFIG"
    log_ok "$name ajouté"
  else
    log_info "$name skippé"
  fi
}

# — Par défaut (aucune clé API requise) —
add_server playwright \
  '{"command":"npx","args":["-y","@playwright/mcp@latest"]}' \
  "Playwright MCP (ton agent pilote un vrai navigateur : tests, scraping, screenshots)" y

add_server context7 \
  '{"command":"npx","args":["-y","@upstash/context7-mcp"]}' \
  "Context7 MCP (docs à jour de n'importe quelle librairie, fini le code déprécié)" y

# — Optionnels (clé/token requis, à mettre dans le keystore — étape 04) —
add_server github \
  '{"type":"http","url":"https://api.githubcopilot.com/mcp/","headers":{"Authorization":"Bearer ${GITHUB_PAT}"}}' \
  "GitHub MCP officiel (issues, PRs, repos — nécessite un Personal Access Token)" n

add_server firecrawl \
  '{"command":"npx","args":["-y","firecrawl-mcp"],"env":{"FIRECRAWL_API_KEY":"${FIRECRAWL_API_KEY}"}}' \
  "Firecrawl MCP (scraping web robuste — nécessite une clé firecrawl.dev)" n

add_server memory \
  '{"command":"npx","args":["-y","@modelcontextprotocol/server-memory"]}' \
  "Memory MCP (graphe de connaissance persistant entre sessions)" n

# Validation finale
if jq -e '.mcpServers' "$CONFIG" >/dev/null 2>&1; then
  log_ok "Config MCP valide — serveurs actifs : $(jq -r '.mcpServers | keys | join(", ")' "$CONFIG")"
else
  log_err "Config invalide — restaure le backup .bak le plus récent"
  exit 1
fi
log_info "Catalogue complet et détails : mcp/servers.md"
