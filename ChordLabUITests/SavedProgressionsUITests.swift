import XCTest

@MainActor
final class SavedProgressionsUITests: ChordLabUITestCase {
    override func setUp() async throws {
        try await super.setUp()
        tab("Sequencer").tap()
    }

    /// The progression grid is a single element labelled "Progression".
    private var grid: XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Progression'")).firstMatch
    }

    /// A button with exactly this label, scrolled into view.
    private func button(_ label: String) -> XCUIElement {
        let element = app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
        for _ in 0..<3 where !element.exists || !element.isHittable { app.swipeUp() }
        return element
    }

    private func progression(_ value: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(grid.waitForExistence(timeout: 3), file: file, line: line)
        XCTAssertEqual(grid.value as? String, value, file: file, line: line)
    }

    private var saveButton: XCUIElement { app.buttons["Save progression"] }
    private var listButton: XCUIElement { app.buttons["Saved progressions"] }
    private var nameField: XCUIElement { app.alerts.textFields.firstMatch }

    /// Builds C G on the grid.
    private func buildCG() {
        XCTAssertTrue(app.buttons["C"].waitForExistence(timeout: 5))
        button("C").tap()
        button("G, tension").tap()
        progression("C G")
    }

    /// Opens the save alert and confirms it, optionally with a typed name.
    private func save(name: String? = nil, file: StaticString = #filePath, line: UInt = #line) {
        saveButton.tap()
        XCTAssertTrue(nameField.waitForExistence(timeout: 3), file: file, line: line)
        if let name {
            nameField.tap()
            let current = nameField.value as? String ?? ""
            nameField.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count) + name)
        }
        app.alerts.buttons["Save"].tap()
        XCTAssertFalse(app.alerts.firstMatch.waitForExistence(timeout: 1), file: file, line: line)
    }

    private func openList(file: StaticString = #filePath, line: UInt = #line) {
        listButton.tap()
        XCTAssertTrue(app.navigationBars["Saved progressions"].waitForExistence(timeout: 3), file: file, line: line)
    }

    // Criterion 2: Save is disabled for an empty progression, the list button is always active
    func testSaveIsDisabledWhenEmpty() {
        progression("Empty")
        XCTAssertTrue(saveButton.exists)
        XCTAssertFalse(saveButton.isEnabled)
        XCTAssertTrue(listButton.isEnabled)
    }

    // Criterion 3: the name is pre-filled with the chords, the saved row shows chords and key
    func testSaveWithDefaultName() {
        buildCG()
        saveButton.tap()
        XCTAssertTrue(app.alerts["Save progression"].waitForExistence(timeout: 3))
        XCTAssertEqual(nameField.value as? String, "C G")
        XCTAssertTrue(app.alerts.buttons["Cancel"].exists)
        app.alerts.buttons["Save"].tap()
        progression("C G")

        openList()
        let row = app.buttons["C G"]
        XCTAssertTrue(row.waitForExistence(timeout: 3))
        XCTAssertEqual(row.value as? String, "C G, C major")
        XCTAssertTrue(app.buttons["Done"].exists)
    }

    // Criterion 3: Cancel saves nothing
    func testCancelSavesNothing() {
        buildCG()
        saveButton.tap()
        XCTAssertTrue(nameField.waitForExistence(timeout: 3))
        app.alerts.buttons["Cancel"].tap()
        progression("C G")

        openList()
        XCTAssertTrue(app.staticTexts["No saved progressions"].waitForExistence(timeout: 3))
    }

    // Criterion 3: a custom name
    func testSaveWithCustomName() {
        buildCG()
        save(name: "Verse")
        openList()
        XCTAssertTrue(app.buttons["Verse"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.buttons["Verse"].value as? String, "C G, C major")
    }

    // Criterion 3: an empty or blank name falls back to the chords
    func testBlankNameFallsBackToChords() {
        buildCG()
        save(name: "   ")
        openList()
        XCTAssertTrue(app.buttons["C G"].waitForExistence(timeout: 3))
    }

    // Criterion 3: saving twice makes two entries
    func testSavingTwiceCreatesTwoEntries() {
        buildCG()
        save()
        save()
        openList()
        XCTAssertTrue(app.buttons["C G"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.buttons.matching(NSPredicate(format: "label == 'C G'")).count, 2)
    }

    // Criterion 4: tapping a row loads the progression and closes the sheet
    func testLoadingReplacesGridAndClosesSheet() {
        buildCG()
        save()
        app.buttons["Clear progression"].tap()
        progression("Empty")

        openList()
        app.buttons["C G"].tap()
        XCTAssertTrue(app.navigationBars["C major"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.navigationBars["Saved progressions"].exists)
        progression("C G")
    }

    // Criterion 4: loading restores the saved key
    func testLoadingRestoresKey() {
        changedKey = true
        buildCG()
        save()
        app.buttons["minor"].tap()
        XCTAssertTrue(app.navigationBars["C minor"].waitForExistence(timeout: 3))
        progression("Cm Gm")

        openList()
        app.buttons["C G"].tap()
        XCTAssertTrue(app.navigationBars["C major"].waitForExistence(timeout: 3))
        progression("C G")
    }

    // Criterion 4: swipe left and Delete removes the entry
    func testSwipeToDelete() {
        buildCG()
        save()
        openList()
        let row = app.buttons["C G"]
        XCTAssertTrue(row.waitForExistence(timeout: 3))
        row.swipeLeft()
        app.buttons["Delete"].tap()
        XCTAssertTrue(app.staticTexts["No saved progressions"].waitForExistence(timeout: 3))
    }

    // Criterion 4: Done closes the sheet
    func testDoneClosesSheet() {
        openList()
        XCTAssertTrue(app.staticTexts["No saved progressions"].exists)
        app.buttons["Done"].tap()
        XCTAssertTrue(waitForDisappearance(app.navigationBars["Saved progressions"]))
    }

    // Criteria 1, 4: the grid and the list survive a restart
    func testSurvivesRestart() {
        buildCG()
        save()

        launch(arguments: english + silent)
        tab("Sequencer").tap()
        progression("C G")
        openList()
        XCTAssertTrue(app.buttons["C G"].waitForExistence(timeout: 3))
    }

    private func waitForDisappearance(_ element: XCUIElement, timeout: TimeInterval = 3) -> Bool {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        return XCTWaiter().wait(for: [expectation], timeout: timeout) == .completed
    }
}
