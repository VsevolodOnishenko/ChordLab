import XCTest

@MainActor
final class UXClarityUITests: ChordLabUITestCase {
    private let hint = "Tap a chord to hear it and see where it can go"

    /// Any element whose label contains the text (legend rows may merge into one label).
    private func text(_ part: String) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", part)).firstMatch
    }

    private func openLegendAndCheck(file: StaticString = #filePath, line: UInt = #line) {
        let button = app.buttons["How to read"]
        XCTAssertTrue(button.waitForExistence(timeout: 3), file: file, line: line)
        button.tap()
        XCTAssertTrue(app.navigationBars["How to read"].waitForExistence(timeout: 3), file: file, line: line)
        // Section titles exist only in the legend; "Tonic" alone would also match the key picker behind the sheet.
        for part in ["Chord roles", "Roman numerals", "Transitions", "Mood", "Calm"] {
            XCTAssertTrue(text(part).exists, "Legend lacks \(part)", file: file, line: line)
        }
        app.buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["How to read"].waitForNonExistence(timeout: 3), file: file, line: line)
    }

    // The chords screen has no "tap a chord" hint, before or after choosing a chord
    func testChordsScreenHasNoHint() {
        tab("Chords").tap()
        XCTAssertTrue(card("I").waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts[hint].exists)
        card("I").tap()
        XCTAssertFalse(app.staticTexts[hint].exists)
    }

    // Criterion 1: weak transition is called calm
    func testWeakTransitionIsCalledCalm() {
        tab("Chords").tap()
        card("I").tap()
        let label = card("iii").label
        XCTAssertTrue(label.contains("Calm transition"), label)
        XCTAssertFalse(label.contains("Weak transition"), label)
    }

    // Criterion 2: legend on the Chords tab
    func testLegendOpensFromChords() {
        tab("Chords").tap()
        openLegendAndCheck()
    }

    // Criterion 2: legend on the Sequencer tab
    func testLegendOpensFromSequencer() {
        tab("Sequencer").tap()
        openLegendAndCheck()
    }

    // Criterion 5: accessibility size puts chord cards in one column
    func testLargeFontUsesOneColumn() {
        launch(arguments: english + silent + reset
            + ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"])
        tab("Chords").tap()
        XCTAssertTrue(card("I").waitForExistence(timeout: 3))
        for _ in 0..<3 where !card("ii").isHittable { app.swipeUp() }
        XCTAssertEqual(card("I").frame.minX, card("ii").frame.minX, accuracy: 1)
    }

    // Criterion 5: regular size keeps two columns
    func testRegularFontUsesTwoColumns() {
        tab("Chords").tap()
        XCTAssertTrue(card("I").waitForExistence(timeout: 3))
        XCTAssertNotEqual(card("I").frame.minX, card("ii").frame.minX, accuracy: 1)
    }
}
