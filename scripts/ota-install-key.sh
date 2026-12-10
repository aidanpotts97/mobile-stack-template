#!/usr/bin/env bash
# Write the Ed25519 public key into app.json for a bake or a push.
# The private key never leaves the publisher. The public half comes from
# EXACT_UPDATE_PUBLIC_KEY (EAS) or from the local .pem.
# Usage: scripts/ota-install-key.sh [app.json]
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app

MANIFEST=${1:-$EXACT_APP/app.json}
KEYS=${APP_SIGNING_KEYS:-$HOME/.mobile-stack-keys}
KEY_ID=${APP_UPDATE_KEY_ID:-app-updates}
KEY_FILE=$KEYS/$KEY_ID.pem

public_from_pem() {
  python3 - "$KEY_FILE" <<'PY'
import base64, subprocess, sys
der = subprocess.check_output(
    ["openssl", "pkey", "-in", sys.argv[1], "-pubout", "-outform", "DER"],
    stderr=subprocess.DEVNULL,
)
raw = der[-32:]
if len(raw) != 32:
    sys.stderr.write("could not read a 32-byte Ed25519 public key from the pem\n")
    sys.exit(1)
sys.stdout.write(base64.b64encode(raw).decode("ascii"))
PY
}

PUBLIC=${EXACT_UPDATE_PUBLIC_KEY:-}
if [ -z "$PUBLIC" ] && [ -f "$KEY_FILE" ]; then
  PUBLIC=$(public_from_pem)
fi
if [ -z "$PUBLIC" ]; then
  echo "no update public key." >&2
  echo "On the cloud machine, generate one (the .pem is never committed):" >&2
  echo "  bash scripts/ota-keygen.sh" >&2
  echo "Put the printed public key in EAS as EXACT_UPDATE_PUBLIC_KEY, then rebuild." >&2
  exit 1
fi

python3 - "$MANIFEST" "$KEY_ID" "$PUBLIC" <<'PY'
import json, sys
path, key_id, public = sys.argv[1:]
public = public.strip()
raw = public.split(":", 1)[-1]
try:
    decoded = __import__("base64").b64decode(raw, validate=True)
except Exception:
    sys.stderr.write("EXACT_UPDATE_PUBLIC_KEY is not canonical base64\n")
    sys.exit(1)
if len(decoded) != 32:
    sys.stderr.write("the update public key must be 32 Ed25519 bytes (AppDrop)\n")
    sys.exit(1)
with open(path, encoding="utf-8") as f:
    data = json.load(f)
signing = data.setdefault("deploy", {}).setdefault("signing", {})
signing["key"] = key_id
keys = signing.setdefault("keys", {})
keys[key_id] = public
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
echo "wrote deploy.signing.keys.$KEY_ID into $MANIFEST"
