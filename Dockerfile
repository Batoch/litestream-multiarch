# Litestream for amd64, arm64 and arm/v7 (32-bit, e.g. Raspberry Pi 2), which
# the official litestream/litestream image does not provide.
# Official release binary, verified against the release checksums.txt.
FROM --platform=$BUILDPLATFORM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS fetch
ARG TARGETARCH
ARG TARGETVARIANT
# renovate: datasource=github-releases depName=benbjohnson/litestream
ARG LITESTREAM_VERSION=v0.5.21
RUN set -eu; \
    case "$TARGETARCH$TARGETVARIANT" in \
      amd64) arch=x86_64 ;; arm64) arch=arm64 ;; armv7) arch=armv7 ;; armv6) arch=armv6 ;; \
      *) echo "unsupported architecture: $TARGETARCH$TARGETVARIANT" >&2; exit 1 ;; \
    esac; \
    v="${LITESTREAM_VERSION#v}"; f="litestream-$v-linux-$arch.tar.gz"; \
    base="https://github.com/benbjohnson/litestream/releases/download/v$v"; \
    cd /tmp; wget -q "$base/$f" "$base/checksums.txt"; \
    grep "  $f\$" checksums.txt | sha256sum -c -; \
    tar -xzf "$f" litestream; install -m 0755 litestream /litestream

FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
# ca-certificates-bundle is already part of alpine (S3/HTTPS replicas).
# sqlite3 and the OpenSSH client (ssh, sftp) are for scripts run in this
# image next to Litestream: database checks and hashes, reading files that
# other nodes publish over SFTP.
RUN apk add --no-cache sqlite openssh-client-default \
 && sqlite3 --version && command -v ssh sftp
COPY --from=fetch /litestream /usr/local/bin/litestream
# Same entrypoint as litestream/litestream: `command: [replicate, ...]` works as is
ENTRYPOINT ["/usr/local/bin/litestream"]
