#!/usr/bin/env bash
# Generate the Ed25519 over-the-air signing key on this cloud machine.
# Prints the public key only. The private PEM stays mode 600 and is never
# committed. The agent uploads it to EAS, then deletes the local file.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app

if [ ! -f "$EXACT_APP/.exact/checkout/scripts/deploy.mjs" ]; then
  echo "no Exact checkout. Run bash scripts/init.sh first." >&2
  exit 1
fi

KEY_ID=${APP_UPDATE_KEY_ID:-app-updates}
KEYS=${APP_SIGNING_KEYS:-$HOME/.mobile-stack-keys}
mkdir -p "$KEYS"
chmod 700 "$KEYS"
OUT=$(mktemp)
bun "$EXACT_APP/.exact/checkout/scripts/deploy.mjs" keygen "$KEY_ID" \
  --algorithm ed25519 --keys "$KEYS" --json > "$OUT"
python3 - "$OUT" "$KEYS" "$KEY_ID" <<'PY'
import json, os, stat, sys
data = json.loads(open(sys.argv[1], encoding="utf-8").read().strip().splitlines()[-1])
public = data["publicKey"].strip()
raw = __import__("base64").b64decode(public, validate=True)
if len(raw) != 32:
    sys.stderr.write("keygen did not return a 32-byte Ed25519 public key\n")
    sys.exit(1)
path = data.get("path") or os.path.join(sys.argv[2], sys.argv[3] + ".pem")
os.chmod(path, stat.S_IRUSR | stat.S_IWUSR)
print(public)
print(f"private key file (do not print or commit): {path}", file=sys.stderr)
PY
rm -f "$OUT"
echo "Next, on this machine, upload without printing the private key:" >&2
echo "  npx eas-cli@27.1.0 env:create --name EXACT_UPDATE_PRIVATE_KEY --type file --value $KEYS/$KEY_ID.pem --environment production --visibility secret --scope project --non-interactive" >&2
echo "  npx eas-cli@27.1.0 env:create --name EXACT_UPDATE_PUBLIC_KEY --value '<the public key printed above>' --environment production --visibility sensitive --scope project --non-interactive" >&2
echo "Then delete $KEYS/$KEY_ID.pem from this machine if EAS accepted the file." >&2
