#!/usr/bin/env bash
# Déploie le service de scoring dans le conteneur td1-api (remplace l'ancien), en arrière-plan.
#   bash scripts/deploy.sh        démarre (variables : IMAGE PORT ROOT CPUS MEMORY LIMIT
#                                  WEB_CONCURRENCY XGB_NTHREAD FEATURES HISTORY_ROWS)
#   bash scripts/deploy.sh stop   arrête td1-api
set -euo pipefail
NAME=td1-api

docker rm -f "$NAME" >/dev/null 2>&1 || true   # remplace le conteneur précédent, s'il existe
[ "${1:-}" = "stop" ] && exit 0

ROOT=${ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
args=(
  --detach --name "$NAME"
  --publish "${PORT:-8765}:8000"
  --cpus "${CPUS:-2}" --memory "${MEMORY:-4g}"          # le quota, ce que l'on paie
  --volume "$ROOT/data:/app/data:ro"                    # les données ne sont pas dans l'image
  --env DATA_DIR=/app/data
  --env "WEB_CONCURRENCY=${WEB_CONCURRENCY:-2}"
  --env "XGB_NTHREAD=${XGB_NTHREAD:-1}"
  --env "FEATURES=${FEATURES:-64}"
  --env "HISTORY_ROWS=${HISTORY_ROWS:-500000}"
)
if [ -n "${LIMIT:-}" ]; then
  args+=(--env "UVICORN_LIMIT_CONCURRENCY=$LIMIT")       # au-delà : 503 immédiat
fi
docker run "${args[@]}" "${IMAGE:-td1-scoring}" >/dev/null
