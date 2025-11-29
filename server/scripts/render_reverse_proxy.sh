#!/usr/bin/env bash
set -e

ENV_FILE="$1"
if [ -z "$ENV_FILE" ]; then
  echo "Usage: $0 path/to/env-file"
  exit 1
fi

if [ ! -f "$ENV_FILE" ]; then
  echo "Env file not found: $ENV_FILE"
  exit 1
fi

# Подтягиваем DOMAIN из env-файла (personal.env или family.env)
set -a
source "$ENV_FILE"
set +a

if [ -z "$DOMAIN" ]; then
  echo "DOMAIN is not set in $ENV_FILE"
  exit 1
fi

TEMPLATE_DIR="server/reverse-proxy"

NGINX_TEMPLATE="${TEMPLATE_DIR}/nginx.conf.example"
NGINX_OUTPUT="${TEMPLATE_DIR}/nginx.conf"

INDEX_TEMPLATE="${TEMPLATE_DIR}/index.html"
INDEX_OUTPUT="${TEMPLATE_DIR}/index.generated.html"

echo "Rendering nginx.conf and index.html for DOMAIN=${DOMAIN}"

# nginx.conf из шаблона
envsubst < "$NGINX_TEMPLATE" > "$NGINX_OUTPUT"

# index.html из шаблона
envsubst < "$INDEX_TEMPLATE" > "$INDEX_OUTPUT"
mv "$INDEX_OUTPUT" "${TEMPLATE_DIR}/index.html"

echo "Done:"
echo "  ${NGINX_OUTPUT}"
echo "  ${TEMPLATE_DIR}/index.html"
