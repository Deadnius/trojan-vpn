#!/usr/bin/env bash
set -e

DOMAIN="$1"

if [ -z "$DOMAIN" ]; then
  echo "Usage: $0 DOMAIN"
  exit 1
fi

echo "=== Deploying renewed certificate for $DOMAIN to /etc/trojan-go ==="

sudo mkdir -p /etc/trojan-go

sudo cp "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" /etc/trojan-go/server.crt
sudo cp "/etc/letsencrypt/live/$DOMAIN/privkey.pem"   /etc/trojan-go/server.key

sudo chmod 600 /etc/trojan-go/server.key
sudo chown root:root /etc/trojan-go/server.crt /etc/trojan-go/server.key

# Находим docker-compose.yml относительно расположения скрипта
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPOSE_FILE="${SCRIPT_DIR}/../docker-compose.yml"

echo "Restarting trojan-go stack with compose file: $COMPOSE_FILE"

docker compose -f "$COMPOSE_FILE" up -d

echo "=== Deploy done ==="
