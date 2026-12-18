import XCTest

@MainActor
final class LessonUITests: ChordLabUITestCase {
    let freeLesson = "C G Am F, C major"
    let proLesson = "G D Em C, G major"

    func launchPro(tempo: Int? = nil) {
        var extra = ["-isPro", "YES"]
        if let tempo { extra += ["-lessonTempo", "\(tempo)"] }
        launch(arguments: english + silent + reset + extra)
    }

    func row(_ label: String) -> XCUIElement { app.buttons[label] }

    func openLessons() {
        tab("Sequencer").tap()
        let link = app.buttons["Lessons"]
        XCTAssertTrue(link.waitForExistence(timeout: 3))
        link.tap()
        XCTAssertTrue(app.navigationBars["Lessons"].waitForExistence(timeout: 3))
    }

    func openExercise(_ name: String) {
        openLessons()
        row(freeLesson).tap()
        XCTAssertTrue(app.navigationBars["C G Am F"].waitForExistence(timeout: 3))
        app.buttons[name].firstMatch.tap()
    }

    var beat: XCUIElement { app.descendants(matching: .any)["Beat"].firstMatch }

    func waitForBeat(startingWith prefix: String, timeout: TimeInterval) -> Bool {
        let predicate = NSPredicate(format: "value BEGINSWITH %@", prefix)
        let result = XCTWaiter().wait(
            for: [XCTNSPredicateExpectation(predicate: predicate, object: beat)], timeout: timeout)
        return result == .completed
    }

    func testListShowsFreeAndLockedLessons() {
        openLessons()
        XCTAssertTrue(row(freeLesson).exists)
        XCTAssertNotEqual(row(freeLesson).value as? String, "Pro")
        XCTAssertTrue(row(proLesson).exists)
        XCTAssertEqual(row(proLesson).value as? String, "Pro")

        row(proLesson).tap()
        XCTAssertTrue(app.navigationBars["Pro"].waitForExistence(timeout: 3))
        app.buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["Lessons"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.navigationBars["Pro"].exists)
    }

    func testProOpensSecondLesson() {
        launchPro()
        openLessons()
        XCTAssertTrue(row(proLesson).exists)
        XCTAssertNotEqual(row(proLesson).value as? String, "Pro")
        row(proLesson).tap()
        XCTAssertTrue(app.navigationBars["G D Em C"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.navigationBars["Pro"].exists)
    }

    func testLessonListsExercises() {
        openLessons()
        row(freeLesson).tap()
        XCTAssertTrue(app.navigationBars["C G Am F"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["G"].exists)
        XCTAssertTrue(app.buttons["G → Am"].exists)
        XCTAssertTrue(app.buttons["C G Am F"].exists)
    }

    func testStartAndStopExercise() {
        openExercise("G")
        XCTAssertTrue(beat.waitForExistence(timeout: 3))
        XCTAssertEqual(beat.value as? String, "Stopped")

        app.buttons["Start"].tap()
        XCTAssertTrue(waitForBeat(startingWith: "Round 1", timeout: 3))
        XCTAssertTrue(app.buttons["Stop"].exists)
        XCTAssertFalse(app.buttons["Start"].exists)

        app.buttons["Stop"].tap()
        XCTAssertTrue(waitForBeat(startingWith: "Stopped", timeout: 3))
        XCTAssertTrue(app.buttons["Start"].exists)
    }

    func testRestFollowsPlay() {
        launch(arguments: english + silent + reset + ["-lessonTempo", "200"])
        openExercise("G")
        app.buttons["Start"].tap()
        XCTAssertTrue(waitForBeat(startingWith: "Rest", timeout: 10))
        XCTAssertTrue((beat.value as? String ?? "").contains("next G"))
        app.buttons["Stop"].tap()
    }

    func testTimerLimitShowsRemainingTime() {
        openExercise("G")
        let picker = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Timer'")).firstMatch
        XCTAssertTrue(picker.waitForExistence(timeout: 3))
        picker.tap()
        app.buttons["2 min"].tap()

        app.buttons["Start"].tap()
        let remaining = app.staticTexts.matching(
            NSPredicate(format: "label BEGINSWITH '1:' OR label BEGINSWITH '2:'")).firstMatch
        XCTAssertTrue(remaining.waitForExistence(timeout: 5))
        app.buttons["Stop"].tap()

        // The setting persists between launches: put it back to "No limit".
        let again = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Timer'")).firstMatch
        again.tap()
        app.buttons["No limit"].tap()
    }
}
