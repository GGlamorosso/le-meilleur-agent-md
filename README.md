# 🏆 Le meilleur AGENT.md — Setup Claude Code complet

**Un AGENT.md global qui rend ton agent 10x plus discipliné + les MCP servers qui comptent + un keystore propre pour tes clés. En une commande.**

La différence entre un Claude Code moyen et un Claude Code chirurgical, c'est rarement le modèle — c'est le **CLAUDE.md global** : les règles permanentes que ton agent suit dans TOUS tes projets. Ce repo installe le mien, avec la config MCP et la gestion des clés qui vont avec.

---

## 🚀 Quick start

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/GGlamorosso/le-meilleur-agent-md/main/install.sh)
```

3 minutes, ~6 questions, **idempotent** : relance-le quand tu veux, il ne casse jamais l'existant (backups automatiques, merge `jq` de la config, skip de ce qui est déjà là).

Ou en mode manuel :

```bash
git clone https://github.com/GGlamorosso/le-meilleur-agent-md.git
cd le-meilleur-agent-md
bash install.sh
```

> Prérequis : [Node.js](https://nodejs.org). Le script installe le reste (Claude Code, jq, gh) si absent.

---

## 📦 Ce que ça installe

| Composant | Destination | Rôle |
| --- | --- | --- |
| **Le AGENT.md** (la pièce maîtresse) | `~/.claude/CLAUDE.md` | Règles globales : communication directe, vérification systématique, discipline git, zéro leak de secrets, gestion d'erreurs |
| Version Codex | `~/.codex/AGENTS.md` | Le même, si Codex est détecté |
| **Playwright MCP** | `~/.claude.json` | Ton agent pilote un vrai navigateur |
| **Context7 MCP** | `~/.claude.json` | Docs à jour de n'importe quelle lib — fini le code déprécié |
| GitHub / Firecrawl / Memory MCP | `~/.claude.json` | Optionnels — voir [`mcp/servers.md`](mcp/servers.md) |
| **Keystore API** | `~/.claude-keystore.env` | Toutes tes clés au même endroit, `chmod 600`, sourcé dans ton shell — jamais en clair dans une config |

## 🧠 Pourquoi ce AGENT.md est différent

La plupart des CLAUDE.md sont des romans que l'agent oublie. Celui-ci est court, dur, et ne contient que des règles qui changent réellement le comportement :

- **"C'est fait" interdit sans preuve exécutée** — test, build ou run réel.
- **Git verrouillé** — jamais de push/reset/rebase non demandé, jamais de commit sur main.
- **2 échecs sur la même approche = on change d'approche** — fini les boucles de retry aveugles.
- **Secrets radioactifs** — aucune clé dans le code, les logs ou les réponses, point.
- **Résultat d'abord, blabla jamais** — zéro "Excellente question !", zéro filler.

Lis-le : [`templates/CLAUDE.md`](templates/CLAUDE.md). Modifie-le après install : c'est TON agent.

## 🔌 Étape par étape (si tu préfères contrôler)

```bash
bash scripts/00-detect.sh     # OS, runtimes — n'installe rien
bash scripts/01-clis.sh       # claude, jq, gh si absents
bash scripts/02-agent-md.sh   # le AGENT.md global (backup avant tout remplacement)
bash scripts/03-mcp.sh        # MCP servers (merge jq, rien d'écrasé)
bash scripts/04-keys.sh       # keystore chmod 600 + sourcing shell
```

## ❓ FAQ

**J'ai déjà un `~/.claude/CLAUDE.md`.** Le script te demande avant de remplacer et fait un backup horodaté. Tu peux aussi juste piquer des règles dans [`templates/CLAUDE.md`](templates/CLAUDE.md).

**Ça marche avec Codex ?** Oui — le même fichier de règles est installé en `~/.codex/AGENTS.md` si Codex est détecté.

**Pourquoi pas 15 MCP servers ?** Chaque serveur actif consomme du contexte à chaque session. Deux par défaut (zéro clé requise), trois optionnels. La qualité d'un setup se mesure à ce qu'il n'installe pas.

**Windows ?** Via WSL ou Git Bash. Les scripts sont du bash standard.

---

*Inspiré de [`gquthier/claude-setup`](https://github.com/gquthier/claude-setup) (MIT) — merci Gauthier pour l'approche install-script idempotent. Réécrit de zéro avec un focus AGENT.md + catalogue MCP.*

MIT — [`LICENSE`](LICENSE)
