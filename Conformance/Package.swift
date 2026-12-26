// swift-tools-version: 5.9
import PackageDescription

// Kept apart from the library's own manifest so apps never see this executable.
let package = Package(
    name: "Conformance",
    platforms: [.macOS(.v10_15)],
    dependencies: [.package(name: "AppDimensDynamic", path: "..")],
    targets: [
        .executableTarget(name: "AppDimensConformance", dependencies: [
            "AppDimens", "AppDimensStrategies", "AppDimensAuto", "AppDimensDensity", "AppDimensDiagonal", "AppDimensFill",
            "AppDimensFit", "AppDimensFluid", "AppDimensInterpolated", "AppDimensLogarithmic", "AppDimensPercent",
            "AppDimensPerimeter", "AppDimensPower", "AppDimensResize", "AppDimensUnits", "AppDimensCustom",
        ].map { .product(name: $0, package: "AppDimensDynamic") })
    ]
)
