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
cp "Sources/Trailmark/Artwork/AppIcon.icns" "$app/Contents/Resources/AppIcon.icns"
cp Trailmark-Info.plist "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify "$app"
