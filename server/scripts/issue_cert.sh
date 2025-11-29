#!/usr/bin/env bash
set -e

# 1 аргумент — путь к env-файлу (personal.env или family.env)
ENV_FILE="$1"
if [ -z "$ENV_FILE" ]; then
  echo "Usage: $0 path/to/env-file"
  exit 1
fi

if [ ! -f "$ENV_FILE" ]; then
  echo "Env file not found: $ENV_FILE"
  exit 1
fi

# Подтягиваем DOMAIN из env-файла
set -a
source "$ENV_FILE"
set +a

if [ -z "$DOMAIN" ]; then
  echo "DOMAIN is not set in $ENV_FILE"
  exit 1
fi

# ВПИШИ сюда свой email для Let's Encrypt
LE_EMAIL="you@example.com"

echo "=== Issuing Let's Encrypt certificate for domain: $DOMAIN ==="

# Останавливаем nginx+trojan-go, чтобы освободить 80/443 для certbot --standalone
echo "Stopping docker-compose services..."
docker compose -f server/docker-compose.yml down || true

# Выдаём сертификат (standalone mode)
sudo certbot certonly \
  --standalone \
  -d "$DOMAIN" \
  --agree-tos \
  -m "$LE_EMAIL" \
  --non-interactive

echo "Certificate obtained for $DOMAIN"

# Копируем в /etc/trojan-go/server.crt / server.key
sudo mkdir -p /etc/trojan-go

sudo cp "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" /etc/trojan-go/server.crt
sudo cp "/etc/letsencrypt/live/$DOMAIN/privkey.pem"   /etc/trojan-go/server.key

sudo chmod 600 /etc/trojan-go/server.key
sudo chown root:root /etc/trojan-go/server.crt /etc/trojan-go/server.key

echo "Copied cert/key to /etc/trojan-go/"

echo "Starting docker-compose services..."
docker compose -f server/docker-compose.yml up -d

echo "=== Done. Trojan-Go now uses Let's Encrypt cert for $DOMAIN ==="
