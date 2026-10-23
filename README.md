# SearXNG — Instance Souveraine KπX

Instance locale auto-hébergée de SearXNG couplée à Valkey (cache Redis ultra-rapide) et Caddy.
Permet d'interroger simultanément Google, Bing, Brave, DuckDuckGo, Qwant, Startpage, GitHub et Wikipédia sans tracking ni censure.

## Démarrage rapide

```bash
make up       # Démarre la stack en tâche de fond
make health   # Vérifie la santé de l'API JSON
make logs     # Consulte les logs
make down     # Arrête la stack
```

## Endpoints

- **API JSON / Web direct** : `http://127.0.0.1:8081`
- **Reverse proxy Caddy** : `http://127.0.0.1:8080` / `https://127.0.0.1:8443`
