import AppDimensCustom
import SwiftUI

/// Strategies of your own, written in Swift. They are in `Model/Brand.swift`.
struct CustomCodePage: View {
    @Environment(\.appDimensConfiguration) private var dimens
    @State private var formula = "base * clamp(sw / 360, 0.85, 1.6)"

    var body: some View {
        DemoScroll {
            DemoCard("Four ways to write one") {
                ForEach(Brand.all, id: \.name) { name, code, strategy in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name).font(.subheadline.weight(.semibold))
                        Text(code).font(.system(.caption, design: .monospaced)).foregroundColor(.secondary)
                        ValueRow("16.cdp(strategy, dimens)", points: 16.cdp(strategy, dimens), id: strategy.id)
                    }
                }
            }
            DemoCard("Text formula", note: "The same names as in Swift. An error says where it is.") {
                TextField("Formula", text: $formula)
                    .font(.system(.footnote, design: .monospaced))
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("formula")
                formulaResult
            }
            DemoCard("In a layout", note: "@CustomDimension reads the strategy given to the views above it.") {
                BrandedRow().scalingStrategy(Brand.main)
                BrandedRow().scalingStrategy(CustomPresets.compactFirst)
            }
            DemoCard("Presets and built-ins", note: "Ready to use or to extend.") {
                ForEach(CustomPresets.all + BuiltInStrategies.all, id: \.id) { strategy in
                    ValueRow(strategy.id, points: 16.cdp(strategy, dimens), id: "preset.\(strategy.id)")
                }
            }
            DemoCard("Why this value", note: "Brand.main.explain(dimens)") {
                Text(Brand.main.explain(dimens))
                    .font(.system(.caption, design: .monospaced))
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
    }

    @ViewBuilder private var formulaResult: some View {
        // Not registered, so typing does not fill the registry.
        switch Result(catching: { try scalingFormula(formula, id: "example.typed", register: false) }) {
        case .success(let strategy):
            ValueRow("16.cdp(formula, dimens)", points: 16.cdp(strategy, dimens), id: "formula")
        case .failure(let error):
            Text("\(error)" as String)
                .font(.caption)
                .foregroundColor(.red)
                .accessibilityIdentifier("formula.error")
        }
    }
}

private struct BrandedRow: View {
    @Environment(\.scalingStrategy) private var strategy
    @CustomDimension(32) private var icon
    @CustomDimension(10) private var gap
    @CustomDimension(text: 14) private var title

    var body: some View {
        HStack(spacing: gap) {
            RoundedRectangle(cornerRadius: gap * 0.6).fill(Color.accentColor).frame(width: icon, height: icon)
            Text(strategy?.id ?? "default").font(.system(size: title))
        }
    }
}
