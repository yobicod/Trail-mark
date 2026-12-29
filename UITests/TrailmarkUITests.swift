import XCTest

@MainActor
final class TrailmarkUITests: XCTestCase {
    private func launch() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing"]
        app.launch()
        app.activate()
        XCTAssertTrue(app.buttons["Start focus"].waitForExistence(timeout: 5))
        return app
    }

    private func create(_ app: XCUIApplication, _ action: String, _ title: String) {
        app.buttons[action].click()
        let field = app.textFields["editor.title"]
        XCTAssertTrue(field.waitForExistence(timeout: 3))
        field.click()
        field.typeText(title)
        app.buttons["Save"].click()
        XCTAssertTrue(field.waitForNonExistence(timeout: 3))
    }

    func testFocusFromToday() {
        let app = launch()
        app.buttons["Start focus"].click()
        app.buttons["Pause"].click()
        app.buttons["+5 min"].click()
        app.buttons["Resume"].click()
        app.buttons["Finish"].click()
        XCTAssertTrue(app.buttons["Save reflection"].exists)
        app.buttons["Skip"].click()
        XCTAssertTrue(app.buttons["Start focus"].waitForExistence(timeout: 3))
    }

    func testPlanFocusAndReflect() {
        let app = launch()
        create(app, "Add task", "Draft project brief")
        create(app, "Add habit", "Evening walk")
        app.buttons["Complete Evening walk"].click()
        XCTAssertTrue(app.buttons["Reopen Evening walk"].exists)
        app.buttons["Draft project brief"].click()
        XCTAssertTrue(app.buttons["Unlink task"].exists)
        app.buttons["Start focus"].click()
        create(app, "Add to Inbox", "Read tomorrow")
        app.buttons["Finish"].click()
        let draft = app.textFields["reflection.draft"]
        draft.click()
        draft.typeText("Finished the outline")
        app.buttons["Save reflection"].click()
        XCTAssertTrue(app.descendants(matching: .any)["reflection.saved"].waitForExistence(timeout: 3))
        app.buttons["Take a break"].click()
        XCTAssertTrue(app.buttons["Finish"].waitForExistence(timeout: 4), app.debugDescription)
        app.buttons["Finish"].click()
        app.buttons["Continue working"].click()
        app.buttons["Finish"].click()
        app.buttons["Skip"].click()
        XCTAssertTrue(app.buttons["Complete Draft project brief"].exists)
        app.buttons["nav.Activities"].click()
        app.radioButtons["Inbox"].click()
        XCTAssertTrue(app.buttons["Read tomorrow"].exists)
        app.buttons["nav.Journal"].click()
        XCTAssertTrue(app.buttons["Finished the outline"].exists)
    }

    func testJourneyAndJournal() {
        let app = launch()
        app.buttons["nav.Atlas"].click()
        create(app, "New journey", "Learn guitar")
        create(app, "Add milestone", "First song")
        app.buttons["Complete First song"].click()
        app.buttons["Skip"].click()
        XCTAssertTrue(app.buttons["Reopen First song"].exists)
        XCTAssertTrue(app.buttons["Complete Learn guitar"].exists)
        app.buttons["nav.Journal"].click()
        create(app, "Record accomplishment", "Learned three chords")
        XCTAssertTrue(app.buttons["Learned three chords"].exists)
        XCTAssertTrue(app.buttons["Reopen First song"].exists)
    }

    func testInboxToTask() {
        let app = launch()
        create(app, "Add to Inbox", "Read book")
        app.buttons["View Inbox"].click()
        app.buttons["Read book"].click()
        let task = app.radioButtons["Task"]
        XCTAssertTrue(task.waitForExistence(timeout: 3), app.debugDescription)
        task.click()
        let estimate = app.textFields["editor.estimate"]
        estimate.click()
        estimate.typeKey("a", modifierFlags: .command)
        estimate.typeText("15")
        app.buttons["Save"].click()
        app.radioButtons["Tasks"].click()
        XCTAssertTrue(app.buttons["Read book"].exists)
        app.descendants(matching: .any)["row.options"].firstMatch.click()
        app.menuItems["Plan today"].click()
        app.buttons["nav.Today"].click()
        XCTAssertTrue(app.buttons["Read book"].exists)
        app.buttons["Complete Read book"].click()
        app.buttons["Skip"].click()
        app.buttons["nav.Journal"].click()
        app.buttons["Reopen Read book"].click()
        app.buttons["nav.Today"].click()
        XCTAssertTrue(app.buttons["Complete Read book"].exists)
    }

    func testMenuBarSession() {
        let app = launch()
        let status = app.statusItems.firstMatch
        XCTAssertTrue(status.waitForExistence(timeout: 3), app.debugDescription)
        status.click()
        app.menuItems["Start Flow · Open-ended"].click()
        XCTAssertTrue(app.buttons["Open Focus"].waitForExistence(timeout: 3))
        status.click()
        app.menuItems["Pause"].click()
        app.buttons["Open Focus"].click()
        XCTAssertTrue(app.buttons["Resume"].exists)
        app.buttons["Resume"].click()
        status.click()
        app.menuItems["Finish"].click()
        XCTAssertTrue(app.buttons["Save reflection"].waitForExistence(timeout: 3))
    }

    func testReschedulingAndArchive() {
        let app = launch()
        create(app, "Add task", "Read")
        let options = app.descendants(matching: .any)["row.options"].firstMatch
        options.click()
        app.menuItems["Defer until tomorrow"].click()
        XCTAssertFalse(app.buttons["Read"].exists)
        app.buttons["nav.Activities"].click()
        XCTAssertTrue(app.buttons["Read"].exists)
        options.click()
        app.menuItems["Archive"].click()
        XCTAssertFalse(app.buttons["Read"].exists)
        app.descendants(matching: .any)["Show archived tasks"].firstMatch.click()
        options.click()
        app.menuItems["Unarchive"].click()
        XCTAssertTrue(app.buttons["Read"].exists)
    }

    func testTimeCorrection() {
        let app = launch()
        app.buttons["Start focus"].click()
        app.buttons["Finish"].click()
        app.buttons["Skip"].click()
        app.buttons["nav.Journal"].click()
        app.buttons["Edit time"].click()
        let field = app.textFields["editor.seconds"]
        XCTAssertTrue(field.waitForExistence(timeout: 3))
        field.click()
        field.typeKey("a", modifierFlags: .command)
        field.typeText("120")
        app.buttons["Save"].click()
        XCTAssertTrue(field.waitForNonExistence(timeout: 3))
        app.buttons["Edit time"].click()
        XCTAssertTrue(field.waitForExistence(timeout: 3))
        XCTAssertEqual(field.value as? String, "120")
        app.buttons["Cancel"].click()
    }

    func testGraphAndDeleteSession() {
        let app = launch()
        app.buttons["Start focus"].click()
        app.buttons["Finish"].click()
        app.buttons["Skip"].click()
        app.buttons["nav.Journal"].click()
        let total = app.staticTexts["graph.total"]
        XCTAssertTrue(total.waitForExistence(timeout: 3), app.debugDescription)
        app.radioButtons["30 days"].click()
        app.radioButtons["All time"].click()
        app.descendants(matching: .any)["graph.metric"].firstMatch.click()
        app.menuItems["Focus sessions"].click()
        XCTAssertEqual(total.value as? String, "1")
        let trash = app.buttons["Delete Pomodoro"]
        trash.click()
        app.buttons["Cancel"].click()
        XCTAssertTrue(total.exists)
        trash.click()
        app.buttons["Delete"].click()
        XCTAssertTrue(total.waitForNonExistence(timeout: 3))
        XCTAssertFalse(trash.exists)
    }

    func testDeleteAllRecords() {
        let app = launch()
        create(app, "Add task", "Temporary test task")
        app.typeKey(",", modifierFlags: .command)
        let clear = app.buttons["data.deleteAll"]
        XCTAssertTrue(clear.waitForExistence(timeout: 3), app.debugDescription)
        clear.click()
        app.buttons["Cancel"].click()
        XCTAssertTrue(app.buttons["Temporary test task"].exists)
        clear.click()
        app.buttons["Delete all records"].click()
        XCTAssertTrue(app.buttons["Temporary test task"].waitForNonExistence(timeout: 3))
        XCTAssertFalse(clear.isEnabled)
    }
}
