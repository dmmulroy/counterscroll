#!/bin/sh
# Installs the Blood release this project is built with into ~/.blood, checked against a fixed hash. For CI.
set -eu
version=0.0.25
sha256=d480f13c805a11a829297fd5dcc9cb0cef71fbcbbacae87725dd3edaabdbe566
dir="$HOME/.blood/toolchains/v$version"
[ ! -e "$HOME/.blood/bin/blood" ] || { "$HOME/.blood/bin/blood" --version; exit 0; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 --max-time 300 -o "$tmp/blood.tar.gz" \
    "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-macos-arm64.tar.gz"
echo "$sha256  $tmp/blood.tar.gz" | shasum -a 256 -c -
mkdir -p "$dir" "$HOME/.blood/bin"
tar -xzf "$tmp/blood.tar.gz" -C "$dir"
ln -s "toolchains/v$version" "$HOME/.blood/default"
ln -s ../default/blood "$HOME/.blood/bin/blood"
"$HOME/.blood/bin/blood" --version
