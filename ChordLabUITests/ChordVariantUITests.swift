import XCTest

@MainActor
final class ChordVariantUITests: ChordLabUITestCase {
    var keyboard: XCUIElement { app.otherElements["Keyboard"] }

    // Criteria 7, 8, 9
    func testVariantSelectionSurvivesRelativeKey() {
        changedKey = true
        restoreKey()

        let variant = app.buttons["G7"]
        XCTAssertTrue(variant.waitForExistence(timeout: 3))
        variant.tap()
        XCTAssertTrue(variant.isSelected)
        XCTAssertEqual(keyboard.value as? String, "G B D F")
        XCTAssertTrue(card("V").isSelected)

        // The card goes back to the triad.
        card("V").tap()
        XCTAssertFalse(app.buttons["G7"].isSelected)
        XCTAssertEqual(keyboard.value as? String, "G B D")
        app.buttons["G7"].tap()

        app.navigationBars["C major"].buttons["A minor"].tap()
        XCTAssertTrue(app.navigationBars["A minor"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["G7"].isSelected)
        XCTAssertEqual(keyboard.value as? String, "G B D F")
    }
}
