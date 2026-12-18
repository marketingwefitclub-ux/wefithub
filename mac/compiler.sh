#!/bin/bash
# Fabrique dist/WefitHub-Mac.dmg (Mac Intel et Apple Silicon, macOS 11 ou plus).
set -euo pipefail
cd "$(dirname "$0")/.."

APP="dist/mac/Couleurs Wefit.app"
rm -rf dist/mac dist/temp
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" dist/temp/icone.iconset

for puce in arm64 x86_64; do
  swiftc -O -swift-version 5 -target "$puce-apple-macos11.0" mac/main.swift -o "dist/temp/app-$puce"
done
lipo -create dist/temp/app-arm64 dist/temp/app-x86_64 -output "$APP/Contents/MacOS/CouleursWefit"

for n in logo formes sourire; do
  cp "app/svg/$n.svg" "app/apercus/$n.png" "$APP/Contents/Resources/"
done

for t in 16 32 128 256 512; do
  sips -z $t $t mac/icone-1024.png --out "dist/temp/icone.iconset/icon_${t}x${t}.png" > /dev/null
  sips -z $((t * 2)) $((t * 2)) mac/icone-1024.png --out "dist/temp/icone.iconset/icon_${t}x${t}@2x.png" > /dev/null
done
iconutil -c icns dist/temp/icone.iconset -o "$APP/Contents/Resources/icone.icns"

cat > "$APP/Contents/Info.plist" <<'FIN'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Couleurs Wefit</string>
  <key>CFBundleDisplayName</key><string>Couleurs Wefit</string>
  <key>CFBundleIdentifier</key><string>club.wefit.couleurs</string>
  <key>CFBundleExecutable</key><string>CouleursWefit</string>
  <key>CFBundleIconFile</key><string>icone</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleDevelopmentRegion</key><string>fr</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>11.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
FIN
plutil -lint "$APP/Contents/Info.plist"

# Signature locale, necessaire pour demarrer sur Apple Silicon.
# Elle ne remplace pas une signature Apple Developer.
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

# Le .dmg montre l'app a cote du dossier Applications.
ln -s /Applications dist/mac/Applications
for essai in 1 2 3; do
  if hdiutil create -volname "Couleurs Wefit" -srcfolder dist/mac -format UDZO -ov dist/WefitHub-Mac.dmg; then break; fi
  if [ "$essai" = 3 ]; then exit 1; fi
  sleep 5
done
echo "Image disque creee."
