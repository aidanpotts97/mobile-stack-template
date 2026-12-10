#!/usr/bin/env bash
# Deploy the optional Snapback server to Fly with a remote builder.
# The cloud agent runs this. The phone does not.
#   FLY_API_TOKEN=... bash backend/deploy.sh
# The token is an environment variable. This script does not print it.
set -euo pipefail
if [ -z "${FLY_API_TOKEN:-}" ]; then
  echo "FLY_API_TOKEN is not set. This backend is optional. See docs/setup-checklist.md." >&2
  exit 1
fi
if ! command -v flyctl >/dev/null 2>&1 && ! command -v fly >/dev/null 2>&1; then
  echo "flyctl is not installed on this cloud computer. Install it here, not on the phone:" >&2
  echo "  curl -L https://fly.io/install.sh | sh" >&2
  exit 1
fi
FLY=$(command -v flyctl || command -v fly)
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if grep -q 'REPLACE_WITH_FLY_APP_NAME' "$HERE/fly.toml"; then
  echo "Set the Fly app name in backend/fly.toml before deploying." >&2
  exit 1
fi
CTX=$(mktemp -d)
trap 'rm -rf "$CTX"' EXIT
cp "$HERE/Dockerfile" "$HERE/fly.toml" "$HERE/start.sh" "$HERE/package.json" "$CTX/"
mkdir -p "$CTX/snapback"
cp "$HERE/snapback/schema.q" "$CTX/snapback/schema.q"
cd "$CTX"
exec "$FLY" deploy --remote-only --depot=false --ha=false "$@"
