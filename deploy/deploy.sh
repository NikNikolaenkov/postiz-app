#!/usr/bin/env bash
set -Eeuo pipefail

APP_DIR="${APP_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
DEPLOY_BRANCH="${DEPLOY_BRANCH:-main}"
COMPOSE_FILE="${COMPOSE_FILE:-docker-compose.prod.yml}"
ENV_FILE="${ENV_FILE:-.env.production}"
BACKUP_DIR="${BACKUP_DIR:-$APP_DIR/backups}"

cd "$APP_DIR"

if [ ! -f "$ENV_FILE" ]; then
  echo "Missing $ENV_FILE. Copy .env.production.example to $ENV_FILE and fill it first." >&2
  exit 1
fi

echo "Deploying $DEPLOY_BRANCH in $APP_DIR"
git fetch origin "$DEPLOY_BRANCH"
git reset --hard "origin/$DEPLOY_BRANCH"

set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a

mkdir -p "$BACKUP_DIR"

if docker compose -f "$COMPOSE_FILE" --env-file "$ENV_FILE" ps --status running -q postiz-postgres >/dev/null 2>&1; then
  backup_file="$BACKUP_DIR/postiz-$(date -u +%Y%m%dT%H%M%SZ).sql.gz"
  echo "Creating PostgreSQL backup: $backup_file"
  if ! docker compose -f "$COMPOSE_FILE" --env-file "$ENV_FILE" exec -T postiz-postgres \
    pg_dump -U "${POSTGRES_USER:-postiz-user}" "${POSTGRES_DB:-postiz-db}" | gzip > "$backup_file"; then
    echo "Backup failed. Deployment stopped." >&2
    exit 1
  fi
fi

docker compose -f "$COMPOSE_FILE" --env-file "$ENV_FILE" up -d --build --remove-orphans
docker compose -f "$COMPOSE_FILE" --env-file "$ENV_FILE" ps
docker image prune -f

echo "Done. aaPanel should proxy your domain to http://${POSTIZ_BIND_HOST:-127.0.0.1}:${POSTIZ_PORT:-4007}"
