# Lia tools container: everything needed to develop Lia, so nothing has to be
# installed on the host Mac except a Docker runtime (OrbStack or Docker Desktop).
#
# Versions checked on 2026-09-29. Bump them here, then run `make rebuild`.
FROM debian:13-slim

ARG FLUTTER_VERSION=3.47.5
ARG SUPABASE_CLI_VERSION=2.118.0
ARG DENO_VERSION=2.9.7
ARG NODE_VERSION=24.21.0
ARG GH_VERSION=2.101.0
ARG TARGETARCH

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    FLUTTER_HOME=/opt/flutter \
    PUB_CACHE=/root/.pub-cache \
    CI=false \
    FLUTTER_SUPPRESS_ANALYTICS=true

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash ca-certificates curl git jq less make openssh-client unzip xz-utils zip \
      docker-cli \
 && rm -rf /var/lib/apt/lists/*

# Node LTS (used for the public web pages tooling).
RUN set -eux; \
    case "$TARGETARCH" in arm64) a=arm64 ;; amd64) a=x64 ;; *) echo "unsupported $TARGETARCH"; exit 1 ;; esac; \
    curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${a}.tar.xz" \
      | tar -xJ -C /usr/local --strip-components=1

# Deno (Supabase Edge Functions tests).
RUN set -eux; \
    case "$TARGETARCH" in arm64) a=aarch64 ;; amd64) a=x86_64 ;; esac; \
    curl -fsSL -o /tmp/deno.zip "https://github.com/denoland/deno/releases/download/v${DENO_VERSION}/deno-${a}-unknown-linux-gnu.zip"; \
    unzip -q /tmp/deno.zip -d /usr/local/bin; rm /tmp/deno.zip

# Supabase CLI (drives the local Supabase stack through the host Docker socket).
RUN set -eux; \
    curl -fsSL "https://github.com/supabase/cli/releases/download/v${SUPABASE_CLI_VERSION}/supabase_linux_${TARGETARCH}.tar.gz" \
      | tar -xz -C /usr/local/bin supabase

# Flutter SDK (stable channel, pinned tag). Web only: Android builds use the
# `android` image (linux/amd64) and iOS builds run in the cloud.
RUN set -eux; \
    git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git "$FLUTTER_HOME"; \
    git config --system --add safe.directory '*'
ENV PATH="$FLUTTER_HOME/bin:$FLUTTER_HOME/bin/cache/dart-sdk/bin:$PUB_CACHE/bin:$PATH"
RUN flutter config --no-analytics --no-cli-animations --enable-web \
      --no-enable-android --no-enable-ios --no-enable-linux-desktop \
 && dart --disable-analytics \
 && flutter precache --web \
 && flutter --version

# GitHub CLI: sign in once with `./lia github-login` (browser, no SSH key).
RUN set -eux; \
    curl -fsSL "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_${TARGETARCH}.tar.gz" \
      | tar -xz -C /tmp; \
    mv /tmp/gh_${GH_VERSION}_linux_${TARGETARCH}/bin/gh /usr/local/bin/gh; \
    rm -rf /tmp/gh_*

WORKDIR /workspace
CMD ["bash"]
