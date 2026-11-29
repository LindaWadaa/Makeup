#!/usr/bin/env bash
set -euo pipefail
fail() { echo "ERREUR: $1" >&2; exit 1; }
[ "$#" -eq 1 ] && [ -n "$1" ] || { echo "Usage: IMAGE=... SERVICE=api bash scripts/rollback.sh <tag>"; exit 1; }
TAG="$1"
IMAGE="${IMAGE:-ghcr.io/lindawadaa/makeup}"
SERVICE="${SERVICE:-api}"
PORT="${SERVER_PORT:-8081}"
COMPOSE_FILE="${COMPOSE_FILE:-compose.staging.yaml}"
ENV_FILE="${ENV_FILE:-.env.deploy}"
REF="${IMAGE}:${TAG}"
if [ "${SKIP_PULL:-0}" != "1" ]; then docker pull "$REF" || fail "pull impossible"; fi
IMAGE_TAG="$TAG" docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d --no-build --force-recreate "$SERVICE" || fail "recreation impossible"
cid=$(docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" ps -q "$SERVICE")
[ -n "$cid" ] || fail "conteneur introuvable"
status=starting
for i in $(seq 1 60); do
  status=$(docker inspect --format '{{.State.Health.Status}}' "$cid" 2>/dev/null || echo starting)
  [ "$status" = healthy ] && break
  [ "$status" = unhealthy ] && fail "conteneur unhealthy"
  sleep 5
done
[ "$status" = healthy ] || fail "healthcheck non healthy"
docker compose -f "$COMPOSE_FILE" exec -T "$SERVICE" wget -q -O - "http://localhost:${PORT}/health" || fail "/health inaccessible"
echo
echo "OK: rollback termine vers ${REF}"
