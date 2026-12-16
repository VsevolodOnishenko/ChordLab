import XCTest

@MainActor
final class SequencerPlaybackUITests: ChordLabUITestCase {
    override func setUp() async throws {
        try await super.setUp()
        tab("Sequencer").tap()
    }

    private func button(_ label: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    private var play: XCUIElement { button("Play") }
    private var stop: XCUIElement { button("Stop") }

    private var tempo: XCUIElement {
        app.steppers.matching(NSPredicate(format: "label BEGINSWITH 'Tempo'")).firstMatch
    }

    private func addCandG() {
        button("C").tap()
        button("G, tension").tap()
    }

    // Criterion 7: empty progression, Play is disabled
    func testPlayDisabledWhenProgressionEmpty() {
        XCTAssertTrue(play.waitForExistence(timeout: 3))
        XCTAssertFalse(play.isEnabled)
    }

    // Criteria 1, 6: Play turns into Stop and back
    func testPlayTogglesToStopAndBack() {
        addCandG()
        XCTAssertTrue(play.waitForExistence(timeout: 3))
        XCTAssertTrue(play.isEnabled)
        play.tap()
        XCTAssertTrue(stop.waitForExistence(timeout: 3))
        stop.tap()
        XCTAssertTrue(play.waitForExistence(timeout: 3))
        XCTAssertFalse(stop.exists)
    }

    // Criteria 5, 7: clearing during playback stops it
    func testClearDuringPlaybackStops() {
        addCandG()
        play.tap()
        XCTAssertTrue(stop.waitForExistence(timeout: 3))
        app.buttons["Clear progression"].tap()
        XCTAssertTrue(play.waitForExistence(timeout: 3))
        XCTAssertFalse(play.isEnabled)
        XCTAssertFalse(stop.exists)
    }

    // Criterion 1: tempo stepper, 90 by default, step 5
    func testTempoStepper() {
        XCTAssertTrue(tempo.waitForExistence(timeout: 3))
        XCTAssertTrue((tempo.value as? String ?? "").contains("90 BPM"))
        tempo.buttons["Increment"].tap()
        XCTAssertTrue((tempo.value as? String ?? "").contains("95 BPM"))
        tempo.buttons["Decrement"].tap()
        XCTAssertTrue((tempo.value as? String ?? "").contains("90 BPM"))
    }

    // Criterion 1: metronome switch exists and is on by default
    func testMetronomeOnByDefault() {
        let metronome = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == 'Metronome'")).firstMatch
        XCTAssertTrue(metronome.waitForExistence(timeout: 3))
        let value = (metronome.value as? String) ?? ""
        XCTAssertTrue(["1", "On"].contains(value), "value: \(value)")
    }
}
