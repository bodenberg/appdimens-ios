# Mathematics and calculus

[Documentation hub](README.md) · [Strategy catalog](STRATEGIES.md) · [API](API.md)

This is the formal reference for the equations implemented by AppDimens. All screen dimensions are **logical Apple points**, not physical pixels.

![Comparison of scaling curves](images/scaling-curves.svg)

## 1. Notation and axioms

| Symbol | Meaning |
|---|---|
| `v` | Design token supplied by the application |
| `w`, `h` | Current window width and height in points |
| `s = min(w,h)` | Smallest window dimension |
| `d` | Dimension selected by `DpQualifier` and `Inverter` |
| `Bw = 300`, `Bh = 533` | Reference width and height |
| `r = d/Bw` | Linear scale ratio |
| `σ` | `displayScale`, in pixels per point |
| `φ` | `fontScale`, representing the user's text-size preference |

The reference canvas is `300 × 533`. Consequently its diagonal is
`sqrt(300² + 533²) ≈ 611.6282` and its half-perimeter measure is `300 + 533 = 833`.
The code divides by the literal `611.6305`, the constant every AppDimens library ships, so that all platforms give the same number (the difference is about 4 parts in a million).
Every geometric input is clamped to a positive value by `DimensConfiguration`, so division and logarithms have a valid domain.

## 2. Selecting the effective dimension

`DpQualifier` chooses `.smallWidth`, `.width`, or `.height`. The inverter can swap the axis in portrait or landscape before the equation runs. This distinction matters in split view: the **window**, rather than the device's full display, is the correct responsive boundary.

```swift
let c = DimensConfiguration(screenWidth: 390, screenHeight: 844)
c.dimension(.smallWidth) // 390
c.dimension(.width)      // 390
c.dimension(.height)     // 844
```

## 3. Complete equation table

| Strategy | Result | Mathematical character |
|---|---|---|
| scaled | `v × d/300` | linear |
| density | `v × σ` | window-independent; follows the display scale |
| auto | `v × d/300` for `d ≤ 480`; `v × [480/300 + 0.4 ln(1+(d−480)/300)]` beyond | linear on phones, damped on tablets |
| diagonal | `v × hypot(w,h)/611.6305` | Euclidean geometry |
| perimeter | `v × (w+h)/833` | arithmetic combination of axes |
| fit | `v × min(sm/300,lg/533)` (sm/lg = smaller/larger window side) | contain; limiting axis wins |
| fill | `v × max(sm/300,lg/533)` | cover; expanding axis wins |
| interpolated | `v × [1+(r−1)t]`, `t = 0.5` | affine blend |
| power | `v × rᵖ` | sublinear for `0<p<1`, linear at `p=1` |
| percent | `v × d/300` (same curve as scaled); literal `spaceW`: `percent/100 × d` | proportional / literal axis percentage |
| fluid | `v × lerp(a,b,clamp((d−L)/(U−L),0,1))` | bounded linear ramp |
| logarithmic | `v × [1+0.4 ln(r)]` if `r≥1`; `v × [1−0.4 ln(1/r)]` otherwise | strongly damped |
| plain / physical | `v` | identity; conversion is handled by `DimenPhysicalUnits` |

Constants are fixed exactly as on Android: `p = 0.75`, `t = 0.5`, fluid `a = 0.8`, `b = 1.2`, `L = 320`, `U = 768`; auto is linear up to 480 and adds `0.4·ln(1 + (d−480)/300)` beyond. Fit/fill use the window's smaller/larger side (`sm/lg`), not width/height.

### Worked example: a 16-point token

For a `390 × 844` window and the default smallest-width qualifier, `r = 390/300 = 1.3`:

* scaled: `16 × 1.3 = 20.8 pt`;
* power with `p=0.75`: `16 × 1.3⁰·⁷⁵ ≈ 19.48 pt`;
* interpolated with `t=0.5`: `16 × (1 + 0.3×0.5) = 18.4 pt`;
* logarithmic: `16 × (1 + 0.4 ln(1.3)) ≈ 17.68 pt`;
* literal percent `10.spaceW`: `10/100 × 390 = 39 pt`.

## 4. Aspect-ratio correction

The optional scaled branch computes `aspect = max(w,h)/min(w,h)`, normalizes it against `1.78`, and takes its natural logarithm, `L = ln(aspect/1.78)`. The default sensitivity is `k = 0.08/30 ≈ 0.0026667`, and `sensitivityK` replaces it.

| Strategy | With the correction |
|---|---|
| scaled, percent | `v × [1 + (d − 300) × (1/300 + k·L)]` |
| all the others | `v × factor × (1 + k·L)` |

At the reference width (`d = 300`) scaled and percent do not change, and a 1.78 window changes nothing in any strategy because `L = 0`. The correction is deliberately opt-in: changing aspect ratio must not silently change established design tokens. Use it only after testing tall phones, iPad split view, landscape, and resizable macOS windows.

## 5. Continuity, monotonicity, and derivatives

For positive dimensions, scaled, diagonal, perimeter, fit, and fill are continuous. Fit/fill are not differentiable exactly where `sm/300 = lg/533`, because the controlling axis changes, but their values do not jump.

For power, `f(r)=v rᵖ` and `f′(r)=vp rᵖ⁻¹`. A `p` below one progressively reduces the slope; a negative power reverses monotonicity and is rarely appropriate for UI sizing. For the large-screen logarithmic branch, `f′(r)=0.4v/r`, so growth continually slows. Interpolated has constant derivative `vt` with `t = 0.5` (halfway between fixed and scaled).

Fluid is continuous at both clamps. Inside the interval its derivative is `v(b−a)/(U−L)`; outside it is zero. If the viewport span is zero, the implementation selects the lower scale below the threshold and the upper scale at or above it, avoiding division by zero.

## 6. Text, pixels, and physical units

Apple layout uses points. A pixel result is `points × displayScale`; it should normally be used only for raster buffers or pixel-aligned drawing. Text with Dynamic Type uses `geometry × fontScale`. Do not use density scaling for ordinary spacing, because SwiftUI and UIKit already rasterize points correctly.

Physical conversion uses `2.54 cm = 1 in` and `25.4 mm = 1 in`, and multiplies inches by `pointsPerInch`. The default is `devicePointsPerInch`, an estimate per device family (163 on iPhone, 132 on iPad, 110 on Mac, 160 elsewhere); pass `pointsPerInch: 72` for typographic points. Device `displayScale` is not physical PPI. Supply calibrated `pixelsPerInch` when a physical measurement must become pixels.

### Custom strategies

`AppDimensCustom` evaluates once per window configuration:

```
r   = A(window) / A(reference),   A ∈ {sw, w, h, min, max, √(w²+h²), w+h}
F   = clamp( c(r) · m · (1 + k·ln(AR/1.78))^[ar], Fmin, Fmax )   (crossed bounds → Fmax)
pt  = T( clamp_|·|( v · F, Vmin, Vmax ) )
c(r) ∈ { r, r^e, 1 + k·ln r, 1 + (r−1)·t, f, piecewise linear over A(window) }
text = pt · φ(fontScale),  φ ∈ { follow: s, ignore: 1, clamp(M): min(s, M) }
```

With reference 300×533 and axis `sw`, the curves `r`, `r^0.75`, `1+0.4·ln r` and `1+(r−1)/2` reproduce scaled, power, logarithmic and interpolated. Matching rules patch the configuration in declaration order, with ranges `[min, max)`.

## 7. Precision and rounding

The engine returns IEEE-754 `Double`. Preserve it through calculations, convert to `CGFloat` only at the UI boundary, and let the renderer place the result on the device pixel grid. Repeated integer rounding creates accumulated drift in stacks and grids. For explicit pixel alignment, round in pixel space: `round(points × σ) / σ`.

## 8. Complexity and caching

All strategies are `O(1)`. `DimensFactors` precomputes immutable ratios for repeated hot-loop use. Resize is different: candidate construction is `O(n)` and `largestFitting` is `O(log n)`, provided the `fits` predicate is monotonic.

## 9. Verification checklist

Test the `300 × 533` identity canvas, a phone portrait and landscape, iPad full screen, narrow split view, large Dynamic Type, and a non-integer display scale if your platform supports it. Also check values immediately below, at, and above every fluid or auto breakpoint.
