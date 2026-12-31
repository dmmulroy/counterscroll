#!/bin/sh
# Builds and signs out/NAME.app.
#   SIGN_ID="Developer ID Application: ..."  sign with a certificate, by name or hash, instead of ad hoc
#   SANDBOX=0                                leave out the App Sandbox, to find out whether it is to blame
set -eu
cd "$(dirname "$0")/.."
. scripts/name.sh
PATH="$HOME/.blood/bin:$PATH"
mkdir -p out
scripts/limit.sh 300 blood pkg fetch
scripts/limit.sh 300 blood build start.main -o out/app-program
scripts/limit.sh 300 blood build icon.main -o out/icon-program

app="out/$NAME.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp out/app-program "$app/Contents/MacOS/$NAME"
scripts/limit.sh 60 out/icon-program "$app/Contents/Resources/icon.icns"
printf 'APPL????' > "$app/Contents/PkgInfo"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>$NAME</string>
    <key>CFBundleDisplayName</key><string>$NAME</string>
    <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
    <key>CFBundleExecutable</key><string>$NAME</string>
    <key>CFBundleIconFile</key><string>icon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>1</string>
    <key>LSMinimumSystemVersion</key><string>26.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST
plutil -lint -s "$app/Contents/Info.plist"
if [ "${SANDBOX:-1}" = 1 ]; then set -- --entitlements app/sandbox.entitlements; else set --; fi
# Notarization wants the time from Apple's server, which an ad hoc signature cannot carry.
[ "${SIGN_ID:--}" = - ] || set -- "$@" --timestamp
scripts/limit.sh 120 codesign -s "${SIGN_ID:--}" -f --options runtime "$@" "$app"
codesign --verify --deep --strict "$app"
echo "built $app"
codesign -d -r- "$app" 2>&1 | grep designated
