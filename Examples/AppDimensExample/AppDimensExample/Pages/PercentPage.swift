import AppDimensDynamic
import AppDimensPercent
import SwiftUI

/// Literal percentages: `50.spaceW` is half of the window.
struct PercentPage: View {
    @Environment(\.appDimensConfiguration) private var dimens
    @State private var percent = 50.0

    var body: some View {
        DemoScroll {
            DemoCard("Of the window") {
                ValueSlider(title: "Percent", value: $percent, range: 0...100, step: 5, suffix: " %")
                ValueRow("\(percent.shortText).spaceW(dimens)", points: percent.spaceW(dimens), id: "spaceW")
                ValueRow("\(percent.shortText).spaceH(dimens)", points: percent.spaceH(dimens), id: "spaceH")
                ValueRow("\(percent.shortText).spaceSw(dimens)", points: percent.spaceSw(dimens), id: "spaceSw")
                miniature
            }
            DemoCard("Of any length", note: "Useful inside a box that you measured.") {
                ValueRow("\(percent.shortText).space(200, dimens)", points: percent.space(200, dimens), id: "space")
            }
            DemoCard("Do not confuse", note: "50.pwdp(dimens) is a design value of 50 that scales with the width, not half of the window.") {
                ValueRow("50.pwdp(dimens)", points: 50.pwdp(dimens), id: "pwdp")
            }
        }
    }

    /// The window at a tenth of its size, with the chosen part filled.
    private var miniature: some View {
        let scale = 160 / max(dimens.screenWidth, dimens.screenHeight)
        return RoundedRectangle(cornerRadius: 6)
            .strokeBorder(Color.secondary)
            .overlay(alignment: .topLeading) {
                Rectangle()
                    .fill(Color.accentColor.opacity(0.6))
                    .frame(width: CGFloat(percent.spaceW(dimens) * scale), height: CGFloat(percent.spaceH(dimens) * scale))
            }
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .frame(width: CGFloat(dimens.screenWidth * scale), height: CGFloat(dimens.screenHeight * scale))
            .accessibilityHidden(true)
    }
}
