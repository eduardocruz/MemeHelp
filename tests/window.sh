#!/bin/sh
# Opens the app's real window for 25 seconds and uses it like a new person would: a username that
# doesn't exist, then a real one, then every view, pinning the first repository. Asks GitHub for real. MEMEHELP_OPEN=1 also opens the first row in
# the browser. usage: tests/window.sh <GitHub username> <picture folder>
set -e
cd "$(dirname "$0")/.."
user="$1"; mkdir -p "$2"; out="$(cd "$2" && pwd)"; pkg="build/window-pkg"
rm -rf "$pkg/src" "$pkg/native" build/window-test
mkdir -p "$pkg/src" "$pkg/native"
cp src/*.blood tests/window.blood "$pkg/src/"
rm "$pkg"/src/*_tests.blood
cp native/bridge.m tests/drive.m "$pkg/native/"
sed 's/app\.main/app.window.main/; s|"native/bridge.m"|"native/bridge.m", "native/drive.m"|' package.blood > "$pkg/package.blood"
sed 's|cd "$(dirname "$0")" .*|cd "$(dirname "$0")/../.." \|\| exit 1|; s|^exec .*|cd '"$pkg"'; exec "$B" "$@"|' build.sh > "$pkg/build.sh"
chmod +x "$pkg/build.sh"
"$pkg/build.sh" pkg lock > /dev/null
"$pkg/build.sh" build app.window.main -o "$PWD/build/window-test"
settings="$(mktemp -d)"
MEMEHELP_USER="$user" MEMEHELP_DIR="$settings" MEMEHELP_OUT="$out" build/window-test
saved="$(cat "$settings/settings.json")"; rm -rf "$settings"
echo "$saved" | grep -qi "\"user\": *\"$user\"" && echo "ok   the username was found and saved" || { echo "FAIL saved: $saved"; exit 1; }
echo "$saved" | grep -q '"pins": *\["' && echo "ok   the first repository was pinned" || { echo "FAIL saved: $saved"; exit 1; }
