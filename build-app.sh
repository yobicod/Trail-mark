#!/bin/zsh
set -eu
cd "${0:A:h}"
if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app/Contents/Developer ]]; then
    export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
swift build
app="$PWD/Trailmark.app"
mkdir -p "$app/Contents/MacOS"
bin="$(swift build --show-bin-path)"
cp "$bin/Trailmark" "$app/Contents/MacOS/Trailmark"
mkdir -p "$app/Contents/Resources"
ditto "$bin/Trailmark_Trailmark.bundle" "$app/Contents/Resources/Trailmark_Trailmark.bundle"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Trailmark</string>
<key>CFBundleExecutable</key><string>Trailmark</string>
<key>CFBundleIdentifier</key><string>local.pomo.companion</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>0.1</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
</dict></plist>
PLIST
codesign --force --sign - "$app"
codesign --verify "$app"
