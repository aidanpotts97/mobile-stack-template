#!/usr/bin/env bash
# Publish the current Contract and TypeScript as a signed Exact update
# (channel prod, AppDrop's update origin). Not `eas update`.
# Native changes still need a new EAS build.
#
#   APP_SIGNING_KEYS   directory of the .pem (default ~/.mobile-stack-keys)
#   APP_OTA_RECEIPTS   *.build.json from EAS (default ~/.mobile-stack-ota/receipts)
#   APP_OTA_SIM=1      publish the simulator stream instead of the device stream
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app
export PATH="$HOME/.bun/bin:$HOME/.bun-1.4.2/bin:$PATH"

KEY_ID=${APP_UPDATE_KEY_ID:-app-updates}
KEYS=${APP_SIGNING_KEYS:-$HOME/.mobile-stack-keys}
RECEIPTS=${APP_OTA_RECEIPTS:-$HOME/.mobile-stack-ota/receipts}
KEY_FILE=$KEYS/$KEY_ID.pem
if [ ! -f "$KEY_FILE" ]; then
  echo "no signing key at $KEY_FILE" >&2
  echo "Generate it in the cloud: bash scripts/ota-keygen.sh" >&2
  echo "The public half is the EAS variable EXACT_UPDATE_PUBLIC_KEY." >&2
  exit 1
fi
if ! grep -q '"ios": "A"' "$EXACT_APP/app.json"; then
  echo "app.json deploy.store.ios is not \"A\", so installed builds have no update store." >&2
  exit 1
fi
if [ ! -d "$EXACT/.git" ]; then
  if [ -d "$EXACT_APP/.exact/checkout/.git" ]; then
    EXACT=$(cd "$EXACT_APP/.exact/checkout" && pwd)
  else
    echo "no Exact checkout. Run bash scripts/init.sh or bash scripts/eas-prepare.sh." >&2
    exit 1
  fi
fi

MANIFEST_BACKUP=$(mktemp)
cp "$EXACT_APP/app.json" "$MANIFEST_BACKUP"
OUT=$(mktemp -d)
cleanup() {
  cp "$MANIFEST_BACKUP" "$EXACT_APP/app.json"
  rm -f "$MANIFEST_BACKUP"
  rm -rf "$OUT"
}
trap cleanup EXIT
bash "$HERE/ota-install-key.sh" "$EXACT_APP/app.json"
if [ -d "$RECEIPTS" ]; then
  find "$RECEIPTS" -maxdepth 1 -name '*.build.json' -print | while IFS= read -r receipt; do
    [ -n "$receipt" ] || continue
    if python3 - "$receipt" <<'PY'
import json, os, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
compat = data.get("compat") or {}
target = str(compat.get("target") or data.get("target") or "")
blob = json.dumps(data)
sim = "ios-sim" in target or target.endswith("-sim") or "aarch64-apple-ios-sim" in blob
want_sim = os.environ.get("APP_OTA_SIM") == "1"
if want_sim:
    sys.exit(0 if sim else 1)
if sim:
    sys.exit(1)
device = target == "aarch64-apple-ios" or (not target and "aarch64-apple-ios" in blob and "ios-sim" not in blob)
sys.exit(0 if device else 1)
PY
    then
      cp "$receipt" "$OUT/"
    else
      echo "skipping $(basename "$receipt") (not the selected stream)" >&2
    fi
  done
fi
cd "$EXACT"
EXACT_BAKE_OUTPUT="$OUT" bun scripts/push.mjs "$EXACT_APP" --keys "$KEYS" "$@"
