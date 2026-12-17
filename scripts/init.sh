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
      # A bare cloud computer: install Node 22 (LTS) for this user from nodejs.org.
      NODE_LINE=${NODE_LINE:-latest-v22.x}
      case "$(uname -s)-$(uname -m)" in
        Linux-x86_64) NODE_ARCH=linux-x64 ;;
        Linux-aarch64|Linux-arm64) NODE_ARCH=linux-arm64 ;;
        Darwin-arm64) NODE_ARCH=darwin-arm64 ;;
        Darwin-x86_64) NODE_ARCH=darwin-x64 ;;
        *) echo "node is missing and this system ($(uname -s) $(uname -m)) is not one this script installs for" >&2; exit 1 ;;
      esac
      NODE_FILE=$(curl -fsSL "https://nodejs.org/dist/$NODE_LINE/SHASUMS256.txt" | awk -v a="$NODE_ARCH" '$2 ~ ("-" a ".tar.gz$") {print $2; exit}')
      if [ -z "$NODE_FILE" ]; then
        echo "could not find a Node download for $NODE_ARCH" >&2
        exit 1
      fi
      NODE_TMP=$(mktemp -d)
      curl -fsSL "https://nodejs.org/dist/$NODE_LINE/$NODE_FILE" -o "$NODE_TMP/$NODE_FILE"
      curl -fsSL "https://nodejs.org/dist/$NODE_LINE/SHASUMS256.txt" | grep " $NODE_FILE\$" > "$NODE_TMP/sum.txt"
      (cd "$NODE_TMP" && { sha256sum -c sum.txt 2>/dev/null || shasum -a 256 -c sum.txt; })
      mkdir -p "$HOME/.local/node"
      tar -xzf "$NODE_TMP/$NODE_FILE" -C "$HOME/.local/node" --strip-components=1
      rm -rf "$NODE_TMP"
      export PATH="$HOME/.local/node/bin:$PATH"
      echo "installed node $(node --version) in $HOME/.local/node. Add $HOME/.local/node/bin to PATH in later shells."
    fi
    cd "$APP_ROOT/starters/expo-app"
    if [ -f package-lock.json ]; then
      LOCK_HASH=$(sha256sum package-lock.json 2>/dev/null | awk '{print $1}' || shasum -a 256 package-lock.json | awk '{print $1}')
      STAMP=node_modules/.mobile-stack-lockhash
      if [ -d node_modules/expo ] && [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "$LOCK_HASH" ]; then
        echo "expo dependencies already installed"
      else
        npm ci
        mkdir -p node_modules
        printf '%s\n' "$LOCK_HASH" > "$STAMP"
      fi
    else
      npm install
    fi
    echo "framework: expo"
    echo "project: $APP_ROOT/starters/expo-app"
    echo "next: bash scripts/bootstrap.sh <slug> from the repository root"
    ;;
  *)
    echo "framework must be exact or expo" >&2
    exit 2
    ;;
esac
if [ "$FRAMEWORK" = "exact" ]; then
  echo "Then walk docs/setup-checklist.md."
fi
