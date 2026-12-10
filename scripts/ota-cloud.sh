#!/usr/bin/env bash
# Publish an Exact update from an EAS worker. Not for a laptop.
#
# Reads EXACT_UPDATE_PRIVATE_KEY (the PEM text, or a path when EAS file env
# vars hand over a path). Writes it to a temp file, mode 600, and deletes
# that file on exit. The value is never printed.
#
# Downloads the device build receipt (APP_OTA_DEVICE_BUILD) and runs ota-push.sh.
# Set APP_OTA_SIM_BUILD as well when a simulator should get its own stream.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app

if [ -z "${EXACT_UPDATE_PRIVATE_KEY:-}" ]; then
  echo "EXACT_UPDATE_PRIVATE_KEY is not set. Add it as a secret on the production environment." >&2
  exit 1
fi
if [ -z "${APP_OTA_DEVICE_BUILD:-}" ]; then
  echo "APP_OTA_DEVICE_BUILD is not set. After the first device build, save its id as that EAS variable." >&2
  exit 1
fi

KEY_ID=${APP_UPDATE_KEY_ID:-app-updates}
KEYDIR=$(mktemp -d)
cleanup() { rm -rf "$KEYDIR"; }
trap cleanup EXIT
KEY_FILE=$KEYDIR/$KEY_ID.pem
umask 077
if [ -f "$EXACT_UPDATE_PRIVATE_KEY" ]; then
  cp "$EXACT_UPDATE_PRIVATE_KEY" "$KEY_FILE"
else
  printf '%s\n' "$EXACT_UPDATE_PRIVATE_KEY" > "$KEY_FILE"
fi
chmod 600 "$KEY_FILE"
if ! grep -q "PRIVATE KEY" "$KEY_FILE"; then
  echo "EXACT_UPDATE_PRIVATE_KEY is not a PEM private key." >&2
  exit 1
fi
export APP_SIGNING_KEYS=$KEYDIR

RECEIPTS=${APP_OTA_RECEIPTS:-$HOME/.mobile-stack-ota/receipts}
mkdir -p "$RECEIPTS"
if [ -z "$(find "$RECEIPTS" -maxdepth 1 -name '*.build.json' -print | head -1)" ]; then
  echo "fetching the device build receipt" >&2
  bash "$HERE/ota-receipts.sh" "$APP_OTA_DEVICE_BUILD"
fi

# Bake the Slack webhook into this publish only. The committed default is empty.
# The value is not printed. A client-embedded webhook can be extracted.
# Restore the file on exit so this checkout cannot be committed with a URL in it.
SUGGEST_ENV=$EXACT_APP/suggest-env.ts
SUGGEST_BACKUP=$(mktemp)
cp "$SUGGEST_ENV" "$SUGGEST_BACKUP"
cleanup() {
  cp "$SUGGEST_BACKUP" "$SUGGEST_ENV"
  rm -f "$SUGGEST_BACKUP"
  rm -rf "$KEYDIR"
}
trap cleanup EXIT
python3 - "$SUGGEST_ENV" <<'PY'
import os, pathlib, sys
path = pathlib.Path(sys.argv[1])
url = os.environ.get("EXPO_PUBLIC_SLACK_WEBHOOK_URL", "")
escaped = url.replace("\\", "\\\\").replace('"', '\\"')
path.write_text(
    "// Filled at publish time. Do not commit a webhook URL.\n"
    f'export const slackWebhookFromBuild = "{escaped}";\n',
    encoding="utf-8",
)
PY

bash "$HERE/ota-push.sh" "$@"

if [ -n "${APP_OTA_SIM_BUILD:-}" ]; then
  SIMROOT=$(mktemp -d)
  echo "fetching the simulator build receipt" >&2
  APP_OTA_RECEIPTS=$SIMROOT bash "$HERE/ota-receipts.sh" "$APP_OTA_SIM_BUILD"
  find "$SIMROOT/simulator" -maxdepth 1 -name '*.build.json' -exec cp {} "$SIMROOT/" \;
  APP_OTA_RECEIPTS=$SIMROOT APP_OTA_SIM=1 bash "$HERE/ota-push.sh"
fi
