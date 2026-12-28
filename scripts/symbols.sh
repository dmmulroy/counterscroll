#!/bin/sh
# Rewrites the symbol list in apple/package.blood: every C symbol, class and selector the bindings use.
set -eu
cd "$(dirname "$0")/.."
list=$(mktemp)
sed -nE -e 's/.*@(objc|objc_class|c_symbol)\("([^"]+)"\).*/\2/p' -e 's/^ .*\) *(-> .*)?= "([^"]+)";.*/\2/p' apple/*.blood |
    LC_ALL=C sort -u | sed 's/.*/            "&",/' > "$list"
awk -v list="$list" '
    /^        symbols: \[/ { print; while ((getline line < list) > 0) print line; skip = 1; next }
    skip && /^        \]/ { skip = 0 }
    !skip { print }' apple/package.blood > "$list.new"
cat "$list.new" > apple/package.blood
rm -f "$list" "$list.new"
