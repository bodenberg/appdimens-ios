import AppDimensAuto
import AppDimensDensity
import AppDimensDiagonal
import AppDimensDynamic
import AppDimensFill
import AppDimensFit
import AppDimensFluid
import AppDimensInterpolated
import AppDimensLogarithmic
import AppDimensPercent
import AppDimensPerimeter
import AppDimensPower

/// A built-in strategy, its accessor and when to choose it.
struct StrategyInfo: Identifiable {
    let strategy: DimensStrategy
    /// What goes before `sdp`, `hdp` or `wdp` in the accessor (`pw` in `16.pwsdp`).
    let prefix: String
    let summary: String
    /// The accessor itself, for the smallest width.
    let accessor: (Double, DimensConfiguration) -> Double

    var id: String { strategy.rawValue }

    /// The name you write in code for these options, such as `pwhdpia`.
    func accessorName(_ axis: DpQualifier, aspectRatio: Bool, ignoreMultiWindows: Bool) -> String {
        if strategy == .plain || strategy == .physical { return "dynamic(.\(strategy.rawValue))" }
        let letter = axis == .smallWidth ? "s" : axis == .height ? "h" : "w"
        return prefix + letter + "dp" + (ignoreMultiWindows ? "i" : "") + (aspectRatio ? "a" : "")
    }

    static let all: [StrategyInfo] = [
        .init(strategy: .scaled, prefix: "", summary: "Proportional to the window. The default choice.") { $0.sdp($1) },
        .init(strategy: .auto, prefix: "a", summary: "Proportional up to 480 pt, then grows slowly.") { $0.asdp($1) },
        .init(strategy: .percent, prefix: "p", summary: "The same line as scaled: a share of the design width.") { $0.psdp($1) },
        .init(strategy: .power, prefix: "pw", summary: "Softer growth: ratio to the power of 0.75.") { $0.pwsdp($1) },
        .init(strategy: .fluid, prefix: "f", summary: "From ×0.8 to ×1.2 between 320 and 768 pt.") { $0.fsdp($1) },
        .init(strategy: .interpolated, prefix: "i", summary: "Half fixed, half proportional.") { $0.isdp($1) },
        .init(strategy: .logarithmic, prefix: "log", summary: "Grows less and less on large windows.") { $0.logsdp($1) },
        .init(strategy: .diagonal, prefix: "dg", summary: "Follows the diagonal of the window.") { $0.dgsdp($1) },
        .init(strategy: .perimeter, prefix: "pr", summary: "Follows width plus height.") { $0.prsdp($1) },
        .init(strategy: .fit, prefix: "ft", summary: "The design always fits inside the window.") { $0.ftsdp($1) },
        .init(strategy: .fill, prefix: "fl", summary: "The design always covers the window.") { $0.flsdp($1) },
        .init(strategy: .density, prefix: "d", summary: "Multiplied by the display scale.") { $0.dsdp($1) },
        .init(strategy: .physical, prefix: "", summary: "Unchanged. For lengths already in physical units.") { $0.dynamic(.physical, $1) },
        .init(strategy: .plain, prefix: "", summary: "Unchanged. The value as written.") { $0.dynamic(.plain, $1) }
    ]
}
