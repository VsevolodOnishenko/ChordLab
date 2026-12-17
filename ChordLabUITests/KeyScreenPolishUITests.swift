import XCTest

@MainActor
final class KeyScreenPolishUITests: ChordLabUITestCase {
    private let hint = "Tap a chord to hear it and see where it can go"

    // Criterion 1: a second tap on the selected chord clears the selection
    func testTappingSelectedChordDeselectsIt() {
        tab("Chords").tap()
        XCTAssertTrue(app.staticTexts[hint].waitForExistence(timeout: 3))

        card("I").tap()
        XCTAssertTrue(card("I").isSelected)
        XCTAssertTrue(app.staticTexts[hint].waitForNonExistence(timeout: 3))

        card("I").tap()
        XCTAssertFalse(card("I").isSelected)
        XCTAssertTrue(app.staticTexts[hint].waitForExistence(timeout: 3))
    }

    // Criterion 1: another card still switches the selection
    func testTappingAnotherChordSwitchesSelection() {
        tab("Chords").tap()
        card("I").tap()
        XCTAssertTrue(card("I").isSelected)

        card("V").tap()
        XCTAssertTrue(card("V").isSelected)
        XCTAssertFalse(card("I").isSelected)
        XCTAssertTrue(app.staticTexts[hint].waitForNonExistence(timeout: 3))
    }

    // Criterion 1: after deselecting, the same chord can be selected again
    func testChordCanBeSelectedAgainAfterDeselect() {
        tab("Chords").tap()
        card("I").tap()
        card("I").tap()
        card("I").tap()
        XCTAssertTrue(card("I").isSelected)
        XCTAssertTrue(app.staticTexts[hint].waitForNonExistence(timeout: 3))
    }

    // Criterion 2: the relative key button is in the navigation bar and still switches the key (the hint is not readable from XCUITest)
    func testRelativeKeyButtonSwitchesKey() {
        changedKey = true
        restoreKey()
        let button = app.navigationBars["C major"].buttons["A minor"]
        XCTAssertTrue(button.waitForExistence(timeout: 3))
        XCTAssertEqual(button.label, "A minor")
        button.tap()
        XCTAssertTrue(app.navigationBars["A minor"].waitForExistence(timeout: 3))
    }

    // Criterion 3: the legend ends with a Relative key section
    func testLegendHasRelativeKeySection() {
        tab("Chords").tap()
        app.buttons["How to read"].tap()
        XCTAssertTrue(app.navigationBars["How to read"].waitForExistence(timeout: 3))
        let title = app.staticTexts["Relative key"]
        for _ in 0..<5 where !title.exists { app.swipeUp() }
        XCTAssertTrue(title.exists, "Legend lacks the Relative key section")
    }
}
