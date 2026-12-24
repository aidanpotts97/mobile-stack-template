#!/usr/bin/env bash
# Start the headline iPhone install build. The device must already be registered.
# A device registered after the last build is not in that build: this script
# refreshes the ad hoc profile.
#   scripts/internal-build.sh --framework expo --profile preview
#   scripts/internal-build.sh --framework expo --profile development
#   scripts/internal-build.sh --framework exact
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_ROOT=$(cd "$HERE/.." && pwd)
FRAMEWORK=""
PROFILE="preview"
while [ $# -gt 0 ]; do
  case "$1" in
    --framework) FRAMEWORK=${2:?--framework needs expo or exact}; shift 2 ;;
    --profile) PROFILE=${2:?--profile needs a profile name}; shift 2 ;;
    -h|--help)
      echo "usage: scripts/internal-build.sh --framework expo|exact [--profile preview|development]"
      exit 0
      ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
if [ -z "${EXPO_TOKEN:-}" ]; then
  echo "EXPO_TOKEN is not set." >&2
  exit 1
fi
case "$FRAMEWORK" in
  expo)
    cd "$APP_ROOT/starters/expo-app"
    case "$PROFILE" in
      preview|development) ;;
      *) echo "expo profile must be preview or development" >&2; exit 2 ;;
    esac
    exec npx --yes eas-cli@latest build --platform ios --profile "$PROFILE" \
      --non-interactive --no-wait --refresh-ad-hoc-provisioning-profile
    ;;
  exact)
    cd "$APP_ROOT"
    echo "Exact internal signing is set up and has not run yet. If the build cannot install, use scripts/appdrop.sh." >&2
    exec npx --yes eas-cli@27.1.0 build --platform ios --profile exact-ios-internal \
      --non-interactive --no-wait --refresh-ad-hoc-provisioning-profile
    ;;
  *)
    echo "framework must be expo or exact" >&2
    exit 2
    ;;
esac
