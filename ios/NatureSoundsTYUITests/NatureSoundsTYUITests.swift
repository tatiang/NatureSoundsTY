import XCTest

final class NatureSoundsTYUITests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testWelcomeOnceAndDiscreetAccess() {
        let app = launch(reset: true)
        XCTAssertTrue(app.staticTexts["Welcome to Nature Sounds TY"].waitForExistence(timeout: 8))
        dismissWelcome(app)
        XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
        app.terminate()
        app.launchArguments.removeAll()
        app.launch()
        XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Welcome to Nature Sounds TY"].exists)
        XCTAssertFalse(app.buttons["About"].exists)
        app.buttons["Appearance"].tap()
        XCTAssertTrue(app.buttons["appearance.theme"].waitForExistence(timeout: 5))
        let policy = app.buttons["appearance.privacyPolicy"]
        XCTAssertTrue(policy.exists)
        policy.tap()
        XCTAssertTrue(app.buttons["Open website"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@", "browser history", "tatiang.github.io")).firstMatch.exists)
        app.buttons["Cancel"].tap()
        XCTAssertTrue(policy.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["resource.card.Resources"].exists)
        XCTAssertFalse(app.buttons["Show welcome instructions"].exists)
        XCTAssertFalse(app.buttons["support.longPress"].exists)
        app.buttons["Home"].tap()
        supportFooter(in: app).press(forDuration: 1.25)
        XCTAssertTrue(app.staticTexts["You are loved."].waitForExistence(timeout: 5))
        app.buttons["resource.card.Affirmations"].tap()
        XCTAssertTrue(app.staticTexts["You are loved."].waitForExistence(timeout: 5))
        app.buttons["Next affirmation"].tap()
        XCTAssertTrue(app.staticTexts["You deserve respect."].waitForExistence(timeout: 5))
        app.buttons["Home"].tap()
        XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
    }

    func testLongPressAndLeaveResources() {
        let app = launch()
        dismissWelcome(app)
        let appearance = app.buttons["Appearance"]
        XCTAssertTrue(appearance.waitForExistence(timeout: 5))
        // Intentionally use a coordinate on the home page, not the separate
        // VoiceOver activation action, to exercise the original gesture.
        let footer = supportFooter(in: app)
        footer.tap()
        XCTAssertFalse(app.staticTexts["You are loved."].exists)
        footer.press(forDuration: 1.25)
        XCTAssertTrue(app.staticTexts["You are loved."].waitForExistence(timeout: 5))
        app.buttons["resource.card.Talk to Someone"].tap()
        app.buttons["resource.card.The Trevor Project"].tap()
        XCTAssertTrue(app.buttons["Open website"].waitForExistence(timeout: 5))
        let handoffMessage = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@",
            "External browsing may be recorded", "www.thetrevorproject.org")).firstMatch
        XCTAssertTrue(handoffMessage.exists)
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.staticTexts["Talk to Someone"].waitForExistence(timeout: 5))
        app.buttons["resource.card.The Trevor Project"].tap()
        XCTAssertTrue(app.buttons["Open website"].waitForExistence(timeout: 5))
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Talk to Someone"].exists)
        XCTAssertFalse(app.buttons["Open website"].exists)
    }

    func testCuratedYouthLinksAndWarning() {
        let app = launch()
        dismissWelcome(app)
        supportFooter(in: app).press(forDuration: 1.25)
        XCTAssertTrue(app.buttons["resource.card.Learn More"].waitForExistence(timeout: 5))
        app.buttons["resource.card.Learn More"].tap()
        let guide = app.buttons["resource.card.Coming Out Handbook · Trevor Project"]
        XCTAssertTrue(guide.waitForExistence(timeout: 5))
        if !guide.isHittable { app.swipeUp() }
        guide.tap()
        XCTAssertTrue(app.buttons["Open website"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@", "browser history", "www.thetrevorproject.org")).firstMatch.exists)
        app.buttons["Cancel"].tap()
        app.buttons["Back"].tap()
        app.buttons["resource.card.Talk to Someone"].tap()
        XCTAssertTrue(app.buttons["resource.card.Trans Lifeline"].waitForExistence(timeout: 5))
        app.buttons["resource.card.Trans Lifeline"].tap()
        XCTAssertTrue(app.buttons["Open website"].waitForExistence(timeout: 5))
        app.buttons["Cancel"].tap()
        app.buttons["Home"].tap()
        XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
    }

    func testImportantInformationInAppearanceAndResourceHub() {
        let app = launch()
        dismissWelcome(app)
        XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Important Information"].exists)
        app.buttons["Appearance"].tap()
        let notice = app.staticTexts["Important Information"]
        XCTAssertTrue(notice.waitForExistence(timeout: 5))
        if !notice.isHittable { app.swipeUp() }
        XCTAssertTrue(notice.isHittable)
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "does not replace professional advice or care")).firstMatch.exists)
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "contact local emergency services")).firstMatch.exists)
        app.buttons["Home"].tap()
        XCTAssertFalse(notice.exists)
        supportFooter(in: app).press(forDuration: 1.25)
        XCTAssertTrue(app.buttons["resource.card.Talk to Someone"].waitForExistence(timeout: 5))
        app.swipeUp()
        XCTAssertTrue(notice.waitForExistence(timeout: 5))
        XCTAssertTrue(notice.isHittable)
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Their availability, privacy, and accuracy are not guaranteed")).firstMatch.exists)
        app.buttons["Home"].tap()
        XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
        XCTAssertFalse(notice.exists)
    }

    func testAllFiveAudioControls() throws {
        guard ProcessInfo.processInfo.environment["NATURE_SOUNDS_TEST_AUDIO"] != "0" else {
            throw XCTSkip("Private media intentionally unavailable")
        }
        let app = launch()
        dismissWelcome(app)
        for sound in ["Rain", "Ocean", "Forest", "Waterfall", "White Noise"] {
            let button = app.buttons[sound]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            if !button.isHittable { app.swipeUp() }
            button.tap()
            let pause = app.buttons["Pause \(sound)"]
            XCTAssertTrue(pause.waitForExistence(timeout: 5), "AVAudioPlayer did not start \(sound)")
            pause.tap()
            let play = app.buttons["Play \(sound)"]
            XCTAssertTrue(play.waitForExistence(timeout: 5))
            play.tap()
            XCTAssertTrue(pause.waitForExistence(timeout: 5))
            app.buttons["Back"].tap()
        }
    }

    func testNowPlayingArtworkAllSounds() throws {
        guard ProcessInfo.processInfo.environment["NATURE_SOUNDS_TEST_AUDIO"] != "0" else {
            throw XCTSkip("Private media intentionally unavailable")
        }
        let app = launch(extra: ["--reset-theme"])
        dismissWelcome(app)
        for sound in ["Rain", "Ocean", "Forest", "Waterfall", "White Noise"] {
            let button = app.buttons[sound]
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            if !button.isHittable { app.swipeUp() }
            button.tap()
            XCTAssertTrue(app.buttons["Pause \(sound)"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.staticTexts[sound].exists)
            capture(app, name: "Daylight-\(sound)")
            app.buttons["Back"].tap()
        }
        for themeName in ["Dusk", "Midnight (Original)"] {
            app.buttons["Appearance"].tap()
            let picker = app.buttons["appearance.theme"]
            XCTAssertTrue(picker.waitForExistence(timeout: 5))
            picker.tap()
            let option = app.buttons[themeName]
            if !option.isHittable { app.swipeUp() }
            option.tap()
            app.buttons["Home"].tap()
            for sound in ["Rain", "Forest", "White Noise"] {
                let button = app.buttons[sound]
                XCTAssertTrue(button.waitForExistence(timeout: 5))
                if !button.isHittable { app.swipeUp() }
                button.tap()
                XCTAssertTrue(app.buttons["Pause \(sound)"].waitForExistence(timeout: 5))
                capture(app, name: "\(themeName)-\(sound)")
                app.buttons["Back"].tap()
            }
        }
    }

    func testDaylightCoreScreensForVisualReview() throws {
        guard ProcessInfo.processInfo.environment["NATURE_SOUNDS_TEST_AUDIO"] != "0" else {
            throw XCTSkip("Private media intentionally unavailable")
        }
        let app = launch()
        dismissWelcome(app)
        XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
        capture(app, name: "01 Sounds")
        app.buttons["Waterfall"].tap()
        XCTAssertTrue(app.buttons["Pause Waterfall"].waitForExistence(timeout: 5))
        capture(app, name: "02 Now Playing")
        app.buttons["Back"].tap()
        app.buttons["Appearance"].tap()
        XCTAssertTrue(app.buttons["appearance.theme"].waitForExistence(timeout: 5))
        capture(app, name: "03 Appearance")
        app.buttons["Home"].tap()
        supportFooter(in: app).press(forDuration: 1.25)
        XCTAssertTrue(app.buttons["resource.card.Talk to Someone"].waitForExistence(timeout: 5))
        capture(app, name: "04 Resources")
    }

    func testThemeSelectionPersistsAndDaylightCanBeRestored() {
        let app = launch(extra: ["--reset-theme"])
        dismissWelcome(app)
        app.buttons["Appearance"].tap()
        let theme = app.buttons["appearance.theme"]
        XCTAssertTrue(theme.waitForExistence(timeout: 8))
        XCTAssertEqual(theme.value as? String, "Daylight")
        theme.tap()
        app.buttons["Meadow"].tap()
        XCTAssertEqual(theme.value as? String, "Meadow")
        app.buttons["Home"].tap()
        capture(app, name: "05 Meadow")

        app.terminate()
        app.launchArguments.removeAll()
        app.launch()
        XCTAssertTrue(app.buttons["Appearance"].waitForExistence(timeout: 8))
        app.buttons["Appearance"].tap()
        XCTAssertEqual(theme.value as? String, "Meadow")
        theme.tap()
        app.buttons["Lavender"].tap()
        XCTAssertEqual(theme.value as? String, "Lavender")
        app.buttons["Home"].tap()
        capture(app, name: "06 Lavender")
        app.buttons["Appearance"].tap()
        theme.tap()
        app.buttons["Daylight"].tap()
        XCTAssertEqual(theme.value as? String, "Daylight")
    }

    func testDarkThemesAndOriginalAppearance() {
        let app = launch(extra: ["--reset-theme"])
        dismissWelcome(app)
        for (i, name) in ["Dusk", "Midnight (Original)"].enumerated() {
            app.buttons["Appearance"].tap()
            let theme = app.buttons["appearance.theme"]
            XCTAssertTrue(theme.waitForExistence(timeout: 8))
            theme.tap()
            let option = app.buttons[name]
            if !option.isHittable { app.swipeUp() }
            option.tap()
            XCTAssertEqual(theme.value as? String, name)
            app.buttons["Home"].tap()
            XCTAssertTrue(app.buttons["Rain"].waitForExistence(timeout: 5))
            capture(app, name: "Dark-\(i + 1)-Sounds")
            if i == 1 {
                app.buttons["Waterfall"].tap()
                XCTAssertTrue(app.buttons["Pause Waterfall"].waitForExistence(timeout: 5))
                capture(app, name: "Midnight-Now-Playing")
                app.buttons["Back"].tap()
            }
        }
        app.terminate()
        app.launchArguments.removeAll()
        app.launch()
        XCTAssertTrue(app.buttons["Appearance"].waitForExistence(timeout: 8))
        app.buttons["Appearance"].tap()
        let theme = app.buttons["appearance.theme"]
        XCTAssertEqual(theme.value as? String, "Midnight (Original)")
        app.buttons["Home"].tap()
        supportFooter(in: app).press(forDuration: 1.25)
        XCTAssertTrue(app.staticTexts["You are loved."].waitForExistence(timeout: 8))
        capture(app, name: "Midnight-Resources")
        app.buttons["Home"].tap()
        supportFooter(in: app).press(forDuration: 1.25)
        XCTAssertTrue(app.staticTexts["You are loved."].waitForExistence(timeout: 8))
        app.buttons["Home"].tap()
        app.buttons["Appearance"].tap()
        theme.tap()
        app.buttons["Daylight"].tap()
        XCTAssertEqual(theme.value as? String, "Daylight")
    }

    private func supportFooter(in app: XCUIApplication) -> XCUICoordinate {
        let hitRegion = app.buttons["support.longPress"]
        XCTAssertTrue(hitRegion.waitForExistence(timeout: 5))
        let bounds = app.frame
        let target = hitRegion.frame
        XCTAssertTrue(bounds.contains(target))
        XCTAssertGreaterThan(target.midY, bounds.midY)
        return app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: target.midX - bounds.minX, dy: target.midY - bounds.minY))
    }

    private func capture(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testLargeTextNavigationAndAccessibleLabels() {
        let app = launch(reset: true, extra: ["--qa-accessibility-size"])
        XCTAssertTrue(app.staticTexts["Welcome to Nature Sounds TY"].waitForExistence(timeout: 8))
        dismissWelcome(app)
        XCTAssertTrue(app.buttons["Appearance"].waitForExistence(timeout: 5))
        let footer = app.buttons["support.longPress"]
        XCTAssertTrue(footer.waitForExistence(timeout: 5))
        XCTAssertEqual(footer.label, "More options")
        app.buttons["Appearance"].tap()
        XCTAssertTrue(app.buttons["appearance.theme"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["resource.card.Resources"].exists)
        app.buttons["Home"].tap()
        supportFooter(in: app).press(forDuration: 1.25)
        XCTAssertTrue(app.staticTexts["You are loved."].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Home"].waitForExistence(timeout: 5))
        app.buttons["Home"].tap()
        XCTAssertTrue(app.buttons["Appearance"].waitForExistence(timeout: 5))
    }

    private func launch(reset: Bool = false, extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = (reset ? ["--reset-welcome"] : []) + extra
        app.launch()
        return app
    }

    private func dismissWelcome(_ app: XCUIApplication) {
        let start = app.buttons["Get started"]
        if start.waitForExistence(timeout: 3) {
            for _ in 0..<6 where !start.isHittable { app.swipeUp() }
            XCTAssertTrue(start.isHittable)
            start.tap()
        }
    }
}
