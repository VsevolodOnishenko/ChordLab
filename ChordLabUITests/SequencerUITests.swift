import XCTest

@MainActor
final class SequencerUITests: ChordLabUITestCase {
    override func setUp() async throws {
        try await super.setUp()
        tab("Sequencer").tap()
    }

    /// The progression grid is a single element labelled "Progression".
    private var grid: XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Progression'")).firstMatch
    }

    /// A button with exactly this label (circle chord or suggestion row), scrolled into view.
    private func button(_ label: String) -> XCUIElement {
        let element = app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
        for _ in 0..<3 where !element.exists || !element.isHittable { app.swipeUp() }
        return element
    }

    private func circle(_ name: String) -> XCUIElement { button(name) }

    private func progression(_ value: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(grid.waitForExistence(timeout: 3), file: file, line: line)
        XCTAssertEqual(grid.value as? String, value, file: file, line: line)
    }

    // Criteria 1, 3, 5: empty state
    func testEmptyProgressionAsksForFirstChord() {
        progression("Empty")
        XCTAssertTrue(app.staticTexts["Choose a first chord"].exists)
    }

    // Criteria 4, 5, 8: circle button adds a chord and shows suggestions
    func testCircleChordAddsChordAndShowsSuggestions() {
        circle("C").tap()
        progression("C")
        XCTAssertTrue(button("F, brighter").exists)
        XCTAssertTrue(button("G, tension").exists)
        XCTAssertTrue(button("Am, darker").exists)
    }

    // Criterion 5: suggestion row adds its chord
    func testSuggestionAddsChord() {
        circle("C").tap()
        button("G, tension").tap()
        progression("C G")
        XCTAssertTrue(button("C, resolution").exists)
    }

    // Criterion 6: remove last and clear
    func testRemoveLastAndClear() {
        circle("C").tap()
        button("G, tension").tap()
        progression("C G")

        app.buttons["Remove last chord"].tap()
        progression("C")

        app.buttons["Clear progression"].tap()
        progression("Empty")
        XCTAssertTrue(app.staticTexts["Choose a first chord"].exists)
        XCTAssertFalse(app.buttons["Remove last chord"].isEnabled)
        XCTAssertFalse(app.buttons["Clear progression"].isEnabled)
    }

    // Criterion 2: key change carries the progression over
    func testKeyChangeCarriesProgression() {
        changedKey = true
        circle("C").tap()
        button("G, tension").tap()
        progression("C G")

        app.buttons["minor"].tap()
        XCTAssertTrue(app.navigationBars["C minor"].waitForExistence(timeout: 3))
        progression("Cm Gm")
    }

    // Criterion 5: full progression
    func testFullProgressionDisablesChords() {
        for _ in 0..<16 { circle("C").tap() }
        XCTAssertTrue(app.staticTexts["The progression is full"].waitForExistence(timeout: 3))
        XCTAssertFalse(circle("C").isEnabled)
    }
}
