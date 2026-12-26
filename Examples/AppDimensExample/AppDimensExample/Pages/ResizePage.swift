import AppDimensDynamic
import SwiftUI

/// Finds the largest size that fits a box. You say what "fits" means.
struct ResizePage: View {
    @Environment(\.appDimensConfiguration) private var dimens
    @State private var width = 240.0
    @State private var height = 90.0
    private let sentence = "The largest text that still fits this box."

    var body: some View {
        DemoScroll {
            DemoCard("Box") {
                ValueSlider(title: "Width", value: $width, range: 80...300, step: 10, suffix: " pt")
                ValueSlider(title: "Height", value: $height, range: 30...200, step: 10, suffix: " pt")
            }
            DemoCard("Text between two sizes", note: "autoResizeText(min: .fixedSp(8), max: .fixedSp(60)) { fits }") {
                textBox(textSize)
                ValueRow("Largest size that fits", "\(textSize.shortText) sp", id: "resizeText")
            }
            DemoCard("Text as a percentage of the box", note: "autoResizeTextPercent(boxWidth:boxHeight:minPercent: 10, maxPercent: 50) { fits }") {
                textBox(percentTextSize)
                ValueRow("Largest size that fits", "\(percentTextSize.shortText) sp", id: "resizeTextPercent")
            }
            DemoCard("Square", note: "Three squares in a row with 8 pt between them: autoResizeSquareSize(min: .fixedDp(8), max: .percent(50, .width)) { fits }") {
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 4).fill(Color.accentColor)
                            .frame(width: CGFloat(squareSide), height: CGFloat(squareSide))
                    }
                }
                .frame(width: CGFloat(width), height: CGFloat(height))
                .border(Color.secondary)
                ValueRow("Largest side that fits", points: squareSide, id: "resizeSquare")
            }
            DemoCard("Candidates", note: "What the search goes through. An invalid range or step never stops the app.") {
                ValueRow("steps(minimum: 10, maximum: 20, step: 4)", list(10, 20, 4), id: "steps")
                ValueRow("steps(minimum: 20, maximum: 10, step: 4)", list(20, 10, 4), id: "stepsReversed")
                ValueRow("steps(minimum: 10, maximum: 20, step: 0)", list(10, 20, 0), id: "stepsZero")
            }
        }
    }

    private var textSize: Double {
        DimensResize.autoResizeText(min: .fixedSp(8), max: .fixedSp(60), configuration: dimens, fits: fits)
    }

    private var percentTextSize: Double {
        DimensResize.autoResizeTextPercent(boxWidth: width, boxHeight: height, minPercent: 10, maxPercent: 50,
                                           stepSp: 0.5, configuration: dimens, fits: fits)
    }

    private var squareSide: Double {
        DimensResize.autoResizeSquareSize(min: .fixedDp(8), max: .percent(50, .width), configuration: dimens) { side in
            side * 3 + 16 <= width && side <= height
        }
    }

    /// The candidate is in sp, so it is drawn at that size times the font scale.
    private func fits(_ sp: Double) -> Bool {
        TextMeasurer.height(of: sentence, size: sp * dimens.fontScale, width: width) <= height
    }

    private func textBox(_ sp: Double) -> some View {
        Text(sentence)
            .font(.system(size: CGFloat(sp * dimens.fontScale)))
            .frame(width: CGFloat(width), height: CGFloat(height), alignment: .topLeading)
            .border(Color.secondary)
    }

    private func list(_ minimum: Double, _ maximum: Double, _ step: Double) -> String {
        DimensResize.steps(minimum: minimum, maximum: maximum, step: step).map(\.shortText).joined(separator: ", ")
    }
}
