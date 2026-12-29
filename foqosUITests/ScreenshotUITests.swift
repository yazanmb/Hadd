import XCTest

/// Walks through the app and saves a screenshot at each step.
/// Used by the CI build to show the app's screens.
final class ScreenshotUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    private func shot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private let buttonWords = [
        "Continue", "Next", "Start", "Get Started", "Done", "Allow", "OK", "Skip", "Agree", "Close",
        "متابعة", "التالي", "ابدأ", "تم", "السماح", "حسنًا", "تخطي", "موافق", "إغلاق", "رجوع",
    ]

    private func logScreen(_ tag: String) {
        print("=== \(tag) ===")
        print("buttons: \(app.buttons.allElementsBoundByIndex.map { $0.label })")
        print("tabs: \(app.tabBars.buttons.allElementsBoundByIndex.map { $0.label })")
        for candidate in app.buttons.allElementsBoundByIndex where candidate.exists && candidate.isHittable {
            if buttonWords.contains(where: { candidate.label.localizedCaseInsensitiveContains($0) }) {
                print("tapping: \(candidate.label)")
                candidate.tap()
                return
            }
        }
        // Fall back to the first tappable button that is not a nav bar item.
        for candidate in app.buttons.allElementsBoundByIndex where candidate.exists && candidate.isHittable {
            print("tapping any: \(candidate.label)")
            candidate.tap()
            return
        }
        // Last resort: tap the bottom area where the intro continue button sits.
        print("coordinate tap")
        let point = app.coordinate(
            withNormalizedOffset: CGVector(dx: 0.5, dy: 0.88))
        point.tap()
    }

    func testWalkthrough() throws {
        app.launch()
        Thread.sleep(forTimeInterval: 6)
        shot("00-launch")
        logScreen("launch")

        for step in 1...16 {
            Thread.sleep(forTimeInterval: 3)
            shot(String(format: "step-%02d", step))

            let tabs = app.tabBars.buttons
            if tabs.count > 0 {
                let index = (step - 1) % max(tabs.count, 1)
                let tab = tabs.element(boundBy: index)
                if tab.exists && tab.isHittable {
                    print("tab: \(tab.label)")
                    tab.tap()
                    Thread.sleep(forTimeInterval: 3)
                    shot(String(format: "tab-%02d", step))
                    continue
                }
            }
            logScreen(String(format: "step-%02d", step))
        }
    }
}
