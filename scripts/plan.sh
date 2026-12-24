#!/usr/bin/env bash
# Read app-plan.yml, check every choice, and print the plan in plain words.
#   bash scripts/plan.sh            check the file and print the plan
#   bash scripts/plan.sh --get KEY  print one value, for other scripts
# Exits 1 when a choice is not allowed (for example Expo Go with an Exact app).
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_ROOT=$(cd "$HERE/.." && pwd)
PLAN=${APP_PLAN:-$APP_ROOT/app-plan.yml}

GET=""
case "${1:-}" in
  --get) GET=${2:?--get needs a key, for example app_type} ;;
  -h|--help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  "") ;;
  *) echo "unknown argument: $1" >&2; exit 2 ;;
esac

if [ ! -f "$PLAN" ]; then
  echo "no plan file at $PLAN" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is missing. Install it (for example apt-get install -y python3) and run this again." >&2
  exit 1
fi

python3 - "$PLAN" "$GET" <<'PY'
import re, sys

path, get = sys.argv[1], sys.argv[2]
allowed = {
    "app_type": {"expo", "exact"},
    "exact_builder": {"exact-build", "expo-build"},
    "backend": {"none", "fly-snapback"},
    "install_on_iphone": {"expo-go", "internal", "appdrop", "testflight", "launch"},
    "simulators": {"yes", "no"},
    "updates": {"yes", "no"},
    "observe": {"yes", "no"},
    "workflows": {"yes", "no"},
    "maestro_check": {"yes", "no"},
    "web": {"yes", "no"},
    "mac": {"yes", "no"},
    "expo_services_app": {"yes", "no"},
    "slack_notes": {"yes", "no"},
}
multi = {"install_on_iphone"}
# Lines added after the first version of this file. A plan copied before
# then has no such line, and gets the default instead of an error.
optional = {"exact_builder": "exact-build", "mac": "no"}

values, errors, notes = {}, [], []
for number, raw in enumerate(open(path, encoding="utf-8"), 1):
    line = raw.split("#", 1)[0].strip()
    if not line:
        continue
    match = re.fullmatch(r"([a-z_]+)\s*:\s*(.*)", line)
    if not match:
        errors.append(f"line {number}: expected 'name: value', found {line!r}")
        continue
    key, value = match.group(1), match.group(2).strip().lower()
    if key not in allowed:
        errors.append(f"line {number}: unknown choice {key!r}")
        continue
    items = [v.strip() for v in value.split(",") if v.strip()] if key in multi else [value]
    if not items:
        errors.append(f"{key}: empty. Pick one of: {', '.join(sorted(allowed[key]))}")
        continue
    for item in items:
        if item not in allowed[key]:
            errors.append(f"{key}: {item!r} is not a choice. Pick from: {', '.join(sorted(allowed[key]))}")
    values[key] = items if key in multi else items[0]

for key in allowed:
    if key not in values:
        if key in optional:
            values[key] = optional[key]
        else:
            errors.append(f"{key}: missing. Add the line back from the template")

if get:
    if get not in values:
        sys.exit(f"{get} is not set in {path}")
    value = values[get]
    print(",".join(value) if isinstance(value, list) else value)
    sys.exit(0)

app = values.get("app_type")
routes = values.get("install_on_iphone", [])
if app == "exact":
    for route, why in (("expo-go", "Expo Go only runs Expo apps"),
                       ("launch", "Expo Launch supports Expo, React Native and Flutter, not Exact")):
        if route in routes:
            errors.append(f"install_on_iphone: {route} does not work with an Exact app. {why}")
    if values.get("maestro_check") == "yes":
        notes.append("maestro_check: yes is ignored for an Exact app, because the Maestro check is only set up for the Expo app")
    if values.get("web") == "yes":
        notes.append("web: .eas/workflows/web.yml builds the web app and puts it on Expo Hosting")
    if values.get("mac") == "yes":
        notes.append("mac: .eas/workflows/mac.yml builds the Mac app on an Expo cloud Mac. It is not signed with an Apple Developer ID, so macOS asks before it opens")
    builder = values.get("exact_builder")
    if builder == "exact-build":
        if "appdrop" not in routes:
            notes.append("exact_builder: Exact Build makes an unsigned app, and AppDrop is how it gets on the iPhone. Add appdrop to install_on_iphone")
        if "testflight" in routes or "internal" in routes:
            notes.append("internal and testflight need a signed build, which Exact Build does not make. Those two still use Expo Build (exact-ios-internal, testflight.yml), set up here, not yet run from this template")
        if values.get("updates") == "yes":
            notes.append("updates: with Exact Build, a small fix is a new Exact Build (seconds) sent to the same AppDrop link. Exact's signed updates (.eas/workflows/ota.yml) need the Expo Build device build")
        if values.get("simulators") == "yes":
            notes.append("simulators: Exact Build makes the simulator app (--target simulator), and the agent installs it on an Expo Simulator")
        if values.get("observe") == "yes":
            notes.append("observe: off in Exact Build installs for now. Observe's launch code is over Exact Build's 32 KiB launch limit. Use exact_builder: expo-build to keep it")
    else:
        if values.get("updates") == "yes":
            notes.append("updates: an Exact app uses Exact's own signed updates (.eas/workflows/ota.yml), not Expo Update")
        if "testflight" in routes or "internal" in routes:
            notes.append("Exact's signed internal build and TestFlight are set up here, not yet run from this template. AppDrop is the route that has run")
elif values.get("mac") == "yes":
    errors.append("mac: an Expo app has no Mac app here. Pick app_type: exact, or mac: no")
if "launch" in routes:
    notes.append("launch: Expo Launch only reads public GitHub repositories. The agent asks before making the repo public")
if "testflight" in routes:
    notes.append("testflight: the agent asks before every TestFlight upload")
if "expo-go" in routes and values.get("observe") == "yes":
    notes.append("observe: Observe is off inside Expo Go. It runs in real installs")
if values.get("maestro_check") == "yes" and values.get("simulators") == "no":
    notes.append("maestro_check: runs on a cloud simulator build, so it also uses Expo simulator minutes")

if errors:
    print("app-plan.yml has problems:")
    for e in errors:
        print(f"  - {e}")
    sys.exit(1)

folder = "starters/expo-app" if app == "expo" else "the repository root"
workflows = "starters/expo-app/.eas/workflows" if app == "expo" else ".eas/workflows"
route_words = {
    "expo-go": "Expo Go (npm run go)",
    "internal": "internal build (" + ("profile preview, internal.yml" if app == "expo" else "profile exact-ios-internal") + ")",
    "appdrop": "AppDrop (" + ("bash scripts/exact-build.sh share" if app == "exact" and values.get("exact_builder") == "exact-build" else "appdrop.yml") + ")",
    "testflight": "TestFlight (testflight.yml, asks first)",
    "launch": "Expo Launch (needs a public repo)",
}
print(f"App type: {app}, in {folder}")
if app == "exact":
    if values.get("exact_builder") == "exact-build":
        print("Builder: Exact Build (bash scripts/exact-build.sh). No Mac, no Expo Build")
    else:
        print("Builder: Expo Build, custom steps in .eas/build/")
print(f"Backend: {values['backend']}")
print("On your iPhone: " + ", ".join(route_words[r] for r in routes))
on = [k for k in ("simulators", "updates", "observe", "workflows", "maestro_check", "web", "mac",
                  "expo_services_app", "slack_notes") if values.get(k) == "yes"]
off = [k for k in ("simulators", "updates", "observe", "workflows", "maestro_check", "web", "mac",
                   "expo_services_app", "slack_notes") if values.get(k) == "no"]
print("On: " + (", ".join(on) or "nothing"))
print("Off: " + (", ".join(off) or "nothing"))
print(f"Workflows folder: {workflows}")
for n in notes:
    print(f"Note: {n}")
PY
