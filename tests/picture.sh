#!/bin/sh
# Draws the app without opening a window, on a Mac or on Linux, with made-up answers from GitHub.
# usage: tests/picture.sh <turn|merge|welcome|still> <second> <picture.png> [width] [height]
# TAB=Charts shows another view, by the name on its button; MAP=6529-ai opens the map of a repository.
# On Linux it needs a Vulkan driver and wgpu-native v29. It also needs ffmpeg, to write the PNG.
set -e
[ $# -ge 3 ] || { sed -n '3p' "$0" >&2; exit 1; }
root="$(cd "$(dirname "$0")/.." && pwd)"; pkg="$root/build/picture-pkg"
scene="$1"; frame="$(awk "BEGIN { printf \"%d\", $2 * 30 }")"; w="${4:-1120}"; h="${5:-800}"
rm -rf "$pkg"; mkdir -p "$pkg/src"
cp "$root"/src/*.blood "$root/tests/picture.blood" "$pkg/src/"
rm "$pkg"/src/*_tests.blood "$pkg/src/main.blood"
sed 's/app\.main/app.picture.main/; /^    ffi: Ffi {/,/^    }/d; /ui\.desktop/d' "$root/package.blood" > "$pkg/package.blood"
B="${BLOOD:-$HOME/.blood/toolchains/v0.0.26/blood}"
(cd "$pkg" && "$B" pkg lock > /dev/null && "$B" build app.picture.main -o "$root/build/picture" --release)
raw="$root/build/picture.raw"
SCENE="$scene" FROM="$frame" TO="$((frame + 1))" W="$w" H="$h" OUT="$raw" "$root/build/picture"
ffmpeg -v error -y -f rawvideo -pix_fmt bgra -s "$((w * 2))x$((h * 2))" -i "$raw" "$3"
rm "$raw"
