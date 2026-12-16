import XCTest

@MainActor
final class ChordLabUITests: ChordLabUITestCase {
    // Criterion 1
    func testSelectedChordSurvivesTabSwitching() {
        let five = card("V")
        five.tap()
        XCTAssertTrue(five.isSelected)
        tab("Tuner").tap()
        tab("Settings").tap()
        tab("Chords").tap()
        XCTAssertTrue(card("V").waitForExistence(timeout: 3))
        XCTAssertTrue(card("V").isSelected)
        XCTAssertFalse(card("I").isSelected)
    }

    // Criterion 2
    func testKeyChangeUpdatesTitleAndRelativeButton() {
        changedKey = true
        restoreKey()
        app.buttons["Tonic, C"].tap()
        app.buttons["D"].tap()
        XCTAssertTrue(app.navigationBars["D major"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.navigationBars["D major"].buttons["B minor"].exists)

        app.navigationBars["D major"].buttons["B minor"].tap()
        XCTAssertTrue(app.navigationBars["B minor"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.navigationBars["B minor"].buttons["D major"].exists)

        app.buttons["D major"].tap()
        XCTAssertTrue(app.navigationBars["D major"].waitForExistence(timeout: 3))
        app.buttons["minor"].tap()
        XCTAssertTrue(app.navigationBars["D minor"].waitForExistence(timeout: 3))
    }

    // Criterion 3
    func testSettingsSurviveRelaunch() {
        changedSettings = true
        restoreSettings()
        app.buttons["Theme, System"].tap()
        app.buttons["Dark"].tap()
        let increment = app.steppers.firstMatch.buttons["Increment"]
        increment.tap()
        increment.tap()
        XCTAssertTrue(app.staticTexts["A4: 442 Hz"].exists)

        launch()
        tab("Settings").tap()
        XCTAssertTrue(app.buttons["Theme, Dark"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["A4: 442 Hz"].exists)
        tab("Tuner").tap()
        XCTAssertTrue(app.staticTexts["A4 = 442 Hz"].waitForExistence(timeout: 3))
    }

    // Criterion 4
    func testTabTitlesFollowLanguage() {
        let cases: [(language: String, locale: String, titles: [String])] = [
            ("en", "en_US", ["Chords", "Tuner", "Settings"]),
            ("ru", "ru_RU", ["Аккорды", "Тюнер", "Настройки"]),
            ("de", "de_DE", ["Chords", "Tuner", "Settings"]),
        ]
        for item in cases {
            // setUp already started the app in English.
            if item.language != "en" {
                launch(arguments: ["-AppleLanguages", "(\(item.language))", "-AppleLocale", item.locale] + silent)
            }
            for title in item.titles {
                XCTAssertTrue(tab(title).exists, "\(title) missing for \(item.language)")
            }
        }
    }

    // Criterion 5
    func testDeniedMicrophoneShowsOpenSettings() {
        allowsMicrophonePrompt = false
        app.resetAuthorizationStatus(for: .microphone)
        launch()
        tab("Tuner").tap()
        let alert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 10))
        alert.buttons["Don’t Allow"].tap()
        XCTAssertTrue(app.staticTexts["No Microphone Access"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Open Settings"].exists)
    }
}
