#!/usr/bin/env bash
# Source this from the store build step. Do not run it as its own step:
# the keychain has to stay unlocked until the archive finishes, and a sourced
# file's EXIT trap runs when that step's shell exits.
# Decodes EAS-managed iOS credentials (one target) into EXACT_IDENTITY and
# EXACT_PROFILE. Does not print the certificate or the password.
# shellcheck shell=bash
set -euo pipefail

if [ -z "${CI_IOS_CREDENTIALS:-}" ] || [ ! -f "$CI_IOS_CREDENTIALS" ]; then
  echo "CI_IOS_CREDENTIALS must be the file of eas.job.secrets.buildCredentials" >&2
  exit 1
fi
if grep -q 'eas.job.secrets.buildCredentials' "$CI_IOS_CREDENTIALS"; then
  echo "Apple credentials were not injected. Use the exact-ios-store profile (it must not set withoutCredentials) after eas credentials has a distribution certificate for this app's bundle id." >&2
  exit 1
fi

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
source "$HERE/eas-paths.sh"
locate_app

CI_SIGN_DIR=$(mktemp -d)
CI_KEYCHAIN="$CI_SIGN_DIR/build.keychain-db"
CI_KEYCHAIN_PASSWORD=$(openssl rand -hex 24)
# shellcheck disable=SC2064
trap 'security delete-keychain "$CI_KEYCHAIN" 2>/dev/null || true; rm -rf "$CI_SIGN_DIR" "$CI_IOS_CREDENTIALS"' EXIT

CI_SIGN_DIR="$CI_SIGN_DIR" CI_IOS_CREDENTIALS="$CI_IOS_CREDENTIALS" bun -e '
  const creds = JSON.parse(await Bun.file(process.env.CI_IOS_CREDENTIALS).text());
  const targets = Object.keys(creds);
  if (targets.length !== 1) throw new Error(`expected one iOS target in the credentials, found ${targets.length}`);
  const target = creds[targets[0]];
  const dir = process.env.CI_SIGN_DIR;
  await Bun.write(`${dir}/dist.p12`, Buffer.from(target.distributionCertificate.dataBase64, "base64"));
  await Bun.write(`${dir}/p12.password`, target.distributionCertificate.password);
  await Bun.write(`${dir}/app.mobileprovision`, Buffer.from(target.provisioningProfileBase64, "base64"));
'

security create-keychain -p "$CI_KEYCHAIN_PASSWORD" "$CI_KEYCHAIN"
security set-keychain-settings -lut 21600 "$CI_KEYCHAIN"
security unlock-keychain -p "$CI_KEYCHAIN_PASSWORD" "$CI_KEYCHAIN"
security import "$CI_SIGN_DIR/dist.p12" -k "$CI_KEYCHAIN" -P "$(cat "$CI_SIGN_DIR/p12.password")" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple: -s -k "$CI_KEYCHAIN_PASSWORD" "$CI_KEYCHAIN"
security list-keychains -d user -s "$CI_KEYCHAIN"
EXACT_IDENTITY=$(security find-identity -v -p codesigning "$CI_KEYCHAIN" | awk '/[0-9A-F]{40}/ {print $2}')
test "$(printf '%s\n' "$EXACT_IDENTITY" | wc -l | tr -d ' ')" = 1
test -n "$EXACT_IDENTITY"
EXACT_PROFILE="$CI_SIGN_DIR/app.mobileprovision"
export EXACT_IDENTITY EXACT_PROFILE
rm -f "$CI_SIGN_DIR/p12.password" "$CI_SIGN_DIR/dist.p12"
echo "imported one iOS signing identity"
