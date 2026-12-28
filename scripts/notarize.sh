#!/bin/sh
# Has Apple check out/NAME.app and staples the ticket to it, so that Gatekeeper lets it open, offline too.
# Build with a Developer ID certificate first, and pack the app afterwards: a zip cannot be stapled.
# Needs an App Store Connect team key: NOTARY_KEY_PATH (the .p8 file), NOTARY_KEY_ID and NOTARY_ISSUER.
set -eu
cd "$(dirname "$0")/.."
. scripts/name.sh
app="out/$NAME.app"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
notary() {
    command=$1
    shift
    scripts/limit.sh 1500 xcrun notarytool "$command" "$@" --key "$NOTARY_KEY_PATH" --key-id "$NOTARY_KEY_ID" --issuer "$NOTARY_ISSUER"
}
ditto -c -k --keepParent "$app" "$tmp/app.zip"
notary submit "$tmp/app.zip" --wait --timeout 20m --output-format json > "$tmp/answer.json" || { cat "$tmp/answer.json"; exit 1; }
status=$(plutil -extract status raw "$tmp/answer.json")
echo "notarization: $status"
# The log may hold warnings even when Apple accepts the app.
notary log "$(plutil -extract id raw "$tmp/answer.json")" || echo "no log"
[ "$status" = Accepted ]
scripts/limit.sh 120 xcrun stapler staple "$app"
scripts/limit.sh 120 xcrun stapler validate "$app"
spctl --assess --type execute -vv "$app"
