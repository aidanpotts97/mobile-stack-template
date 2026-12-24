#!/usr/bin/env bash
# Build the Exact iOS simulator .app, an unsigned device .ipa for AppDrop,
# or a signed App Store .ipa.
# Usage: eas-ios.sh simulator | device | store
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app

MODE=${1:-simulator}
PRODUCT=$(product_name)
RUST_STABLE=$(sed -n 's/^channel = "\(.*\)"/\1/p' "$EXACT/rust-toolchain.toml" | head -1)
HERMES_INSTALLER="$EXACT/vendor/ibex/crates/hermes-lean-sys-installer/Cargo.toml"
cargo +"$RUST_STABLE" run --locked --manifest-path "$HERMES_INSTALLER" -- \
  --target aarch64-apple-ios-sim --target aarch64-apple-ios
rustup target add aarch64-apple-ios aarch64-apple-ios-sim --toolchain "$RUST_STABLE"

cd "$EXACT_APP"
MANIFEST_BACKUP=$(mktemp)
cp "$EXACT_APP/app.json" "$MANIFEST_BACKUP"
restore_manifest() { cp "$MANIFEST_BACKUP" "$EXACT_APP/app.json"; rm -f "$MANIFEST_BACKUP"; }
trap restore_manifest EXIT
bash "$HERE/ota-install-key.sh" "$EXACT_APP/app.json"
mkdir -p "$APP_ROOT/dist"
export EXACT_BAKE_OUTPUT="$APP_ROOT/dist/ota-bake/$MODE"
rm -rf "$EXACT_BAKE_OUTPUT"
mkdir -p "$EXACT_BAKE_OUTPUT"

case "$MODE" in
  simulator)
    JSON=$APP_ROOT/dist/ios-simulator.json
    bun exact.mjs ios --release --no-install --json > "$JSON"
    APP_PATH=$(python3 - "$JSON" <<'PY'
import json, sys
lines = open(sys.argv[1], encoding="utf-8").read().strip().splitlines()
if not lines:
    sys.stderr.write("the build printed no JSON\n")
    sys.exit(1)
data = json.loads(lines[-1])
if data.get("error") and not data.get("path"):
    sys.stderr.write(data["error"] + "\n")
    sys.exit(1)
print(data["path"])
PY
)
    if [ ! -d "$APP_PATH" ]; then
      echo "simulator build did not leave an .app at $APP_PATH" >&2
      exit 1
    fi
    rm -rf "$APP_ROOT/dist/$PRODUCT.app"
    cp -R "$APP_PATH" "$APP_ROOT/dist/$PRODUCT.app"
    echo "simulator app: $APP_ROOT/dist/$PRODUCT.app"
    ;;
  device)
    bun exact.mjs ios --device --release --archive "$APP_ROOT/dist/$PRODUCT.ipa" --unsigned --json \
      > "$APP_ROOT/dist/ios-device.json"
    test -f "$APP_ROOT/dist/$PRODUCT.ipa"
    echo "device ipa: $APP_ROOT/dist/$PRODUCT.ipa (unsigned; AppDrop re-signs it)"
    ;;
  store|internal)
    if [ -z "${EXACT_IDENTITY:-}" ] || [ -z "${EXACT_PROFILE:-}" ]; then
      echo "$MODE build needs EXACT_IDENTITY and EXACT_PROFILE. Source scripts/eas-sign.sh in the same step first." >&2
      exit 1
    fi
    # No --unsigned. Exact signs with the identity and profile eas-sign.sh exported.
    # Exact's own recipe (docs/recipes/expo-build-ios.md at the pin) says this route has
    # reached TestFlight. It has not been run from this template yet.
    bun exact.mjs ios --device --release --archive "$APP_ROOT/dist/$PRODUCT.ipa" --json \
      > "$APP_ROOT/dist/ios-$MODE.json"
    test -f "$APP_ROOT/dist/$PRODUCT.ipa"
    echo "$MODE ipa: $APP_ROOT/dist/$PRODUCT.ipa"
    ;;
  *)
    echo "unknown mode $MODE" >&2
    exit 2
    ;;
esac

if ! compgen -G "$EXACT_BAKE_OUTPUT/*.build.json" > /dev/null; then
  echo "no update receipt. The iOS build needs EXACT_UPDATE_PUBLIC_KEY and EXACT_UPDATE_GENESIS=1." > "$EXACT_BAKE_OUTPUT/README.txt"
fi
tar -czf "$APP_ROOT/dist/ota-bake-$MODE.tgz" -C "$APP_ROOT/dist/ota-bake" "$MODE"
echo "update receipt: $APP_ROOT/dist/ota-bake-$MODE.tgz"
