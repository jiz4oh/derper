# derper

Docker image for upstream Tailscale `cmd/derper` with self-signed certificate support for both DNS hostnames and IP addresses.

## Run

```bash
git clone https://github.com/jiz4oh/derper.git
cd derper
docker compose up -d
```

## Environment Variables

| Variable | Default | Description |
| --- | --- | --- |
| `DERP_HOST` | `127.0.0.1` | Hostname or IP address (`--hostname`) |
| `DERP_ADDR` | `:443` | HTTPS listen address (`--a`) |
| `DERP_HTTP_PORT` | `80` | HTTP listen port (`--http-port`, `-1` to disable) |
| `DERP_CERTS` | `/app/certs` | Certificate directory (`--certdir`) |
| `DERP_CERT_MODE` | `manual` | Certificate mode (`--certmode`) |
| `DERP_STUN` | `true` | Enable STUN server (`--stun`) |
| `DERP_STUN_PORT` | `3478` | STUN UDP port (`--stun-port`; also falls back to `STUN_PORT`) |
| `DERP_VERIFY_CLIENTS` | `false` | Verify clients via local `tailscaled` (`--verify-clients`) |
| `DERP_SOCKET` | *(empty)* | Optional alternate `tailscaled` socket path (`--socket`), e.g. `/host-run/tailscale/tailscaled.sock` |
| `DERP_HOME` | `blank` | Root HTTP handler (`--home`) |

When `DERP_CERT_MODE=manual`, the entrypoint generates a self-signed certificate only if `<DERP_CERTS>/<DERP_HOST>.{crt,key}` are absent (existing certificates are never overwritten) and prints `CertName: sha256-raw:<fingerprint>` on startup.

## Configure

Add the node to `derpMap` in `https://login.tailscale.com/admin/acls/file`:

```json
{
    "Name": "custom",
    "RegionID": 900,
    "HostName": "YOUR_DOMAIN_OR_IP",
    "CertName": "sha256-raw:YOUR_CERT_SHA256_HEX"
}
```

Check `docker logs derper` for the `CertName: sha256-raw:...` line.

## Credits

Originally inspired by https://github.com/yangchuansheng/ip_derper
