import AppDimensDynamic
import SwiftUI

/// Lengths of the real world.
struct UnitsPage: View {
    @Environment(\.appDimensConfiguration) private var dimens
    @State private var pointsPerInch = DimenPhysicalUnits.devicePointsPerInch
    @State private var centimetres = 4.0

    var body: some View {
        DemoScroll {
            DemoCard("Ruler", note: "Apple does not publish the density of the panel, so the library starts from an estimate per device. Put a real ruler on the screen and adjust it.") {
                Ruler(centimetres: 5, pointsPerInch: pointsPerInch)
                ValueSlider(title: "Points per inch", value: $pointsPerInch, range: 80...240, step: 1)
            }
            DemoCard("To points") {
                ValueSlider(title: "Length", value: $centimetres, range: 0.5...10, step: 0.5, suffix: " cm")
                ValueRow("toDpFromCm(\(centimetres.shortText))",
                         points: DimenPhysicalUnits.toDpFromCm(centimetres, pointsPerInch: pointsPerInch), id: "cm")
                ValueRow("toDpFromMm(\((centimetres * 10).shortText))",
                         points: DimenPhysicalUnits.toDpFromMm(centimetres * 10, pointsPerInch: pointsPerInch), id: "mm")
                ValueRow("toDpFromInch(1)", points: DimenPhysicalUnits.toDpFromInch(1, pointsPerInch: pointsPerInch), id: "inch")
                ValueRow("toSpFromCm(\(centimetres.shortText))",
                         "\(DimenPhysicalUnits.toSpFromCm(centimetres, dimens, pointsPerInch: pointsPerInch).shortText) sp", id: "cmSp")
                ValueRow("toPxFromCm(\(centimetres.shortText))",
                         "\(DimenPhysicalUnits.toPxFromCm(centimetres, dimens, pointsPerInch: pointsPerInch).shortText) px", id: "cmPx")
            }
            DemoCard("Short form", note: "Uses the estimate for this device.") {
                ValueRow("1.cm", points: Double(1.cm), id: "short.cm")
                ValueRow("10.mm", points: Double(10.mm), id: "short.mm")
                ValueRow("1.inch", points: Double(1.inch), id: "short.inch")
            }
            DemoCard("Between units") {
                ValueRow("\(centimetres.shortText).cmToMm()", "\(centimetres.cmToMm().shortText) mm", id: "cmToMm")
                ValueRow("\(centimetres.shortText).cmToInch()", "\(centimetres.cmToInch().shortText) in", id: "cmToInch")
                ValueRow("1.inchToCm()", "\(1.inchToCm().shortText) cm", id: "inchToCm")
            }
            DemoCard("Circle", note: "A coin with a diameter of 2 cm, from radiusFromDiameter(2, .cm, dimens).") {
                let radius = DimenPhysicalUnits.radiusFromDiameter(2, .cm, dimens, pointsPerInch: pointsPerInch)
                Circle().fill(Color.accentColor.opacity(0.7)).frame(width: CGFloat(radius * 2), height: CGFloat(radius * 2))
                    .accessibilityHidden(true)
                ValueRow("radius", points: radius)
            }
        }
    }
}

private struct Ruler: View {
    let centimetres: Int
    let pointsPerInch: Double

    var body: some View {
        let millimetre = CGFloat(DimenPhysicalUnits.toDpFromMm(1, pointsPerInch: pointsPerInch))
        Canvas { context, _ in
            for tick in 0...(centimetres * 10) {
                let x = CGFloat(tick) * millimetre + 1
                let length: CGFloat = tick % 10 == 0 ? 24 : tick % 5 == 0 ? 17 : 10
                context.fill(Path(CGRect(x: x - 0.5, y: 0, width: 1, height: length)), with: .style(.primary))
                if tick % 10 == 0 {
                    context.draw(Text("\(tick / 10)").font(.caption2), at: CGPoint(x: x + 5, y: 34))
                }
            }
        }
        .frame(height: 44)
        .accessibilityElement()
        .accessibilityLabel("Ruler of \(centimetres) centimetres")
    }
}
