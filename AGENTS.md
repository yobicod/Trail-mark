# Trailmark

Trailmark is a native, local-first macOS 26+ app. Read the relevant section of the [PRD](macOS%20Productivity%20Companion%20PRD.md) before changing user-facing behavior. Check the implementation for current scope.

## Code map

- `Sources/Trailmark/App.swift` owns the window, menu bar, settings and app lifecycle.
- `Store.swift` owns SwiftData, JSON migration and shared focus state. Keep both windows and menu commands on the same session controller.
- `Dashboard.swift`, `Activities.swift` and `Focus.swift` contain the five screens and their shared views.
- Keep bundled artwork available in both Swift Package Manager and Xcode builds.

## Behavior to preserve

- Core features work offline without an account. Keep the existing bundle identifier and store path unless a migration is part of the change.
- Exclude sleep and uncertain downtime from focus time. Recover paused and let the user resume or correct the record.
- Record each reflection once. Keep task completion and milestone confirmation independent of time spent.
- Use temporary stores for tests. Never run fixtures against personal data.

## Verification

Run the test command in README.md after behavior changes. Use `swift test` for a quick unit check. After packaging or resource changes, run `zsh build-app.sh` and inspect the affected screens in Trailmark.app.

Keep README.md current when build or usage instructions change. Review staged files before publishing. Exclude local data, credentials, app bundles, build products and Xcode user settings.
