#!/bin/bash
set -euo pipefail

CERT_HOST=$1
CERT_DIR=${2%/}
CONF_FILE=${3:-/tmp/san.conf}
CERT_NAME="${CERT_HOST//[^a-zA-Z0-9.-]/}"

# Check if CERT_HOST looks like an IPv4 or IPv6 address
if [[ "$CERT_HOST" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || [[ "$CERT_HOST" == *:* ]]; then
  SAN_ENTRY="IP.1 = $CERT_HOST"
else
  SAN_ENTRY="DNS.1 = $CERT_HOST"
fi

cat > "$CONF_FILE" <<EOF
[req]
default_bits  = 2048
distinguished_name = req_distinguished_name
req_extensions = req_ext
x509_extensions = v3_req
prompt = no

[req_distinguished_name]
countryName = XX
stateOrProvinceName = N/A
localityName = N/A
organizationName = Self-signed certificate
commonName = $CERT_HOST: Self-signed certificate

[req_ext]
subjectAltName = @alt_names

[v3_req]
subjectAltName = @alt_names

[alt_names]
$SAN_ENTRY
EOF

mkdir -p "$CERT_DIR"
openssl req -x509 -nodes -days 730 -newkey rsa:2048 \
  -keyout "$CERT_DIR/$CERT_NAME.key" \
  -out "$CERT_DIR/$CERT_NAME.crt" \
  -config "$CONF_FILE"
chmod 600 "$CERT_DIR/$CERT_NAME.key"
rm -f "$CONF_FILE"
