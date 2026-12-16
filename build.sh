#!/bin/bash
# Builds KeynoteWebpage.app next to this script. Needs Xcode or the Command Line Tools (xcode-select --install).
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP="KeynoteWebpage.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp .build/release/KeynoteWebpage "$APP/Contents/MacOS/KeynoteWebpage"

# Translations: one <language>.lproj folder per language
cp -R Localization/*.lproj "$APP/Contents/Resources/"

# Menu-bar icon (template image, 1x and 2x)
cp Icon/MenuBarIcon.png Icon/MenuBarIcon@2x.png "$APP/Contents/Resources/"

# App icon: build AppIcon.icns from the 1024 px PNG
ICONSET="$(mktemp -d)/AppIcon.iconset"
mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
  sips -z $size $size Icon/AppIcon-1024.png --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z $double $double Icon/AppIcon-1024.png --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>                 <string>KeynoteWebpage</string>
    <key>CFBundleDisplayName</key>          <string>KeynoteWebpage</string>
    <key>CFBundleIdentifier</key>           <string>local.escalab.keynotewebpage</string>
    <key>CFBundleExecutable</key>           <string>KeynoteWebpage</string>
    <key>CFBundlePackageType</key>          <string>APPL</string>
    <key>CFBundleIconFile</key>             <string>AppIcon</string>
    <key>CFBundleDevelopmentRegion</key>    <string>en</string>
    <key>CFBundleLocalizations</key>
    <array>
LANGS_PLACEHOLDER
    </array>
    <key>CFBundleShortVersionString</key>   <string>0.1</string>
    <key>CFBundleVersion</key>              <string>1</string>
    <key>LSMinimumSystemVersion</key>       <string>13.0</string>
    <key>LSUIElement</key>                  <true/>
    <key>NSAppleEventsUsageDescription</key>
    <string>KeynoteWebpage watches which Keynote slide is playing so it can show live web pages on it.</string>
    <key>NSAppTransportSecurity</key>
    <dict><key>NSAllowsArbitraryLoads</key><true/></dict>
</dict>
</plist>
PLIST

# List every language in Localization/ in the Info.plist
LANGS=""
for d in Localization/*.lproj; do
  LANGS+="        <string>$(basename "$d" .lproj)</string>"$'\n'
done
python3 - "$APP/Contents/Info.plist" "$LANGS" <<'PY'
import sys
path, langs = sys.argv[1], sys.argv[2].rstrip("\n")
s = open(path).read().replace("LANGS_PLACEHOLDER", langs)
open(path, "w").write(s)
PY

# Ad-hoc signature so macOS remembers the Automation permission between launches.
codesign --force --deep --sign - "$APP"

echo "Built $(pwd)/$APP"
echo "Run it with:  open \"$APP\"   (or drag it to /Applications)"
