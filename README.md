# Trailmark

Trailmark is a native, local-first productivity companion for macOS 26 and later. Plan your day, focus on what matters, and look back on your progress. Your records stay on your Mac, and the core features work offline without an account.

## Screenshots

**Today** combines your daily plan, habits, and focus timer.

![Today screen with a sample task and focus timer](docs/screenshots/today.jpg)

**Focus** gives you a dedicated space for a session.

![Focus screen with the Pomodoro timer](docs/screenshots/focus.jpg)

**Journal** shows your activity trends and history.

![Journal screen with a sample focus time graph](docs/screenshots/journal.jpg)

The screenshots use sample data.

## Get started

1. On **Today**, add a task or enter an optional intention. You can also start without either.
2. Choose a focus mode and select **Start focus**. Pause, resume, extend a timed session, or finish whenever you need to.
3. Save an optional reflection, take a break, or continue working. Task and milestone completion are separate choices.
4. Open **Journal** to review your history and activity trends.

Today’s time budget compares your task estimates with the time you have available. It does not change the timer.

## Features

- **Focus** offers Pomodoro, Deep Work, Momentum, and open-ended Flow. Start and control sessions from the app or the menu bar. Timer durations, sounds, and notifications are available in Settings.
- **Tasks & Habits** keeps tasks, routines, and your Inbox together. Schedule or archive tasks, check off habits, and turn captured ideas into tasks or notes.
- **Journeys** connects goals with milestones and related work.
- **Journal** brings completed sessions, habit check-ins, reflections, and accomplishments together. Correct a session’s recorded time when needed.
- **Activity trends** charts focus time, focus sessions, completed tasks, habit check-ins, and milestones over 7 days, 30 days, or all time. Point at a bar, or focus the graph and use the arrow keys to inspect values. The selected period filters the graph only. Focus sessions count on their start date, and breaks are excluded.

## Keyboard shortcuts

| Shortcut | Action |
| --- | --- |
| Shift-Command-R | Start or resume focus |
| Shift-Command-I | Add an idea to Inbox |
| Command-comma | Open Settings |

## Build and run

Trailmark requires macOS 26 or later, full Xcode with the macOS 26 SDK or later, and Swift 6.2 or later.

Open `Trailmark.xcodeproj`, choose the Trailmark scheme and My Mac, and press Command-R. To build and open a standalone app from the repository root, run

```sh
zsh build-app.sh
open Trailmark.app
```

To install Trailmark, build it with the command above, then drag `Trailmark.app` from the repository folder into **Applications** in Finder. You can also run it directly from the repository folder.

To uninstall Trailmark, quit it with **Command-Q**, then move `Trailmark.app` from **Applications** to the Trash. If you ran it from the repository folder, move that copy to the Trash instead. Removing the app leaves your local records on your Mac.

## Test

Run the unit and UI test suite with

```sh
xcodebuild test -project Trailmark.xcodeproj -scheme Trailmark -destination 'platform=macOS' -parallel-testing-enabled NO
```

For a quick unit test, run `swift test`. macOS may request local authentication to enable XCTest UI automation. Tests use temporary stores rather than your personal records.

## Your data

Trailmark stores its data locally with SwiftData at `~/Library/Application Support/Pomo/Pomo.store`. The original path preserves data from existing installations. On first import, the previous JSON file is archived as `Local.json.imported`.

To save a copy of your records, choose **More options → Export data as JSON** in the main window. Trailmark does not currently have an import or restore interface.

To remove your local records and legacy archive when uninstalling, quit Trailmark, open **Finder → Go → Go to Folder**, enter `~/Library/Application Support/Pomo`, and move the `Pomo` folder to the Trash. This permanently deletes the local database and archived JSON files. JSON exports saved elsewhere are separate and must be deleted separately.

To delete an individual record, use its **… → Delete** menu or the trash button in Journal. Linked records remain. To delete all records, finish or discard any active timer, close the editor, and choose **Settings → Local data → Delete all records**. Review the confirmation before deleting. This permanently removes local records, including plans and journal history. Settings, exports, and archived JSON files remain on disk.

The [product requirements](macOS%20Productivity%20Companion%20PRD.md) describe the broader proposed scope.
