import AppDimensDynamic
import SwiftUI

/// All strategies resolving the same value, with the options every accessor has.
struct StrategiesPage: View {
    @Environment(\.appDimensConfiguration) private var dimens
    @State private var value = 16.0
    @State private var axis = DpQualifier.smallWidth
    @State private var aspectRatio = false
    @State private var ignoreMultiWindows = false

    private var options: StrategyOptions {
        StrategyOptions(qualifier: axis, applyAspectRatio: aspectRatio, ignoreMultiWindows: ignoreMultiWindows)
    }

    var body: some View {
        let rows = StrategyInfo.all.map { ($0, resolved($0)) }
        let longest = max(rows.map(\.1).max() ?? 1, 1)
        DemoScroll {
            DemoCard("Options") {
                ValueSlider(title: "Value", value: $value, range: 4...64, step: 4, suffix: " pt")
                Picker("Axis", selection: $axis) {
                    Text("Smallest side").tag(DpQualifier.smallWidth)
                    Text("Height").tag(DpQualifier.height)
                    Text("Width").tag(DpQualifier.width)
                }
                .pickerStyle(.segmented)
                Toggle("Aspect ratio correction (a)", isOn: $aspectRatio)
                Toggle("Do not scale in split view (i)", isOn: $ignoreMultiWindows)
            }
            DemoCard("Results", note: "The bar is the size of the value, relative to the largest one.") {
                ForEach(rows, id: \.0.id) { info, result in
                    StrategyRow(info: info, code: code(info), result: result, share: result / longest)
                }
            }
            DemoCard("Factors in a loop", note: "DimensFactors(dimens) keeps the factors of this window for particles, charts and other hot loops.") {
                let factors = DimensFactors(dimens)
                ValueRow("factors.resolve(16, strategy: .power)", points: factors.resolve(16, strategy: .power), id: "factors")
            }
        }
    }

    private func code(_ info: StrategyInfo) -> String {
        "\(value.shortText).\(info.accessorName(axis, aspectRatio: aspectRatio, ignoreMultiWindows: ignoreMultiWindows))"
    }

    /// The short accessor on the default path, and `dynamic` when the options are chosen at run time.
    private func resolved(_ info: StrategyInfo) -> Double {
        if options == StrategyOptions() { return info.accessor(value, dimens) }
        return value.dynamic(info.strategy, dimens, options: options)
    }
}

private struct StrategyRow: View {
    let info: StrategyInfo
    let code: String
    let result: Double
    let share: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(info.strategy.rawValue.capitalized).font(.subheadline.weight(.semibold))
            ValueRow(code, points: result, id: info.id)
            Capsule()
                .fill(Color.accentColor.opacity(0.25))
                .overlay(alignment: .leading) {
                    GeometryReader { box in
                        Capsule().fill(Color.accentColor).frame(width: box.size.width * CGFloat(share))
                    }
                }
                .frame(height: 6)
                .accessibilityHidden(true)
            Text(info.summary).font(.caption).foregroundColor(.secondary)
        }
    }
}
