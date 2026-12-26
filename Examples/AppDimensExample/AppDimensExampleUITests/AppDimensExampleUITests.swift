import XCTest

/// Opens every screen on a simulator, checks the numbers on it and keeps a screenshot of each one.
@MainActor
final class AppDimensExampleUITests: XCTestCase {
    private lazy var app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    // MARK: Screens

    func testHomeOpensAScreenAndComesBack() {
        app.launch()
        let tile = app.buttons["page.strategies"]
        XCTAssertTrue(tile.waitForExistence(timeout: 20))
        keepScreenshot("home")
        tile.tap()
        XCTAssertTrue(element("value.scaled").waitForExistence(timeout: 10))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(tile.waitForExistence(timeout: 10))
    }

    func testWindowAndRotation() {
        open("window", expecting: "value.screenWidth")
        checkWindow()
        keepScreenshot("window-portrait")

        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(wait { self.text("value.orientation") == "landscape" })
        checkWindow()
        keepScreenshot("window-landscape")
    }

    func testStrategies() {
        open("strategies", expecting: "value.scaled")
        XCTAssertEqual(points("value.plain"), 16)
        XCTAssertEqual(points("value.physical"), 16)
        XCTAssertGreaterThan(points("value.scaled"), points("value.power"), "power grows less than scaled")
        XCTAssertGreaterThan(points("value.power"), points("value.logarithmic"))
        keepScreenshot("strategies")

        // 834 × 1194 pt, whatever the device.
        app.buttons["simulator.window"].tap()
        app.buttons["Tablet"].tap()
        XCTAssertEqual(points("value.scaled"), 44.48, accuracy: 0.01)
        XCTAssertEqual(points("value.fluid"), 19.2, accuracy: 0.01)
        XCTAssertEqual(points("value.density"), 32, accuracy: 0.01)
        keepScreenshot("strategies-tablet")
    }

    func testConditions() {
        open("conditions", expecting: "value.builder")
        let large = points("value.sdp") / 16 >= 2 // 600 pt
        XCTAssertEqual(text("value.entry"), large ? "24" : "default")
        XCTAssertEqual(points("value.builder"), points("value.sdp") * (large ? 1.5 : 1), accuracy: 0.05)
        keepScreenshot("conditions-portrait")

        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(wait { abs(self.points("value.hdpLw") - self.points("value.wdp")) < 0.05 })
        if !large { XCTAssertEqual(text("value.entry"), "12") }
        keepScreenshot("conditions-landscape")
    }

    func testTextFollowsDynamicType() {
        open("text", expecting: "value.ssp")
        XCTAssertEqual(points("value.ssp"), points("value.sem"), accuracy: 0.01)
        let fixed = points("value.sem")
        keepScreenshot("text")
        app.terminate()

        open("text", expecting: "value.ssp", extra: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityL"])
        XCTAssertEqual(points("value.sem"), fixed, accuracy: 0.01)
        XCTAssertEqual(points("value.ssp"), fixed * 33 / 17, accuracy: 0.05)
        keepScreenshot("text-accessibility")
    }

    func testPercent() {
        open("percent", expecting: "value.spaceW")
        XCTAssertEqual(points("value.spaceW"), Double(app.windows.firstMatch.frame.width) / 2, accuracy: 0.05)
        XCTAssertEqual(points("value.space"), 100)
        keepScreenshot("percent")
    }

    func testResize() {
        open("resize", expecting: "value.resizeText")
        let start = number("value.resizeText")
        XCTAssertGreaterThan(start, 8)
        XCTAssertLessThan(start, 60)
        XCTAssertEqual(text("value.steps"), "10, 14, 18, 20")
        XCTAssertEqual(text("value.stepsReversed"), "10, 14, 18, 20")
        XCTAssertEqual(text("value.stepsZero"), "10")
        keepScreenshot("resize")

        app.sliders["slider.Height"].adjust(toNormalizedSliderPosition: 1)
        XCTAssertGreaterThan(number("value.resizeText"), start, "a taller box takes larger text")
        keepScreenshot("resize-tall")
    }

    func testCustomInCode() {
        open("customCode", expecting: "value.formula")
        XCTAssertGreaterThan(points("value.example.main"), 0)
        XCTAssertEqual(points("value.preset.fixed"), 16)
        keepScreenshot("custom-code")
    }

    func testCustomJSON() {
        open("customJSON", expecting: "value.json.spacing")
        XCTAssertEqual(element("json.message").label, "5 strategies loaded")
        keepScreenshot("custom-json")

        element("json").tap()
        element("json").typeText("x")
        app.buttons["json.load"].tap()
        XCTAssertNotEqual(element("json.message").label, "5 strategies loaded")
        XCTAssertTrue(element("value.json.spacing").exists, "an invalid document keeps the previous strategies")
        keepScreenshot("custom-json-error")

        app.buttons["json.restore"].tap()
        XCTAssertEqual(element("json.message").label, "5 strategies loaded")
    }

    func testPhysicalUnits() {
        open("units", expecting: "value.cm")
        XCTAssertEqual(points("value.cm"), points("value.mm"), accuracy: 0.01)
        XCTAssertEqual(points("value.cm") / points("value.inch"), 4 / 2.54, accuracy: 0.001)
        XCTAssertEqual(text("value.cmToMm"), "40 mm")
        keepScreenshot("units")
    }

    func testAmbientUIKitAndMetal() {
        open("ambient", expecting: "value.ambient.sdp")
        let ambient = points("value.ambient.sdp")
        XCTAssertGreaterThan(ambient, 16)
        keepScreenshot("ambient")
        app.terminate()

        open("platformViews", expecting: "platform.title")
        keepScreenshot("uikit")
        app.terminate()

        open("metal", expecting: "metal.bars")
        XCTAssertEqual(number("value.metal.scaled"), ambient / 16, accuracy: 0.01)
        keepScreenshot("metal")
    }

    // MARK: Helpers

    private func open(_ page: String, expecting identifier: String, extra: [String] = []) {
        app.launchArguments = ["-demoPage", page] + extra
        app.launch()
        XCTAssertTrue(element(identifier).waitForExistence(timeout: 20), "\(page) did not show \(identifier)")
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func text(_ identifier: String) -> String { element(identifier).value as? String ?? "" }

    /// The first number in the value.
    private func number(_ identifier: String) -> Double {
        let digits = text(identifier).drop { !$0.isNumber }.prefix { $0.isNumber || $0 == "." }
        return Double(digits) ?? .nan
    }

    /// Reads the screen until `condition` is true.
    private func wait(_ condition: () -> Bool) -> Bool {
        let limit = Date().addingTimeInterval(10)
        while Date() < limit {
            if condition() { return true }
            RunLoop.current.run(until: Date().addingTimeInterval(0.25))
        }
        return false
    }

    private func points(_ identifier: String) -> Double { number(identifier) }

    /// The numbers on the screen against the real size of the window.
    private func checkWindow(file: StaticString = #filePath, line: UInt = #line) {
        let window = app.windows.firstMatch.frame
        let width = Double(window.width), height = Double(window.height)
        XCTAssertEqual(points("value.screenWidth"), width, accuracy: 0.05, file: file, line: line)
        XCTAssertEqual(text("value.isMultiWindow"), "no", "the app fills the screen", file: file, line: line)
        XCTAssertEqual(points("value.screenHeight"), height, accuracy: 0.05, file: file, line: line)
        XCTAssertEqual(points("value.sdp"), 48 * min(width, height) / 300, accuracy: 0.05, file: file, line: line)
        XCTAssertEqual(points("value.hdp"), 48 * height / 300, accuracy: 0.05, file: file, line: line)
        XCTAssertEqual(points("value.wdp"), 48 * width / 300, accuracy: 0.05, file: file, line: line)
    }

    private func keepScreenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
