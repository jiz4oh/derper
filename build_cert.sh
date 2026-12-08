#!/usr/bin/env bash
set -euo pipefail

CERT_HOST="${1:?usage: build_cert.sh <hostname-or-ip> <cert-dir> [conf-file]}"
CERT_DIR="${2:?usage: build_cert.sh <hostname-or-ip> <cert-dir> [conf-file]}"
CONF_FILE="${3:-}"

# Match derper's unsafeHostnameCharacters ([^a-zA-Z0-9-\.])
KEY_NAME="$(printf '%s' "$CERT_HOST" | tr -cd 'a-zA-Z0-9.-')"
CRT_FILE="${CERT_DIR%/}/${KEY_NAME}.crt"
KEY_FILE="${CERT_DIR%/}/${KEY_NAME}.key"

if [[ -e "$CRT_FILE" || -e "$KEY_FILE" ]]; then
  echo "Refusing to overwrite existing certificate/key in ${CERT_DIR%/} for ${CERT_HOST}" >&2
  exit 1
fi

if [[ "$CERT_HOST" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ || "$CERT_HOST" == *:* ]]; then
  SAN_ENTRY="IP.1 = $CERT_HOST"
else
  SAN_ENTRY="DNS.1 = $CERT_HOST"
fi

TMP_CONF=""
if [[ -z "$CONF_FILE" ]]; then
  TMP_CONF="$(mktemp)"
  CONF_FILE="$TMP_CONF"
  trap 'rm -f "$TMP_CONF"' EXIT
fi

cat > "$CONF_FILE" <<EOF
[req]
default_bits = 2048
distinguished_name = req_distinguished_name
req_extensions = req_ext
x509_extensions = v3_req
prompt = no

[req_distinguished_name]
countryName = XX
stateOrProvinceName = N/A
localityName = N/A
organizationName = Self-signed certificate
commonName = ${CERT_HOST}

[req_ext]
subjectAltName = @alt_names

[v3_req]
subjectAltName = @alt_names

[alt_names]
${SAN_ENTRY}
EOF

mkdir -p "$CERT_DIR"
openssl req -x509 -nodes -days 3650 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
  -keyout "$KEY_FILE" -out "$CRT_FILE" -config "$CONF_FILE"
chmod 600 "$KEY_FILE"
chmod 644 "$CRT_FILE"
