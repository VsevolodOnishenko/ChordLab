import XCTest

/// The grid and the Play row stay pinned; only the circle and the hints scroll.
@MainActor
final class SequencerLayoutUITests: ChordLabUITestCase {
    override func setUp() async throws {
        try await super.setUp()
        tab("Sequencer").tap()
    }

    private var grid: XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Progression'")).firstMatch
    }

    private var play: XCUIElement { app.buttons["Play"] }

    private func button(_ label: String) -> XCUIElement {
        let element = app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
        for _ in 0..<3 where !element.exists || !element.isHittable { app.swipeUp() }
        return element
    }

    private func cell(_ number: Int, _ name: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@", "Chord \(number), \(name)")).firstMatch
    }

    /// Swipes up over the lower part of the screen, where the circle and the hints live.
    private func scrollDown(times: Int = 4) {
        let window = app.windows.firstMatch
        for _ in 0..<times {
            let from = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9))
            let to = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
            from.press(forDuration: 0.05, thenDragTo: to)
        }
    }

    /// Builds C G Am, then scrolls to the end of the hints.
    private func buildCGAmAndScroll() {
        button("C").tap()
        button("G, tension").tap()
        button("Am, darker").tap()
        XCTAssertTrue(grid.waitForExistence(timeout: 3))
        XCTAssertEqual(grid.value as? String, "C G Am")
        for _ in 0..<3 { app.swipeDown() }
        XCTAssertTrue(grid.isHittable, "grid must be visible before scrolling")
        scrollDown()
    }

    func testGridAndPlayStayVisibleAfterScrolling() {
        buildCGAmAndScroll()
        XCTAssertTrue(grid.isHittable)
        XCTAssertTrue(play.isHittable)
    }

    func testCanReplaceChordWithoutScrollingBack() {
        buildCGAmAndScroll()
        XCTAssertTrue(cell(2, "G").isHittable, "the cell must be reachable without scrolling back")
        cell(2, "G").tap()
        XCTAssertTrue(app.staticTexts["Replace G"].waitForExistence(timeout: 3))

        // Suggestions come from the previous chord, C. Take any row that is not G itself.
        let row = app.buttons.matching(NSPredicate(
            format: "label MATCHES %@ AND NOT label BEGINSWITH 'G, '", "^[A-G][#b]?[a-z0-9°]*, [a-z ]+$"
        )).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 3))
        for _ in 0..<3 where !row.isHittable { scrollDown(times: 1) }
        row.tap()

        XCTAssertFalse(app.staticTexts["Replace G"].exists)
        XCTAssertNotEqual(grid.value as? String, "C G Am")
        XCTAssertTrue(grid.isHittable)
    }

    func testNavigationTitleIsShown() {
        XCTAssertTrue(app.navigationBars["C major"].waitForExistence(timeout: 3))
    }
}
