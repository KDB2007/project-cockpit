#!/bin/sh
# Build "Project Cockpit.app" and a DMG of it in dist/.
set -eu
cd "$(dirname "$0")/.."

BLOOD=${BLOOD:-$(command -v blood || echo "$HOME/.blood/bin/blood")}
NAME="Project Cockpit"
VERSION=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
APP="dist/$NAME.app"
DMG="dist/ProjectCockpit-$VERSION.dmg"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

rm -rf "$APP" "$DMG"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/fonts"

"$BLOOD" build cockpit.main --release -o "$WORK/cockpit"
cp "$WORK/cockpit" "$APP/Contents/MacOS/cockpit-bin"
clang -O2 -mmacosx-version-min=15.0 -o "$APP/Contents/MacOS/cockpit" packaging/launcher.c
cp fonts/*.ttf fonts/OFL.txt "$APP/Contents/Resources/fonts/"

python3 packaging/make_icon.py "$WORK/icon.png"
mkdir "$WORK/icon.iconset"
for size in 16 32 128 256 512; do
    sips -z $size $size "$WORK/icon.png" --out "$WORK/icon.iconset/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    sips -z $double $double "$WORK/icon.png" --out "$WORK/icon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$WORK/icon.iconset" -o "$APP/Contents/Resources/icon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>$NAME</string>
    <key>CFBundleDisplayName</key><string>$NAME</string>
    <key>CFBundleIdentifier</key><string>io.github.kdb2007.project-cockpit</string>
    <key>CFBundleExecutable</key><string>cockpit</string>
    <key>CFBundleIconFile</key><string>icon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>$VERSION</string>
    <key>LSMinimumSystemVersion</key><string>15.0</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.developer-tools</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSAppleEventsUsageDescription</key><string>Project Cockpit uses Terminal to run your project commands.</string>
    <key>NSDownloadsFolderUsageDescription</key><string>Project Cockpit looks for your projects here.</string>
    <key>NSDocumentsFolderUsageDescription</key><string>Project Cockpit looks for your projects here.</string>
    <key>NSDesktopFolderUsageDescription</key><string>Project Cockpit looks for your projects here.</string>
</dict>
</plist>
PLIST

plutil -lint "$APP/Contents/Info.plist" >/dev/null
codesign --force --sign - "$APP/Contents/MacOS/cockpit-bin"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

mkdir "$WORK/dmg"
cp -R "$APP" "$WORK/dmg/"
ln -s /Applications "$WORK/dmg/Applications"
hdiutil create -quiet -volname "$NAME" -srcfolder "$WORK/dmg" -format UDZO "$DMG"

echo "Built $APP"
echo "Built $DMG"
