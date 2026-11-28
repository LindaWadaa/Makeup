#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "ERREUR: $1"
  exit 1
}

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  echo "Usage: IMAGE=ghcr.io/lindawadaa/makeup SERVER_PORT=8081 bash scripts/rollback.sh <sha|tag>"
  exit 1
fi

TAG="$1"
IMAGE="${IMAGE:-ghcr.io/lindawadaa/makeup}"
PORT="${SERVER_PORT:-8081}"
REF="${IMAGE}:${TAG}"

if [ "${SKIP_PULL:-0}" != "1" ]; then
  echo "-> docker pull ${REF}"
  docker pull "${REF}" || fail "impossible de récupérer ${REF}"
else
  echo "-> pull ignoré (SKIP_PULL=1)"
fi

echo "-> redéploiement de ${REF}"
IMAGE="${REF}" SERVER_PORT="${PORT}" docker compose up -d --no-build --force-recreate app || fail "échec du redéploiement"

container=$(docker compose ps -q app)
[ -n "${container}" ] || fail "conteneur app introuvable"

status="starting"
for i in $(seq 1 120); do
  status=$(docker inspect --format '{{.State.Health.Status}}' "${container}" 2>/dev/null || echo starting)
  if [ "${status}" = "healthy" ]; then
    break
  fi
  if [ "${status}" = "unhealthy" ]; then
    fail "conteneur app unhealthy"
  fi
  sleep 2
done

[ "${status}" = "healthy" ] || fail "healthcheck non healthy après 240s"

echo "-> vérification /health"
docker compose exec -T app wget -q -O - "http://localhost:${PORT}/health" || fail "/health inaccessible"
echo
echo "OK: rollback terminé vers ${REF}"
