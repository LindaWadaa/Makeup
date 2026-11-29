Incident : v1.0.0 déployée avec DB_URL invalide, /health indisponible.
Détection : wait-healthy.sh a renvoyé « staging non sain », code 1.
Première erreur utile : Caused by: java.net.UnknownHostException: db-indisponible
Action : .env.deploy corrigé puis rollback.sh v1.0.0, image déjà publiée, aucun rebuild.
Durée : ~3 min. Prévention : tag immuable + healthcheck bloquant + protection de main.
