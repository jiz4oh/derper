# derper

Docker image for upstream Tailscale `cmd/derper` with self-signed certificate support for both DNS hostnames and IP addresses.

## Run

```bash
git clone https://github.com/jiz4oh/derper.git
cd derper
docker compose up -d
```

Check the built `derper` version:

```bash
docker run --rm ghcr.io/jiz4oh/derper:latest --version
```

## Build Locally

Standard build:

```bash
docker build -t derper:local .
```

Building behind a proxy (e.g. in China):

```bash
docker build \
  --build-arg GOPROXY=https://goproxy.cn,direct \
  --build-arg HTTPS_PROXY=http://127.0.0.1:7890 \
  --build-arg HTTP_PROXY=http://127.0.0.1:7890 \
  -t derper:local .
```

## Environment Variables

| Variable | Default | Description |
| --- | --- | --- |
| `DERP_HOST` | `127.0.0.1` | Hostname or IP address (`--hostname`) |
| `DERP_ADDR` | `:443` | HTTPS listen address (`--a`) |
| `DERP_HTTP_PORT` | `80` | HTTP listen port (`--http-port`, `-1` to disable) |
| `DERP_CERTS` | `/app/certs` | Certificate directory (`--certdir`) |
| `DERP_CERT_MODE` | `manual` | Certificate mode (`--certmode`) |
| `DERP_CONFIG` | `/var/lib/derper/derper.key` | DERP server private key / config path (`-c`) |
| `DERP_STUN` | `true` | Enable STUN server (`--stun`) |
| `DERP_STUN_PORT` | `3478` | STUN UDP port (`--stun-port`; also falls back to `STUN_PORT`) |
| `DERP_VERIFY_CLIENTS` | `false` | Verify clients via local `tailscaled` (`--verify-clients`) |
| `DERP_SOCKET` | *(auto/empty)* | Alternate `tailscaled` socket path (`--socket`). Defaults to `/host-run/tailscale/tailscaled.sock` when `DERP_VERIFY_CLIENTS=true` and that socket exists |
| `DERP_HOME` | `blank` | Root HTTP handler (`--home`) |

### Persistent Volumes

- `/app/certs`: TLS certificates. When `DERP_CERT_MODE=manual`, the entrypoint generates a self-signed certificate only if `<DERP_CERTS>/<DERP_HOST>.{crt,key}` are absent (existing certificates are never overwritten) and prints `CertName: sha256-raw:<fingerprint>` on startup.
- `/var/lib/derper`: Persists `derper.key` (the DERP server's WireGuard/node private key) across container recreates. Mount e.g. `./data:/var/lib/derper`, or point `DERP_CONFIG` to another mounted path.
- `/run:/host-run:ro` (when using `DERP_VERIFY_CLIENTS=true`): Mount the host's `/run` directory read-only instead of `/var/run/tailscale` directly — systemd deletes and recreates `/run/tailscale` when `tailscaled` restarts, which would leave a direct `/var/run/tailscale` bind mount pointing to a stale deleted directory.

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
