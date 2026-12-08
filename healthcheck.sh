#!/usr/bin/env bash
set -euo pipefail

ADDR="${DERP_ADDR:-:443}"
HOST="${DERP_HOST:-127.0.0.1}"
CERT_MODE="${DERP_CERT_MODE:-manual}"
PORT="${ADDR##*:}"

if [[ "$CERT_MODE" == "manual" || "$PORT" == "443" ]]; then
  if [[ "$HOST" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ || "$HOST" == *:* ]]; then
    exec curl -ksf --max-time 4 "https://127.0.0.1:${PORT}/generate_204"
  else
    exec curl -ksf --max-time 4 --resolve "${HOST}:${PORT}:127.0.0.1" "https://${HOST}:${PORT}/generate_204"
  fi
else
  exec curl -sf --max-time 4 "http://127.0.0.1:${PORT}/generate_204"
fi
