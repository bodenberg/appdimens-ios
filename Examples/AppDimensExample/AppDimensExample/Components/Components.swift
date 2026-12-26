import AppDimensCustom
import AppDimensDynamic
import SwiftUI

/// Scrolling screen with margins that follow the window.
struct DemoScroll<Content: View>: View {
    @Environment(\.appDimensConfiguration) private var dimens
    private let content: Content

    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CGFloat(12.asdp(dimens))) {
                content
            }
            .frame(maxWidth: 760, alignment: .leading)
            .padding(CGFloat(16.asdp(dimens)))
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
    }
}

/// Titled block of a screen.
struct DemoCard<Content: View>: View {
    @Environment(\.appDimensConfiguration) private var dimens
    private let title: String
    private let note: String?
    private let content: Content

    init(_ title: String, note: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.note = note
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: CGFloat(10.asdp(dimens))) {
            Text(title).font(.headline)
            if let note {
                Text(note)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(CGFloat(14.asdp(dimens)))
        .background(
            RoundedRectangle(cornerRadius: CGFloat(14.asdp(dimens)), style: .continuous)
                .fill(Color.gray.opacity(0.12))
        )
    }
}

/// Code on one side and its result on the other. `id` is what the UI tests look for.
struct ValueRow: View {
    let code: String
    let value: String
    let id: String

    init(_ code: String, _ value: String, id: String? = nil) {
        self.code = code
        self.value = value
        self.id = id ?? code
    }

    /// A length in points.
    init(_ code: String, points: Double, id: String? = nil) {
        self.init(code, points.pointsText, id: id)
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                codeText
                Spacer(minLength: 12)
                valueText
            }
            VStack(alignment: .leading, spacing: 2) {
                codeText.fixedSize(horizontal: false, vertical: true)
                valueText
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(code)
        .accessibilityValue(value)
        .accessibilityIdentifier("value.\(id)")
    }

    private var codeText: some View { Text(code).font(.system(.footnote, design: .monospaced)) }
    private var valueText: some View { Text(value).font(.system(.footnote, design: .monospaced)).bold() }
}

/// A slider with its name and current value.
struct ValueSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    var suffix = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(title): \(value.shortText)\(suffix)").font(.subheadline)
            Slider(value: $value, in: range, step: step)
                .accessibilityLabel(title)
                .accessibilityIdentifier("slider.\(title)")
        }
    }
}

/// Chooses the window and the font scale that the screen resolves against.
struct WindowSimulatorBar: View {
    @ObservedObject var simulator: WindowSimulator

    var body: some View {
        HStack {
            Picker("Window", selection: $simulator.window) {
                Text("This window").tag(SampleWindow?.none)
                ForEach(SampleWindow.all) { window in
                    Text(window.name).tag(SampleWindow?.some(window))
                }
            }
            .accessibilityIdentifier("simulator.window")
            Spacer(minLength: 0)
            Picker("Font scale", selection: $simulator.fontScale) {
                Text("This font size").tag(Double?.none)
                ForEach([1, 1.3, 2, 3.1], id: \.self) { scale in
                    Text("Text ×\(scale.shortText)").tag(Double?.some(scale))
                }
            }
            .accessibilityIdentifier("simulator.fontScale")
        }
        .labelsHidden()
        .pickerStyle(.menu)
        .padding(.horizontal)
        .padding(.vertical, 4)
        .background(.bar)
    }
}

extension Double {
    /// Up to two decimals, without trailing zeros.
    var shortText: String { formatted(.number.precision(.fractionLength(0...2)).grouping(.never).locale(Locale(identifier: "en_US_POSIX"))) }
    var pointsText: String { shortText + " pt" }
}
