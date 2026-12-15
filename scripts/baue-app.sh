#!/bin/bash
# Baut Pixelschieber.app (Universal: Apple-Silicon + Intel) in den Ordner build/.
# Aufruf im Projektordner:  ./scripts/baue-app.sh
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${VERSION:-1.2.0}"
APP="build/Pixelschieber.app"

echo "▶ Kompiliere (Release, arm64 + x86_64) …"
swift build -c release --arch arm64 --arch x86_64
BIN="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)/Pixelschieber"

echo "▶ Erstelle $APP …"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/Pixelschieber"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>Pixelschieber</string>
    <key>CFBundleDisplayName</key><string>Pixelschieber</string>
    <key>CFBundleIdentifier</key><string>de.pixelschieber.app</string>
    <key>CFBundleExecutable</key><string>Pixelschieber</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>${VERSION}</string>
    <key>CFBundleVersion</key><string>${VERSION}</string>
    <key>CFBundleDevelopmentRegion</key><string>de</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.puzzle-games</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
PLIST

# Programmsymbol aus der Spielfigur erzeugen (Pixelbild, scharf vergrößert)
if "$APP/Contents/MacOS/Pixelschieber" --symbol build/symbol.png >/dev/null 2>&1 && [ -f build/symbol.png ]; then
    ICONSET="build/Pixelschieber.iconset"
    rm -rf "$ICONSET"; mkdir -p "$ICONSET"
    for g in 16 32 128 256 512; do
        sips -z $g $g build/symbol.png --out "$ICONSET/icon_${g}x${g}.png" >/dev/null
        sips -z $((g*2)) $((g*2)) build/symbol.png --out "$ICONSET/icon_${g}x${g}@2x.png" >/dev/null
    done
    iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
    /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "$APP/Contents/Info.plist"
fi

echo "▶ Signiere (ad hoc, nur für diesen Mac) …"
codesign --force --deep --sign - "$APP"

echo "✔ Fertig: $APP"
echo "  Starten:  open \"$APP\"   – oder in den Programme-Ordner ziehen."
