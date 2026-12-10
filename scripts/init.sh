#!/usr/bin/env bash
# First step on the cloud computer. Clones public expo/exact, links it, and
# checks Bun. Does not build, sign, or talk to Expo, Apple, AppDrop, or Fly.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_ROOT=$(cd "$HERE/.." && pwd)
# shellcheck disable=SC1091
set -a
source "$APP_ROOT/pins.env"
set +a

if ! command -v bun >/dev/null 2>&1; then
  curl -fsSL https://bun.sh/install | bash -s -- bun-v1.4.2
  export PATH="$HOME/.bun/bin:$PATH"
fi
echo "bun $(bun --version)"

PARENT=$(cd "$APP_ROOT/.." && pwd)
if mkdir -p "$PARENT/vendor" 2>/dev/null && [ -w "$PARENT/vendor" ]; then
  DEST=$PARENT/vendor/exact
else
  DEST=${EXACT_CACHE:-$HOME/.cache/mobile-stack/exact}
  mkdir -p "$(dirname "$DEST")"
  echo "cannot write $PARENT/vendor; using $DEST" >&2
fi

if [ ! -d "$DEST/.git" ]; then
  GIT_TERMINAL_PROMPT=0 git clone --filter=blob:none "$EXACT_URL" "$DEST"
fi
GIT_TERMINAL_PROMPT=0 git -C "$DEST" fetch --depth 1 origin "$EXACT_REV"
GIT_TERMINAL_PROMPT=0 git -C "$DEST" checkout --detach "$EXACT_REV"

mkdir -p "$APP_ROOT/.exact"
ln -sfn "$DEST" "$APP_ROOT/.exact/checkout"
echo "Exact checkout: $DEST"
echo "linked: $APP_ROOT/.exact/checkout"
echo "next: walk docs/setup-checklist.md one item at a time, then bun exact.mjs test web"
