# SearXNG — Instance Souveraine KπX

Instance locale auto-hébergée de SearXNG couplée à Valkey (cache Redis ultra-rapide) et Caddy.
> Ancienne formulation, non garantie : permet d'interroger simultanément Google, Bing, Brave, DuckDuckGo, Qwant, Startpage, GitHub et Wikipédia sans tracking ni censure.

L'interface est locale, mais les fournisseurs amont voient les requetes et l'IP
de sortie. Ni l'absence de suivi, ni l'absence de filtrage, ni l'exhaustivite ne
sont garanties. L'etat reel des moteurs est indique dans les reponses du CLI web.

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

## Resilience locale et VPN (2026-10-24)

- Le CLI utilise de preference le socket prive
  `$HOME/.cache/web/searxng/searxng.sock`. Le dossier est en mode 0700 ; le
  socket cree par Caddy est en mode 0666 a l'interieur de ce dossier inaccessible
  aux autres utilisateurs. Le transport local ne depend plus du routage TCP du VPN.
- `make prepare` cree ce dossier. `make up` et `make recover` valident les fichiers
  puis attendent les controles de sante. `make recover` ne supprime aucun volume
  et ne redemarre ni Docker globalement ni le WiFi.
- `make health` verifie les API JSON du backend et du frontend depuis Ubuntu.
  Une panne produit un code non nul. `make live` ajoute une vraie recherche externe.
- Tor est installe lors du build de l'image, pas a chaque redemarrage. Son etat
  healthy indique le processus local ; ce n'est pas une preuve de circuit Internet.
- Les journaux Docker sont bornes. Caddy utilise HTTP/1 pour les acces locaux,
  sans redirection HTTP vers le mauvais port HTTPS. Le certificat HTTPS interne
  n'est pas installe automatiquement dans la confiance de l'hote.
- Ahmia/Torch disposent de leur propre proxy Tor dans la configuration SearXNG ;
  les moteurs de surface ne sont pas forces dans Tor. Haystack n'est pas fourni
  par cette version de SearXNG et n'est plus annonce comme moteur fonctionnel.
- Le warning Caddy `admin endpoint disabled` est intentionnel. Les erreurs de
  syntaxe, de catalogue, de transport et les echecs des moteurs ne sont pas caches.

La panne du pont Docker provenait d'une reactivation NetworkManager a 16:17,
qui a detache ses ports. La protection permanente est centralisee dans le skill
k-ubuntu et enregistree dans links.jsonc. Un second conflit de routage Psiphon a
ete reproduit et corrige dans son depot. Voir
`$HOME/.agents/skills/k-ubuntu/references/docker-network-ownership.md`.

Ces corrections ne promettent pas une disponibilite absolue : un kill switch
tiers peut toujours couper les sorties des conteneurs ou le DNS. Le CLI remonte
alors une erreur explicite et ne modifie pas silencieusement la politique VPN.

## Revision web 2.0 et cycle de vie

Le CLI principal s'appelle maintenant `web` (distribution PyPI `k-web`), dans le
depot frere `web`. Les chemins historiques `xsearch` ont ete migres sans effacer
les anciens resultats. Les depots sont kpihx-labs/web et kpihx-labs/searxng sur
GitHub et GitLab. Le Dockerfile Tor ne contient pas de code modifie de Tor.

La surface utilise maintenant `surface-settings.yml` en lecture seule et une
image locale non-root (UID 977) construite sans modifier le code SearXNG. Les
anciens fichiers du dossier searxng restent historiques, non deployes. L'etat
modifiable appartient au conteneur, pas aux fichiers de configuration de l'hote.
Le profil optionnel `onion` utilise son propre worker/config et le proxy Tor.
`make onion-up` l'active apres la surface ; `make onion-down` l'arrete seul.
Une panne de verification Tor ne peut plus empecher la surface de demarrer.
`make down`/`uninstall` arretent tous les profils en conservant leurs volumes.

`make prepare` cree le dossier IPC prive et une cle interne SearXNG aleatoire dans
`$XDG_STATE_HOME/web/backend.env` (par defaut `$HOME/.local/state/web/backend.env`).
Le fichier est en mode 0600, hors depot et hors montage Caddy. Sa valeur n'est
jamais affichee. Compose exige ce fichier ; les commandes Make le preparent avant
validation/demarrage. Il ne s'agit pas d'une cle d'API externe ou payante.

Un premier build demande Docker/Compose et un acces aux images/paquets Alpine.
Les redemarrages reutilisent l'image Tor deja construite, sans apk ni rebuild
reseau obligatoire. Les mises a jour amont restent explicites et peuvent changer
les moteurs ; `make check`, `make health` et `make live` permettent de les verifier.

`make uninstall` arrete uniquement cette stack. `make purge CONFIRM=searxng`
sauvegarde d'abord chaque volume appartenant au projet dans un dossier /tmp prive
(archives .bak), puis retire les volumes de la stack. Les sources et les images
partagees sont conservees. `make prune` ne declenche plus de nettoyage Docker
global. Ne pas purger des preuves ou des dossiers de telechargement arbitraires.

La licence BUSL du depot concerne cette configuration originale seulement ; les
logiciels tiers des images conservent leurs propres licences (SearXNG, Caddy,
Valkey, Tor, Alpine). Le client k-web conserve sa licence MIT historique.
