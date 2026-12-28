#!/bin/sh
# Packs the built app into release/, with its checksum. `ditto` keeps the signature intact, which `zip` may not.
set -eu
cd "$(dirname "$0")/.."
. scripts/name.sh
name=$(printf %s "$NAME" | tr '[:upper:]' '[:lower:]')
rm -rf release
mkdir release
ditto -c -k --keepParent "out/$NAME.app" "release/$name-macos-arm64.zip"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ditto -x -k "release/$name-macos-arm64.zip" "$tmp"
codesign --verify --deep --strict "$tmp/$NAME.app"
[ "$(defaults read "$tmp/$NAME.app/Contents/Info" CFBundleShortVersionString)" = "$VERSION" ]
(cd release && shasum -a 256 -- *.zip > checksums-sha256.txt && cat checksums-sha256.txt)
