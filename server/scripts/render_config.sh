#!/usr/bin/env bash
set -e

ENV_FILE="$1"
if [ -z "$ENV_FILE" ]; then
  echo "Usage: $0 path/to/env-file"
  exit 1
fi

TEMPLATE="server/trojan-go/config.template.json"
OUTPUT="server/trojan-go/config.json"

if [ ! -f "$ENV_FILE" ]; then
  echo "Env file not found: $ENV_FILE"
  exit 1
fi

set -a
source "$ENV_FILE"
set +a

envsubst < "$TEMPLATE" > "$OUTPUT"

echo "Сгенерирован $OUTPUT (env: $ENV_FILE)"
