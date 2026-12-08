ARG GO_VERSION=1.27.4
ARG TAILSCALE_VERSION=v1.106.4

FROM --platform=$BUILDPLATFORM golang:${GO_VERSION}-trixie AS builder

ARG TAILSCALE_VERSION
ARG GOPROXY=https://proxy.golang.org,direct
ARG TARGETOS
ARG TARGETARCH

ENV GOPROXY=${GOPROXY}

WORKDIR /src

RUN git clone --depth 1 --branch "${TAILSCALE_VERSION}" https://github.com/tailscale/tailscale.git /src/tailscale

WORKDIR /src/tailscale

RUN set -eu; \
    VERSION_SHORT="${TAILSCALE_VERSION#v}"; \
    GIT_HASH="$(git rev-parse --short=9 HEAD)"; \
    VERSION_LONG="${VERSION_SHORT}-t${GIT_HASH}"; \
    CGO_ENABLED=0 GOOS="${TARGETOS:-$(go env GOOS)}" GOARCH="${TARGETARCH:-$(go env GOARCH)}" \
      go build -trimpath \
        -ldflags "-s -w -X tailscale.com/version.shortStamp=${VERSION_SHORT} -X tailscale.com/version.longStamp=${VERSION_LONG}" \
        -o /app/derper ./cmd/derper

FROM debian:trixie-slim

WORKDIR /app

ENV DERP_ADDR=":443" \
    DERP_HTTP_PORT="80" \
    DERP_HOST="127.0.0.1" \
    DERP_CERTS="/app/certs" \
    DERP_CERT_MODE="manual" \
    DERP_CONFIG="/var/lib/derper/derper.key" \
    DERP_STUN="true" \
    DERP_STUN_PORT="3478" \
    DERP_VERIFY_CLIENTS="false" \
    DERP_SOCKET="" \
    DERP_HOME="blank"

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl openssl && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir -p /app/certs /var/lib/derper

COPY build_cert.sh entrypoint.sh healthcheck.sh /app/
RUN chmod +x /app/build_cert.sh /app/entrypoint.sh /app/healthcheck.sh
COPY --from=builder /app/derper /app/derper

VOLUME ["/app/certs", "/var/lib/derper"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["/app/healthcheck.sh"]

ENTRYPOINT ["/app/entrypoint.sh"]
