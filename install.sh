#!/usr/bin/env bash
# install.sh — Le meilleur AGENT.md : orchestrateur.
# Usage : bash <(curl -fsSL https://raw.githubusercontent.com/GGlamorosso/le-meilleur-agent-md/main/install.sh)
#   ou  : bash install.sh   (après git clone)
set -euo pipefail

# Résout le dossier du script, même en mode curl | bash
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
  SCRIPT_DIR="$(mktemp -d)"
  echo "==> Téléchargement de le-meilleur-agent-md…"
  command -v git >/dev/null 2>&1 || { echo "ERREUR : git est requis." >&2; exit 1; }
  git clone --depth 1 https://github.com/GGlamorosso/le-meilleur-agent-md.git "$SCRIPT_DIR" >/dev/null 2>&1 \
    || { echo "ERREUR : clone échoué." >&2; exit 1; }
fi

source "$SCRIPT_DIR/scripts/lib.sh"
trap 'log_err "Échec à la ligne $LINENO — relance install.sh, il reprendra où il en était (idempotent)."' ERR

cat <<'BANNER'

  ██╗     ███████╗    ███╗   ███╗███████╗██╗██╗     ██╗     ███████╗██╗   ██╗██████╗
  ██║     ██╔════╝    ████╗ ████║██╔════╝██║██║     ██║     ██╔════╝██║   ██║██╔══██╗
  ██║     █████╗      ██╔████╔██║█████╗  ██║██║     ██║     █████╗  ██║   ██║██████╔╝
  ██║     ██╔══╝      ██║╚██╔╝██║██╔══╝  ██║██║     ██║     ██╔══╝  ██║   ██║██╔══██╗
  ███████╗███████╗    ██║ ╚═╝ ██║███████╗██║███████╗███████╗███████╗╚██████╔╝██║  ██║
  ╚══════╝╚══════╝    ╚═╝     ╚═╝╚══════╝╚═╝╚══════╝╚══════╝╚══════╝ ╚═════╝ ╚═╝  ╚═╝
                          A G E N T . M D   —   S E T U P   C L A U D E

BANNER
printf "AGENT.md global + MCP servers + keystore — en 3 minutes, idempotent.\n\n"

if ! ask_yes_no "On y va ?" "y"; then echo "Bye."; exit 0; fi

bash "$SCRIPT_DIR/scripts/00-detect.sh"
bash "$SCRIPT_DIR/scripts/01-clis.sh"
bash "$SCRIPT_DIR/scripts/02-agent-md.sh"
bash "$SCRIPT_DIR/scripts/03-mcp.sh"
bash "$SCRIPT_DIR/scripts/04-keys.sh"

log_step "05" "Récap"
SERVERS="aucun"
command -v jq >/dev/null 2>&1 && [ -f "$HOME/.claude.json" ] \
  && SERVERS="$(jq -r '.mcpServers // {} | keys | join(", ")' "$HOME/.claude.json" 2>/dev/null || echo aucun)"
KEYS=0
[ -f "$HOME/.claude-keystore.env" ] && KEYS="$(grep -cE '^[A-Z_]+=' "$HOME/.claude-keystore.env" 2>/dev/null || true)"
KEYS="${KEYS:-0}"

cat <<EOR

  ────────────────────────────────────────────────────
  AGENT.md global   : ~/.claude/CLAUDE.md
  MCP servers       : $SERVERS
  Clés en keystore  : $KEYS (~/.claude-keystore.env, chmod 600)
  ────────────────────────────────────────────────────

  Next steps :
    1. Ouvre un nouveau terminal (pour charger le keystore)
    2. Lance :  claude
    3. Vérifie les MCP :  /mcp
    4. Ton agent suit maintenant les règles de ~/.claude/CLAUDE.md

  Relance install.sh quand tu veux : il ne casse jamais l'existant.

EOR
