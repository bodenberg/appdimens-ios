import AppDimensDynamic

/// Windows to try without leaving the current device.
struct SampleWindow: Identifiable, Hashable {
    let name: String
    let configuration: DimensConfiguration

    var id: String { name }

    static let all: [SampleWindow] = [
        .init(name: "Small phone", configuration: .init(screenWidth: 320, screenHeight: 568, displayScale: 2, uiMode: .normal)),
        .init(name: "Phone", configuration: .init(screenWidth: 393, screenHeight: 852, displayScale: 3, uiMode: .normal)),
        .init(name: "Phone, landscape", configuration: .init(screenWidth: 852, screenHeight: 393, displayScale: 3, uiMode: .normal)),
        .init(name: "Tablet", configuration: .init(screenWidth: 834, screenHeight: 1194, displayScale: 2, uiMode: .normal)),
        .init(name: "Tablet, split view", configuration: .init(screenWidth: 507, screenHeight: 1194, displayScale: 2, uiMode: .normal,
                                                               maximumWindowWidth: 834, maximumWindowHeight: 1194)),
        .init(name: "Desktop", configuration: .init(screenWidth: 1440, screenHeight: 900, displayScale: 2, uiMode: .desk)),
        .init(name: "Television", configuration: .init(screenWidth: 1920, screenHeight: 1080, displayScale: 2, uiMode: .television)),
        .init(name: "Car", configuration: .init(screenWidth: 800, screenHeight: 480, displayScale: 2, uiMode: .car)),
        .init(name: "Watch", configuration: .init(screenWidth: 198, screenHeight: 242, displayScale: 2, uiMode: .watch))
    ]
}

extension DimensConfiguration {
    /// The same window with another Dynamic Type scale.
    func with(fontScale: Double) -> DimensConfiguration {
        DimensConfiguration(screenWidth: screenWidth, screenHeight: screenHeight, displayScale: displayScale,
                            fontScale: fontScale, uiMode: uiMode, maximumWindowWidth: maximumWindowWidth,
                            maximumWindowHeight: maximumWindowHeight, isInMultiWindowMode: multiWindowOverride,
                            smallestScreenWidth: smallestScreenWidthOverride)
    }
}
