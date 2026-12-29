import XCTest

final class TrailmarkUITests: XCTestCase {
    @MainActor func testFocusFromToday() {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing"]
        app.launch()
        let start = app.buttons.matching(NSPredicate(format:"label BEGINSWITH 'Start Focus'")).firstMatch
        XCTAssertTrue(start.waitForExistence(timeout:5))
        start.click()
        app.buttons["Pause"].click()
        app.buttons["Resume"].click()
        app.buttons["Finish"].click()
        XCTAssertTrue(app.buttons["Save reflection"].exists)
        app.buttons["Skip"].click()
        XCTAssertTrue(start.waitForExistence(timeout:3))
    }
}
