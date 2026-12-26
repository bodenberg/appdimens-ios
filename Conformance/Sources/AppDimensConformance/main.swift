// Adapter between the shared AppDimens vectors and this library. It only calls public API and
// never computes an answer itself. Protocol: conformance/README.md in bodenberg/appdimens.
//
//     python3 <hub>/conformance/run.py -- Conformance/.build/release/AppDimensConformance
import AppDimensCustom
import AppDimensPercent
import AppDimensResize
import AppDimensStrategies
import AppDimensUnits
import Foundation

struct Screen: Decodable {
    let width, height, smallestWidth, density, fontScale: Double
    let landscape, multiWindow: Bool
    let device: String

    var configuration: DimensConfiguration {
        DimensConfiguration(screenWidth: width, screenHeight: height, displayScale: density, fontScale: fontScale,
                            isInMultiWindowMode: multiWindow, smallestScreenWidth: smallestWidth)
    }
    var snapshot: ScreenSnapshot {
        ScreenSnapshot(widthDp: width, heightDp: height, smallestWidthDp: smallestWidth, density: density,
                       fontScale: fontScale, isLandscape: landscape, isMultiWindow: multiWindow,
                       device: DeviceClass(rawValue: device)!)
    }
}

struct Input: Decodable {
    var strategy, qualifier, inverter, name, kind, axis, unit, to, from, formula, document: String?
    var aspectRatio, ignoreMultiWindow, px: Bool?
    var sensitivity, base, percent, value, ppi, density, fontScale, min, max, step, limit: Double?
    var screen: Screen?
}

struct Request: Decodable {
    let id, op: String
    let input: Input
    enum CodingKeys: String, CodingKey { case id, op, input = "in" }
}

struct Answer: Encodable {
    var id = ""
    var value, first, last, factor, dp, spDp: Double?
    var count: Int?
    var nonFinite, error, accepted: Bool?
    var rules: [String]?
    var unsupported: String?
}

let qualifiers: [String: DpQualifier] = ["SMALL_WIDTH": .smallWidth, "WIDTH": .width, "HEIGHT": .height]
let inverters: [String: Inverter] = [
    "DEFAULT": .default, "PH_TO_LW": .phToLw, "PW_TO_LH": .pwToLh, "LH_TO_PW": .lhToPw, "LW_TO_PH": .lwToPh,
    "SW_TO_LH": .swToLh, "SW_TO_LW": .swToLw, "SW_TO_PH": .swToPh, "SW_TO_PW": .swToPw,
]
var documents: [String: ScalingStrategyJSON.Document] = [:]

func size(_ i: Input) -> Double {
    let c = i.screen!.configuration, strategy = DimensStrategy(rawValue: i.strategy!)!
    let builder = i.kind == "dp" ? i.base!.dimen(strategy) : i.base!.dimenSp(strategy, fontScale: i.kind == "sp")
    return i.px! ? builder.px(c) : builder.resolve(c)
}

func unit(_ i: Input) -> Double {
    // The screen only carries the density and the font scale here; its size does not matter.
    let c = DimensConfiguration(screenWidth: 300, screenHeight: 533, displayScale: i.density!, fontScale: i.fontScale!)
    let v = i.value!, ppi = i.ppi! / i.density!, u = DimenPhysicalUnits.self // points per inch
    switch (i.unit!, i.to!) {
    case ("mm", "dp"): return u.toDpFromMm(v, pointsPerInch: ppi)
    case ("cm", "dp"): return u.toDpFromCm(v, pointsPerInch: ppi)
    case ("inch", "dp"): return u.toDpFromInch(v, pointsPerInch: ppi)
    case ("mm", "px"): return u.toPxFromMm(v, c, pointsPerInch: ppi)
    case ("cm", "px"): return u.toPxFromCm(v, c, pointsPerInch: ppi)
    case ("inch", "px"): return u.toPxFromInch(v, c, pointsPerInch: ppi)
    case ("mm", "sp"): return u.toSpFromMm(v, c, pointsPerInch: ppi)
    case ("cm", "sp"): return u.toSpFromCm(v, c, pointsPerInch: ppi)
    case ("inch", "sp"): return u.toSpFromInch(v, c, pointsPerInch: ppi)
    default: fatalError("unknown unit \(i.unit!) to \(i.to!)")
    }
}

func radius(_ i: Input) -> Double {
    let c = DimensConfiguration(screenWidth: 300, screenHeight: 533, displayScale: i.density!, fontScale: i.fontScale!)
    let type = UnitType(rawValue: i.unit!)!, ppi = i.ppi! / i.density!
    return i.from == "diameter" ? DimenPhysicalUnits.radiusFromDiameter(i.value!, type, c, pointsPerInch: ppi)
        : DimenPhysicalUnits.radiusFromCircumference(i.value!, type, c, pointsPerInch: ppi)
}

func answer(_ op: String, _ i: Input) throws -> Answer {
    switch op {
    case "factor":
        // The factor is the size of base 1.
        return Answer(value: AppDimens.resolve(1, strategy: DimensStrategy(rawValue: i.strategy!)!, configuration: i.screen!.configuration,
            qualifier: qualifiers[i.qualifier!]!, inverter: inverters[i.inverter!]!, ignoreMultiWindows: i.ignoreMultiWindow!,
            applyAspectRatio: i.aspectRatio!, sensitivityK: i.sensitivity))
    case "name":
        let c = i.screen!.configuration
        AppDimens.update(c)
        guard let v = callName(i.name!, i.base!, c) else { return Answer(unsupported: "name " + i.name!) }
        // `16.sdp` and `16.sdp(c)` are separate code: a difference is reported as a wrong answer.
        return Answer(value: v.explicit == v.ambient ? v.explicit : .nan)
    case "size":
        return Answer(value: size(i))
    case "space":
        let c = i.screen!.configuration, p = i.percent!
        switch i.axis! {
        case "WIDTH": return Answer(value: p.spaceW(c))
        case "HEIGHT": return Answer(value: p.spaceH(c))
        default: return Answer(value: p.spaceSw(c))
        }
    case "unit":
        return Answer(value: unit(i))
    case "radius":
        return Answer(value: radius(i))
    case "resize":
        let steps = DimensResize.steps(minimum: i.min!, maximum: i.max!, step: i.step!)
        return Answer(value: DimensResize.largestFitting(steps) { $0 <= i.limit! })
    case "resizeSteps":
        let steps = DimensResize.steps(minimum: i.min!, maximum: i.max!, step: i.step!)
        return Answer(first: steps.first, last: steps.last, count: steps.count)
    case "expression":
        guard let strategy = try? scalingFormula(i.formula!) else { return Answer(error: true) }
        let v = strategy.resolve(screen: i.screen!.snapshot).scale(i.base!)
        return v.isFinite ? Answer(value: v) : Answer(nonFinite: true)
    case "document":
        ScalingStrategies.resetForTesting()
        return Answer(accepted: (try? ScalingStrategies.load(json: i.document!)) != nil)
    case "custom":
        if documents[i.document!] == nil {
            documents[i.document!] = try ScalingStrategyJSON.parse(i.document!, lookup: { ScalingStrategies[$0]?.config })
        }
        let id = i.strategy!
        guard let config = documents[i.document!]!.configs[id] ?? ScalingStrategies[id]?.config else {
            return Answer(unsupported: "strategy " + id)
        }
        let r = try ScalingStrategy(id, config: config).resolve(screen: i.screen!.snapshot)
        return Answer(factor: r.factor, dp: r.scale(i.base!), spDp: r.scaleSpDp(i.base!), rules: r.appliedRules)
    default:
        return Answer(unsupported: op)
    }
}

guard CommandLine.arguments.count == 3 else {
    FileHandle.standardError.write(Data("usage: AppDimensConformance <requests> <answers>\n".utf8))
    exit(2)
}
let decoder = JSONDecoder(), encoder = JSONEncoder()
encoder.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "inf", negativeInfinity: "-inf", nan: "nan")
var output = Data()
for line in try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])).split(separator: UInt8(ascii: "\n")) {
    let request = try decoder.decode(Request.self, from: line)
    var result = try answer(request.op, request.input)
    result.id = request.id
    output.append(try encoder.encode(result))
    output.append(UInt8(ascii: "\n"))
}
try output.write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
