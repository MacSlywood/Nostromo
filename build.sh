#!/bin/bash
set -e
cd "$(dirname "$0")"
APP="Nostromo.app"
mkdir -p "$APP/Contents/MacOS"
swiftc -parse-as-library -O -target arm64-apple-macos13.0 App.swift -o "$APP/Contents/MacOS/Nostromo"
mkdir -p "$APP/Contents/Resources" icone.iconset
for n in 16 32 128 256 512; do
  sips -z $n $n icone.png --out icone.iconset/icon_${n}x${n}.png >/dev/null
  sips -z $((n*2)) $((n*2)) icone.png --out icone.iconset/icon_${n}x${n}@2x.png >/dev/null
done
iconutil -c icns icone.iconset -o "$APP/Contents/Resources/icone.icns"
rm -r icone.iconset
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Nostromo</string>
<key>CFBundleIdentifier</key><string>local.nostromo.reglages</string>
<key>CFBundleName</key><string>Nostromo</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleIconFile</key><string>icone</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$APP"
echo "Terminé : déplacez Nostromo.app dans Applications."
