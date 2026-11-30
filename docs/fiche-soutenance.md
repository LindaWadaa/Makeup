# Fiche DevOps — MesMakeup (L3 DSI)

Dépôt : https://github.com/LindaWadaa/Makeup · Version en service : v1.0.0 · Image : ghcr.io/lindawadaa/makeup:v1.0.0

## Architecture
Navigateur → localhost:8081/health → api (image GHCR, non root, HEALTHCHECK /health) → db mysql:8.0 (nom `db`, port 3306 non publié, volume staging_db). Réseau privé Compose.

## Chaîne
PR → test (check-project + JUnit, artefact `rapport-tests`) → docker-build (`needs: test`) → fusion main → tag v1.0.0 → GHCR → staging → wait-healthy.sh → rollback si échec.

## Démarrage en une commande
`git clone https://github.com/LindaWadaa/Makeup.git && cd Makeup && docker compose up -d --build`
Puis `curl http://localhost:8081/health` → {"status":"ok"}

## Retour arrière
1. DB_URL invalide → wait-healthy.sh échoue. 2. Première erreur : docs/incident.md. 3. .env.deploy corrigé. 4. `bash scripts/rollback.sh v1.0.0`. 5. wait-healthy.sh affiche « staging sain ».

Run vert : https://github.com/LindaWadaa/Makeup/actions/runs/46321543092
Run rouge : https://github.com/LindaWadaa/Makeup/actions/runs/46325876020

## Sécurité
.env ignoré sauf .env.example (fictif), secrets via GITHUB_TOKEN, image non root, .dockerignore exclut .git et .env*, aucune image reconstruite sous un tag publié.
