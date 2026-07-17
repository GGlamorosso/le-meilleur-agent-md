#!/usr/bin/env bash
# lib.sh — couleurs, logs, questions. Sourcé par tous les scripts.

C_RESET="\033[0m"; C_DIM="\033[2m"; C_GREEN="\033[32m"; C_RED="\033[31m"
C_YELLOW="\033[33m"; C_BCYAN="\033[1;36m"

log_step() { printf "\n${C_BCYAN}[%s] %s${C_RESET}\n" "$1" "$2"; }
log_ok()   { printf "${C_GREEN}  ✓ %s${C_RESET}\n" "$1"; }
log_skip() { printf "${C_DIM}  ↷ %s (déjà en place)${C_RESET}\n" "$1"; }
log_info() { printf "  · %s\n" "$1"; }
log_warn() { printf "${C_YELLOW}  ! %s${C_RESET}\n" "$1"; }
log_err()  { printf "${C_RED}  ✗ %s${C_RESET}\n" "$1" >&2; }

# ask_yes_no "Question ?" "y|n"  — AUTO_YES=1 force la valeur par défaut (mode non-interactif)
ask_yes_no() {
  local q="$1" def="${2:-y}" ans
  if [ "${AUTO_YES:-0}" = "1" ]; then [ "$def" = "y" ]; return; fi
  if [ "$def" = "y" ]; then printf "%s [Y/n] " "$q"; else printf "%s [y/N] " "$q"; fi
  read -r ans </dev/tty || ans=""
  ans="$(printf '%s' "$ans" | tr '[:upper:]' '[:lower:]')"
  case "$ans" in
    "") [ "$def" = "y" ] ;;
    y|yes|o|oui) true ;;
    *) false ;;
  esac
}
