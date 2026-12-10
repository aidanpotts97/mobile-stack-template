#!/usr/bin/env bash
# Download update receipts (ota-bake-*.tgz) from EAS build artifacts.
# Needs EXPO_TOKEN. The phone on AppDrop is the device build
# (target aarch64-apple-ios). A simulator receipt is a different stream.
# Putting both in the same directory makes push refuse. Simulator receipts
# go to receipts/simulator.
#
# Usage: scripts/ota-receipts.sh <eas-build-id> [more ids]
set -euo pipefail
if [ "$#" -eq 0 ]; then
  if [ -n "${APP_OTA_DEVICE_BUILD:-}" ]; then
    set -- "$APP_OTA_DEVICE_BUILD"
  else
    echo "usage: scripts/ota-receipts.sh <eas-build-id>" >&2
    echo "Or set APP_OTA_DEVICE_BUILD to the device build that is on the phone." >&2
    exit 2
  fi
fi
RECEIPTS=${APP_OTA_RECEIPTS:-$HOME/.mobile-stack-ota/receipts}
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_ROOT=$(cd "$HERE/.." && pwd)
mkdir -p "$RECEIPTS" "$RECEIPTS/simulator"

classify_receipt() {
  python3 - "$1" <<'PY'
import json, sys
path = sys.argv[1]
with open(path, encoding="utf-8") as f:
    data = json.load(f)
compat = data.get("compat") or {}
inputs = compat.get("inputs") or data.get("inputs") or {}
target = str(compat.get("target") or data.get("target") or "")
platform = str(inputs.get("platform") or "")
blob = json.dumps(data)
if "ios-sim" in target or target.endswith("-sim") or "simulator" in target or "ios-sim" in blob:
    sys.exit(2)
if platform == "ios" and "apple-ios" in target and "sim" not in target:
    sys.exit(0)
if platform == "ios" and "sim" not in blob and "aarch64-apple-ios" in blob:
    sys.exit(0)
sys.exit(1)
PY
}

for id in "$@"; do
  url=$(cd "$APP_ROOT" && EAS_NO_VCS=1 npx --yes eas-cli@27.1.0 build:view "$id" --json 2>/dev/null \
    | python3 -c 'import sys,json; s=sys.stdin.read(); print((json.loads(s[s.index("{"):]).get("artifacts") or {}).get("buildArtifactsUrl") or "")')
  if [ -z "$url" ]; then echo "build $id has no build artifact (an update receipt)" >&2; exit 1; fi
  tmp=$(mktemp -d)
  curl -fsSL "$url" -o "$tmp/receipt.tgz"
  tar -xzf "$tmp/receipt.tgz" -C "$tmp"
  found=0
  while IFS= read -r receipt; do
    [ -n "$receipt" ] || continue
    found=1
    set +e
    classify_receipt "$receipt"
    kind=$?
    set -e
    base=$(basename "$receipt")
    if [ "$kind" -eq 0 ]; then
      cp "$receipt" "$RECEIPTS/$base"
      echo "$id: device receipt $base -> $RECEIPTS"
    elif [ "$kind" -eq 2 ]; then
      cp "$receipt" "$RECEIPTS/simulator/$base"
      echo "$id: simulator receipt $base -> $RECEIPTS/simulator (not used by the default push)"
    else
      echo "$id: skipped $base (not an iOS device or simulator receipt)" >&2
    fi
  done <<EOF
$(find "$tmp" -name '*.build.json' -print)
EOF
  rm -rf "$tmp"
  if [ "$found" -eq 0 ]; then
    echo "build $id archive has no *.build.json" >&2
    exit 1
  fi
done
echo "device receipts:"
find "$RECEIPTS" -maxdepth 1 -name '*.build.json' -print
