@_exported import AppDimens
import Foundation

/// Screen metric used to resolve [ResizeBound.percent] — matches sdp/wdp/hdp
/// axes (Android `typealias ResizeAxisQualifier = DpQualifier`).
public typealias ResizeAxisQualifier = DpQualifier

/// One end of a resize range or the step granularity — port of Android
/// `ResizeBound` (sealed class → enum with associated values).
public enum ResizeBound: Hashable, Sendable {
    /// Logical dp already chosen by the caller (e.g. `16.sdp` → pass 16).
    case fixedDp(Double)
    /// sp value; converts points with `fontScale` (like `COMPLEX_UNIT_SP`).
    case fixedSp(Double)
    /// `value` is 0–100 of `axis`.
    case percent(Double, ResizeAxisQualifier)

    /// Android `resolveToPx(configuration, density, fontScale)` — px = dp × density.
    /// A density that is not a positive number counts as 1, like in ``DimensConfiguration``.
    @inlinable public func resolveToPx(_ configuration: DimensConfiguration, density: Double, fontScale: Double) -> Double {
        let density = density.isFinite && density > 0 ? density : 1
        let fs = fontScale > 0 ? fontScale : 1
        switch self {
        case .fixedDp(let dp): return max(0, dp) * density
        case .fixedSp(let sp): return max(0, sp) * density * fs
        case .percent(let p, let axis):
            let axisDp = configuration.dimension(axis)
            return min(max(p, 0), 100) / 100 * axisDp * density
        }
    }

    /// iOS convenience — resolves to points with the configuration's scale.
    @inlinable public func resolveToPoints(_ configuration: DimensConfiguration) -> Double {
        switch self {
        case .fixedDp(let dp): return max(0, dp)
        case .fixedSp(let sp): return max(0, sp) * configuration.fontScale
        case .percent(let p, let axis): return min(max(p, 0), 100) * configuration.dimension(axis) / 100
        }
    }
}

@inlinable public func resizeFixedDp(_ dp: Double) -> ResizeBound { .fixedDp(dp) }
@inlinable public func resizeFixedSp(_ sp: Double) -> ResizeBound { .fixedSp(sp) }
/// % of the smallest screen side (sw).
@inlinable public func resizePercentSw(_ percent: Double) -> ResizeBound { .percent(percent, .smallWidth) }
/// % of the screen width.
@inlinable public func resizePercentW(_ percent: Double) -> ResizeBound { .percent(percent, .width) }
/// % of the screen height.
@inlinable public func resizePercentH(_ percent: Double) -> ResizeBound { .percent(percent, .height) }

/// Basis for `*Percent` auto-resize bounds (Android `AutoResizePercentBasis`).
public enum AutoResizePercentBasis: String, Sendable, CaseIterable {
    case height       /// Inner content height.
    case width        /// Inner content width.
    case minSide      /// `min(inner width, inner height)`.
}

public enum DimensResize {
    /// Most candidates a range may have (Android `MAX_RESIZE_STEPS`).
    public static let maximumSteps = 4096

    /// Ascending candidates `minimum, minimum + step, …` up to `maximum`, which is always the last
    /// one unless the limit of ``maximumSteps`` is reached first (Android `buildResizeStepsPx`).
    ///
    /// Never traps: a reversed range is swapped, a step that is not a positive finite number gives
    /// only the minimum, and a range without a finite minimum (or with a NaN) gives no candidates.
    @inlinable public static func steps(minimum: Double, maximum: Double, step: Double) -> [Double] {
        guard !minimum.isNaN && !maximum.isNaN else { return [] }
        let low = min(minimum, maximum), high = max(minimum, maximum)
        guard low.isFinite else { return [] }
        guard step > 0 && step.isFinite else { return [low] }
        // A step that ends within 0.0001 × step of the maximum lands on it.
        let whole = ((high - low) / step + 1e-4).rounded(.down)
        let count = whole < Double(maximumSteps) ? Int(whole) + 1 : maximumSteps
        var values: [Double] = []
        values.reserveCapacity(count + 1)
        // Multiplying instead of adding keeps rounding errors from piling up.
        for i in 0..<count { values.append(min(low + Double(i) * step, high)) }
        if count < maximumSteps && values[count - 1] < high {
            if values[count - 1] < high - step * 1e-4 { values.append(high) } else { values[count - 1] = high }
        }
        return values
    }

    /// Binary search over an ascending sorted ladder for the largest fitting value (0 when none fits).
    @inlinable public static func largestFitting(_ sorted: [Double], fits: (Double) -> Bool) -> Double {
        var l = 0, r = sorted.count - 1, answer: Double = 0
        while l <= r { let m = l + (r - l) / 2; if fits(sorted[m]) { answer = sorted[m]; l = m + 1 } else { r = m - 1 } }
        return answer
    }

    @available(*, deprecated, message: "Mixes dp and sp. Use ResizeBound.resolveToPoints(_:).")
    @inlinable public static func boundEngineValue(_ bound: ResizeBound, configuration: DimensConfiguration) -> Double {
        switch bound {
        case .fixedDp(let dp): return max(0, dp)
        case .fixedSp(let sp): return max(0, sp)
        case .percent(let p, let axis): return min(max(p, 0), 100) * configuration.dimension(axis) / 100
        }
    }

    /// Bound of a text range in sp: a dp or percent bound is divided by the font scale, so the
    /// text is drawn at that size.
    @inlinable static func spValue(_ bound: ResizeBound, _ c: DimensConfiguration) -> Double {
        if case .fixedSp(let sp) = bound { return max(0, sp) }
        return bound.resolveToPoints(c) / c.fontScale
    }

    /// Auto-resize text (Android `autoResizeTextSp`): finds the largest sp in
    /// `min…max` that satisfies `fits`. `fits` receives candidate sp values.
    @inlinable public static func autoResizeText(min minimum: ResizeBound, max maximum: ResizeBound,
        step: ResizeBound = .fixedSp(1), configuration: DimensConfiguration = AppDimens.configuration,
        maxLines: Int? = nil, fits: (Double) -> Bool) -> Double {
        let ladder = steps(minimum: spValue(minimum, configuration), maximum: spValue(maximum, configuration),
                           step: spValue(step, configuration))
        return largestFitting(ladder, fits: fits)
    }

    /// Auto-resize square size (Android `autoResizeSquareSize`): largest side
    /// in points satisfying `fits`.
    @inlinable public static func autoResizeSquareSize(min minimum: ResizeBound, max maximum: ResizeBound,
        step: ResizeBound = .fixedDp(1), configuration: DimensConfiguration = AppDimens.configuration,
        fits: (Double) -> Bool) -> Double {
        let ladder = steps(minimum: minimum.resolveToPoints(configuration), maximum: maximum.resolveToPoints(configuration),
                           step: step.resolveToPoints(configuration))
        return largestFitting(ladder, fits: fits)
    }

    /// Auto-resize width/height size — same ladder search with explicit bounds.
    @inlinable public static func autoResizeSize(min: ResizeBound, max: ResizeBound,
        step: ResizeBound = .fixedDp(1), configuration: DimensConfiguration = AppDimens.configuration,
        fits: (Double) -> Bool) -> Double {
        autoResizeSquareSize(min: min, max: max, step: step, configuration: configuration, fits: fits)
    }

    // ── Range as a percentage of the box ─────────────────────────────────────

    /// `percent` (0–100) of the box edge chosen by `basis`, in points. A box side that is not a
    /// positive finite number counts as 0.
    @inlinable static func percentOfBox(_ percent: Double, _ width: Double, _ height: Double,
                                        _ basis: AutoResizePercentBasis) -> Double {
        let w = width.isFinite ? max(0, width) : 0, h = height.isFinite ? max(0, height) : 0
        let edge: Double
        switch basis {
        case .height: edge = h
        case .width: edge = w
        case .minSide: edge = min(w, h)
        }
        return min(max(percent, 0), 100) / 100 * edge
    }

    /// Largest text size, in sp, whose range is a percentage of the **box** the text goes in
    /// (Android `autoResizeTextSpPercent`).
    ///
    /// - Parameters:
    ///   - boxWidth: Width available to the text in points, without padding.
    ///   - boxHeight: Height available to the text in points, without padding.
    ///   - minPercent: Smallest drawn size, 0–100 % of the edge chosen by `percentBasis`.
    ///   - maxPercent: Largest drawn size, same unit.
    ///   - stepSp: Distance between candidates in sp.
    ///   - fits: Receives a candidate in sp; multiply it by the font scale to measure in points.
    @inlinable public static func autoResizeTextPercent(boxWidth: Double, boxHeight: Double,
        minPercent: Double, maxPercent: Double, stepSp: Double = 2, percentBasis: AutoResizePercentBasis = .height,
        configuration: DimensConfiguration = AppDimens.configuration, fits: (Double) -> Bool) -> Double {
        let ladder = steps(minimum: percentOfBox(minPercent, boxWidth, boxHeight, percentBasis) / configuration.fontScale,
                           maximum: percentOfBox(maxPercent, boxWidth, boxHeight, percentBasis) / configuration.fontScale,
                           step: stepSp)
        return largestFitting(ladder, fits: fits)
    }

    /// Largest size, in points, whose range is a percentage of the **box** (Android
    /// `autoResizeWidthSizePercent`, `autoResizeHeightSizePercent` and `autoResizeSquareSizePercent`,
    /// chosen with `percentBasis`). `boxWidth` and `boxHeight` are in points, without padding.
    @inlinable public static func autoResizeSizePercent(boxWidth: Double, boxHeight: Double,
        minPercent: Double, maxPercent: Double, stepDp: Double = 2, percentBasis: AutoResizePercentBasis = .minSide,
        fits: (Double) -> Bool) -> Double {
        let ladder = steps(minimum: percentOfBox(minPercent, boxWidth, boxHeight, percentBasis),
                           maximum: percentOfBox(maxPercent, boxWidth, boxHeight, percentBasis), step: stepDp)
        return largestFitting(ladder, fits: fits)
    }

    /// Uses the whole window as the box, so it only suits text that fills the window.
    @available(*, deprecated, message: "Measures the window, not the box. Pass boxWidth: and boxHeight:.")
    @inlinable public static func autoResizeTextPercent(minPercent: Double, maxPercent: Double,
        stepSp: Double = 2, percentBasis: AutoResizePercentBasis = .height,
        configuration: DimensConfiguration = AppDimens.configuration, maxLines: Int? = nil, fits: (Double) -> Bool) -> Double {
        autoResizeTextPercent(boxWidth: configuration.screenWidth, boxHeight: configuration.screenHeight,
            minPercent: minPercent, maxPercent: maxPercent, stepSp: stepSp, percentBasis: percentBasis,
            configuration: configuration, fits: fits)
    }
}
