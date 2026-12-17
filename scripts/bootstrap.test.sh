#!/usr/bin/env bash
# Offline checks for the Expo fast path. Does not call Expo.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
TOOL="$HERE/bootstrap_tool.py"
fail=0

py() { python3 "$TOOL" "$@"; }

# Slug rule: kebab-case app-agent, no spaces.
out=$(py check-slug grocery-list-cursor)
printf '%s\n' "$out" | grep -qx 'name: Grocery List Cursor'
printf '%s\n' "$out" | grep -qx 'bundle: com.example.grocery.list.cursor'
printf '%s\n' "$out" | grep -qx 'slug: grocery-list-cursor'

for bad in 'My App' 'My_App' 'MyApp' 'notes' 'Grocery-List' '-cursor' 'app--cursor'; do
  if py check-slug "$bad" >/dev/null 2>&1; then
    echo "FAIL: accepted bad slug: $bad" >&2
    fail=1
  fi
done

link=$(py link 00000000-0000-4000-8000-000000000000 1.0.0 preview)
[ "$link" = "exp://u.expo.dev/00000000-0000-4000-8000-000000000000?runtime-version=1.0.0&channel-name=preview" ]
case "$link" in
  */group/*) echo "FAIL: channel link is pinned to a group" >&2; fail=1 ;;
esac

page=$(py page MyAccount grocery-list-cursor preview)
[ "$page" = "https://expo.dev/accounts/MyAccount/projects/grocery-list-cursor/channels/preview" ]

if py channel production >/dev/null 2>&1; then
  echo "FAIL: production channel was allowed" >&2
  fail=1
fi

tmp=$(mktemp -d)
mkdir -p "$tmp/src"
printf 'one\n' > "$tmp/src/a.ts"
hash1=$(py hash "$tmp")
printf 'two\n' > "$tmp/src/a.ts"
hash2=$(py hash "$tmp")
[ "$hash1" != "$hash2" ]

cat > "$tmp/app.json" <<'EOF'
{
  "expo": {
    "name": "Example",
    "slug": "example-app",
    "version": "1.0.0",
    "runtimeVersion": { "policy": "appVersion" },
    "updates": { "url": "https://u.expo.dev/already" },
    "extra": { "eas": { "projectId": "project-1" } }
  }
}
EOF
py ensure-config "$tmp/app.json" preview
python3 - "$tmp/app.json" <<'PY'
import json, sys
expo = json.load(open(sys.argv[1]))["expo"]
assert expo["runtimeVersion"] == {"policy": "appVersion"}
assert expo["updates"]["url"] == "https://u.expo.dev/already"
assert expo["updates"]["requestHeaders"]["expo-channel-name"] == "preview"
assert expo["updates"]["checkAutomatically"] == "ON_LOAD"
assert expo["extra"]["eas"]["projectId"] == "project-1"
assert expo["version"] == "1.0.0"
PY

cfg=$(py read-config "$tmp/app.json")
[ "$(printf '%s' "$cfg" | python3 -c 'import json,sys; print(json.load(sys.stdin)["projectId"])')" = "project-1" ]

printf '%s\n' '{"id":"run-1","url":"https://expo.dev/accounts/a/projects/b/workflows/run-1"}' > "$tmp/workflow.json"
wf=$(py workflow "$tmp/workflow.json")
[ "$(printf '%s\n' "$wf" | sed -n '1p')" = "run-1" ]
[ "$(printf '%s\n' "$wf" | sed -n '2p')" = "https://expo.dev/accounts/a/projects/b/workflows/run-1" ]

cat > "$tmp/view.json" <<'EOF'
{"jobs":[{"outputs":{"install":"Open https://appdrop.app/d/abc"}},{"outputs":{"skip":"https://appdrop.app/d/abc/manage"}}]}
EOF
[ "$(py appdrop-url "$tmp/view.json")" = "https://appdrop.app/d/abc" ]

printf '%s\n' 'fullName    @aidan/grocery-list-cursor' > "$tmp/info.txt"
[ "$(py owner "$tmp/info.txt")" = "aidan" ]

state="$tmp/state.json"
py state-kv "$state" slug grocery-list-cursor expoGo "$link"
[ "$(py state-get "$state" slug)" = "grocery-list-cursor" ]
[ "$(py state-get "$state" expoGo)" = "$link" ]

# Rename writes the same slug into the Expo app, the scheme, and the bundle id.
fixture=$(mktemp -d)
mkdir -p "$fixture/starters/expo-app/maestro"
cat > "$fixture/app.json" <<'EOF'
{"name":"Example App","short_name":"Example App","id":"com.example.app","app":{"id":"com.example.app","name":"Example App"}}
EOF
printf '%s\n' 'com.example.app Example App example-app' > "$fixture/app.config.js"
printf '%s\n' 'Example App' > "$fixture/app.contract"
printf '%s\n' 'Example App' > "$fixture/app.test.contract"
printf '%s\n' '{"name":"example-app"}' > "$fixture/package.json"
printf '%s\n' 'process.exit(await run({ dir: import.meta.dir, name: "example-app", commit, exact2: EXACT, args: process.argv.slice(2) }));' > "$fixture/exact.mjs"
cat > "$fixture/starters/expo-app/app.json" <<'EOF'
{"expo":{"name":"Example App","slug":"example-app","scheme":"expoapp","ios":{"bundleIdentifier":"com.example.app"},"android":{"package":"com.example.app"}}}
EOF
printf '%s\n' '{"name":"expo-app"}' > "$fixture/starters/expo-app/package.json"
printf '%s\n' 'appId: com.example.app' > "$fixture/starters/expo-app/maestro/home.yaml"
MOBILE_STACK_ROOT="$fixture" bash "$HERE/rename.sh" --name "Grocery List Cursor" --bundle-id com.example.grocery.list.cursor --slug grocery-list-cursor
python3 - "$fixture" <<'PY'
import json, sys
from pathlib import Path
root = Path(sys.argv[1])
expo = json.loads((root / "starters/expo-app/app.json").read_text())["expo"]
assert expo["slug"] == "grocery-list-cursor"
assert expo["scheme"] == "grocery-list-cursor"
assert expo["ios"]["bundleIdentifier"] == "com.example.grocery.list.cursor"
assert expo["name"] == "Grocery List Cursor"
pkg = json.loads((root / "starters/expo-app/package.json").read_text())
assert pkg["name"] == "grocery-list-cursor"
assert "com.example.app" not in (root / "starters/expo-app/maestro/home.yaml").read_text()
PY

# The handoff the agent sends names the three destinations and is not a code block in the script's output markers.
bash "$HERE/bootstrap.sh" --help >/dev/null
if bash "$HERE/bootstrap.sh" --check-slug 'My App' >/dev/null 2>&1; then
  echo "FAIL: bootstrap accepted a slug with a space" >&2
  fail=1
fi
grep -q 'Simulator: running. Open it in the Expo Services app.' "$HERE/bootstrap.sh"
grep -q 'AppDrop:' "$HERE/bootstrap.sh"
grep -q 'Expo Go:' "$HERE/bootstrap.sh"
# Agents are told not to fence the links.
grep -q 'not inside a code block' "$ROOT/AGENTS.md" || grep -q 'not in a code block' "$ROOT/AGENTS.md"

rm -rf "$tmp" "$fixture"
if [ "$fail" -ne 0 ]; then
  echo "bootstrap tests failed" >&2
  exit 1
fi
echo "bootstrap tests passed"
