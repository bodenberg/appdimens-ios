import AppDimensDynamic
import AppDimensPower
import SwiftUI

/// Text sizes: `sp` follows Dynamic Type and `em` does not.
struct TextPage: View {
    @Environment(\.appDimensConfiguration) private var dimens

    var body: some View {
        DemoScroll {
            DemoCard("Follows the text size of the system", note: "Scaled by the window and then by Dynamic Type, now ×\(dimens.fontScale.shortText).") {
                sample("16.ssp(dimens)", 16.ssp(dimens), id: "ssp")
                sample("16.assp(dimens)", 16.assp(dimens), id: "assp")
                sample("16.pwssp(dimens)", 16.pwssp(dimens), id: "pwssp")
            }
            DemoCard("Fixed for the reader", note: "Only the window matters. Keep it for logos and numbers in a drawing: other text should follow Dynamic Type.") {
                sample("16.sem(dimens)", 16.sem(dimens), id: "sem")
            }
            DemoCard("Per axis", note: "Text can follow the height or the width too.") {
                ValueRow("16.hsp(dimens)", points: 16.hsp(dimens), id: "hsp")
                ValueRow("16.wsp(dimens)", points: 16.wsp(dimens), id: "wsp")
            }
            DemoCard("Conditions", note: "14, or 18 from 600 pt.") {
                sample("14.sspQualifier(18, .smallWidth, 600, dimens)", 14.sspQualifier(18, .smallWidth, 600, dimens), id: "sspQualifier")
            }
        }
    }

    private func sample(_ code: String, _ size: Double, id: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Responsive text").font(.system(size: CGFloat(size)))
            ValueRow(code, points: size, id: id)
        }
    }
}
