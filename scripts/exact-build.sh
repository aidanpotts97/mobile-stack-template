#!/usr/bin/env bash
# Build the Exact app's iPhone file with Exact Build (https://exact.appdrop.app).
# No Mac and no Expo Build: the app folder is uploaded, and Exact Build sends
# back an unsigned .ipa in seconds. AppDrop then signs it on each phone.
# Docs: https://exact.appdrop.app/docs
#
#   bash scripts/exact-build.sh login                 start the Expo sign-in, prints a link
#   bash scripts/exact-build.sh login --match 42      finish it with the number the person sees
#   bash scripts/exact-build.sh whoami                which Expo account the token belongs to
#   bash scripts/exact-build.sh pack                  make the upload archive only, and check it
#
# The upload is a copy: the script writes the update public key into its
# app.json and leaves Observe out of "launch" (see prepare_manifest).
#   bash scripts/exact-build.sh build                 device .ipa into dist/
#   bash scripts/exact-build.sh build --target simulator   simulator app into dist/simulator/
#   bash scripts/exact-build.sh share                 device build, then an AppDrop link
#   bash scripts/exact-build.sh usage                 how much of the build limit is used
#
# The token comes from EXACT_TOKEN (agent secret store) or ~/.exact-build-token.
# It lasts 30 days. Never print it and never commit it.
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_ROOT=$(cd "$HERE/.." && pwd)
API=${EXACT_BUILD_API:-https://exact.appdrop.app}
TOKEN_FILE=${EXACT_BUILD_TOKEN_FILE:-$HOME/.exact-build-token}
STATE_DIR=${EXACT_BUILD_STATE:-$APP_ROOT/.build/exact-build}
DIST=$APP_ROOT/dist
POLL_SECONDS=${EXACT_BUILD_POLL:-2}
TIMEOUT_SECONDS=${EXACT_BUILD_TIMEOUT:-900}

die() { echo "exact-build: $*" >&2; exit 1; }

need() {
  command -v "$1" >/dev/null 2>&1 || die "$1 is missing. Install it and run this again."
}
need curl
need tar
need python3

# Read one field from a JSON file: json_get FILE KEY [DEFAULT]
json_get() {
  python3 - "$1" "$2" "${3:-}" <<'PY'
import json, sys
path, key, default = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    data = json.load(open(path, encoding="utf-8"))
except Exception:
    print(default)
    sys.exit(0)
value = data
for part in key.split("."):
    if isinstance(value, dict) and part in value:
        value = value[part]
    else:
        value = default
        break
if isinstance(value, (dict, list)):
    print(json.dumps(value))
elif value is None:
    print(default)
else:
    print(value)
PY
}

load_token() {
  if [ -n "${EXACT_TOKEN:-}" ]; then
    TOKEN=$EXACT_TOKEN
  elif [ -f "$TOKEN_FILE" ]; then
    TOKEN=$(tr -d '[:space:]' < "$TOKEN_FILE")
  else
    die "no token. Run: bash scripts/exact-build.sh login (or set EXACT_TOKEN in the agent's secrets)"
  fi
  [ -n "$TOKEN" ] || die "the token is empty. Run: bash scripts/exact-build.sh login"
}

# The token goes in a header file, so it never shows up in the process list.
auth_header_file() {
  load_token
  HEADER_FILE=$(mktemp)
  chmod 600 "$HEADER_FILE"
  printf 'Authorization: Bearer %s\n' "$TOKEN" > "$HEADER_FILE"
}

cleanup() {
  [ -n "${HEADER_FILE:-}" ] && rm -f "$HEADER_FILE"
  [ -n "${WORK:-}" ] && rm -rf "$WORK"
  return 0
}
trap cleanup EXIT

mkdir -p "$STATE_DIR"
WORK=$(mktemp -d)

cmd_login() {
  local match=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --match) match=${2:?--match needs the number from the browser}; shift 2 ;;
      *) die "unknown login argument: $1" ;;
    esac
  done
  if [ -z "$match" ]; then
    curl -fsS -X POST "$API/auth/device" -o "$WORK/device.json" \
      || die "could not start the sign-in at $API/auth/device"
    json_get "$WORK/device.json" request_id > "$STATE_DIR/login-request"
    local url
    url=$(json_get "$WORK/device.json" url)
    echo "Send this link to the person. They sign in to Expo, approve, and read you a number:"
    echo "  $url"
    echo "The link expires at $(json_get "$WORK/device.json" expires_at)."
    echo "Then run: bash scripts/exact-build.sh login --match <number>"
    return 0
  fi
  [ -f "$STATE_DIR/login-request" ] || die "no sign-in in progress. Run: bash scripts/exact-build.sh login"
  local req
  req=$(tr -d '[:space:]' < "$STATE_DIR/login-request")
  python3 -c 'import json,sys; print(json.dumps({"match": sys.argv[1]}))' "$match" > "$WORK/match.json"
  curl -sS -X POST "$API/auth/device/$req" -H 'Content-Type: application/json' \
    --data-binary @"$WORK/match.json" -o "$WORK/login.json" \
    || die "could not reach $API to finish the sign-in"
  local status
  status=$(json_get "$WORK/login.json" status unknown)
  case "$status" in
    authenticated)
      ( umask 077; json_get "$WORK/login.json" token > "$TOKEN_FILE" )
      chmod 600 "$TOKEN_FILE"
      rm -f "$STATE_DIR/login-request"
      echo "Signed in. The token is saved at $TOKEN_FILE (lasts 30 days)."
      ;;
    authorization_pending) die "the person has not approved yet. Run the same command again in a few seconds." ;;
    matching_required) die "send the number shown in the browser: bash scripts/exact-build.sh login --match <number>" ;;
    slow_down) die "too fast. Wait a few seconds, then run the same command again." ;;
    *) die "sign-in ended with status '$status'. Start again: bash scripts/exact-build.sh login" ;;
  esac
}

cmd_whoami() {
  auth_header_file
  curl -fsS -H @"$HEADER_FILE" "$API/auth/token" -o "$WORK/token.json" \
    || die "the token was refused. Run: bash scripts/exact-build.sh login"
  # Print the account and expiry, never the token itself.
  python3 - "$WORK/token.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
data.pop("token", None)
print(json.dumps(data, indent=2))
PY
}

cmd_usage() {
  auth_header_file
  curl -fsS -H @"$HEADER_FILE" "$API/usage"
  echo
}

# The update key the app trusts. Expo Build writes it into app.json during the
# build (scripts/ota-install-key.sh); Exact Build gets app.json as uploaded, so
# this script writes it into the uploaded copy. The public half comes from
# EXACT_UPDATE_PUBLIC_KEY, or from the private key in ~/.mobile-stack-keys. With
# neither, it makes that private key once (never uploaded, never committed).
KEYS_DIR=${APP_SIGNING_KEYS:-$HOME/.mobile-stack-keys}

# Make the private key once if there is no public key to use. Not in a
# subshell, so NEW_KEY reaches the caller.
ensure_update_key() {
  local pem=$KEYS_DIR/$1.pem
  NEW_KEY=0
  [ -n "${EXACT_UPDATE_PUBLIC_KEY:-}" ] && return 0
  [ -f "$pem" ] && return 0
  need openssl
  mkdir -p "$KEYS_DIR"
  chmod 700 "$KEYS_DIR"
  ( umask 077; openssl genpkey -algorithm ed25519 -out "$pem" 2>/dev/null ) \
    || die "could not make an update key at $pem"
  echo "made a new update signing key at $pem (private: keep it off git)." >&2
  echo "Save its public half, printed below, as the EAS variable EXACT_UPDATE_PUBLIC_KEY so later builds and updates use the same key." >&2
  NEW_KEY=1
}

update_public_key() {
  if [ -n "${EXACT_UPDATE_PUBLIC_KEY:-}" ]; then
    printf '%s' "$EXACT_UPDATE_PUBLIC_KEY"
    return 0
  fi
  need openssl
  openssl pkey -in "$KEYS_DIR/$1.pem" -pubout -outform DER 2>/dev/null \
    | python3 -c 'import base64,sys; d=sys.stdin.buffer.read(); sys.stdout.write(base64.b64encode(d[-32:]).decode())'
}

# Change the uploaded copy of app.json, never the one in the repository:
# - put in the update public key (see above)
# - leave Observe out of "launch": its launch code is over Exact Build's
#   32 KiB launch budget (seen again December 24, 2026). EXACT_BUILD_KEEP_OBSERVE=1 keeps it.
prepare_manifest() {
  local manifest=$1 key_id public
  key_id=$(json_get "$manifest" deploy.signing.key app-updates)
  if ! python3 - "$manifest" "$key_id" <<'PY'
import base64, json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
value = str(data.get("deploy", {}).get("signing", {}).get("keys", {}).get(sys.argv[2], ""))
try:
    ok = len(base64.b64decode(value.split(":", 1)[-1], validate=True)) == 32
except Exception:
    ok = False
sys.exit(0 if ok else 1)
PY
  then
    ensure_update_key "$key_id"
    public=$(update_public_key "$key_id")
    [ -n "$public" ] || die "could not read the update public key"
    [ "$NEW_KEY" -eq 1 ] && echo "  EXACT_UPDATE_PUBLIC_KEY=$public" >&2
    python3 - "$manifest" "$key_id" "$public" <<'PY'
import base64, json, sys
path, key_id, public = sys.argv[1:]
public = public.strip()
if len(base64.b64decode(public.split(":", 1)[-1], validate=True)) != 32:
    sys.exit("the update public key must be 32 Ed25519 bytes in base64")
data = json.load(open(path, encoding="utf-8"))
signing = data.setdefault("deploy", {}).setdefault("signing", {})
signing["key"] = key_id
signing.setdefault("keys", {})[key_id] = public
json.dump(data, open(path, "w", encoding="utf-8"), indent=2)
open(path, "a", encoding="utf-8").write("\n")
PY
    echo "update key: wrote the public key into the uploaded app.json" >&2
  fi
  if [ "${EXACT_BUILD_KEEP_OBSERVE:-}" != 1 ]; then
    python3 - "$manifest" <<'PY'
import json, sys
path = sys.argv[1]
data = json.load(open(path, encoding="utf-8"))
launch = data.get("launch")
if isinstance(launch, list) and "observe" in launch:
    launch = [m for m in launch if m != "observe"]
    if launch:
        data["launch"] = launch
    else:
        data.pop("launch")
    json.dump(data, open(path, "w", encoding="utf-8"), indent=2)
    open(path, "a", encoding="utf-8").write("\n")
    sys.stderr.write("observe: left out of this build (over Exact Build's launch size limit). EXACT_BUILD_KEEP_OBSERVE=1 keeps it\n")
PY
  fi
}

# Upload only the Exact app: no other starters, server, docs, scripts or build output.
# Exact Build needs app.contract at the archive root. Limits: 64 MiB packed,
# 512 MiB or 20,000 files unpacked.
cmd_pack() {
  [ -f "$APP_ROOT/app.contract" ] || die "no app.contract at $APP_ROOT. This only builds the Exact app."
  local out=${1:-$WORK/app.tar.gz} stage=$WORK/stage
  rm -rf "$stage"
  mkdir -p "$stage"
  tar -ch -f - -C "$APP_ROOT" \
    --exclude=./.git --exclude=./.exact --exclude=./.build --exclude=./.eas-cache \
    --exclude=./.eas --exclude=./.github --exclude=./.vscode \
    --exclude=./node_modules --exclude=./dist --exclude='./dist.*' --exclude=./target --exclude=./vendor \
    --exclude=./starters --exclude=./backend --exclude=./examples --exclude=./docs --exclude=./scripts \
    --exclude='./.env' --exclude='./.env.*' --exclude='*.pem' --exclude='*.p8' --exclude='*.p12' \
    --exclude='*.key' --exclude='*.mobileprovision' --exclude='*.ipa' --exclude='*.tar.gz' \
    --exclude=./.exact-build-token --exclude=./.appdrop . | tar -x -f - -C "$stage"
  [ -f "$stage/app.json" ] && prepare_manifest "$stage/app.json"
  tar -cz -f "$out" -C "$stage" .
  local files bytes list=$WORK/archive-list
  tar -tzf "$out" > "$list"
  files=$(grep -vc '/$' "$list" || true)
  bytes=$(wc -c < "$out" | tr -d ' ')
  [ "$bytes" -le $((64 * 1024 * 1024)) ] || die "the archive is $bytes bytes, over Exact Build's 64 MiB limit"
  [ "$files" -le 20000 ] || die "the archive has $files files, over Exact Build's 20,000 limit"
  grep -qx './app.contract' "$list" || die "app.contract is not at the archive root"
  echo "archive: $files files, $bytes bytes" >&2
  if [ $# -eq 0 ]; then
    grep -v '/$' "$list" | sed 's#^\./#  #'
  fi
}

# The commit of public expo/exact this app uses. Commits with a prebuilt
# snapshot build fastest, so keep pins.env in step with exact.mjs. exact2-final is one.
exact_rev() {
  if [ -f "$APP_ROOT/pins.env" ]; then
    sed -n 's/^EXACT_REV=//p' "$APP_ROOT/pins.env" | head -1
  fi
}

cmd_build() {
  local target=device full=0 version build_number base="" query
  while [ $# -gt 0 ]; do
    case "$1" in
      --target) target=${2:?--target needs device or simulator}; shift 2 ;;
      --full) full=1; shift ;;
      --version) version=${2:?}; shift 2 ;;
      --build-number) build_number=${2:?}; shift 2 ;;
      *) die "unknown build argument: $1" ;;
    esac
  done
  case "$target" in device|simulator) ;; *) die "--target must be device or simulator" ;; esac
  version=${version:-${EXACT_VERSION:-$(json_get "$APP_ROOT/app.json" version 1.0.0)}}
  # AppDrop refuses an update with the same build number, and this cloud
  # computer may be new each time, so the default number comes from the clock:
  # year, day of the year, hour, minute (for example 263491840). It stays below
  # 2^31 and only goes up.
  build_number=${build_number:-${EXACT_BUILD_NUMBER:-$(date -u +%y%j%H%M | sed 's/^0*//')}}
  if [ "$full" -eq 0 ] && [ -f "$STATE_DIR/last-$target" ]; then
    base=$(tr -d '[:space:]' < "$STATE_DIR/last-$target")
  fi

  auth_header_file
  cmd_pack "$WORK/app.tar.gz"

  query="target=$target&version=$version&buildNumber=$build_number"
  local rev
  rev=$(exact_rev)
  [ -n "$rev" ] && query="$query&exact=$rev"
  if [ "$full" -eq 1 ]; then
    query="$query&base=none"
  elif [ -n "$base" ]; then
    query="$query&base=$base"
  fi

  echo "uploading to Exact Build ($target, version $version, build $build_number)" >&2
  local code
  code=$(curl -sS -o "$WORK/build.json" -w '%{http_code}' -X POST "$API/build?$query" \
    -H @"$HEADER_FILE" -H 'Content-Type: application/gzip' --data-binary @"$WORK/app.tar.gz") \
    || die "could not reach $API"
  case "$code" in
    202) ;;
    401|403) die "the token was refused (HTTP $code). Run: bash scripts/exact-build.sh login" ;;
    429)
      die "the build limit is used up: $(cat "$WORK/build.json"). Limits per Expo account: 15 min an hour, 60 a day, 4 hours a week, 4 builds at once."
      ;;
    *) die "upload refused (HTTP $code): $(cat "$WORK/build.json")" ;;
  esac
  local id
  id=$(json_get "$WORK/build.json" id)
  [ -n "$id" ] || die "no build id in the reply: $(cat "$WORK/build.json")"
  echo "build $id" >&2

  local start status last=""
  start=$(date +%s)
  while :; do
    curl -fsS -H @"$HEADER_FILE" "$API/$id/" -o "$WORK/status.json" || die "could not read the status of build $id"
    status=$(json_get "$WORK/status.json" status unknown)
    if [ "$status" != "$last" ]; then
      echo "  $status ($(( $(date +%s) - start ))s)" >&2
      last=$status
    fi
    case "$status" in
      succeeded) break ;;
      failed)
        echo "Build $id failed at stage: $(json_get "$WORK/status.json" stage '?')" >&2
        echo "Error: $(json_get "$WORK/status.json" error '')" >&2
        python3 - "$WORK/status.json" >&2 <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
for d in data.get("diagnostics") or []:
    print(f"  {d.get('file')}:{d.get('line')}:{d.get('col')} {d.get('severity')}: {d.get('message')}")
PY
        exit 1
        ;;
    esac
    if [ $(( $(date +%s) - start )) -gt "$TIMEOUT_SECONDS" ]; then
      die "build $id is still '$status' after ${TIMEOUT_SECONDS}s. Check again: curl $API/$id/"
    fi
    sleep "$POLL_SECONDS"
  done

  mkdir -p "$DIST"
  local name
  name=$(python3 - "$APP_ROOT/app.json" <<'PY'
import json, re, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
name = str(data.get("short_name") or data.get("name") or "App")
print(re.sub(r"[^A-Za-z0-9]", "", name) or "App")
PY
)
  if [ "$target" = device ]; then
    curl -fsS -H @"$HEADER_FILE" "$API/$id.ipa" -o "$DIST/$name.ipa" || die "could not download the .ipa of build $id"
    BUILT_PATH=$DIST/$name.ipa
  else
    curl -fsS -H @"$HEADER_FILE" "$API/$id.ipa" -o "$DIST/$name-simulator.zip" || die "could not download the simulator app of build $id"
    rm -rf "$DIST/simulator"
    mkdir -p "$DIST/simulator"
    (cd "$DIST/simulator" && python3 -m zipfile -e "../$name-simulator.zip" .)
    BUILT_PATH=$(find "$DIST/simulator/Payload" -maxdepth 1 -name '*.app' -print | head -1)
  fi
  echo "$BUILT_PATH"
  printf '%s\n' "$id" > "$STATE_DIR/last-$target"
  echo "done in $(( $(date +%s) - start ))s. Worker seconds: $(json_get "$WORK/status.json" worker_seconds '?')" >&2
}

cmd_share() {
  BUILT_PATH=""
  cmd_build --target device "$@"
  [ -f "$BUILT_PATH" ] || die "the build did not leave an .ipa"
  bash "$HERE/appdrop.sh" "$BUILT_PATH"
}

sub=${1:-}
[ $# -gt 0 ] && shift
case "$sub" in
  login) cmd_login "$@" ;;
  whoami) cmd_whoami ;;
  usage) cmd_usage ;;
  pack) cmd_pack ;;
  build) cmd_build "$@" ;;
  share) cmd_share "$@" ;;
  -h|--help|"") awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0" ;;
  *) die "unknown command: $sub (try --help)" ;;
esac
