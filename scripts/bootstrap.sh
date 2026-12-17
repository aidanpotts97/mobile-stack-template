#!/usr/bin/env bash
# Expo fast path, one command.
#   bash scripts/bootstrap.sh <slug>
#   bash scripts/bootstrap.sh <slug> --links
#
# Installs dependencies, renames the app to the slug, links the Expo project,
# publishes an update on the preview channel, and starts the simulator and
# AppDrop workflows. Safe to run again: same Expo project, no second pair of
# workflows, and a new update only when the Expo app files changed.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_ROOT=${MOBILE_STACK_ROOT:-$(cd "$HERE/.." && pwd)}
EXPO_DIR="$APP_ROOT/starters/expo-app"
TOOL="$HERE/bootstrap_tool.py"
STATE_DIR="$APP_ROOT/.mobile-stack"
STATE="$STATE_DIR/bootstrap.json"
APP_JSON="$EXPO_DIR/app.json"

CHANNEL=preview
MODE=run
SLUG=""
REPUBLISH=0
RERUN=0

usage() {
  cat <<'EOF'
usage: scripts/bootstrap.sh <slug> [--channel preview] [--republish] [--rerun-workflows] [--links]
       scripts/bootstrap.sh --check-slug <slug>

slug    kebab-case <app>-<agent-name>. Same string as the GitHub repo.
        Example: grocery-list-cursor
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --channel) CHANNEL=${2:?--channel needs a name}; shift 2 ;;
    --republish) REPUBLISH=1; shift ;;
    --rerun-workflows) RERUN=1; shift ;;
    --links) MODE=links; shift ;;
    --check-slug) MODE=check-slug; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
    *)
      if [ -n "$SLUG" ]; then
        echo "unexpected extra argument: $1" >&2
        exit 2
      fi
      SLUG=$1
      shift
      ;;
  esac
done

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is missing" >&2
  exit 1
fi

py() {
  python3 "$TOOL" "$@"
}

if [ "$MODE" = "check-slug" ]; then
  [ -n "$SLUG" ] || { echo "--check-slug needs a slug" >&2; exit 2; }
  py check-slug "$SLUG"
  exit 0
fi

py channel "$CHANNEL" >/dev/null

eas_bin() {
  if command -v eas >/dev/null 2>&1; then
    command eas "$@"
  else
    npx --yes eas-cli@latest "$@"
  fi
}

require_token() {
  if [ -z "${EXPO_TOKEN:-}" ]; then
    cat <<'EOF' >&2
EXPO_TOKEN is not set.
Ask once, and only for this. Do not ask about EAS, simulator, or build cost.
https://expo.dev/settings/access-tokens
Store the token as the secret EXPO_TOKEN. Do not print it. Do not commit it.
EOF
    exit 2
  fi
}

config_field() {
  local json=$1 field=$2
  printf '%s' "$json" | python3 -c 'import json,sys; print(json.load(sys.stdin).get(sys.argv[1], ""))' "$field"
}

state_get() {
  if [ ! -f "$STATE" ]; then
    printf ''
    return 0
  fi
  py state-get "$STATE" "$1"
}

state_kv() {
  mkdir -p "$STATE_DIR"
  py state-kv "$STATE" "$@"
}

print_early() {
  cat <<EOF

--- send this Expo Go link now, before you keep going ---
Expo Go: $1
Be signed in to Expo Go. If a page offers two buttons, tap Expo Go, not Development build. Close Expo Go and tap this same link again after each change.
Page: $2
Simulator and AppDrop are building. The next message has all three links.
--- end ---
EOF
}

print_handoff() {
  cat <<EOF

--- handoff ---
Expo Go: $1
Be signed in to Expo Go. If a page offers two buttons, tap Expo Go, not Development build. This link is the preview channel, so close Expo Go and tap it again after each change.
Page: $2

Simulator: running. Open it in the Expo Services app.
$3

AppDrop: $4
--- end ---
EOF
}

print_saved_handoff() {
  local expo_go page sim install workflow appdrop
  expo_go=$(state_get expoGo)
  page=$(state_get page)
  sim=$(state_get simulatorWorkflowUrl)
  install=$(state_get appdropInstallUrl)
  workflow=$(state_get appdropWorkflowUrl)
  [ -n "$sim" ] || sim="starting"
  if [ -n "$install" ]; then
    appdrop=$install
  elif [ -n "$workflow" ]; then
    appdrop="building. Open the workflow in Expo Services: ${workflow}"
  else
    appdrop="starting"
  fi
  print_handoff "$expo_go" "$page" "$sim" "$appdrop"
}

refresh_appdrop() {
  local run_id=$1 out url
  [ -n "$run_id" ] || return 0
  [ -n "${EXPO_TOKEN:-}" ] || return 0
  out=$(mktemp)
  if (cd "$EXPO_DIR" && eas_bin workflow:view "$run_id" --json --non-interactive) >"$out" 2>/dev/null; then
    url=$(py appdrop-url "$out" || true)
    if [ -n "$url" ]; then
      state_kv appdropInstallUrl "$url"
    fi
  fi
  rm -f "$out"
}

start_workflow() {
  local file=$1 out=$2
  (cd "$EXPO_DIR" && eas_bin workflow:run "$file" --non-interactive --json --no-wait) >"$out" 2>"$out.err"
}

remember_workflow() {
  local out=$1 id_key=$2 url_key=$3 parsed ident url
  if parsed=$(py workflow "$out" 2>/dev/null); then
    ident=$(printf '%s\n' "$parsed" | sed -n '1p')
    url=$(printf '%s\n' "$parsed" | sed -n '2p')
    state_kv "$id_key" "$ident" "$url_key" "$url"
  fi
}

if [ "$MODE" = "links" ]; then
  if [ ! -f "$STATE" ]; then
    echo "no bootstrap state yet. Run: bash scripts/bootstrap.sh <slug>" >&2
    exit 2
  fi
  saved=$(state_get slug)
  if [ -n "$SLUG" ] && [ "$SLUG" != "$saved" ]; then
    echo "this repo is already bootstrapped as ${saved}. Use that slug." >&2
    exit 2
  fi
  refresh_appdrop "$(state_get appdropWorkflowId)"
  print_saved_handoff
  exit 0
fi

[ -n "$SLUG" ] || { usage >&2; exit 2; }
py check-slug "$SLUG" >/dev/null
require_token

if [ -f "$STATE" ]; then
  saved=$(state_get slug)
  if [ -n "$saved" ] && [ "$saved" != "$SLUG" ]; then
    echo "this repo is already bootstrapped as ${saved}. Use that slug." >&2
    exit 2
  fi
fi

bash "$HERE/init.sh" --framework expo
mapfile -t NAME_LINES < <(py names "$SLUG")
NAME=${NAME_LINES[0]}
BUNDLE=${NAME_LINES[1]}
MOBILE_STACK_ROOT="$APP_ROOT" bash "$HERE/rename.sh" --name "$NAME" --bundle-id "$BUNDLE" --slug "$SLUG"

cfg=$(py read-config "$APP_JSON")
project_id=$(config_field "$cfg" projectId)
updates_url=$(config_field "$cfg" updatesUrl)
owner=$(config_field "$cfg" owner)
version=$(config_field "$cfg" version)
[ -n "$owner" ] || owner=$(state_get owner)

if [ -z "$project_id" ]; then
  init_out=$(mktemp)
  (cd "$EXPO_DIR" && eas_bin init --non-interactive --json) >"$init_out"
  project_id=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("projectId",""))' "$init_out")
  owner=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("owner",""))' "$init_out")
  rm -f "$init_out"
fi

if [ -z "$project_id" ]; then
  echo "eas init did not return a project id" >&2
  exit 1
fi

if [ -z "$owner" ]; then
  info_out=$(mktemp)
  (cd "$EXPO_DIR" && eas_bin project:info) >"$info_out" || true
  owner=$(py owner "$info_out" || true)
  rm -f "$info_out"
fi

if [ -z "$updates_url" ]; then
  (cd "$EXPO_DIR" && eas_bin update:configure --non-interactive --environment "$CHANNEL")
fi
py ensure-config "$APP_JSON" "$CHANNEL"

cfg=$(py read-config "$APP_JSON")
version=$(config_field "$cfg" version)
hash=$(py hash "$EXPO_DIR")
saved_hash=$(state_get sourceHash)
runtime=$version

publish=0
if [ "$REPUBLISH" -eq 1 ] || [ -z "$saved_hash" ] || [ "$saved_hash" != "$hash" ]; then
  publish=1
fi

if [ "$publish" -eq 1 ] && [ -n "$saved_hash" ]; then
  bash "$HERE/check-expo.sh"
fi

if [ "$publish" -eq 1 ]; then
  upd_out=$(mktemp)
  message="preview ${hash:0:12}"
  (cd "$EXPO_DIR" && eas_bin update --channel "$CHANNEL" --environment "$CHANNEL" --platform ios --message "$message" --non-interactive --json) >"$upd_out"
  got=$(py runtime "$upd_out" || true)
  if [ -n "$got" ]; then
    runtime=$got
  fi
  rm -f "$upd_out"
else
  saved_runtime=$(state_get runtimeVersion)
  if [ -n "$saved_runtime" ]; then
    runtime=$saved_runtime
  fi
fi

expo_go=$(py link "$project_id" "$runtime" "$CHANNEL")
if [ -n "$owner" ]; then
  page=$(py page "$owner" "$SLUG" "$CHANNEL")
else
  page="https://expo.dev (open the ${SLUG} project, channel ${CHANNEL})"
fi

print_early "$expo_go" "$page"

state_kv \
  slug "$SLUG" \
  channel "$CHANNEL" \
  projectId "$project_id" \
  owner "$owner" \
  runtimeVersion "$runtime" \
  sourceHash "$hash" \
  expoGo "$expo_go" \
  page "$page"

start_one=0
if [ "$RERUN" -eq 1 ] || [ -z "$(state_get simulatorWorkflowUrl)" ] || [ -z "$(state_get appdropWorkflowUrl)" ]; then
  start_one=1
fi

if [ "$start_one" -eq 1 ]; then
  tmp=$(mktemp -d)
  set +e
  if [ "$RERUN" -eq 1 ] || [ -z "$(state_get simulatorWorkflowUrl)" ]; then
    start_workflow .eas/workflows/simulator.yml "$tmp/simulator" &
    sim_pid=$!
  else
    sim_pid=""
  fi
  if [ "$RERUN" -eq 1 ] || [ -z "$(state_get appdropWorkflowUrl)" ]; then
    start_workflow .eas/workflows/appdrop.yml "$tmp/appdrop" &
    ad_pid=$!
  else
    ad_pid=""
  fi
  sim_status=0
  ad_status=0
  if [ -n "$sim_pid" ]; then
    wait "$sim_pid"
    sim_status=$?
  fi
  if [ -n "$ad_pid" ]; then
    wait "$ad_pid"
    ad_status=$?
  fi
  set -e
  if [ -n "$sim_pid" ]; then
    if [ "$sim_status" -eq 0 ]; then
      remember_workflow "$tmp/simulator" simulatorWorkflowId simulatorWorkflowUrl
    else
      echo "simulator workflow did not start" >&2
      cat "$tmp/simulator.err" >&2 || true
    fi
  fi
  if [ -n "$ad_pid" ]; then
    if [ "$ad_status" -eq 0 ]; then
      remember_workflow "$tmp/appdrop" appdropWorkflowId appdropWorkflowUrl
    else
      echo "AppDrop workflow did not start" >&2
      cat "$tmp/appdrop.err" >&2 || true
    fi
  fi
  rm -rf "$tmp"
fi

refresh_appdrop "$(state_get appdropWorkflowId)"
print_saved_handoff
