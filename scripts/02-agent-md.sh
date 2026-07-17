#!/usr/bin/env bash
# 02-agent-md.sh — Installe le CLAUDE.md global (~/.claude/CLAUDE.md) et AGENTS.md (~/.codex/AGENTS.md).
# Backup systématique avant remplacement. Idempotent.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
source "$SCRIPT_DIR/lib.sh"

log_step "02" "Le meilleur AGENT.md (mémoire globale de ton agent)"

install_agent_file() {
  local src="$1" dest="$2" label="$3"
  mkdir -p "$(dirname "$dest")"
  if [ -f "$dest" ]; then
    if cmp -s "$src" "$dest"; then log_skip "$label"; return; fi
    if ! ask_yes_no "$label existe déjà. Le remplacer ? (backup automatique)" "y"; then
      log_skip "$label conservé tel quel"; return
    fi
    cp "$dest" "$dest.bak.$(date +%s)"
    log_info "Backup: $dest.bak.*"
  fi
  cp "$src" "$dest"
  log_ok "$label installé"
}

install_agent_file "$ROOT_DIR/templates/CLAUDE.md" "$HOME/.claude/CLAUDE.md" "~/.claude/CLAUDE.md (Claude Code)"

if [ -d "$HOME/.codex" ] || command -v codex >/dev/null 2>&1; then
  install_agent_file "$ROOT_DIR/templates/AGENTS.md" "$HOME/.codex/AGENTS.md" "~/.codex/AGENTS.md (Codex)"
else
  log_info "Codex non détecté — AGENTS.md dispo dans templates/ si besoin plus tard"
fi
