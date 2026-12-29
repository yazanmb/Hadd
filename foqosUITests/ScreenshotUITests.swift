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
        "متابعة", "التالي", "ابدأ", "تم", "السماح", "حسنًا", "تخطي", "موافق", "إغلاق",
    ]

    private func tapMatchingButton(in element: XCUIElementQuery) -> Bool {
        for candidate in element.allElementsBoundByIndex where candidate.exists && candidate.isHittable {
            let label = candidate.label
            if buttonWords.contains(where: { label.localizedCaseInsensitiveContains($0) }) {
                candidate.tap()
                return true
            }
        }
        return false
    }

    private func dismissSystemAlerts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let words = ["Allow", "OK", "Continue", "السماح", "حسنًا", "متابعة"]
        for candidate in springboard.buttons.allElementsBoundByIndex where candidate.exists && candidate.isHittable {
            if words.contains(where: { candidate.label.localizedCaseInsensitiveContains($0) }) {
                candidate.tap()
                Thread.sleep(forTimeInterval: 1)
            }
        }
    }

    func testWalkthrough() throws {
        app.launch()
        Thread.sleep(forTimeInterval: 4)
        dismissSystemAlerts()
        shot("01-launch")

        for step in 1...14 {
            var tapped = false

            if tapMatchingButton(in: app.buttons) {
                tapped = true
            } else if tapMatchingButton(in: app.collectionViews.buttons) {
                tapped = true
            } else if tapMatchingButton(in: app.scrollViews.buttons) {
                tapped = true
            }

            dismissSystemAlerts()
            Thread.sleep(forTimeInterval: 3)
            shot(String(format: "step-%02d", step))

            if !tapped {
                break
            }
        }

        let tabs = app.tabBars.buttons
        let tabCount = tabs.count
        for index in 0..<tabCount {
            let tab = tabs.element(boundBy: index)
            if tab.exists && tab.isHittable {
                tab.tap()
                Thread.sleep(forTimeInterval: 3)
                dismissSystemAlerts()
                shot(String(format: "tab-%02d", index + 1))
            }
        }
    }
}
