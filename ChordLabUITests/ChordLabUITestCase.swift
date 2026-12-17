import XCTest

/// Common setup: English, no chord sound, and a clean state before and after every test.
@MainActor
class ChordLabUITestCase: XCTestCase {
    let english = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
    let silent = ["-playsChordOnTap", "NO"]
    let reset = ["-resetProgressions", "YES"]
    var app = XCUIApplication()
    var allowsMicrophonePrompt = true
    var changedKey = false
    var changedSettings = false

    override func setUp() async throws {
        continueAfterFailure = false
        // An unexpected microphone prompt (the Tuner tab opens it) must not block a tap.
        addUIInterruptionMonitor(withDescription: "Microphone") { alert in
            guard self.allowsMicrophonePrompt, alert.buttons["Allow"].exists else { return false }
            alert.buttons["Allow"].tap()
            return true
        }
        launch()
    }

    override func tearDown() async throws {
        // Each test says what it changed; put exactly that back so the next one starts clean.
        if changedKey { restoreKey() }
        if changedSettings { restoreSettings() }
        app.terminate()
        app.resetAuthorizationStatus(for: .microphone)
    }

    /// Starts a fresh process with the given launch arguments (English, silent and
    /// with no saved progressions by default).
    func launch(arguments: [String]? = nil) {
        if app.state != .notRunning { app.terminate() }
        app = XCUIApplication()
        app.launchArguments = arguments ?? (english + silent + reset)
        app.launch()
        XCTAssertTrue(app.tabBars.buttons.firstMatch.waitForExistence(timeout: 10))
    }

    func tab(_ name: String) -> XCUIElement { app.tabBars.buttons[name] }

    /// The chord card whose label starts with the roman numeral, e.g. `V`.
    func card(_ numeral: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "\(numeral), ")).firstMatch
    }

    /// Sets key back to C major through the UI. Does nothing when it already is.
    func restoreKey() {
        if app.state == .notRunning { launch() }
        if !app.navigationBars["C major"].exists {
            tab("Chords").tap()
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Tonic, '")).firstMatch.tap()
            app.buttons["C"].tap()
            app.buttons["major"].tap()
        }
        XCTAssertTrue(app.navigationBars["C major"].waitForExistence(timeout: 3))
    }

    /// Sets theme to System, instrument to Piano and A4 to 440 Hz through the UI.
    func restoreSettings() {
        if app.state == .notRunning { launch() }
        tab("Settings").tap()
        if !app.buttons["Theme, System"].exists {
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Theme, '")).firstMatch.tap()
            app.buttons["System"].tap()
        }
        if !app.buttons["Instrument, Piano"].exists {
            app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Instrument, '")).firstMatch.tap()
            app.buttons["Piano"].tap()
        }
        let a4 = app.steppers.firstMatch
        for _ in 0..<20 {
            let value = Int(a4.value as? String ?? "") ?? 440
            if value == 440 { break }
            a4.buttons[value < 440 ? "Increment" : "Decrement"].tap()
        }
        XCTAssertEqual(a4.value as? String, "440")
    }
}
