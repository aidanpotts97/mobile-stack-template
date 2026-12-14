#!/usr/bin/env bash
# First step on the cloud computer. Ask which framework, then prepare that one.
#   scripts/init.sh --framework exact
#   scripts/init.sh --framework expo
#   scripts/init.sh                    (uses app_type from app-plan.yml)
# Does not build, sign, register a device, or talk to Apple, AppDrop, or Fly.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_ROOT=$(cd "$HERE/.." && pwd)

FRAMEWORK=""
while [ $# -gt 0 ]; do
  case "$1" in
    --framework) FRAMEWORK=${2:?--framework needs exact or expo}; shift 2 ;;
    -h|--help)
      echo "usage: scripts/init.sh --framework exact|expo"
      exit 0
      ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

# No --framework: use app_type from app-plan.yml, after checking the whole plan.
if [ -z "$FRAMEWORK" ] && [ -f "$APP_ROOT/app-plan.yml" ]; then
  bash "$HERE/plan.sh"
  FRAMEWORK=$(bash "$HERE/plan.sh" --get app_type)
  echo "framework from app-plan.yml: $FRAMEWORK"
fi

if [ -z "$FRAMEWORK" ]; then
  cat <<'EOF' >&2
Ask which framework before continuing. Do not guess.

  exact  One Contract file. Exact updates. The signed internal install and
         TestFlight are unproven, so AppDrop is the fallback that has shipped.
  expo   React Native with Expo Router. This is the usual choice for a new app:
         internal distribution, EAS Update, and TestFlight are the standard path.

Then run: bash scripts/init.sh --framework exact
      or: bash scripts/init.sh --framework expo
EOF
  exit 2
fi

case "$FRAMEWORK" in
  exact)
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
    echo "framework: exact"
    echo "Exact checkout: $DEST"
    echo "next: bun exact.mjs test web, from the repository root"
    ;;
  expo)
    if ! command -v node >/dev/null 2>&1; then
      echo "node is missing on this cloud computer" >&2
      exit 1
    fi
    cd "$APP_ROOT/starters/expo-app"
    if [ -f package-lock.json ]; then
      npm ci
    else
      npm install
    fi
    echo "framework: expo"
    echo "project: $APP_ROOT/starters/expo-app"
    echo "next: npm test && npx expo lint, from starters/expo-app"
    echo "Run later Expo commands from starters/expo-app, with npx eas-cli@latest."
    ;;
  *)
    echo "framework must be exact or expo" >&2
    exit 2
    ;;
esac
echo "Then walk docs/setup-checklist.md. The phone install starts with device registration, then an internal build."
