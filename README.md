# ip derper

Custom Tailscale `derper` Docker image supporting IP-only self-signed certificates.

## Run

```bash
git clone https://github.com/jiz4oh/derper.git
cd derper
docker compose up -d
```

## Environment Variables

| Variable | Default | Description |
| --- | --- | --- |
| `DERP_HOST` | `127.0.0.1` | Hostname or IP address for TLS certificate and `--hostname` |
| `DERP_ADDR` | `:443` | HTTPS listen address (`--a`) |
| `DERP_HTTP_PORT` | `80` | HTTP listen port (`--http-port`, `-1` to disable) |
| `DERP_CERTS` | `/app/certs/` | Directory for manual certs (`--certdir`); self-signed cert is generated only if missing |
| `DERP_STUN` | `true` | Enable STUN server (`--stun`) |
| `DERP_STUN_PORT` | `3478` | STUN UDP port (`--stun-port`) |
| `DERP_VERIFY_CLIENTS` | `false` | Verify clients via local `tailscaled` (`--verify-clients`) |
| `DERP_SOCKET` | *(unset)* | Optional alternate `tailscaled` socket path (`--socket`, e.g. `/host-run/tailscale/tailscaled.sock`) |
| `DERP_HOME` | `blank` | Root HTTP response (`--home`) |

## Updating Tailscale Version

Bump `ARG TAILSCALE_VERSION=...` at the top of `Dockerfile`. CI builds and pushes both `:latest` and `:<TAILSCALE_VERSION>` tags for `linux/amd64` and `linux/arm64`.

## Configure

Add to `https://login.tailscale.com/admin/acls/file`:

```json
{
    "Name": "custom",
    "RegionID": 900,
    "HostName": "YOUR_OWN_HOST_OR_IP",
    "CertName": "sha256-raw:YOUR_OWN_CERT_SHA256"
}
```

The `CertName` value is printed in the container logs (`docker logs -f derper`).

## Credits

https://github.com/yangchuansheng/ip_derper
