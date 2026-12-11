#!/bin/sh
# Checks the widgets without a running Plasma session:
#  1. every metadata.json is valid JSON with the right id
#  2. every widget carries the same copy of shared/Nexus.qml
#  3. every QML file parses (qmllint, syntax only)
#  4. kpackagetool6 accepts and installs every widget (into a throwaway HOME)
# Needs: qt6-declarative (qmllint), kpackagetool6 (kpackage), jq.
set -eu
cd "$(dirname "$0")/.."
QMLLINT=$(command -v qmllint6 || command -v qmllint || echo /usr/lib/qt6/bin/qmllint)
fail=0
for dir in plasmoids/*/; do
    id=$(basename "$dir")
    printf '%s\n' "== $id"
    jq -e --arg id "$id" '.KPlugin.Id == $id and .KPackageStructure == "Plasma/Applet"' "$dir/metadata.json" >/dev/null \
        || { echo "metadata.json is invalid or its Id doesn't match the folder"; fail=1; }
    [ "$(sha256sum < shared/Nexus.qml)" = "$(sha256sum < "$dir/contents/ui/Nexus.qml")" ] \
        || { echo "contents/ui/Nexus.qml differs from shared/Nexus.qml (run: make sync)"; fail=1; }
    for qml in "$dir"/contents/ui/*.qml; do
        # Plasma's QML modules aren't all visible to qmllint, so only syntax errors count.
        out=$("$QMLLINT" --bare -I /usr/lib/qt6/qml "$qml" 2>&1 || true)
        if printf '%s\n' "$out" | grep -q '\[syntax\]'; then
            printf '%s\n' "$out" | grep -A2 '\[syntax\]'; fail=1
        fi
    done
done
tmp=$(mktemp -d)
for dir in plasmoids/*/; do
    HOME=$tmp kpackagetool6 --type Plasma/Applet --install "$dir" >/dev/null || { echo "kpackagetool6 refused $dir"; fail=1; }
done
HOME=$tmp kpackagetool6 --type Plasma/Applet --list | grep -c praneethashok14.nexus | grep -qx 4 || { echo "not all 4 widgets installed"; fail=1; }
rm -rf "$tmp"
[ "$fail" -eq 0 ] && echo "All checks passed."
exit "$fail"
