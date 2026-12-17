#!/usr/bin/env bash
# Rename the starter. Run on the cloud computer before the first device build.
#   scripts/rename.sh --name "My App" --bundle-id com.example.myapp [--slug my-app]
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_ROOT=${MOBILE_STACK_ROOT:-$(cd "$HERE/.." && pwd)}

NAME=""
BUNDLE=""
SLUG=""
while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME=${2:?--name needs the name people see}; shift 2 ;;
    --bundle-id) BUNDLE=${2:?--bundle-id needs a reverse-DNS id}; shift 2 ;;
    --slug) SLUG=${2:?--slug needs a short url name}; shift 2 ;;
    -h|--help)
      echo "usage: scripts/rename.sh --name \"My App\" --bundle-id com.example.myapp [--slug my-app]"
      exit 0
      ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [ -z "$NAME" ] || [ -z "$BUNDLE" ]; then
  echo "usage: scripts/rename.sh --name \"My App\" --bundle-id com.example.myapp [--slug my-app]" >&2
  exit 2
fi
if ! printf '%s' "$BUNDLE" | grep -Eq '^[a-zA-Z][a-zA-Z0-9]*(\.[a-zA-Z][a-zA-Z0-9]*)+$'; then
  echo "bundle id must look like com.example.myapp" >&2
  exit 2
fi
if [ -z "$SLUG" ]; then
  SLUG=$(printf '%s' "$NAME" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-//;s/-$//')
fi

export APP_ROOT NAME BUNDLE SLUG
python3 - <<'PY'
import json, os, pathlib, re
root = pathlib.Path(os.environ["APP_ROOT"])
name = os.environ["NAME"]
bundle = os.environ["BUNDLE"]
slug = os.environ["SLUG"]

def replace_text(path: pathlib.Path):
    text = path.read_text()
    text = text.replace("com.example.app", bundle)
    text = text.replace("Example App", name)
    text = text.replace("example-app", slug)
    path.write_text(text)

manifest_path = root / "app.json"
manifest = json.loads(manifest_path.read_text())
manifest["name"] = name
manifest["short_name"] = name
manifest["id"] = bundle
manifest.setdefault("app", {})
manifest["app"]["id"] = bundle
manifest["app"]["name"] = name
manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")

for rel in ["app.config.js", "app.contract", "app.test.contract", "package.json"]:
    replace_text(root / rel)

expo_manifest = root / "starters" / "expo-app" / "app.json"
if expo_manifest.exists():
    expo = json.loads(expo_manifest.read_text())
    block = expo.setdefault("expo", {})
    block["name"] = name
    block["slug"] = slug
    block["scheme"] = slug
    ios = block.setdefault("ios", {})
    ios["bundleIdentifier"] = bundle
    android = block.setdefault("android", {})
    android["package"] = bundle
    expo_manifest.write_text(json.dumps(expo, indent=2) + "\n")
    expo_pkg = root / "starters" / "expo-app" / "package.json"
    if expo_pkg.exists():
        pkg = json.loads(expo_pkg.read_text())
        pkg["name"] = slug
        expo_pkg.write_text(json.dumps(pkg, indent=2) + "\n")
    for flow in (root / "starters" / "expo-app" / "maestro").glob("*.yaml"):
        replace_text(flow)

launcher = root / "exact.mjs"
launcher_text = launcher.read_text()
launcher_text = re.sub(
    r'name: "[^"]+"',
    f'name: "{slug}"',
    launcher_text,
    count=1,
)
launcher.write_text(launcher_text)
print(f"renamed to {name} ({bundle}), slug {slug}")
PY
echo "renamed. Expo fast path: bash scripts/bootstrap.sh continues. Exact app: bun exact.mjs test web"
