import AppDimensDynamic
import AppDimensPower
import SwiftUI

/// Another value for an orientation, a device or a size.
struct ConditionsPage: View {
    @Environment(\.appDimensConfiguration) private var dimens

    /// The first entry that matches wins: device and size, device, size, orientation.
    private let inset = 16.scaledDp()
        .screen(.television, .smallWidth, 900, customValue: 48)
        .screen(.television, customValue: 40)
        .screen(.smallWidth, 600, customValue: 24)
        .screen(.landscape, customValue: 12)

    var body: some View {
        DemoScroll {
            DemoCard("Builder", note: "16 by default; 48 on a large television, 40 on any television, 24 from 600 pt, 12 in landscape.") {
                ValueRow("inset.matchingEntry(dimens)", inset.matchingEntry(dimens).map { $0.customValue.shortText } ?? "default", id: "entry")
                ValueRow("inset.sdp(dimens)", points: inset.sdp(dimens), id: "builder")
                Text("Padding in use")
                    .font(.subheadline)
                    .padding(CGFloat(inset.sdp(dimens)))
                    .background(Color.accentColor.opacity(0.2))
                    .overlay(Rectangle().strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 1, dash: [4])))
            }
            DemoCard("One condition", note: "One call when there is a single exception.") {
                ValueRow("30.sdpRotate(20, dimens)", points: 30.sdpRotate(20, dimens), id: "rotate")
                ValueRow("30.sdpMode(60, .television, dimens)", points: 30.sdpMode(60, .television, dimens), id: "mode")
                ValueRow("30.sdpQualifier(45, .smallWidth, 600, dimens)", points: 30.sdpQualifier(45, .smallWidth, 600, dimens), id: "qualifier")
                ValueRow("30.sdpScreen(50, .normal, .smallWidth, 600, dimens)", points: 30.sdpScreen(50, .normal, .smallWidth, 600, dimens), id: "screen")
                ValueRow("30.pwsdpRotate(20, dimens)", points: 30.pwsdpRotate(20, dimens), id: "powerRotate")
            }
            DemoCard("Swap the axis when rotating", note: "50.hdpLw follows the height in portrait and the width in landscape.") {
                ValueRow("50.hdp(dimens)", points: 50.hdp(dimens), id: "hdp")
                ValueRow("50.hdpLw(dimens)", points: 50.hdpLw(dimens), id: "hdpLw")
                ValueRow("50.wdp(dimens)", points: 50.wdp(dimens), id: "wdp")
                ValueRow("50.wdpLh(dimens)", points: 50.wdpLh(dimens), id: "wdpLh")
            }
            DemoCard("Split view", note: "The i variants keep the design value while the window is only a part of the screen.") {
                ValueRow("isMultiWindow", dimens.isMultiWindow ? "yes" : "no")
                ValueRow("16.sdp(dimens)", points: 16.sdp(dimens), id: "sdp")
                ValueRow("16.sdpi(dimens)", points: 16.sdpi(dimens), id: "sdpi")
            }
        }
    }
}
