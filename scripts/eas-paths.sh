# Locate this app whether the shell started at the git root.
# shellcheck shell=bash
locate_app() {
  if [ -f "$PWD/exact.mjs" ] && [ -f "$PWD/app.contract" ]; then
    APP_ROOT=$PWD
  else
    echo "cannot find the Exact app from $PWD (expected exact.mjs and app.contract)" >&2
    exit 1
  fi
  APP_ROOT=$(cd "$APP_ROOT" && pwd)
  REPO_ROOT=$APP_ROOT
  EXACT_APP=$APP_ROOT
  # Outside the app tree. The bake walks every non-dot directory of the app
  # and refuses symlinks. The Exact checkout contains some. A checkout inside
  # this repo is captured and the bake stops. Keep it at ../vendor/exact.
  EXACT=$(cd "$APP_ROOT/.." && pwd)/vendor/exact
  # shellcheck disable=SC1091
  set -a
  # shellcheck disable=SC1091
  source "$APP_ROOT/pins.env"
  set +a
  if [ -d /opt/homebrew/opt/rustup/bin ]; then
    PATH="/opt/homebrew/opt/rustup/bin:$PATH"
  fi
  if [ -d /usr/local/opt/rustup/bin ]; then
    PATH="/usr/local/opt/rustup/bin:$PATH"
  fi
  # EAS jobs keep Cargo and rustup under .build, which Exact's native-source
  # check skips. A folder named .eas-cache inside the app is recorded in the
  # binary and then shows up as "native sources differ" on every push.
  if [ -x "$APP_ROOT/.build/eas-cache/cargo/bin/cargo" ]; then
    export APP_EAS_CACHE=1
  fi
  if [ "${APP_EAS_CACHE:-}" = "1" ]; then
    export CARGO_HOME="${CARGO_HOME:-$APP_ROOT/.build/eas-cache/cargo}"
    export RUSTUP_HOME="${RUSTUP_HOME:-$APP_ROOT/.build/eas-cache/rustup}"
    mkdir -p "$CARGO_HOME" "$RUSTUP_HOME"
  fi
  if [ -n "${CARGO_HOME:-}" ] && [ -f "$CARGO_HOME/env" ]; then
    # shellcheck disable=SC1091
    source "$CARGO_HOME/env"
  elif [ -f "$HOME/.cargo/env" ]; then
    # shellcheck disable=SC1091
    source "$HOME/.cargo/env"
  fi
  export PATH="$HOME/.bun/bin:$HOME/.bun-1.4.2/bin:${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"
}

# Letters and digits from the Exact manifest name. Used for App.app / App.ipa.
product_name() {
  python3 - "$EXACT_APP/app.json" <<'PY'
import json, re, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
name = str(data.get("short_name") or data.get("name") or "App")
clean = re.sub(r"[^A-Za-z0-9]", "", name) or "App"
print(clean)
PY
}
