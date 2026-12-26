import AppDimensCustom
import AppDimensDynamic
import AppDimensPercent
import AppDimensPower
import SwiftUI

/// The shortest way to write it. `16.sdp` reads the window published by `.appDimens()`.
///
/// Good for apps with one window. With several, pass the configuration of each one, as the other screens do.
struct AmbientPage: View {
    var body: some View {
        // From iOS 17 and macOS 14, reading `16.sdp` here is enough to update the view when the window changes.
        ScrollView {
            VStack(alignment: .leading, spacing: 12.asdp) {
                Text("This window: \(Double(100.spaceW).shortText) × \(Double(100.spaceH).shortText) pt")
                    .font(.system(size: 14.assp))
                    .foregroundColor(.secondary)
                HStack(spacing: 8.asdp) {
                    ForEach(0..<3, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 12.asdp)
                            .fill(Color.accentColor.opacity(1 - Double(index) * 0.3))
                            .frame(width: 64.asdp, height: 64.asdp)
                    }
                }
                ValueRow("16.sdp", points: Double(16.sdp), id: "ambient.sdp")
                ValueRow("16.ssp", points: Double(16.ssp), id: "ambient.ssp")
                ValueRow("16.pwsdp", points: Double(16.pwsdp), id: "ambient.pwsdp")
                ValueRow("50.spaceW", points: Double(50.spaceW), id: "ambient.spaceW")
                ValueRow("30.sdpRotate(20)", points: Double(30.sdpRotate(20)), id: "ambient.rotate")
                ValueRow("16.cdp(Brand.card)", points: Double(16.cdp(Brand.card)), id: "ambient.cdp")
            }
            .padding(16.asdp)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
