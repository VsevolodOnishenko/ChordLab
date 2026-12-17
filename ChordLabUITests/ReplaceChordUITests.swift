import XCTest

@MainActor
final class ReplaceChordUITests: ChordLabUITestCase {
    override func setUp() async throws {
        try await super.setUp()
        tab("Sequencer").tap()
    }

    private var grid: XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Progression'")).firstMatch
    }

    private func button(_ label: String) -> XCUIElement {
        let element = app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
        for _ in 0..<3 where !element.exists || !element.isHittable { app.swipeUp() }
        return element
    }

    private func circle(_ name: String) -> XCUIElement { button(name) }

    /// A filled grid cell, e.g. `cell(2, "G")`.
    private func cell(_ number: Int, _ name: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@", "Chord \(number), \(name)")).firstMatch
    }

    private func progression(_ value: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(grid.waitForExistence(timeout: 3), file: file, line: line)
        XCTAssertEqual(grid.value as? String, value, file: file, line: line)
    }

    /// Builds C G Am: C from the circle, then G and Am from the suggestions.
    private func buildCGAm() {
        circle("C").tap()
        button("G, tension").tap()
        button("Am, darker").tap()
        progression("C G Am")
    }

    func testReplaceMiddleChordFromCircle() {
        buildCGAm()
        cell(2, "G").tap()
        XCTAssertTrue(app.staticTexts["Replace G"].waitForExistence(timeout: 3))
        XCTAssertTrue(cell(2, "G").isSelected)

        circle("F").tap()
        progression("C F Am")
        XCTAssertFalse(app.staticTexts["Replace G"].exists)
        XCTAssertFalse(cell(2, "F").isSelected)
    }

    func testTappingSelectedCellAgainDeselects() {
        buildCGAm()
        cell(2, "G").tap()
        XCTAssertTrue(app.staticTexts["Replace G"].waitForExistence(timeout: 3))

        cell(2, "G").tap()
        XCTAssertFalse(app.staticTexts["Replace G"].exists)
        XCTAssertFalse(cell(2, "G").isSelected)
        progression("C G Am")
    }

    func testTappingAnotherCellMovesSelection() {
        buildCGAm()
        cell(2, "G").tap()
        XCTAssertTrue(app.staticTexts["Replace G"].waitForExistence(timeout: 3))
        cell(3, "Am").tap()
        XCTAssertTrue(app.staticTexts["Replace Am"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["Replace G"].exists)
        XCTAssertTrue(cell(3, "Am").isSelected)
        XCTAssertFalse(cell(2, "G").isSelected)
    }

    func testDeleteChordShiftsTheRest() {
        buildCGAm()
        cell(2, "G").tap()
        app.buttons["Delete chord"].tap()
        progression("C Am")
        XCTAssertFalse(app.buttons["Delete chord"].exists)
    }

    func testReplaceInFullProgression() {
        for _ in 0..<8 { circle("C").tap() }
        XCTAssertTrue(app.staticTexts["The progression is full"].waitForExistence(timeout: 3))

        cell(1, "C").tap()
        XCTAssertTrue(app.staticTexts["Replace C"].waitForExistence(timeout: 3))
        XCTAssertTrue(circle("G").isEnabled)
        circle("G").tap()
        progression("G C C C C C C C")
    }

    func testReplaceFromSuggestionRow() {
        buildCGAm()
        cell(3, "Am").tap()
        XCTAssertTrue(app.staticTexts["Replace Am"].waitForExistence(timeout: 3))
        // Suggestions come from the previous chord, G.
        button("Em, darker").tap()
        progression("C G Em")
        XCTAssertFalse(app.staticTexts["Replace Am"].exists)
    }

    func testRemoveLastClearsSelection() {
        buildCGAm()
        cell(2, "G").tap()
        app.buttons["Remove last chord"].tap()
        progression("C G")
        XCTAssertFalse(app.staticTexts["Replace G"].exists)
        XCTAssertFalse(app.staticTexts["Replace Am"].exists)
    }
}
