import AppDimensCustom
import SwiftUI

/// The document every AppDimens library reads: it can come from the bundle or from your server.
struct CustomJSONPage: View {
    @Environment(\.appDimensConfiguration) private var dimens
    @State private var json = CustomJSONPage.bundled
    @State private var strategies: [ScalingStrategy] = []
    @State private var message = ""
    @State private var failed = false

    var body: some View {
        DemoScroll {
            DemoCard("strategies.json", note: "Change a number and load it. A document with an error changes nothing.") {
                TextEditor(text: $json)
                    .font(.system(.caption, design: .monospaced))
                    .autocorrectionDisabled()
                    .frame(height: 260)
                    .accessibilityIdentifier("json")
                HStack {
                    Button("Load") { load() }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("json.load")
                    Button("Restore") {
                        json = Self.bundled
                        load()
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("json.restore")
                }
                Text(message)
                    .font(.caption)
                    .foregroundColor(failed ? .red : .secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("json.message")
            }
            DemoCard("Result", note: "16.cdp(strategy, dimens) and 16.csp(strategy, dimens)") {
                ForEach(strategies, id: \.id) { strategy in
                    ValueRow(strategy.id, "\(16.cdp(strategy, dimens).pointsText) · text \(16.csp(strategy, dimens).pointsText)",
                             id: "json.\(strategy.id)")
                }
            }
        }
        .onAppear { if strategies.isEmpty { load() } }
    }

    private func load() {
        do {
            // From the bundle in one call: ScalingStrategies.load(resource: "strategies")
            let loaded = try ScalingStrategies.load(json: json)
            strategies = loaded.values.sorted { $0.id < $1.id }
            message = "\(loaded.count) strategies loaded"
            failed = false
        } catch {
            message = "\(error)"
            failed = true
        }
    }

    private static let bundled: String = {
        guard let url = Bundle.main.url(forResource: "strategies", withExtension: "json"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return "{}" }
        return text
    }()
}
