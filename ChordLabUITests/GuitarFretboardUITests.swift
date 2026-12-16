import XCTest

@MainActor
final class GuitarFretboardUITests: ChordLabUITestCase {
    var fretboard: XCUIElement { app.otherElements["Fretboard"] }
    var keyboard: XCUIElement { app.otherElements["Keyboard"] }

    func selectGuitar() {
        tab("Settings").tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Instrument, '")).firstMatch.tap()
        app.buttons["Guitar"].tap()
        tab("Chords").tap()
    }

    // Criteria 1, 3, 4, 7
    func testFingeringsFollowChordAndVariant() {
        changedKey = true
        changedSettings = true
        restoreKey()
        selectGuitar()

        XCTAssertTrue(fretboard.waitForExistence(timeout: 3))
        XCTAssertFalse(keyboard.exists)

        card("I").tap()
        XCTAssertEqual(fretboard.value as? String, "x32010, 1 of 5")

        app.buttons["Next fingering"].tap()
        XCTAssertEqual(fretboard.value as? String, "x32013, 2 of 5")

        // A new variant goes back to the first fingering.
        app.buttons["Cmaj7"].tap()
        XCTAssertEqual(fretboard.value as? String, "x32000, 1 of 5")

        card("IV").tap()
        XCTAssertEqual(fretboard.value as? String, "133211, 1 of 5")
    }

    // Criterion 1 (the choice is stored)
    func testGuitarSurvivesRelaunch() {
        changedSettings = true
        selectGuitar()
        launch(arguments: english + silent)
        tab("Chords").tap()
        XCTAssertTrue(fretboard.waitForExistence(timeout: 3))
        XCTAssertFalse(keyboard.exists)
    }
}
