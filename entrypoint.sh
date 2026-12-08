#!/bin/bash
set -euo pipefail

if [ "${1:-}" = "--version" ] || [ "${1:-}" = "-version" ]; then
  exec /app/derper --version
fi

DERP_ADDR="${DERP_ADDR:-:443}"
DERP_HTTP_PORT="${DERP_HTTP_PORT:-80}"
DERP_HOST="${DERP_HOST:-127.0.0.1}"
DERP_CERTS="${DERP_CERTS:-/app/certs}"
DERP_STUN="${DERP_STUN:-true}"
DERP_STUN_PORT="${DERP_STUN_PORT:-3478}"
DERP_VERIFY_CLIENTS="${DERP_VERIFY_CLIENTS:-false}"
DERP_HOME="${DERP_HOME-blank}"

CERT_DIR="${DERP_CERTS%/}"
CERT_NAME="${DERP_HOST//[^a-zA-Z0-9.-]/}"
CERT_FILE="${CERT_DIR}/${CERT_NAME}.crt"
KEY_FILE="${CERT_DIR}/${CERT_NAME}.key"

if [ ! -f "$CERT_FILE" ] && [ ! -f "$KEY_FILE" ]; then
  /app/build_cert.sh "$DERP_HOST" "$CERT_DIR" /tmp/san.conf
fi

ARGS=(
  "--hostname=${DERP_HOST}"
  "--certmode=manual"
  "--certdir=${CERT_DIR}"
  "--stun=${DERP_STUN}"
  "--stun-port=${DERP_STUN_PORT}"
  "--a=${DERP_ADDR}"
  "--http-port=${DERP_HTTP_PORT}"
  "--verify-clients=${DERP_VERIFY_CLIENTS}"
  "--home=${DERP_HOME}"
)

if [ -n "${DERP_SOCKET:-}" ]; then
  ARGS+=("--socket=${DERP_SOCKET}")
fi

exec /app/derper "${ARGS[@]}" "$@"
