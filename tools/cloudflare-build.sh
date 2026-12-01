#!/usr/bin/env bash
# Builds the Lia web app for Cloudflare Pages (also works anywhere with bash).
#
# Cloudflare Pages settings:
#   Build command:           bash tools/cloudflare-build.sh
#   Build output directory:  apps/mobile/build/web
#
# Variables (set in the Cloudflare dashboard, never in Git). They are PUBLIC
# values compiled into the app, so never put a secret key here:
#   SUPABASE_URL, SUPABASE_ANON_KEY   required for sign-in and real data
#   LIA_ENV (dev|prod), PUBLIC_WEB_URL, LIA_WHATSAPP, AUTH_GOOGLE_ENABLED...  optional
#   FLUTTER_VERSION                   optional, default below
#   BASE_HREF                         optional, default "/" (GitHub Pages: "/lia/")
set -euo pipefail
cd "$(dirname "$0")/.."

FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.5}"

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -x "$HOME/flutter/bin/flutter" ]; then
    echo "Installing Flutter $FLUTTER_VERSION..."
    git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$HOME/flutter"
  fi
  export PATH="$HOME/flutter/bin:$PATH"
fi
export CI=true
flutter config --no-analytics >/dev/null 2>&1 || true
flutter --version

# The app reads its configuration at build time (String.fromEnvironment).
defines=()
for name in LIA_ENV SUPABASE_URL SUPABASE_ANON_KEY PHONE_OTP_ENABLED \
  AUTH_GOOGLE_ENABLED AUTH_APPLE_ENABLED AUTH_FACEBOOK_ENABLED LIA_WHATSAPP \
  PAYMENT_PROVIDERS_ENABLED MAP_TILE_URL SENTRY_DSN PUBLIC_WEB_URL; do
  value="${!name:-}"
  # Cloudflare provides the preview address itself.
  if [ "$name" = "PUBLIC_WEB_URL" ] && [ -z "$value" ] && [ -n "${CF_PAGES_URL:-}" ]; then
    value="$CF_PAGES_URL"
  fi
  [ -n "$value" ] && defines+=("--dart-define=$name=$value")
done

if [ -z "${SUPABASE_URL:-}" ] || [ -z "${SUPABASE_ANON_KEY:-}" ]; then
  echo "WARNING: SUPABASE_URL or SUPABASE_ANON_KEY is missing: the app will open but sign-in and data will not work."
fi

flutter pub get
(cd packages/lia_core && flutter gen-l10n)
(cd apps/mobile && flutter build web --release --no-web-resources-cdn --base-href "${BASE_HREF:-/}" "${defines[@]}")

# Link previews need absolute addresses: fill them in, or drop the tags.
web_url="${PUBLIC_WEB_URL:-${CF_PAGES_URL:-}}"
if [ -n "$web_url" ]; then
  web_url="${web_url%/}/"
  sed -i.bak "s|__PUBLIC_WEB_URL__|$web_url|g" apps/mobile/build/web/index.html
else
  sed -i.bak '/__PUBLIC_WEB_URL__/d' apps/mobile/build/web/index.html
fi
rm -f apps/mobile/build/web/index.html.bak

# Name the offline cache after this deploy (see apps/mobile/web/lia-sw.js).
build_id="${CF_PAGES_COMMIT_SHA:-$(git rev-parse --short HEAD 2>/dev/null || echo local)}-$(date +%s)"
sed -i.bak "s/__BUILD_ID__/$build_id/" apps/mobile/build/web/lia-sw.js
rm -f apps/mobile/build/web/lia-sw.js.bak
echo "Done: apps/mobile/build/web"
