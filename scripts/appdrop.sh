#!/usr/bin/env bash
# Publish an .ipa to one persistent AppDrop app (npx appdrop@0.7.2).
#
# Run this on an EAS or other cloud machine, never on a laptop. AppDrop only
# lets the machine that first published a link replace it. The manage key
# lives in that machine's ~/.appdrop/drops.json. `appdrop login` does not
# move the key. After the first publish, copy the manage link into the EAS
# secret APPDROP_UPDATE_LINK so the next cloud machine can pass --update.
#
#   npx appdrop@0.7.2 login
#   scripts/appdrop.sh dist/ExampleApp.ipa
#   scripts/appdrop.sh --build-id <eas-build-id> --force
#
# Login approval links expire within minutes. Re-uploading the same build
# number needs --force. --update keeps the install link the phone already has.
# Extra flags are passed through, including --force and any notes flag
# `npx appdrop --help` lists.
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app

APPDROP_SPEC=${APPDROP_SPEC:-appdrop@0.7.2}
EAS_CLI=${EAS_CLI:-eas-cli@27.1.0}

usage() {
  cat <<EOF
usage: scripts/appdrop.sh <App.ipa> [appdrop flags]
       scripts/appdrop.sh --build-id <eas-build-id> [appdrop flags]

Runs: npx --yes ${APPDROP_SPEC} <file> [--update <link>]
The CLI prints an install link on https://appdrop.app/d/<id>.

Log in once on this cloud machine: npx appdrop@0.7.2 login
The update link is APPDROP_UPDATE_LINK, or the file \$HOME/.mobile-stack-appdrop/url.
Downloading --build-id needs EXPO_TOKEN.
Pass --force when the build number was uploaded before.
EOF
}

BUILD=""
FILE=""
EXTRA=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --build-id) BUILD=${2:?--build-id needs an EAS build id}; shift 2 ;;
    --) shift; EXTRA+=("$@"); break ;;
    --*) EXTRA+=("$1"); shift ;;
    *)
      if [ -n "$FILE" ]; then EXTRA+=("$1"); else FILE=$1; fi
      shift
      ;;
  esac
done

if [ -z "$FILE" ] && [ -z "$BUILD" ]; then
  usage >&2
  exit 2
fi

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

if [ -n "$BUILD" ]; then
  echo "downloading EAS build $BUILD (needs EXPO_TOKEN)" >&2
  stamp=$workdir/stamp
  touch "$stamp"
  if ! (cd "$EXACT_APP" && npx --yes "$EAS_CLI" build:download --build-id "$BUILD" --non-interactive); then
    echo "eas build:download failed" >&2
    exit 1
  fi
  FILE=$(find "$EXACT_APP" -name '*.ipa' -newer "$stamp" -print | head -1)
  if [ -z "$FILE" ]; then
    echo "eas build:download finished but left no new .ipa in $EXACT_APP" >&2
    exit 1
  fi
  mv "$FILE" "$workdir/"
  FILE=$workdir/$(basename "$FILE")
fi

if [ ! -f "$FILE" ]; then
  echo "no artifact at $FILE" >&2
  echo "Build one with: npx eas-cli@27.1.0 build --profile exact-ios-device --platform ios --non-interactive" >&2
  exit 2
fi

SAVED_DIR=${APPDROP_HOME_DIR:-$HOME/.mobile-stack-appdrop}
SAVED_URL=${APPDROP_UPDATE_LINK:-${APPDROP_UPDATE:-}}
if [ -z "$SAVED_URL" ] && [ -f "$SAVED_DIR/url" ]; then
  SAVED_URL=$(tr -d '[:space:]' < "$SAVED_DIR/url")
fi
UPDATE_ARGS=()
HAS_UPDATE=0
for arg in "${EXTRA[@]+"${EXTRA[@]}"}"; do
  if [ "$arg" = "--update" ]; then HAS_UPDATE=1; fi
done
if [ "$HAS_UPDATE" -eq 0 ] && [ -n "$SAVED_URL" ]; then
  UPDATE_ARGS=(--update "$SAVED_URL")
  echo "updating the saved AppDrop app" >&2
else
  echo "creating an AppDrop link (log in first: npx appdrop@0.7.2 login)" >&2
fi

LOG=$workdir/appdrop.out
set +e
npx --yes "$APPDROP_SPEC" "$FILE" ${UPDATE_ARGS[@]+"${UPDATE_ARGS[@]}"} ${EXTRA[@]+"${EXTRA[@]}"} | tee "$LOG"
STATUS=${PIPESTATUS[0]}
set -e
if [ "$STATUS" -ne 0 ]; then
  exit "$STATUS"
fi
if [ -z "$SAVED_URL" ]; then
  FOUND=$(grep -oE 'https://appdrop.app/[^[:space:]]+' "$LOG" | head -1 || true)
  if [ -n "$FOUND" ]; then
    mkdir -p "$SAVED_DIR"
    printf '%s\n' "$FOUND" > "$SAVED_DIR/url"
    echo "saved the install link at $SAVED_DIR/url" >&2
    echo "Copy the manage link (npx appdrop links) into the EAS secret APPDROP_UPDATE_LINK before this machine goes away." >&2
  fi
fi
