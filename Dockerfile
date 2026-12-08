ARG TAILSCALE_VERSION=v1.106.4

FROM --platform=$BUILDPLATFORM golang:1.27-trixie AS builder

ARG TAILSCALE_VERSION
ARG TARGETOS
ARG TARGETARCH

WORKDIR /src

RUN git clone --depth 1 --branch "${TAILSCALE_VERSION}" https://github.com/tailscale/tailscale.git /src/tailscale

WORKDIR /src/tailscale

RUN CGO_ENABLED=0 \
    GOOS="${TARGETOS:-$(go env GOHOSTOS)}" \
    GOARCH="${TARGETARCH:-$(go env GOHOSTARCH)}" \
    ./build_dist.sh --strip -o /app/derper ./cmd/derper

FROM debian:trixie-slim

WORKDIR /app

# ========= CONFIG =========
ENV DERP_ADDR=:443
ENV DERP_HTTP_PORT=80
ENV DERP_HOST=127.0.0.1
ENV DERP_CERTS=/app/certs/
ENV DERP_STUN=true
ENV DERP_STUN_PORT=3478
ENV DERP_VERIFY_CLIENTS=false
ENV DERP_SOCKET=""
ENV DERP_HOME=blank
# ==========================

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates openssl curl && \
    rm -rf /var/lib/apt/lists/*

COPY --chmod=755 build_cert.sh entrypoint.sh /app/
COPY --from=builder /app/derper /app/derper

ENTRYPOINT ["/app/entrypoint.sh"]
