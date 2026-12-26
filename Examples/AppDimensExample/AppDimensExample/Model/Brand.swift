import AppDimensCustom

/// Strategies written in code. Declare each one once: the factor is computed once per window.
enum Brand {
    /// Configured: reference screen, curve, limits, font-scale policy and a rule for large devices.
    static let main: ScalingStrategy = {
        do {
            return try ScalingStrategy.define("example.main",
                reference: ReferenceScreen(width: 360, height: 640),
                curve: .power(0.8), minFactor: 0.85, maxFactor: 1.6, fontScale: .clamp(1.3),
                rules: [.on([.tablet, .desktop], ScalingPatch(curve: .logarithmic(0.4)), name: "large")])
        } catch {
            fatalError("The strategy written above is invalid: \(error)")
        }
    }()

    /// Factor closure: you return the number that multiplies every value.
    static let card = CustomScaleStrategy(id: "example.card") { s in s.clamp(s.width / 360, 0.85, 1.8) }

    /// Formula closure: you return the final value.
    static let hud = scalingFormula(id: "example.hud") { s in
        s.tablet ? s.base * 1.2 : s.base * s.pow(s.sw / 360, 0.8)
    }

    /// Fixed points joined by straight lines, on the width of the window.
    static let steps: ScalingStrategy = {
        do {
            return try ScalingStrategy.define("example.steps", axis: .width,
                curve: .breakpoints([Breakpoint(360, 1), Breakpoint(600, 1.25), Breakpoint(840, 1.5)]))
        } catch {
            fatalError("The strategy written above is invalid: \(error)")
        }
    }()

    static let all: [(name: String, code: String, strategy: ScalingStrategy)] = [
        ("Configured", "ScalingStrategy.define(…)", main),
        ("Factor closure", "CustomScaleStrategy { s in s.clamp(s.width / 360, 0.85, 1.8) }", card),
        ("Formula closure", "scalingFormula { s in s.tablet ? s.base * 1.2 : … }", hud),
        ("Breakpoints", ".breakpoints([360: 1, 600: 1.25, 840: 1.5])", steps)
    ]
}
