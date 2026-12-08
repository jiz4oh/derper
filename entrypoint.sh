#!/usr/bin/env bash
set -euo pipefail

case "${1:-}" in
  --version|-version|-h|-help|--help)
    exec /app/derper "$@"
    ;;
esac

DERP_HOST="${DERP_HOST:-127.0.0.1}"
DERP_CERTS="${DERP_CERTS:-/app/certs}"
DERP_CERT_MODE="${DERP_CERT_MODE:-manual}"
DERP_CONFIG="${DERP_CONFIG:-/var/lib/derper/derper.key}"
DERP_ADDR="${DERP_ADDR:-:443}"
DERP_HTTP_PORT="${DERP_HTTP_PORT:-80}"
DERP_STUN="${DERP_STUN:-true}"
DERP_STUN_PORT="${DERP_STUN_PORT:-${STUN_PORT:-3478}}"
DERP_VERIFY_CLIENTS="${DERP_VERIFY_CLIENTS:-false}"
DERP_HOME="${DERP_HOME:-blank}"
DERP_SOCKET="${DERP_SOCKET:-}"

if [[ -z "$DERP_SOCKET" && "$DERP_VERIFY_CLIENTS" == "true" && -S "/host-run/tailscale/tailscaled.sock" ]]; then
  DERP_SOCKET="/host-run/tailscale/tailscaled.sock"
fi

if [[ "$DERP_CERT_MODE" == "manual" ]]; then
  KEY_NAME="$(printf '%s' "$DERP_HOST" | tr -cd 'a-zA-Z0-9.-')"
  CRT_FILE="${DERP_CERTS%/}/${KEY_NAME}.crt"
  KEY_FILE="${DERP_CERTS%/}/${KEY_NAME}.key"

  if [[ -f "$CRT_FILE" && -f "$KEY_FILE" ]]; then
    echo "Using existing certificate: $CRT_FILE"
  elif [[ -e "$CRT_FILE" || -e "$KEY_FILE" ]]; then
    echo "Error: incomplete certificate pair in ${DERP_CERTS%/} for ${DERP_HOST} (found only one of .crt/.key); refusing to overwrite." >&2
    exit 1
  else
    echo "Generating self-signed certificate for ${DERP_HOST} in ${DERP_CERTS%/}"
    /app/build_cert.sh "$DERP_HOST" "$DERP_CERTS"
  fi

  CERT_HASH="$(openssl x509 -in "$CRT_FILE" -outform DER | sha256sum | awk '{print $1}')"
  echo "CertName: sha256-raw:${CERT_HASH}"
fi

ARGS=(
  "--hostname=${DERP_HOST}"
  "--certmode=${DERP_CERT_MODE}"
  "--certdir=${DERP_CERTS}"
  "-c=${DERP_CONFIG}"
  "--stun=${DERP_STUN}"
  "--stun-port=${DERP_STUN_PORT}"
  "--a=${DERP_ADDR}"
  "--http-port=${DERP_HTTP_PORT}"
  "--verify-clients=${DERP_VERIFY_CLIENTS}"
  "--home=${DERP_HOME}"
)

if [[ -n "$DERP_SOCKET" ]]; then
  ARGS+=("--socket=${DERP_SOCKET}")
fi

exec /app/derper "${ARGS[@]}" "$@"
