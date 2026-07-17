# Catalogue MCP — les serveurs qui valent le coup

Le script `scripts/03-mcp.sh` configure tout ça proprement (merge jq, backup, rien d'écrasé). Référence ci-dessous.

## Installés par défaut (aucune clé requise)

| Serveur | Ce que ça débloque | Config |
| --- | --- | --- |
| **Playwright** | Ton agent pilote un vrai navigateur : tester ton site, remplir des forms, screenshots, debugging front | `npx -y @playwright/mcp@latest` |
| **Context7** | Documentation à jour de n'importe quelle librairie, injectée dans le contexte — fini le code déprécié halluciné | `npx -y @upstash/context7-mcp` |

## Optionnels (clé/token requis → keystore, étape 04)

| Serveur | Ce que ça débloque | Prérequis |
| --- | --- | --- |
| **GitHub** (officiel, remote) | Issues, PRs, repos, actions directement depuis l'agent | PAT dans `GITHUB_PAT` — [créer un token](https://github.com/settings/tokens) |
| **Firecrawl** | Scraping web robuste (JS rendering, anti-bot) | Clé [firecrawl.dev](https://firecrawl.dev) dans `FIRECRAWL_API_KEY` |
| **Memory** | Graphe de connaissance persistant entre sessions | Rien, juste pas activé par défaut |

## Commandes utiles

```bash
claude mcp list                  # voir les serveurs actifs
claude mcp get playwright        # détail d'un serveur
jq '.mcpServers' ~/.claude.json  # config brute
```

## Règles

- Un serveur MCP = du contexte consommé à chaque session. N'active que ce que tu utilises.
- Les clés vont dans le keystore (`~/.claude-keystore.env`, chmod 600), jamais dans `~/.claude.json` en clair — la config référence `${VAR}`.
- Un serveur qui ne se charge pas : vérifie `npx` dans le PATH, puis `claude mcp list` pour le diagnostic.
