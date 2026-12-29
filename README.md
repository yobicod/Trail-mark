# Trail-mark

Trailmark is a local-first productivity companion for macOS 26 and later. Plan your day, run a focus session from the main window or menu bar, and connect tasks and habits to milestones in Atlas. Journal keeps a history of your work and reflections.

![Trailmark alpine panorama](Sources/Trailmark/Artwork/AlpinePanorama.png)

## Run locally

Use full Xcode with the macOS 26 SDK or later and Swift 6.2 or later. Open `Trailmark.xcodeproj`, choose the Trailmark scheme and My Mac, then press Command-R.

To build and open a standalone app from the repository root, run

```sh
zsh build-app.sh
open Trailmark.app
```

## Test

```sh
xcodebuild test -project Trailmark.xcodeproj -scheme Trailmark -destination 'platform=macOS' -parallel-testing-enabled NO
```

The scheme runs unit and UI tests. macOS may request local authentication to enable XCTest UI automation.

## Data

Trailmark uses SwiftData locally. To preserve existing installations, it keeps the original store at `~/Library/Application Support/Pomo/Pomo.store`. The first import archives the previous JSON file as `Local.json.imported`. Export writes a JSON snapshot. The app has no restore interface.

See the [product requirements](macOS%20Productivity%20Companion%20PRD.md) for the proposed product scope.
