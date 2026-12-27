import XCTest
import Foundation
import AppDimensDynamic
import AppDimensCustom

final class ResizeRangeTests: XCTestCase {
    func testReversedRangeIsSwapped() {
        XCTAssertEqual(DimensResize.steps(minimum: 20, maximum: 12, step: 4), [12, 16, 20])
        XCTAssertEqual(DimensResize.autoResizeText(min: .fixedSp(20), max: .fixedSp(12), configuration: Fixture.phone) { $0 <= 15 }, 15)
        XCTAssertEqual(DimensResize.autoResizeSquareSize(min: .percent(50, .width), max: .fixedDp(10),
                                                         configuration: Fixture.phone) { $0 <= 42 }, 42)
    }

    func testInvalidStepGivesOnlyTheMinimum() {
        for step in [0, -1, -.infinity, .infinity, .nan] as [Double] {
            XCTAssertEqual(DimensResize.steps(minimum: 12, maximum: 20, step: step), [12], "step \(step)")
        }
        XCTAssertEqual(DimensResize.autoResizeSize(min: .fixedDp(12), max: .fixedDp(20), step: .fixedDp(0),
                                                   configuration: Fixture.phone) { _ in true }, 12)
    }

    func testMaximumIsAlwaysTheLastCandidateBelowTheLimit() {
        XCTAssertEqual(DimensResize.steps(minimum: 12, maximum: 20, step: 3), [12, 15, 18, 20])
        XCTAssertEqual(DimensResize.steps(minimum: 12, maximum: 12, step: 1), [12])
        for step in [0.1, 0.3, 0.7, 1.1] {
            let steps = DimensResize.steps(minimum: 10, maximum: 11, step: step)
            XCTAssertEqual(steps.last, 11)
            XCTAssertEqual(steps, steps.sorted())
            XCTAssertEqual(Set(steps).count, steps.count, "no duplicates for step \(step)")
        }
        XCTAssertEqual(DimensResize.steps(minimum: 10, maximum: 11, step: 0.1).count, 11, "rounding must not add a twelfth")
    }

    func testExtremeRangesNeverTrap() {
        XCTAssertEqual(DimensResize.steps(minimum: 0, maximum: 1000, step: 1e-300).count, DimensResize.maximumSteps)
        XCTAssertEqual(DimensResize.steps(minimum: 10, maximum: .infinity, step: 1).count, DimensResize.maximumSteps)
        XCTAssertEqual(DimensResize.steps(minimum: -.greatestFiniteMagnitude, maximum: .greatestFiniteMagnitude, step: 1).count,
                       DimensResize.maximumSteps)
        XCTAssertEqual(DimensResize.steps(minimum: .nan, maximum: 10, step: 1), [])
        XCTAssertEqual(DimensResize.steps(minimum: 1, maximum: .nan, step: 1), [])
        XCTAssertEqual(DimensResize.steps(minimum: -.infinity, maximum: 10, step: 1), [])
        XCTAssertEqual(ResizeBound.fixedDp(10).resolveToPx(Fixture.phone, density: 0, fontScale: 1), 10)
    }
}

final class ResizeUnitTests: XCTestCase {
    /// Font scale 1.25: 20 pt of drawn text is 16 sp.
    let c = DimensConfiguration(screenWidth: 400, screenHeight: 800, displayScale: 3, fontScale: 1.25)

    func testTextBoundsInPointsAreConvertedToSp() {
        XCTAssertEqual(DimensResize.autoResizeText(min: .fixedDp(10), max: .fixedDp(20), configuration: c) { _ in true }, 16)
        XCTAssertEqual(DimensResize.autoResizeText(min: .fixedSp(8), max: .percent(5, .width), configuration: c) { _ in true }, 16)
        XCTAssertEqual(DimensResize.autoResizeText(min: .fixedSp(8), max: .fixedSp(20), configuration: c) { _ in true }, 20)
    }

    func testSizeBoundsInSpAreConvertedToPoints() {
        XCTAssertEqual(DimensResize.autoResizeSquareSize(min: .fixedSp(8), max: .fixedSp(16), configuration: c) { _ in true }, 20)
    }

    func testPercentReadsTheBoxAndNotTheWindow() {
        // Half of a 200 × 40 box is 20 pt (16 sp); half of the window would be 400 pt.
        func text(_ basis: AutoResizePercentBasis) -> Double {
            DimensResize.autoResizeTextPercent(boxWidth: 200, boxHeight: 40, minPercent: 10, maxPercent: 50, stepSp: 1,
                                               percentBasis: basis, configuration: c) { _ in true }
        }
        XCTAssertEqual(text(.height), 16)
        XCTAssertEqual(text(.width), 80)
        XCTAssertEqual(text(.minSide), 16)

        func size(_ basis: AutoResizePercentBasis) -> Double {
            DimensResize.autoResizeSizePercent(boxWidth: 200, boxHeight: 40, minPercent: 10, maxPercent: 50,
                                               percentBasis: basis) { _ in true }
        }
        XCTAssertEqual(size(.height), 20)
        XCTAssertEqual(size(.width), 100)
        XCTAssertEqual(size(.minSide), 20)
    }

    func testDocumentedExample() {
        XCTAssertEqual(DimensResize.autoResizeSizePercent(boxWidth: 200, boxHeight: 40, minPercent: 10, maxPercent: 50) { $0 <= 18 }, 18)
    }

    func testPercentRangeEdges() {
        func size(_ w: Double, _ h: Double, _ lo: Double, _ hi: Double, step: Double = 2) -> Double {
            DimensResize.autoResizeSizePercent(boxWidth: w, boxHeight: h, minPercent: lo, maxPercent: hi, stepDp: step) { _ in true }
        }
        XCTAssertEqual(size(100, 100, 80, 20), 80, "reversed")
        XCTAssertEqual(size(100, 100, 20, 250), 100, "percent is clamped to 0…100")
        XCTAssertEqual(size(100, 100, 20, 80, step: 0), 20)
        XCTAssertEqual(size(0, 0, 20, 80), 0)
        XCTAssertEqual(size(.infinity, -5, 20, 80), 0)
        XCTAssertEqual(size(.nan, 100, 20, 80), 0)
        XCTAssertEqual(size(100, 100, .nan, 80), 0)
    }
}

final class SmallestWidthTests: XCTestCase {
    func testDeviceSmallestWidthDrivesOnlyTheSmallestWidthAxis() {
        // A 400 × 800 window on a device whose shorter side is 600.
        let split = DimensConfiguration(screenWidth: 400, screenHeight: 800, smallestScreenWidth: 600)
        XCTAssertEqual(16.sdp(split), 32, accuracy: 1e-12)
        XCTAssertEqual(16.wdp(split), 16 * 400 / 300, accuracy: 1e-12)
        XCTAssertEqual(split.dimension(.smallWidth), 600)
        XCTAssertEqual(Double(AppDimensUniforms(split).viewport.z), 600)
        XCTAssertEqual(screenSnapshot(split).smallestWidthDp, 600)
        let window = DimensConfiguration(screenWidth: 400, screenHeight: 800)
        XCTAssertNotEqual(split, window)
        XCTAssertEqual(split.metrics.diagonalScale, window.metrics.diagonalScale)
    }

    func testDefaultAndInvalidValuesUseTheWindow() {
        let window = DimensConfiguration(screenWidth: 400, screenHeight: 800)
        XCTAssertEqual(window.smallestScreenWidth, 400)
        for bad in [0, -1, .nan, .infinity] as [Double] {
            XCTAssertEqual(DimensConfiguration(screenWidth: 400, screenHeight: 800, smallestScreenWidth: bad).smallestScreenWidth, 400)
        }
    }
}

/// Text that arrives from a file or the network must fail with an error, never stop the app.
final class HostileInputTests: XCTestCase {
    /// Runs `body` with the stack of a secondary thread on Apple platforms.
    private func onSmallStack(_ body: @escaping @Sendable () throws -> Void) {
        let done = expectation(description: "thread")
        let thread = Thread {
            do { try body() } catch { XCTFail("\(error)") }
            done.fulfill()
        }
        thread.stackSize = 512 * 1024
        thread.start()
        wait(for: [done], timeout: 60)
    }

    func testDeepFormulasThrow() {
        onSmallStack {
            let deep = [
                String(repeating: "(", count: 50_000) + "1" + String(repeating: ")", count: 50_000),
                String(repeating: "-", count: 50_000) + "1",
                String(repeating: "!", count: 50_000) + "1",
                String(repeating: "2^", count: 50_000) + "1",
                String(repeating: "sw>1?1:", count: 50_000) + "1",
                String(repeating: "abs(", count: 50_000) + "1" + String(repeating: ")", count: 50_000),
                String(repeating: "1+", count: 50_000) + "1",
            ]
            for formula in deep { XCTAssertThrowsError(try ScalingExpression.parse(formula), String(formula.prefix(8))) }
        }
    }

    func testLargeButReasonableFormulasWork() {
        onSmallStack {
            let nested = String(repeating: "(", count: 60) + "base" + String(repeating: ")", count: 60)
            XCTAssertEqual(try? scalingFormula(nested).resolve(Fixture.phone).scale(16), 16)
            let chain = String(repeating: "base+", count: 300) + "base"
            XCTAssertEqual(try? scalingFormula(chain).resolve(Fixture.phone).scale(1), 301)
        }
    }

    func testDeepJSONThrows() {
        onSmallStack {
            for n in [400, 50_000] {
                let arrays = String(repeating: "[", count: n) + String(repeating: "]", count: n)
                XCTAssertThrowsError(try ScalingStrategies.load(json: arrays))
                let objects = String(repeating: "{\"id\":", count: n) + "1" + String(repeating: "}", count: n)
                XCTAssertThrowsError(try ScalingStrategies.load(json: objects))
            }
        }
    }

    func testNestedNotesInADocumentAreAccepted() {
        onSmallStack {
            let notes = String(repeating: "[", count: 60) + String(repeating: "]", count: 60)
            XCTAssertNoThrow(try ScalingStrategyJSON.parse(#"{"id":"s","notes":\#(notes),"formula":"scaled"}"#))
        }
    }

    func testLongExtendsChainDoesNotOverflow() {
        onSmallStack {
            let n = 3000
            let list = (0..<n).map { #"{"id":"chain\#($0)","extends":"\#($0 + 1 < n ? "chain\($0 + 1)" : "scaled")"}"# }
            let doc = try ScalingStrategyJSON.parse("[" + list.joined(separator: ",") + "]", lookup: { ScalingStrategies[$0]?.config })
            XCTAssertEqual(doc.ids.count, n)
        }
    }

    func testExtendsReportsCyclesAndUnknownParents() {
        func message(_ json: String) -> String {
            do { _ = try ScalingStrategyJSON.parse(json); return "" } catch { return "\(error)" }
        }
        XCTAssertEqual(message(#"[{"id":"a","extends":"b"},{"id":"b","extends":"a"}]"#), "Cyclic 'extends': a → b → a")
        XCTAssertEqual(message(#"[{"id":"a","extends":"a"}]"#), "Cyclic 'extends': a → a")
        XCTAssertEqual(message(#"[{"id":"a","extends":"b"},{"id":"b","extends":"x"}]"#), "'b' extends unknown strategy 'x'")
    }

    func testMalformedDocumentsAreRejected() {
        for json in [#"{"strategies":[{"id":"s"},]}"#, #"{"strategies":[{"id":"s",}]}"#, "[{\"id\":\"s\"} , \n ]",
                     #"{"strategies":[{"id":"s","rules":{}}]}"#, #"{"strategies":[{"id":"s","rules":"x"}]}"#] {
            XCTAssertThrowsError(try ScalingStrategyJSON.parse(json), json)
        }
        for json in [#"[{"id":"a,]b"}]"#, #"[{"id":"a\",}"}]"#, #"[{"id":"s","rules":null}]"#, #"[{"id":"s","rules":[]}]"#] {
            XCTAssertNoThrow(try ScalingStrategyJSON.parse(json), json)
        }
    }

    func testExplainPrintsAnyNumber() throws {
        let huge = try ScalingStrategy.define("huge", multiplier: 1e300, register: false)
        XCTAssertTrue(huge.explain(Fixture.phone).contains("factor"))
        let infinite = try ScalingStrategy.define("infinite", curve: .expression("1 / 0"), register: false)
        XCTAssertTrue(infinite.explain(Fixture.phone).contains("factor 1"))
    }
}

#if canImport(SwiftUI)
import SwiftUI

/// The example of Documentation/strategies/resize.md, kept here so that it compiles.
private struct Badge: View {
    @Environment(\.appDimensConfiguration) private var dimens
    let text: String

    var body: some View {
        GeometryReader { box in
            // Between 20 % and 60 % of the height of this box, and no wider than it.
            let sp = DimensResize.autoResizeTextPercent(
                boxWidth: Double(box.size.width), boxHeight: Double(box.size.height),
                minPercent: 20, maxPercent: 60, stepSp: 1, configuration: dimens
            ) { candidate in
                Double(text.count) * candidate * dimens.fontScale * 0.55 <= Double(box.size.width)
            }
            Text(text).font(.system(size: CGFloat(sp * dimens.fontScale)))
        }
    }
}
#endif
