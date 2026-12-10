#!/usr/bin/env bash
# Print the iPhone registration link. The person opens it in Safari on the phone.
# Needs EXPO_TOKEN. Does not print the token.
set -euo pipefail
if [ -z "${EXPO_TOKEN:-}" ]; then
  echo "EXPO_TOKEN is not set. The person creates it at https://expo.dev/settings/access-tokens" >&2
  exit 1
fi
echo "Send the URL this command prints. They open it on the iPhone, not on a computer." >&2
exec npx --yes eas-cli@latest device:create "$@"
