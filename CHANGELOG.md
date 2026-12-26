# Changelog

## 3.3.0 — proposed, not tagged yet

### Fixed
- **Resize no longer stops the app.** `DimensResize.steps`, and every `autoResize…` built on it, trapped on a reversed range, a step of zero or less, a step too small for the range, and an infinite bound. The rules are now those of every AppDimens library: a reversed range is swapped, an invalid step gives only the minimum, and there are at most 4,096 candidates. A step such as 0.1 no longer adds a duplicate next to the maximum.
- **Percentage of the box.** `autoResizeTextPercent` measured the window instead of the box around the text. The new form takes `boxWidth:` and `boxHeight:`; the old one is deprecated and still uses the window.
- **Resize with Dynamic Type.** `autoResizeText` treated a dp or percent bound as sp, so the text was drawn larger than the bound when the font scale was not 1. In the same way, `autoResizeSquareSize` and `autoResizeSize` now apply the font scale to an sp bound.
- **Formulas and JSON from outside the app.** Extremely nested formulas, JSON or long `extends` chains overflowed the stack. Nesting is limited to 64 levels in a formula and 32 in a document, a formula to 300 operators, and `extends` chains can have any length.
- **Rotation in SwiftUI.** After a rotation, `.appDimens()` compared the new window with the screen from before it, so a full-screen window counted as split view and the `i` variants (`16.sdpi`) stopped scaling.
- `explain()` stopped the app when a number did not fit in an `Int`.
- A strategies document with a trailing comma, or with `rules` that is not an array, is now rejected, as on the other platforms.
- A `sensitivityK` that is not finite falls back to the default in `scaled` and `percent` too.

### Changed
- In `autoResizeText`, `autoResizeSquareSize` and `autoResizeSize`, a step of zero gives only the minimum. It used to mean 0.01.

### Added
- `DimensResize.autoResizeSizePercent(boxWidth:boxHeight:minPercent:maxPercent:…)` for sizes in points.
- `DimensConfiguration(…, smallestScreenWidth:)` for a window whose device has a different shorter side (Android `smallestScreenWidthDp` in split screen). Without it, the shorter side of the window is used, as before.
- The 15,347 conformance cases shared by every AppDimens library run on macOS and Linux in CI (`Conformance/`).
- `LLMS.txt`.
- Example app for iPhone, iPad and Mac (`Examples/AppDimensExample`), tested on simulators in CI. It replaces the two loose files in `Examples`.
- **`AppDimensCustom`: custom scaling strategies**, a port of Android `appdimens-dynamic-custom`.
  - **Config format:** the same JSON as every AppDimens platform (`custom-strategy.schema.json`). It covers reference frame, axis, curves (linear, power, logarithmic, interpolated, constant, breakpoints, free-form text expression, closure), a per-value text formula, factor/value bounds, aspect ratio, font-scale policy, and rules per device class / screen range / orientation / multi-window.
  - **Composition:** `extend` from built-ins and presets.
  - **Simplest form:** one line of typed Swift with autocomplete — the programmable factor `CustomScaleStrategy { s in s.clamp(s.width / 360, 0.85, 1.8) }` (runs once per window) and the value formula `scalingFormula { $0.base * $0.pow($0.sw / 360, 0.8) }` / `ScalingStrategy.formula { … }`; the closures get a `ScreenScope` / `FormulaScope` with the same names as the text language. The same formula as text, for JSON and remote config: `try 16.cdp("base * pow(sw / 360, 0.8)")` (also `cdpPx`, `csp`, `cspPx` and the explicit-window forms), `@CustomDimension(16, formula: "…")`, `try scalingFormula("…")` (shared per text, or named with `id:`), `try ScalingStrategies.formula("…")` / `ScalingStrategy.formula("…")`. Formulas shaped `base * (…)` are screen-only: the `(…)` part is computed once per window. `explain()` shows the formula.
  - **APIs:** `ScalingStrategy.define`, `ScalingStrategies.load(json:|data:|resource:)`, `16.cdp(brand)` / `14.csp(brand)` / `16.cdp`, `@CustomDimension`, `.scalingStrategy(_:)`, `explain()`.
  - **Device class** comes from UI mode, platform and size, and can be overridden.
  - **Tests:** `CustomStrategyTests`, including the cross-platform parity fixture.

## 3.2.0 — Android 3.2 parity, zero-argument API, production hardening

### Fixed
- `Inverter.default` no longer swaps height and width in landscape: `hdp`/`wdp` always use the window axis, exactly like Android (`DEFAULT -> Unit`).
- Invalid configuration inputs (zero, negative, NaN, infinite) are normalized to the design reference instead of trapping.
- The SwiftUI provider measures the full window (safe-area and keyboard insets added back), so showing the keyboard no longer rescales the interface.

### Added
- Compose-style zero-argument accessors on every number: `16.sdp`, `16.ssp`, `16.pwsdp`, `25.spaceW` … backed by a thread-safe ambient window snapshot (`AppDimens.configuration`, `update`, `observe`, `configurationVersion`).
- Swift Observation integration: on iOS 17 / macOS 14 / tvOS 17 / watchOS 10 / visionOS, SwiftUI bodies reading `16.sdp` re-evaluate on window changes.
- `AppDimens.startAutomaticUpdates()` for UIKit (tracker view + scene/orientation/Dynamic Type notifications) and AppKit (key-window tracking).
- Android-faithful builders: `scaledDp()`, `scaledSp()`, `<strategy>Dp()`, `<strategy>Sp()`, `<strategy>ScaledDp()`, `dimen(_:)` with priority 1–4 resolution, `finalQualifierResolver`, per-entry inverter and font scale.
- Facilitators with Android signatures for every family and satellite: `Rotate`, `Mode`, `Qualifier`, `Screen` + `Px`, `Plain`, `PlainPx`.
- Android `Px` spellings (`sdpPxPh`, `sspPxa` …) and pixel variants for every inverter.
- Percent `space` family with ambient, `i`, `Px`, `Sp` variants; Android-named physical unit conversions (`toDpFromMm` …, `radiusFromCircumference`) and ambient `5.mm`.
- Metal: 96-byte uniforms with every strategy factor, `metalSource` MSL helpers, `makeLibrary`, `setAppDimensUniforms` for render and compute encoders.
- `DimensFactors` covers every strategy, plus in-place buffer resolution.
- `UIFont.ssp/sem`, `NSFont.ssp`, `UiModeType.platformDefault`, `.appDimensConfiguration(_:)` for previews.
- Test suite: Android Float32 parity, concurrency (torn-read detection), Observation, builders, facilitators, Metal layout, performance. CI: Linux (Swift 5.10 / 6.1), Swift 6 language mode, release performance run, generated-catalog check.

### Changed
- All factors are precomputed once per window (`DimenMetrics`); kernels never evaluate `log`/`pow`/`sqrt` per call.
- Extensions target the `DimensNumber` protocol (all numeric types and `CGFloat`).
- See [Migration](Documentation/MIGRATION.md#from-31x-ios) for source changes from 3.1.x.

## 3.1.6 — complete direct port

- Ported the principal common/core/plain/scaled API with a stable window/scene configuration.
- Ported all Android satellite modules: auto, density, diagonal, fill, fit, fluid, interpolated, logarithmic, percent, perimeter, power, resize and units.
- Added aggregate `AppDimensDynamic` and Apple-specific `AppDimensMetal` products.
- Added automatic SwiftUI/UIKit window discovery and cross-module parity tests.
