# Trailmark

Trailmark is a local-first productivity companion for macOS 26 and later. Plan your day, run a focus session from the main window or menu bar, and link tasks and habits to goals in Journeys. Journal keeps a history of your work and reflections.

![Trailmark alpine panorama](Sources/Trailmark/Artwork/AlpinePanorama.png)

## Using Trailmark

On **Today**, select a planned task or enter an optional intention, then choose **Start focus**. You can start with neither. The time budget compares task estimates with your available time. It never changes the timer.

- **Focus** lets you pause, resume, extend a timed session or finish. Flow counts up. Afterward you can save a reflection, take a break or keep working. Completing a task or milestone is always a separate choice.
- **Tasks & Habits** includes the Inbox. Open a captured idea there to turn it into a task or note.
- **Journeys** shows milestones and linked work.
- **Journal** shows your history and an interactive graph. Choose focus time, focus sessions, completed tasks, habit check-ins or milestones. Switch between **7 days**, **30 days** and **All time**. Point at a bar or focus the graph and use the arrow keys to inspect a value. The period only filters the graph. Finished focus sessions count toward their start date. Breaks are excluded.

Use Shift-Command-R to start or resume and Shift-Command-I to capture an idea in Trailmark. Change timer durations and alerts in Settings (Command-comma). Choose **More options → Export data as JSON** to save a copy of your records.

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

To delete one record, use its **… → Delete** menu or the trash button in Journal. Linked records remain. To clear everything, finish or discard any active timer, close the editor and choose **Settings → Local data → Delete all records**. Review the count before confirming. This permanently removes local records, including plans and journal history. Preferences, exported files and archived JSON files remain. Deletion cannot be undone.

Trailmark uses SwiftData locally. To preserve existing installations, it keeps the original store at `~/Library/Application Support/Pomo/Pomo.store`. The first import archives the previous JSON file as `Local.json.imported`. Export writes a JSON snapshot. The app has no restore interface.

See the [product requirements](macOS%20Productivity%20Companion%20PRD.md) for the proposed product scope.
