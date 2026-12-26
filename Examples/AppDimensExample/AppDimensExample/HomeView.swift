import AppDimensDynamic
import SwiftUI

/// Lists the screens.
struct HomeView: View {
    @Environment(\.appDimensConfiguration) private var dimens
    @StateObject private var simulator = WindowSimulator()
    @State private var path: [DemoPage] = HomeView.initialPath

    /// `-demoPage strategies` opens that screen directly.
    private static var initialPath: [DemoPage] {
        UserDefaults.standard.string(forKey: "demoPage").flatMap(DemoPage.init(rawValue:)).map { [$0] } ?? []
    }

    var body: some View {
        NavigationStack(path: $path) {
            DemoScroll {
                Text("Every screen shows the code next to the result. Rotate the device, resize the window or change the text size and the values follow.")
                    .font(.system(size: CGFloat(14.assp(dimens))))
                    .foregroundColor(.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: CGFloat(120.asdp(dimens))), spacing: gap)], spacing: gap) {
                    ForEach(DemoPage.allCases) { page in
                        NavigationLink(value: page) { HomeTile(page: page) }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("page.\(page.id)")
                    }
                }
            }
            .navigationTitle("AppDimens")
            .navigationDestination(for: DemoPage.self) { page in
                PageHost(page: page, simulator: simulator)
            }
        }
    }

    private var gap: CGFloat { CGFloat(12.asdp(dimens)) }
}

private struct HomeTile: View {
    @Environment(\.appDimensConfiguration) private var dimens
    let page: DemoPage

    var body: some View {
        VStack(alignment: .leading, spacing: CGFloat(6.asdp(dimens))) {
            Image(systemName: page.symbol)
                .font(.system(size: CGFloat(20.asdp(dimens))))
                .foregroundColor(.accentColor)
                .frame(height: CGFloat(24.asdp(dimens)))
            Text(page.title).font(.system(size: CGFloat(14.assp(dimens)), weight: .semibold))
            Text(page.summary)
                .font(.system(size: CGFloat(11.assp(dimens))))
                .foregroundColor(.secondary)
            Spacer(minLength: 0)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, minHeight: CGFloat(96.asdp(dimens)), alignment: .topLeading)
        .padding(CGFloat(12.asdp(dimens)))
        .background(
            RoundedRectangle(cornerRadius: CGFloat(14.asdp(dimens)), style: .continuous)
                .fill(Color.gray.opacity(0.12))
        )
        .contentShape(Rectangle())
    }
}

/// Shows one screen, resolved against the window chosen in the bar at the bottom.
private struct PageHost: View {
    @Environment(\.appDimensConfiguration) private var real
    let page: DemoPage
    @ObservedObject var simulator: WindowSimulator

    var body: some View {
        Group {
            switch page {
            // These read the real window, so there is nothing to simulate.
            case .ambient: AmbientPage()
            case .platformViews: PlatformViewsPage()
            default:
                simulated
                    .environment(\.appDimensConfiguration, simulator.configuration(for: real))
                    .safeAreaInset(edge: .bottom, spacing: 0) { WindowSimulatorBar(simulator: simulator) }
            }
        }
        .navigationTitle(page.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    @ViewBuilder private var simulated: some View {
        switch page {
        case .window: WindowPage()
        case .strategies: StrategiesPage()
        case .conditions: ConditionsPage()
        case .text: TextPage()
        case .percent: PercentPage()
        case .resize: ResizePage()
        case .customCode: CustomCodePage()
        case .customJSON: CustomJSONPage()
        case .units: UnitsPage()
        case .metal: MetalPage()
        case .ambient, .platformViews: EmptyView()
        }
    }
}
