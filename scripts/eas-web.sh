#!/usr/bin/env bash
# Build the Exact web app into dist/, which `eas deploy` publishes.
# Does not deploy. Deploy with: npx eas-cli@27.1.0 deploy
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app

if [ ! -d "$EXACT/.git" ] && [ ! -d "$EXACT_APP/.exact/checkout" ]; then
  echo "no Exact checkout. Run bash scripts/init.sh or bash scripts/eas-prepare.sh." >&2
  exit 1
fi

cd "$EXACT_APP"
bun exact.mjs web-build --out "$APP_ROOT/dist"
test -f "$APP_ROOT/dist/index.html"
echo "web: $APP_ROOT/dist"
echo "next: npx eas-cli@27.1.0 deploy"
