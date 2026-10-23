# CHANGELOG — searxng

## [1.0.0] - 2026-10-23
- Initialisation de la stack souveraine SearXNG sous `~/Labs/KpihX-Labs/searxng`.
- Déploiement Caddy 2, Valkey 8 et SearXNG latest avec `formats: [html, json]`.
- Port binding 8081 pour accès CLI instantané sans conflit Tailscale.
- Makefile standard k-docker ajouté (`up`, `down`, `restart`, `health`).
