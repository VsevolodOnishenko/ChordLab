import XCTest

@MainActor
final class SecondaryDominantUITests: ChordLabUITestCase {
    var keyboard: XCUIElement { app.otherElements["Keyboard"] }

    func launchPro() {
        launch(arguments: english + silent + reset + ["-isPro", "YES"])
    }

    func testLockedCardOpensProSheet() {
        let dominant = card("V7/vi")
        XCTAssertTrue(dominant.waitForExistence(timeout: 3))
        XCTAssertEqual(dominant.value as? String, "Pro")

        dominant.tap()
        XCTAssertTrue(app.navigationBars["Pro"].waitForExistence(timeout: 3))

        app.buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["C major"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.navigationBars["Pro"].exists)
        XCTAssertFalse(card("V7/vi").isSelected)
        XCTAssertEqual(keyboard.value as? String, "No chord selected")
    }

    func testProCardSelectsAndSwitchesWithDiatonicCard() {
        launchPro()
        let dominant = card("V7/vi")
        XCTAssertTrue(dominant.waitForExistence(timeout: 3))
        XCTAssertNotEqual(dominant.value as? String, "Pro")

        dominant.tap()
        XCTAssertTrue(dominant.isSelected)
        XCTAssertEqual(keyboard.value as? String, "E G# B D")
        XCTAssertFalse(app.navigationBars["Pro"].exists)

        card("I").tap()
        XCTAssertTrue(card("I").isSelected)
        XCTAssertFalse(card("V7/vi").isSelected)

        card("V7/vi").tap()
        XCTAssertTrue(card("V7/vi").isSelected)
        XCTAssertFalse(card("I").isSelected)

        card("V7/vi").tap()
        XCTAssertFalse(card("V7/vi").isSelected)
    }

    func testNoDominantOfTheTonicInCMajor() {
        XCTAssertTrue(card("V7/ii").waitForExistence(timeout: 3))
        XCTAssertFalse(card("V7/I").exists)
    }
}
