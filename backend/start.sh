#!/bin/sh
# Activate the schema on the Fly volume at /data, then serve it.
# deploy does nothing when the schema is unchanged and refuses an incompatible
# change, so the previous release keeps its data.
set -eu
cd /app
mkdir -p "$SNAPBACK_DEPLOYMENT"
npx --no-install snapback4 deploy "$SNAPBACK_DEPLOYMENT"
# Fly's proxy terminates TLS. The process listens in cleartext on the private port.
exec npx --no-install snapback4 serve "$SNAPBACK_DEPLOYMENT" \
  --port "$PORT" --bind 0.0.0.0 --i-understand-cleartext
