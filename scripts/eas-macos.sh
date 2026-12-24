#!/usr/bin/env bash
# Build the Exact Mac app into dist/<App>-macos.zip. Needs a Mac with Xcode.
# Shares nothing. The app is signed for local use only, not with an Apple
# Developer ID, so macOS asks the person to confirm before it opens.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app
[ "$(uname)" = Darwin ] || { echo "the Mac app needs a Mac with Xcode. Use .eas/workflows/mac.yml." >&2; exit 1; }

PRODUCT=$(product_name)
cd "$EXACT_APP"
MANIFEST_BACKUP=$(mktemp)
cp app.json "$MANIFEST_BACKUP"
trap 'cp "$MANIFEST_BACKUP" "$EXACT_APP/app.json"; rm -f "$MANIFEST_BACKUP"' EXIT
# Each Mac change is a new build, so this build takes no signed updates and
# needs no update key. (An unfilled key placeholder would stop the build.)
python3 - app.json <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
data["deploy"] = {"store": {platform: "0" for platform in data.get("host", {})}}
json.dump(data, open(sys.argv[1], "w", encoding="utf-8"), indent=2)
PY
mkdir -p "$APP_ROOT/dist"
bun exact.mjs mac --release --json > "$APP_ROOT/dist/mac.json"
APP_PATH=$(python3 - "$APP_ROOT/dist/mac.json" <<'PY'
import json, sys
text = open(sys.argv[1], encoding="utf-8").read().strip().splitlines()
data = json.loads(text[-1]) if text else {}
if not data.get("path"):
    sys.exit(data.get("error") or "the build printed no app path")
print(data["path"])
PY
)
rm -f "$APP_ROOT/dist/$PRODUCT-macos.zip"
ditto -c -k --keepParent "$APP_PATH" "$APP_ROOT/dist/$PRODUCT-macos.zip"
echo "Mac app: $APP_ROOT/dist/$PRODUCT-macos.zip"
