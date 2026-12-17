#!/usr/bin/env bash
# Fast local check for starters/expo-app. Typecheck and lint.
# Pass --export to bundle iOS once. That is the whole local check.
# Do not start Metro, a web server, Expo Go's dev server, or Playwright.
# The simulator workflow runs Maestro (starters/expo-app/.eas/workflows/simulator.yml).
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
EXPO_DIR=$(cd "$HERE/../starters/expo-app" && pwd)
EXPORT=0

while [ $# -gt 0 ]; do
  case "$1" in
    --export) EXPORT=1; shift ;;
    -h|--help)
      echo "usage: scripts/check-expo.sh [--export]"
      exit 0
      ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

cd "$EXPO_DIR"
npx tsc --noEmit
npx expo lint
if [ "$EXPORT" -eq 1 ]; then
  rm -rf /tmp/mobile-stack-export
  npx expo export --platform ios --output-dir /tmp/mobile-stack-export
  echo "exported ios bundle to /tmp/mobile-stack-export"
fi
echo "expo check passed"
