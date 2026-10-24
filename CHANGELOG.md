# CHANGELOG — searxng

## [2.0.0] - 2026-10-24
- Backend du CLI web/k-web : IPC Unix prive, HTTP local sans redirection de port
  incorrecte, controles de sante reels et recovery limite a cette stack.
- Correction de la syntaxe Caddy, journaux bornes, configurations utilisateurs
  en lecture seule et workers non-root avec etat modifiable separe.
- Separation du profil Tor/onion optionnel : aucune verification Tor ne bloque
  le demarrage des moteurs de surface. Les images locales sont reutilisees au
  redemarrage ; les rebuilds/mises a jour restent explicites.
- Cle interne SearXNG aleatoire hors depot, fichier prive obligatoire genere sans
  affichage. Uninstall conserve les volumes ; purge confirmee les sauvegarde
  avant retrait, sans Docker prune global.
- GitHub/GitLab kpihx-labs, topics search, documentation des dependances et licences
  tierces. Le code applicatif SearXNG/Tor amont n'est pas modifie.

## [1.0.0] - 2026-10-23
- Initialisation de la stack souveraine SearXNG sous `~/Labs/KpihX-Labs/searxng`.
- Déploiement Caddy 2, Valkey 8 et SearXNG latest avec `formats: [html, json]`.
- Port binding 8081 pour accès CLI instantané sans conflit Tailscale.
- Makefile standard k-docker ajouté (`up`, `down`, `restart`, `health`).
