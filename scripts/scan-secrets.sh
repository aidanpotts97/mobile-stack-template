#!/usr/bin/env bash
# Fail if the git tree looks like it contains a secret. Safe to run on the
# public template. Does not print matching lines that look like credentials;
# it prints the file path and the rule name only.
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
cd "$ROOT"

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  FILES=$( { git ls-files; git ls-files --others --exclude-standard; } | sort -u)
else
  FILES=$(find . -type f -not -path './.git/*' -not -path './target/*' -not -path './.exact/*')
fi

fail=0
report() {
  echo "secret-scan: $1 in $2" >&2
  fail=1
}

while IFS= read -r file; do
  [ -n "$file" ] || continue
  case "$file" in
    scripts/scan-secrets.sh|target/*|.exact/*) continue ;;
  esac
  base=$(basename "$file")
  case "$base" in
    *.pem|*.p8|*.p12|*.mobileprovision|*.key|id_rsa|id_ed25519)
      report "private-key-file" "$file"
      continue
      ;;
  esac
  [ -f "$file" ] || continue
  if grep -Eq 'BEGIN (RSA |OPENSSH |EC |PRIVATE )KEY' "$file"; then
    report "private-key-block" "$file"
  fi
  if grep -Eq 'hooks\.slack\.com/services/' "$file"; then
    report "slack-webhook" "$file"
  fi
  if grep -Eq 'FlyV1 fm' "$file"; then
    report "fly-token" "$file"
  fi
  if grep -Eq 'appdrop\.app/d/[A-Za-z0-9]+/manage#' "$file"; then
    report "appdrop-manage-link" "$file"
  fi
  if grep -Eq 'gh[pousr]_[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]+|sk_live_[A-Za-z0-9]+' "$file"; then
    report "token-prefix" "$file"
  fi
done <<EOF
$FILES
EOF

if [ "$fail" -ne 0 ]; then
  echo "secret-scan failed. Remove the file or the value before pushing." >&2
  exit 1
fi
echo "secret-scan: no private keys, webhook urls, or token prefixes in tracked files"
