#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
COMPOSE_FILE="$SCRIPT_DIR/docker-compose.prod.yml"

cd "$APP_DIR"

echo "Pulling frontend image..."
if ! docker compose -f "$COMPOSE_FILE" pull; then
  if [ -n "${GITHUB_TOKEN:-}" ] && [ -n "${GHCR_USER:-}" ]; then
    echo "$GITHUB_TOKEN" | docker login ghcr.io -u "$GHCR_USER" --password-stdin
    docker compose -f "$COMPOSE_FILE" pull
  else
    exit 1
  fi
fi

echo "Starting dhansource-web container..."
docker compose -f "$COMPOSE_FILE" up -d --remove-orphans

echo "Pruning unused images..."
docker image prune -f

echo "Frontend check:"
curl -I -s http://127.0.0.1:7015 | head -n 5 || true
