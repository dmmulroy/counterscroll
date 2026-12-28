#!/bin/sh
# For CI only: puts the Developer ID certificate into a keychain of its own and hands its hash to the later steps
# as SIGN_ID. Needs CERTIFICATE_P12 (in base64) and CERTIFICATE_PASSWORD. The runner is thrown away afterwards.
set -eu
cd "$(dirname "$0")/.."
umask 077
keychain="$RUNNER_TEMP/signing.keychain-db"
p12="$RUNNER_TEMP/certificate.p12"
password=$(uuidgen)
probe="$RUNNER_TEMP/probe"
trap 'rm -f "$p12" "$probe"' EXIT
printf %s "$CERTIFICATE_P12" | base64 -D > "$p12"
security create-keychain -p "$password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$password" "$keychain"
scripts/limit.sh 60 security import "$p12" -k "$keychain" -P "$CERTIFICATE_PASSWORD" -T /usr/bin/codesign
# Without this, codesign would wait for someone to click Allow.
scripts/limit.sh 60 security set-key-partition-list -S apple-tool:,apple: -s -k "$password" "$keychain" > /dev/null
# codesign looks only in the keychains on this list. No path on a runner has a space.
# shellcheck disable=SC2046
security list-keychains -d user -s "$keychain" $(security list-keychains -d user | tr -d '"')
id=$(security find-identity -v -p codesigning "$keychain" | awk '/Developer ID Application/ { print $2; exit }')
[ -n "$id" ] || { echo "::error::The secret holds no valid Developer ID Application certificate"; exit 1; }
# Fails here, not after the build, if macOS cannot follow the certificate to Apple's root. It needs Apple's intermediate
# "Developer ID Certification Authority" (G2) in the login or System keychain; GitHub's runners have it.
cp /usr/bin/true "$probe"
scripts/limit.sh 60 codesign -s "$id" -f --timestamp "$probe"
echo "SIGN_ID=$id" >> "$GITHUB_ENV"
