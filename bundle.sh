#!/bin/sh
# Builds the app. usage: ./bundle.sh ["/Applications/MemeHelp.app"]; quit it first when replacing it.
set -e
cd "$(dirname "$0")"
app="${1:-build/MemeHelp.app}"
version="$(sed -n 's/^ *version: "\(.*\)".*/\1/p' package.blood)"
[ -n "$version" ] || { echo 'no version in package.blood' >&2; exit 1; }
grep -q "VERSION: str = \"$version\"" src/app.blood || { echo "src/app.blood shows another version than package.blood, $version" >&2; exit 1; }
mkdir -p build "$app/Contents/MacOS"
./build.sh build -o build/memehelp --release
strip -o "$app/Contents/MacOS/memehelp" build/memehelp
cat > "$app/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>memehelp</string>
<key>CFBundleIdentifier</key><string>com.eduardocruz.memehelp</string>
<key>CFBundleName</key><string>MemeHelp</string>
<key>CFBundleShortVersionString</key><string>$version</string>
<key>CFBundleVersion</key><string>$version</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>14.4</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
codesign -s - -f "$app"
