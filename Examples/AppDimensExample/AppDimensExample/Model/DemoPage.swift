/// One screen of the example. Open a screen directly with the launch argument `-demoPage <id>`.
enum DemoPage: String, CaseIterable, Identifiable, Hashable {
    case window, strategies, conditions, text, percent, resize, customCode, customJSON, units, ambient, platformViews, metal

    var id: String { rawValue }

    var title: String {
        switch self {
        case .window: return "Window"
        case .strategies: return "Strategies"
        case .conditions: return "Conditions and rotation"
        case .text: return "Text"
        case .percent: return "Percentages"
        case .resize: return "Auto resize"
        case .customCode: return "Custom in code"
        case .customJSON: return "Custom from JSON"
        case .units: return "Physical units"
        case .ambient: return "Short accessors"
        case .platformViews: return "UIKit and AppKit"
        case .metal: return "Metal"
        }
    }

    var summary: String {
        switch self {
        case .window: return "What the library reads from the window, live"
        case .strategies: return "All 14 side by side, with every option"
        case .conditions: return "Values per orientation, device and size"
        case .text: return "With and without Dynamic Type"
        case .percent: return "Parts of the window or of a length"
        case .resize: return "The largest text or size that fits a box"
        case .customCode: return "Your own curves, formulas and limits"
        case .customJSON: return "Edit and load a strategies document"
        case .units: return "Millimetres, centimetres and inches"
        case .ambient: return "16.sdp without passing a configuration"
        case .platformViews: return "Layouts without SwiftUI"
        case .metal: return "The same factors inside a shader"
        }
    }

    var symbol: String {
        switch self {
        case .window: return "macwindow"
        case .strategies: return "chart.bar.xaxis"
        case .conditions: return "rotate.right"
        case .text: return "textformat.size"
        case .percent: return "percent"
        case .resize: return "arrow.up.left.and.arrow.down.right"
        case .customCode: return "function"
        case .customJSON: return "curlybraces"
        case .units: return "ruler"
        case .ambient: return "bolt"
        case .platformViews: return "square.stack.3d.up"
        case .metal: return "cpu"
        }
    }
}
