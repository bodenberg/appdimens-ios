import AppDimensCustom
import AppDimensDynamic
import SwiftUI

/// Everything that values are resolved from. Rotate, resize or split the window to see it change.
struct WindowPage: View {
    @Environment(\.appDimensConfiguration) private var dimens

    var body: some View {
        DemoScroll {
            DemoCard("Configuration", note: "Rotate the device, use Split View or resize the window.") {
                ValueRow("screenWidth", points: dimens.screenWidth)
                ValueRow("screenHeight", points: dimens.screenHeight)
                ValueRow("smallestScreenWidth", points: dimens.smallestScreenWidth)
                ValueRow("orientation", dimens.orientation.rawValue)
                ValueRow("displayScale", "@\(dimens.displayScale.shortText)x")
                ValueRow("fontScale", "×\(dimens.fontScale.shortText)")
                ValueRow("aspectRatio", dimens.aspectRatio.shortText)
                ValueRow("isMultiWindow", dimens.isMultiWindow ? "yes" : "no")
                ValueRow("uiMode", dimens.uiMode.rawValue)
                ValueRow("defaultDeviceClass(dimens)", defaultDeviceClass(dimens).rawValue)
            }
            DemoCard("The three axes", note: "s is the smallest side and ignores rotation. h and w follow the height and the width.") {
                ValueRow("48.sdp(dimens)", points: 48.sdp(dimens), id: "sdp")
                ValueRow("48.hdp(dimens)", points: 48.hdp(dimens), id: "hdp")
                ValueRow("48.wdp(dimens)", points: 48.wdp(dimens), id: "wdp")
                ValueRow("48.sdpPx(dimens)", "\(48.sdpPx(dimens).shortText) px", id: "sdpPx")
            }
            DemoCard("In a real layout", note: "The same card written once.") {
                ProfileCard()
            }
        }
    }
}

/// A small layout where every measure comes from the library.
private struct ProfileCard: View {
    @ScaledDimension(48, strategy: .auto) private var avatar
    @ScaledDimension(12, strategy: .auto) private var gap
    @ScaledDimension(text: 16, strategy: .auto) private var name
    @ScaledDimension(text: 12, strategy: .auto) private var detail

    var body: some View {
        HStack(spacing: gap) {
            Image(systemName: "person.fill")
                .font(.system(size: avatar * 0.45))
                .foregroundColor(.white)
                .frame(width: avatar, height: avatar)
                .background(Circle().fill(Color.accentColor))
            VStack(alignment: .leading, spacing: gap / 4) {
                Text("Ada Lovelace").font(.system(size: name, weight: .semibold))
                Text("@ScaledDimension(48) var avatar").font(.system(size: detail)).foregroundColor(.secondary)
            }
        }
    }
}
