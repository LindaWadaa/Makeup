Incident : v1.0.0 déployée avec DB_URL invalide, /health indisponible.
Détection : wait-healthy.sh a renvoyé « staging non sain », code 1.
Première erreur utile : [COLLEZ LA 1RE LIGNE D'ERREUR DES LOGS].
Action : .env.deploy corrigé puis rollback.sh v1.0.0, image déjà publiée, aucun rebuild.
Durée : ~X min. Prévention : tag immuable + healthcheck bloquant + protection de main.
