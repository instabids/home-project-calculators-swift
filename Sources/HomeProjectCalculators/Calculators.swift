import Foundation

/// Semantic version of the HomeProjectCalculators Swift package.
public let packageVersion = "1.0.0"

/// Aligned Open Home Quote Standard (OHQS) snapshot version.
public let ohqsVersion = "1.4.0"

/// Validation errors thrown when calculator inputs are non-finite or out of range.
public enum CalculatorError: Error, Equatable, Sendable {
    case invalidPositive(String)
    case invalidNonNegative(String)
    case invalidRange(String)
    case invalidOption(String)
}

/// Metadata describing one bundled pure-math residential sizing calculator.
public struct CalculatorInfo: Codable, Equatable, Sendable {
    public let slug: String
    public let function: String
    public let category: String
    public let webURL: String

    enum CodingKeys: String, CodingKey {
        case slug, function, category
        case webURL = "web_url"
    }
}

private let galPerCuFt = 7.480519
private let litersPerGal = 3.785412
private let sqftPerAcre = 43560.0
private let sqftPerSqM = 10.76391
private let cuftPerCuYd = 27.0
private let cuftPerCuM = 35.314667

private func requirePos(_ v: Double, _ name: String) throws {
    guard v.isFinite && v > 0 else {
        throw CalculatorError.invalidPositive("\(name) must be a finite number > 0")
    }
}

private func requireNonNeg(_ v: Double, _ name: String) throws {
    guard v.isFinite && v >= 0 else {
        throw CalculatorError.invalidNonNegative("\(name) must be a finite number >= 0")
    }
}

private func roundTo(_ v: Double, _ digits: Int) -> Double {
    let factor = pow(10.0, Double(digits))
    return (v * factor).rounded() / factor
}

private func ceilClean(_ v: Double) -> Int {
    Int(ceil(roundTo(v, 9)))
}

/// Zero-dependency pure-math residential trade geometry, sizing, and material-quantity calculators.
/// Maintained openly by InstaBids Labs, Inc. (MIT License). Physical quantities only — zero pricing.
public enum HomeCalculators {

    /// Returns metadata for all 36 bundled pure-math residential sizing calculators.
    public static func listCalculators() -> [CalculatorInfo] {
        [
            CalculatorInfo(slug: "roof-pitch", function: "roofPitch", category: "roofing-exterior", webURL: "https://instabids.ai/us/calculators/roof-pitch"),
            CalculatorInfo(slug: "roof-squares", function: "roofSquares", category: "roofing-exterior", webURL: "https://instabids.ai/us/calculators/roof-squares"),
            CalculatorInfo(slug: "siding-materials", function: "sidingMaterials", category: "roofing-exterior", webURL: "https://instabids.ai/us/calculators/siding-materials"),
            CalculatorInfo(slug: "gutter-downspout-sizing", function: "gutterDownspoutSizing", category: "roofing-exterior", webURL: "https://instabids.ai/us/calculators/gutter-guards"),
            CalculatorInfo(slug: "concrete", function: "concreteSlab", category: "concrete-masonry", webURL: "https://instabids.ai/us/calculators/concrete"),
            CalculatorInfo(slug: "sonotube-concrete", function: "sonotubeConcrete", category: "concrete-masonry", webURL: "https://instabids.ai/us/calculators/sonotube-concrete"),
            CalculatorInfo(slug: "asphalt", function: "asphaltTonnage", category: "concrete-masonry", webURL: "https://instabids.ai/us/calculators/asphalt"),
            CalculatorInfo(slug: "deck-boards", function: "deckBoards", category: "decking-fencing-carpentry", webURL: "https://instabids.ai/us/calculators/deck-boards"),
            CalculatorInfo(slug: "railing-baluster", function: "railingBalusters", category: "decking-fencing-carpentry", webURL: "https://instabids.ai/us/calculators/railing-baluster"),
            CalculatorInfo(slug: "fence-materials", function: "fenceMaterials", category: "decking-fencing-carpentry", webURL: "https://instabids.ai/us/calculators/fence-materials"),
            CalculatorInfo(slug: "board-foot", function: "boardFeet", category: "decking-fencing-carpentry", webURL: "https://instabids.ai/us/calculators/board-foot"),
            CalculatorInfo(slug: "stair-geometry", function: "stairGeometry", category: "decking-fencing-carpentry", webURL: "https://instabids.ai/us/calculators"),
            CalculatorInfo(slug: "wheelchair-ramp-slope", function: "wheelchairRampSlope", category: "decking-fencing-carpentry", webURL: "https://instabids.ai/us/calculators/wheelchair-ramp-slope"),
            CalculatorInfo(slug: "paint", function: "paintCoverage", category: "interior-finishes", webURL: "https://instabids.ai/us/calculators/paint"),
            CalculatorInfo(slug: "drywall", function: "drywallSheets", category: "interior-finishes", webURL: "https://instabids.ai/us/calculators/drywall"),
            CalculatorInfo(slug: "tile-grout-mortar", function: "tileAndMortar", category: "interior-finishes", webURL: "https://instabids.ai/us/calculators/tile-grout-mortar"),
            CalculatorInfo(slug: "backsplash-tile", function: "backsplashTile", category: "interior-finishes", webURL: "https://instabids.ai/us/calculators/backsplash-tile"),
            CalculatorInfo(slug: "hardwood-flooring", function: "hardwoodFlooring", category: "interior-finishes", webURL: "https://instabids.ai/us/calculators/hardwood-flooring"),
            CalculatorInfo(slug: "carpet", function: "carpetArea", category: "interior-finishes", webURL: "https://instabids.ai/us/calculators/carpet"),
            CalculatorInfo(slug: "attic-insulation-sizing", function: "atticInsulation", category: "interior-finishes", webURL: "https://instabids.ai/us/calculators/attic-insulation-sizing"),
            CalculatorInfo(slug: "btu-hvac-sizing", function: "btuHVACSizing", category: "hvac-plumbing-electrical", webURL: "https://instabids.ai/us/calculators/btu-hvac-sizing"),
            CalculatorInfo(slug: "cfm-airflow", function: "cfmAirflow", category: "hvac-plumbing-electrical", webURL: "https://instabids.ai/us/calculators/cfm-airflow"),
            CalculatorInfo(slug: "bathroom-exhaust-fan", function: "bathroomExhaustFan", category: "hvac-plumbing-electrical", webURL: "https://instabids.ai/us/calculators/bathroom-exhaust-fan"),
            CalculatorInfo(slug: "dehumidifier-sizing", function: "dehumidifierSizing", category: "hvac-plumbing-electrical", webURL: "https://instabids.ai/us/calculators/dehumidifier-sizing"),
            CalculatorInfo(slug: "water-heater-sizing", function: "waterHeaterSizing", category: "hvac-plumbing-electrical", webURL: "https://instabids.ai/us/calculators/water-heater-sizing"),
            CalculatorInfo(slug: "electrical-panel-load", function: "electricalPanelLoad", category: "hvac-plumbing-electrical", webURL: "https://instabids.ai/us/calculators/electrical-panel-load"),
            CalculatorInfo(slug: "solar-battery-sizing", function: "solarBatterySizing", category: "hvac-plumbing-electrical", webURL: "https://instabids.ai/us/calculators/solar-battery-sizing"),
            CalculatorInfo(slug: "mulch", function: "mulchVolume", category: "landscaping-pool", webURL: "https://instabids.ai/us/calculators/mulch"),
            CalculatorInfo(slug: "gravel", function: "gravelVolume", category: "landscaping-pool", webURL: "https://instabids.ai/us/calculators/gravel"),
            CalculatorInfo(slug: "artificial-turf", function: "artificialTurfArea", category: "landscaping-pool", webURL: "https://instabids.ai/us/calculators/artificial-turf"),
            CalculatorInfo(slug: "grass-seed", function: "grassSeed", category: "landscaping-pool", webURL: "https://instabids.ai/us/calculators/grass-seed"),
            CalculatorInfo(slug: "pool-pump-sizing", function: "poolPumpSizing", category: "landscaping-pool", webURL: "https://instabids.ai/us/calculators/pool-pump-sizing"),
            CalculatorInfo(slug: "square-footage", function: "squareFootage", category: "geometry-volume", webURL: "https://instabids.ai/us/calculators/square-footage"),
            CalculatorInfo(slug: "cubic-yard", function: "cubicYards", category: "geometry-volume", webURL: "https://instabids.ai/us/calculators/cubic-yard"),
            CalculatorInfo(slug: "pipe-volume", function: "pipeVolume", category: "geometry-volume", webURL: "https://instabids.ai/us/calculators/pipe-volume"),
            CalculatorInfo(slug: "tank-volume", function: "tankVolumeCylinder", category: "geometry-volume", webURL: "https://instabids.ai/us/calculators/tank-volume"),
        ]
    }

    // MARK: - 1. Roofing & Exterior

    public struct RoofPitchResult: Codable, Equatable, Sendable {
        public let pitchRatio: String
        public let risePer12: Double
        public let angleDegrees: Double
        public let slopePercent: Double
        public let pitchMultiplier: Double
    }

    public static func roofPitch(riseIn: Double, runIn: Double = 12.0) throws -> RoofPitchResult {
        try requireNonNeg(riseIn, "riseIn")
        try requirePos(runIn, "runIn")
        let ratio12 = (riseIn / runIn) * 12.0
        let angleDeg = atan2(riseIn, runIn) * (180.0 / Double.pi)
        let slopePct = (riseIn / runIn) * 100.0
        let mult = hypot(riseIn, runIn) / runIn
        let roundedRatio = roundTo(ratio12, 2)
        return RoofPitchResult(
            pitchRatio: "\(roundedRatio)/12",
            risePer12: roundedRatio,
            angleDegrees: roundTo(angleDeg, 2),
            slopePercent: roundTo(slopePct, 2),
            pitchMultiplier: roundTo(mult, 4)
        )
    }

    public struct RoofSquaresResult: Codable, Equatable, Sendable {
        public let pitchMultiplier: Double
        public let slopedSqFt: Double
        public let totalSqFtWithWaste: Double
        public let roofingSquares: Double
        public let shingleBundles: Int
        public let underlaymentRolls: Int
    }

    public static func roofSquares(
        footprintSqFt: Double,
        pitchRisePer12: Double = 6.0,
        wastePercent: Double = 10.0,
        bundlesPerSquare: Int = 3,
        underlaymentSqFtPerRoll: Double = 400.0
    ) throws -> RoofSquaresResult {
        try requirePos(footprintSqFt, "footprintSqFt")
        try requireNonNeg(pitchRisePer12, "pitchRisePer12")
        try requireNonNeg(wastePercent, "wastePercent")
        guard bundlesPerSquare > 0 else { throw CalculatorError.invalidPositive("bundlesPerSquare must be > 0") }
        try requirePos(underlaymentSqFtPerRoll, "underlaymentSqFtPerRoll")
        let mult = hypot(pitchRisePer12, 12.0) / 12.0
        let sloped = footprintSqFt * mult
        let total = sloped * (1.0 + wastePercent / 100.0)
        let squares = total / 100.0
        return RoofSquaresResult(
            pitchMultiplier: roundTo(mult, 4),
            slopedSqFt: roundTo(sloped, 2),
            totalSqFtWithWaste: roundTo(total, 2),
            roofingSquares: roundTo(squares, 2),
            shingleBundles: Int(ceil(squares * Double(bundlesPerSquare))),
            underlaymentRolls: Int(ceil(total / underlaymentSqFtPerRoll))
        )
    }

    public struct SidingMaterialsResult: Codable, Equatable, Sendable {
        public let netSqFt: Double
        public let totalSqFtWithWaste: Double
        public let sidingSquares: Double
        public let panelsNeeded: Int
    }

    public static func sidingMaterials(
        wallAreaSqFt: Double,
        openingsSqFt: Double = 0.0,
        wastePercent: Double = 10.0,
        panelCoverageSqFt: Double = 10.0
    ) throws -> SidingMaterialsResult {
        try requirePos(wallAreaSqFt, "wallAreaSqFt")
        try requireNonNeg(openingsSqFt, "openingsSqFt")
        guard openingsSqFt < wallAreaSqFt else { throw CalculatorError.invalidRange("openingsSqFt must be < wallAreaSqFt") }
        try requireNonNeg(wastePercent, "wastePercent")
        try requirePos(panelCoverageSqFt, "panelCoverageSqFt")
        let net = wallAreaSqFt - openingsSqFt
        let total = net * (1.0 + wastePercent / 100.0)
        return SidingMaterialsResult(
            netSqFt: roundTo(net, 2),
            totalSqFtWithWaste: roundTo(total, 2),
            sidingSquares: roundTo(total / 100.0, 2),
            panelsNeeded: Int(ceil(total / panelCoverageSqFt))
        )
    }

    public struct GutterDownspoutResult: Codable, Equatable, Sendable {
        public let roofDrainageSqFt: Double
        public let peakRunoffGPM: Double
        public let recommendedDownspouts: Int
    }

    public static func gutterDownspoutSizing(
        roofDrainageSqFt: Double,
        rainfallInPerHr: Double = 4.0,
        downspoutCapacitySqFt: Double = 600.0
    ) throws -> GutterDownspoutResult {
        try requirePos(roofDrainageSqFt, "roofDrainageSqFt")
        try requirePos(rainfallInPerHr, "rainfallInPerHr")
        try requirePos(downspoutCapacitySqFt, "downspoutCapacitySqFt")
        let gpm = roofDrainageSqFt * rainfallInPerHr * 0.01039
        return GutterDownspoutResult(
            roofDrainageSqFt: roundTo(roofDrainageSqFt, 2),
            peakRunoffGPM: roundTo(gpm, 2),
            recommendedDownspouts: max(1, Int(ceil(roofDrainageSqFt / downspoutCapacitySqFt)))
        )
    }

    // MARK: - 2. Concrete, Masonry & Paving

    public struct ConcreteSlabResult: Codable, Equatable, Sendable {
        public let areaSqFt: Double
        public let baseCubicFeet: Double
        public let totalCubicFeet: Double
        public let totalCubicYards: Double
        public let bags60lb: Int
        public let bags80lb: Int
    }

    public static func concreteSlab(
        lengthFt: Double,
        widthFt: Double,
        thicknessIn: Double = 4.0,
        wastePercent: Double = 10.0
    ) throws -> ConcreteSlabResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        try requirePos(thicknessIn, "thicknessIn")
        try requireNonNeg(wastePercent, "wastePercent")
        let baseCuFt = lengthFt * widthFt * (thicknessIn / 12.0)
        let totalCuFt = baseCuFt * (1.0 + wastePercent / 100.0)
        return ConcreteSlabResult(
            areaSqFt: roundTo(lengthFt * widthFt, 2),
            baseCubicFeet: roundTo(baseCuFt, 2),
            totalCubicFeet: roundTo(totalCuFt, 2),
            totalCubicYards: roundTo(totalCuFt / cuftPerCuYd, 3),
            bags60lb: Int(ceil(totalCuFt / 0.45)),
            bags80lb: Int(ceil(totalCuFt / 0.60))
        )
    }

    public struct SonotubeConcreteResult: Codable, Equatable, Sendable {
        public let tubeCount: Int
        public let cubicFeetPerTube: Double
        public let totalCubicFeet: Double
        public let totalCubicYards: Double
        public let bags80lb: Int
    }

    public static func sonotubeConcrete(
        diameterIn: Double,
        depthIn: Double,
        tubeCount: Int = 1,
        wastePercent: Double = 10.0
    ) throws -> SonotubeConcreteResult {
        try requirePos(diameterIn, "diameterIn")
        try requirePos(depthIn, "depthIn")
        guard tubeCount > 0 else { throw CalculatorError.invalidPositive("tubeCount must be > 0") }
        try requireNonNeg(wastePercent, "wastePercent")
        let dFt = diameterIn / 12.0
        let hFt = depthIn / 12.0
        let perTube = Double.pi * pow(dFt / 2.0, 2.0) * hFt
        let total = perTube * Double(tubeCount) * (1.0 + wastePercent / 100.0)
        return SonotubeConcreteResult(
            tubeCount: tubeCount,
            cubicFeetPerTube: roundTo(perTube, 3),
            totalCubicFeet: roundTo(total, 3),
            totalCubicYards: roundTo(total / cuftPerCuYd, 3),
            bags80lb: Int(ceil(total / 0.60))
        )
    }

    public struct AsphaltTonnageResult: Codable, Equatable, Sendable {
        public let areaSqFt: Double
        public let cubicYards: Double
        public let estimatedTons: Double
    }

    public static func asphaltTonnage(
        lengthFt: Double,
        widthFt: Double,
        compactedDepthIn: Double = 3.0,
        densityLbPerCuFt: Double = 145.0,
        wastePercent: Double = 5.0
    ) throws -> AsphaltTonnageResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        try requirePos(compactedDepthIn, "compactedDepthIn")
        try requirePos(densityLbPerCuFt, "densityLbPerCuFt")
        try requireNonNeg(wastePercent, "wastePercent")
        let cuft = lengthFt * widthFt * (compactedDepthIn / 12.0) * (1.0 + wastePercent / 100.0)
        let tons = (cuft * densityLbPerCuFt) / 2000.0
        return AsphaltTonnageResult(
            areaSqFt: roundTo(lengthFt * widthFt, 2),
            cubicYards: roundTo(cuft / cuftPerCuYd, 3),
            estimatedTons: roundTo(tons, 2)
        )
    }

    // MARK: - 3. Decking, Fencing & Carpentry

    public struct DeckBoardsResult: Codable, Equatable, Sendable {
        public let deckAreaSqFt: Double
        public let boardRows: Int
        public let totalLinearFeet: Double
        public let boardsNeeded: Int
    }

    public static func deckBoards(
        deckLengthFt: Double,
        deckWidthFt: Double,
        boardWidthIn: Double = 5.5,
        boardGapIn: Double = 0.125,
        boardLengthFt: Double = 12.0,
        wastePercent: Double = 10.0
    ) throws -> DeckBoardsResult {
        try requirePos(deckLengthFt, "deckLengthFt")
        try requirePos(deckWidthFt, "deckWidthFt")
        try requirePos(boardWidthIn, "boardWidthIn")
        try requireNonNeg(boardGapIn, "boardGapIn")
        try requirePos(boardLengthFt, "boardLengthFt")
        try requireNonNeg(wastePercent, "wastePercent")
        let rows = Int(ceil((deckWidthFt * 12.0) / (boardWidthIn + boardGapIn)))
        let totalLinFt = Double(rows) * deckLengthFt * (1.0 + wastePercent / 100.0)
        return DeckBoardsResult(
            deckAreaSqFt: roundTo(deckLengthFt * deckWidthFt, 2),
            boardRows: rows,
            totalLinearFeet: roundTo(totalLinFt, 2),
            boardsNeeded: Int(ceil(totalLinFt / boardLengthFt))
        )
    }

    public struct RailingBalustersResult: Codable, Equatable, Sendable {
        public let balustersNeeded: Int
        public let actualClearSpacingIn: Double
        public let onCenterSpacingIn: Double
    }

    public static func railingBalusters(
        railingLengthFt: Double,
        balusterWidthIn: Double = 1.5,
        maxClearSpacingIn: Double = 4.0
    ) throws -> RailingBalustersResult {
        try requirePos(railingLengthFt, "railingLengthFt")
        try requirePos(balusterWidthIn, "balusterWidthIn")
        try requirePos(maxClearSpacingIn, "maxClearSpacingIn")
        let runIn = railingLengthFt * 12.0
        let n = max(1, Int(ceil((runIn - maxClearSpacingIn) / (balusterWidthIn + maxClearSpacingIn))))
        let gap = (runIn - Double(n) * balusterWidthIn) / Double(n + 1)
        return RailingBalustersResult(
            balustersNeeded: n,
            actualClearSpacingIn: roundTo(gap, 3),
            onCenterSpacingIn: roundTo(gap + balusterWidthIn, 3)
        )
    }

    public struct FenceMaterialsResult: Codable, Equatable, Sendable {
        public let sections: Int
        public let postsNeeded: Int
        public let railsNeeded: Int
        public let picketsNeeded: Int
        public let concreteBagsNeeded: Int
    }

    public static func fenceMaterials(
        runLengthFt: Double,
        postSpacingFt: Double = 8.0,
        railsPerSection: Int = 3,
        picketWidthIn: Double = 5.5,
        picketGapIn: Double = 0.25,
        concreteBagsPerPost: Int = 2,
        wastePercent: Double = 10.0
    ) throws -> FenceMaterialsResult {
        try requirePos(runLengthFt, "runLengthFt")
        try requirePos(postSpacingFt, "postSpacingFt")
        guard railsPerSection > 0 else { throw CalculatorError.invalidPositive("railsPerSection must be > 0") }
        try requirePos(picketWidthIn, "picketWidthIn")
        try requireNonNeg(picketGapIn, "picketGapIn")
        guard concreteBagsPerPost >= 0 else { throw CalculatorError.invalidNonNegative("concreteBagsPerPost must be >= 0") }
        try requireNonNeg(wastePercent, "wastePercent")
        let sections = Int(ceil(runLengthFt / postSpacingFt))
        let posts = sections + 1
        let basePickets = ceil((runLengthFt * 12.0) / (picketWidthIn + picketGapIn))
        let totalPickets = Int(ceil(basePickets * (1.0 + wastePercent / 100.0)))
        return FenceMaterialsResult(
            sections: sections,
            postsNeeded: posts,
            railsNeeded: sections * railsPerSection,
            picketsNeeded: totalPickets,
            concreteBagsNeeded: posts * concreteBagsPerPost
        )
    }

    public struct BoardFeetResult: Codable, Equatable, Sendable {
        public let boardFeetPerPiece: Double
        public let totalBoardFeet: Double
        public let quantity: Int
    }

    public static func boardFeet(
        thicknessIn: Double,
        widthIn: Double,
        lengthFt: Double,
        quantity: Int = 1
    ) throws -> BoardFeetResult {
        try requirePos(thicknessIn, "thicknessIn")
        try requirePos(widthIn, "widthIn")
        try requirePos(lengthFt, "lengthFt")
        guard quantity > 0 else { throw CalculatorError.invalidPositive("quantity must be > 0") }
        let perPiece = (thicknessIn * widthIn * lengthFt) / 12.0
        return BoardFeetResult(
            boardFeetPerPiece: roundTo(perPiece, 3),
            totalBoardFeet: roundTo(perPiece * Double(quantity), 3),
            quantity: quantity
        )
    }

    public struct StairGeometryResult: Codable, Equatable, Sendable {
        public let riserCount: Int
        public let actualRiserIn: Double
        public let treadCount: Int
        public let treadDepthIn: Double
        public let totalRunIn: Double
        public let stringerLengthIn: Double
    }

    public static func stairGeometry(
        totalRiseIn: Double,
        targetRiserIn: Double = 7.25,
        treadDepthIn: Double = 10.5
    ) throws -> StairGeometryResult {
        try requirePos(totalRiseIn, "totalRiseIn")
        try requirePos(targetRiserIn, "targetRiserIn")
        try requirePos(treadDepthIn, "treadDepthIn")
        let risers = max(1, Int((totalRiseIn / targetRiserIn).rounded()))
        let actualRiser = totalRiseIn / Double(risers)
        let treads = max(0, risers - 1)
        let totalRun = Double(treads) * treadDepthIn
        return StairGeometryResult(
            riserCount: risers,
            actualRiserIn: roundTo(actualRiser, 3),
            treadCount: treads,
            treadDepthIn: roundTo(treadDepthIn, 2),
            totalRunIn: roundTo(totalRun, 2),
            stringerLengthIn: roundTo(hypot(totalRiseIn, totalRun), 2)
        )
    }

    public struct WheelchairRampResult: Codable, Equatable, Sendable {
        public let slopeRatio: String
        public let runInches: Double
        public let runFeet: Double
        public let angleDegrees: Double
        public let intermediateLandings: Int
    }

    public static func wheelchairRampSlope(
        riseIn: Double,
        slopeRatioDenominator: Double = 12.0,
        maxSingleRunFt: Double = 30.0
    ) throws -> WheelchairRampResult {
        try requirePos(riseIn, "riseIn")
        try requirePos(slopeRatioDenominator, "slopeRatioDenominator")
        try requirePos(maxSingleRunFt, "maxSingleRunFt")
        let runIn = riseIn * slopeRatioDenominator
        let runFt = runIn / 12.0
        let angle = atan2(1.0, slopeRatioDenominator) * (180.0 / Double.pi)
        let landings = max(0, Int(ceil(runFt / maxSingleRunFt)) - 1)
        return WheelchairRampResult(
            slopeRatio: "1:\(roundTo(slopeRatioDenominator, 1))",
            runInches: roundTo(runIn, 2),
            runFeet: roundTo(runFt, 2),
            angleDegrees: roundTo(angle, 2),
            intermediateLandings: landings
        )
    }

    // MARK: - 4. Interior Finishes, Insulation & Flooring

    public struct PaintCoverageResult: Codable, Equatable, Sendable {
        public let netAreaSqFt: Double
        public let totalCoatAreaSqFt: Double
        public let exactGallons: Double
        public let gallonsToBuy: Int
        public let quartsEquivalent: Int
    }

    public static func paintCoverage(
        wallAreaSqFt: Double,
        coats: Int = 2,
        coverageSqFtPerGallon: Double = 350.0,
        openingsSqFt: Double = 0.0
    ) throws -> PaintCoverageResult {
        try requirePos(wallAreaSqFt, "wallAreaSqFt")
        try requireNonNeg(openingsSqFt, "openingsSqFt")
        guard openingsSqFt < wallAreaSqFt else { throw CalculatorError.invalidRange("openingsSqFt must be < wallAreaSqFt") }
        guard coats > 0 else { throw CalculatorError.invalidPositive("coats must be > 0") }
        try requirePos(coverageSqFtPerGallon, "coverageSqFtPerGallon")
        let net = wallAreaSqFt - openingsSqFt
        let total = net * Double(coats)
        let gal = total / coverageSqFtPerGallon
        return PaintCoverageResult(
            netAreaSqFt: roundTo(net, 2),
            totalCoatAreaSqFt: roundTo(total, 2),
            exactGallons: roundTo(gal, 2),
            gallonsToBuy: Int(ceil(gal)),
            quartsEquivalent: Int(ceil(gal * 4.0))
        )
    }

    public struct DrywallSheetsResult: Codable, Equatable, Sendable {
        public let totalAreaSqFt: Double
        public let sheetAreaSqFt: Double
        public let sheetsNeeded: Int
        public let jointTapeFeet: Int
        public let screwsEstimated: Int
    }

    public static func drywallSheets(
        surfaceAreaSqFt: Double,
        sheetLengthFt: Double = 8.0,
        sheetWidthFt: Double = 4.0,
        wastePercent: Double = 10.0
    ) throws -> DrywallSheetsResult {
        try requirePos(surfaceAreaSqFt, "surfaceAreaSqFt")
        try requirePos(sheetLengthFt, "sheetLengthFt")
        try requirePos(sheetWidthFt, "sheetWidthFt")
        try requireNonNeg(wastePercent, "wastePercent")
        let sheetSqFt = sheetLengthFt * sheetWidthFt
        let total = surfaceAreaSqFt * (1.0 + wastePercent / 100.0)
        let sheets = ceilClean(total / sheetSqFt)
        return DrywallSheetsResult(
            totalAreaSqFt: roundTo(total, 2),
            sheetAreaSqFt: roundTo(sheetSqFt, 2),
            sheetsNeeded: sheets,
            jointTapeFeet: Int(ceil(Double(sheets) * (sheetLengthFt + sheetWidthFt))),
            screwsEstimated: sheets * 32
        )
    }

    public struct TileAndMortarResult: Codable, Equatable, Sendable {
        public let totalAreaSqFt: Double
        public let tilesNeeded: Int
        public let thinset50lbBags: Int
        public let grout10lbBags: Int
    }

    public static func tileAndMortar(
        areaSqFt: Double,
        tileLengthIn: Double = 12.0,
        tileWidthIn: Double = 12.0,
        wastePercent: Double = 10.0,
        mortarSqFtPer50lbBag: Double = 80.0,
        groutSqFtPer10lbBag: Double = 100.0
    ) throws -> TileAndMortarResult {
        try requirePos(areaSqFt, "areaSqFt")
        try requirePos(tileLengthIn, "tileLengthIn")
        try requirePos(tileWidthIn, "tileWidthIn")
        try requireNonNeg(wastePercent, "wastePercent")
        try requirePos(mortarSqFtPer50lbBag, "mortarSqFtPer50lbBag")
        try requirePos(groutSqFtPer10lbBag, "groutSqFtPer10lbBag")
        let tileSqFt = (tileLengthIn * tileWidthIn) / 144.0
        let total = areaSqFt * (1.0 + wastePercent / 100.0)
        return TileAndMortarResult(
            totalAreaSqFt: roundTo(total, 2),
            tilesNeeded: ceilClean(total / tileSqFt),
            thinset50lbBags: ceilClean(total / mortarSqFtPer50lbBag),
            grout10lbBags: ceilClean(total / groutSqFtPer10lbBag)
        )
    }

    public struct BacksplashTileResult: Codable, Equatable, Sendable {
        public let netAreaSqFt: Double
        public let totalAreaSqFt: Double
        public let tilesNeeded: Int
    }

    public static func backsplashTile(
        widthIn: Double,
        heightIn: Double,
        tileLengthIn: Double = 6.0,
        tileWidthIn: Double = 3.0,
        wastePercent: Double = 15.0
    ) throws -> BacksplashTileResult {
        try requirePos(widthIn, "widthIn")
        try requirePos(heightIn, "heightIn")
        try requirePos(tileLengthIn, "tileLengthIn")
        try requirePos(tileWidthIn, "tileWidthIn")
        try requireNonNeg(wastePercent, "wastePercent")
        let net = (widthIn * heightIn) / 144.0
        let total = net * (1.0 + wastePercent / 100.0)
        let tileSqFt = (tileLengthIn * tileWidthIn) / 144.0
        return BacksplashTileResult(
            netAreaSqFt: roundTo(net, 2),
            totalAreaSqFt: roundTo(total, 2),
            tilesNeeded: ceilClean(total / tileSqFt)
        )
    }

    public struct HardwoodFlooringResult: Codable, Equatable, Sendable {
        public let netAreaSqFt: Double
        public let totalAreaSqFt: Double
        public let boxesNeeded: Int
    }

    public static func hardwoodFlooring(
        lengthFt: Double,
        widthFt: Double,
        sqFtPerBox: Double = 20.0,
        wastePercent: Double = 10.0
    ) throws -> HardwoodFlooringResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        try requirePos(sqFtPerBox, "sqFtPerBox")
        try requireNonNeg(wastePercent, "wastePercent")
        let net = lengthFt * widthFt
        let total = net * (1.0 + wastePercent / 100.0)
        return HardwoodFlooringResult(
            netAreaSqFt: roundTo(net, 2),
            totalAreaSqFt: roundTo(total, 2),
            boxesNeeded: ceilClean(total / sqFtPerBox)
        )
    }

    public struct CarpetAreaResult: Codable, Equatable, Sendable {
        public let totalSqFt: Double
        public let totalSqYd: Double
        public let linearFeetOfRoll: Double
    }

    public static func carpetArea(
        lengthFt: Double,
        widthFt: Double,
        rollWidthFt: Double = 12.0,
        wastePercent: Double = 10.0
    ) throws -> CarpetAreaResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        try requirePos(rollWidthFt, "rollWidthFt")
        try requireNonNeg(wastePercent, "wastePercent")
        let total = lengthFt * widthFt * (1.0 + wastePercent / 100.0)
        return CarpetAreaResult(
            totalSqFt: roundTo(total, 2),
            totalSqYd: roundTo(total / 9.0, 2),
            linearFeetOfRoll: roundTo(total / rollWidthFt, 2)
        )
    }

    public struct AtticInsulationResult: Codable, Equatable, Sendable {
        public let addedRValue: Double
        public let addedDepthIn: Double
        public let bagsNeeded: Int
    }

    public static func atticInsulation(
        atticAreaSqFt: Double,
        targetRValue: Double = 49.0,
        existingRValue: Double = 0.0,
        rPerInch: Double = 3.5,
        bagCoverageSqFt: Double = 40.0
    ) throws -> AtticInsulationResult {
        try requirePos(atticAreaSqFt, "atticAreaSqFt")
        try requirePos(targetRValue, "targetRValue")
        try requireNonNeg(existingRValue, "existingRValue")
        try requirePos(rPerInch, "rPerInch")
        try requirePos(bagCoverageSqFt, "bagCoverageSqFt")
        let addedR = max(0.0, targetRValue - existingRValue)
        let addedIn = addedR / rPerInch
        let bags = addedR == 0 ? 0 : Int(ceil(atticAreaSqFt / bagCoverageSqFt))
        return AtticInsulationResult(
            addedRValue: roundTo(addedR, 1),
            addedDepthIn: roundTo(addedIn, 2),
            bagsNeeded: bags
        )
    }

    // MARK: - 5. HVAC, Ventilation, Plumbing & Electrical Sizing

    public struct BTUHVACResult: Codable, Equatable, Sendable {
        public let estimatedBTUPerHr: Int
        public let estimatedTons: Double
        public let nominalHalfTonStep: Double
    }

    public static func btuHVACSizing(
        conditionedSqFt: Double,
        ceilingHeightFt: Double = 8.0,
        btuPerSqFt: Double = 25.0
    ) throws -> BTUHVACResult {
        try requirePos(conditionedSqFt, "conditionedSqFt")
        try requirePos(ceilingHeightFt, "ceilingHeightFt")
        try requirePos(btuPerSqFt, "btuPerSqFt")
        let btu = conditionedSqFt * btuPerSqFt * (ceilingHeightFt / 8.0)
        let tons = btu / 12000.0
        return BTUHVACResult(
            estimatedBTUPerHr: Int(btu.rounded()),
            estimatedTons: roundTo(tons, 2),
            nominalHalfTonStep: roundTo(ceil(tons * 2.0) / 2.0, 1)
        )
    }

    public struct CFMAirflowResult: Codable, Equatable, Sendable {
        public let roomVolumeCuFt: Double
        public let requiredCFM: Double
    }

    public static func cfmAirflow(
        lengthFt: Double,
        widthFt: Double,
        heightFt: Double = 8.0,
        airChangesPerHour: Double = 6.0
    ) throws -> CFMAirflowResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        try requirePos(heightFt, "heightFt")
        try requirePos(airChangesPerHour, "airChangesPerHour")
        let vol = lengthFt * widthFt * heightFt
        return CFMAirflowResult(
            roomVolumeCuFt: roundTo(vol, 2),
            requiredCFM: roundTo((vol * airChangesPerHour) / 60.0, 1)
        )
    }

    public struct BathroomExhaustFanResult: Codable, Equatable, Sendable {
        public let cfmByArea: Double
        public let cfmBy8ACH: Double
        public let recommendedMinCFM: Int
    }

    public static func bathroomExhaustFan(areaSqFt: Double, ceilingHeightFt: Double = 8.0) throws -> BathroomExhaustFanResult {
        try requirePos(areaSqFt, "areaSqFt")
        try requirePos(ceilingHeightFt, "ceilingHeightFt")
        let byACH = (areaSqFt * ceilingHeightFt * 8.0) / 60.0
        let rec = max(50.0, max(areaSqFt, byACH))
        return BathroomExhaustFanResult(
            cfmByArea: roundTo(areaSqFt, 1),
            cfmBy8ACH: roundTo(byACH, 1),
            recommendedMinCFM: Int(ceil(rec))
        )
    }

    public struct DehumidifierResult: Codable, Equatable, Sendable {
        public let areaSqFt: Double
        public let dampness: String
        public let recommendedPintsPerDay: Int
    }

    public static func dehumidifierSizing(areaSqFt: Double, dampness: String = "moderate") throws -> DehumidifierResult {
        try requirePos(areaSqFt, "areaSqFt")
        let factors: [String: Double] = ["mild": 0.025, "moderate": 0.035, "very_damp": 0.050, "wet": 0.065]
        let key = dampness.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let factor = factors[key] else {
            throw CalculatorError.invalidOption("dampness must be one of mild, moderate, very_damp, wet")
        }
        return DehumidifierResult(
            areaSqFt: roundTo(areaSqFt, 2),
            dampness: key,
            recommendedPintsPerDay: Int(ceil(max(20.0, areaSqFt * factor)))
        )
    }

    public struct WaterHeaterResult: Codable, Equatable, Sendable {
        public let occupants: Int
        public let peakDemandGPM: Double
        public let recommendedTankFHRGallons: Int
    }

    public static func waterHeaterSizing(
        occupants: Int,
        simultaneousShowers: Int = 2,
        simultaneousFaucets: Int = 1,
        showerGPM: Double = 2.0,
        faucetGPM: Double = 1.0
    ) throws -> WaterHeaterResult {
        guard occupants > 0 else { throw CalculatorError.invalidPositive("occupants must be > 0") }
        guard simultaneousShowers >= 0 && simultaneousFaucets >= 0 else {
            throw CalculatorError.invalidNonNegative("simultaneous fixtures must be >= 0")
        }
        try requirePos(showerGPM, "showerGPM")
        try requirePos(faucetGPM, "faucetGPM")
        let gpm = Double(simultaneousShowers) * showerGPM + Double(simultaneousFaucets) * faucetGPM
        let fhr = max(40, 20 + occupants * 12 + simultaneousShowers * 10)
        return WaterHeaterResult(
            occupants: occupants,
            peakDemandGPM: roundTo(gpm, 2),
            recommendedTankFHRGallons: fhr
        )
    }

    public struct ElectricalPanelLoadResult: Codable, Equatable, Sendable {
        public let generalConnectedVA: Int
        public let generalDemandVA: Int
        public let totalDemandVA: Int
        public let estimatedAmps: Double
    }

    public static func electricalPanelLoad(
        conditionedSqFt: Double,
        smallApplianceCircuits: Int = 2,
        laundryCircuits: Int = 1,
        fixedAppliancesVA: Double = 0.0,
        voltage: Double = 240.0
    ) throws -> ElectricalPanelLoadResult {
        try requirePos(conditionedSqFt, "conditionedSqFt")
        guard smallApplianceCircuits >= 0 && laundryCircuits >= 0 else {
            throw CalculatorError.invalidNonNegative("circuit counts must be >= 0")
        }
        try requireNonNeg(fixedAppliancesVA, "fixedAppliancesVA")
        try requirePos(voltage, "voltage")
        let generalVA = conditionedSqFt * 3.0 + Double(smallApplianceCircuits + laundryCircuits) * 1500.0
        let demandGeneral = min(3000.0, generalVA) + max(0.0, generalVA - 3000.0) * 0.35
        let totalVA = demandGeneral + fixedAppliancesVA
        return ElectricalPanelLoadResult(
            generalConnectedVA: Int(generalVA.rounded()),
            generalDemandVA: Int(demandGeneral.rounded()),
            totalDemandVA: Int(totalVA.rounded()),
            estimatedAmps: roundTo(totalVA / voltage, 1)
        )
    }

    public struct SolarBatteryResult: Codable, Equatable, Sendable {
        public let usableKWhRequired: Double
        public let nominalBatteryKWh: Double
    }

    public static func solarBatterySizing(
        dailyLoadKWh: Double,
        backupDays: Double = 1.0,
        depthOfDischarge: Double = 0.85,
        roundTripEfficiency: Double = 0.90
    ) throws -> SolarBatteryResult {
        try requirePos(dailyLoadKWh, "dailyLoadKWh")
        try requirePos(backupDays, "backupDays")
        try requirePos(depthOfDischarge, "depthOfDischarge")
        try requirePos(roundTripEfficiency, "roundTripEfficiency")
        guard depthOfDischarge <= 1.0 && roundTripEfficiency <= 1.0 else {
            throw CalculatorError.invalidRange("depthOfDischarge and roundTripEfficiency must be <= 1.0")
        }
        let usable = dailyLoadKWh * backupDays
        let nominal = usable / (depthOfDischarge * roundTripEfficiency)
        return SolarBatteryResult(
            usableKWhRequired: roundTo(usable, 2),
            nominalBatteryKWh: roundTo(nominal, 2)
        )
    }

    // MARK: - 6. Landscaping, Grading & Pool

    public struct MulchVolumeResult: Codable, Equatable, Sendable {
        public let cubicFeet: Double
        public let cubicYards: Double
        public let bagsNeeded: Int
    }

    public static func mulchVolume(areaSqFt: Double, depthIn: Double = 3.0, bagCuFt: Double = 2.0) throws -> MulchVolumeResult {
        try requirePos(areaSqFt, "areaSqFt")
        try requirePos(depthIn, "depthIn")
        try requirePos(bagCuFt, "bagCuFt")
        let cuft = areaSqFt * (depthIn / 12.0)
        return MulchVolumeResult(
            cubicFeet: roundTo(cuft, 2),
            cubicYards: roundTo(cuft / cuftPerCuYd, 3),
            bagsNeeded: Int(ceil(cuft / bagCuFt))
        )
    }

    public struct GravelVolumeResult: Codable, Equatable, Sendable {
        public let areaSqFt: Double
        public let cubicYards: Double
        public let estimatedTons: Double
    }

    public static func gravelVolume(
        lengthFt: Double,
        widthFt: Double,
        depthIn: Double = 4.0,
        tonsPerCubicYard: Double = 1.4,
        wastePercent: Double = 10.0
    ) throws -> GravelVolumeResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        try requirePos(depthIn, "depthIn")
        try requirePos(tonsPerCubicYard, "tonsPerCubicYard")
        try requireNonNeg(wastePercent, "wastePercent")
        let cuyd = (lengthFt * widthFt * (depthIn / 12.0) / cuftPerCuYd) * (1.0 + wastePercent / 100.0)
        return GravelVolumeResult(
            areaSqFt: roundTo(lengthFt * widthFt, 2),
            cubicYards: roundTo(cuyd, 3),
            estimatedTons: roundTo(cuyd * tonsPerCubicYard, 2)
        )
    }

    public struct ArtificialTurfResult: Codable, Equatable, Sendable {
        public let netAreaSqFt: Double
        public let totalAreaSqFt: Double
        public let rollLinearFeet: Double
        public let infillPounds: Double
    }

    public static func artificialTurfArea(
        lengthFt: Double,
        widthFt: Double,
        rollWidthFt: Double = 15.0,
        infillLbsPerSqFt: Double = 1.5,
        wastePercent: Double = 10.0
    ) throws -> ArtificialTurfResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        try requirePos(rollWidthFt, "rollWidthFt")
        try requireNonNeg(infillLbsPerSqFt, "infillLbsPerSqFt")
        try requireNonNeg(wastePercent, "wastePercent")
        let net = lengthFt * widthFt
        let total = net * (1.0 + wastePercent / 100.0)
        return ArtificialTurfResult(
            netAreaSqFt: roundTo(net, 2),
            totalAreaSqFt: roundTo(total, 2),
            rollLinearFeet: roundTo(total / rollWidthFt, 2),
            infillPounds: roundTo(net * infillLbsPerSqFt, 1)
        )
    }

    public struct GrassSeedResult: Codable, Equatable, Sendable {
        public let areaSqFt: Double
        public let seedPounds: Double
    }

    public static func grassSeed(areaSqFt: Double, lbsPer1000SqFt: Double = 5.0) throws -> GrassSeedResult {
        try requirePos(areaSqFt, "areaSqFt")
        try requirePos(lbsPer1000SqFt, "lbsPer1000SqFt")
        return GrassSeedResult(
            areaSqFt: roundTo(areaSqFt, 2),
            seedPounds: roundTo((areaSqFt / 1000.0) * lbsPer1000SqFt, 2)
        )
    }

    public struct PoolPumpResult: Codable, Equatable, Sendable {
        public let poolGallons: Double
        public let turnoverHours: Double
        public let requiredGPM: Double
    }

    public static func poolPumpSizing(poolGallons: Double, turnoverHours: Double = 8.0) throws -> PoolPumpResult {
        try requirePos(poolGallons, "poolGallons")
        try requirePos(turnoverHours, "turnoverHours")
        return PoolPumpResult(
            poolGallons: roundTo(poolGallons, 1),
            turnoverHours: roundTo(turnoverHours, 2),
            requiredGPM: roundTo(poolGallons / (turnoverHours * 60.0), 2)
        )
    }

    // MARK: - 7. Universal Geometry & Volume

    public struct SquareFootageResult: Codable, Equatable, Sendable {
        public let squareFeet: Double
        public let squareYards: Double
        public let squareMeters: Double
        public let acres: Double
    }

    public static func squareFootage(lengthFt: Double, widthFt: Double) throws -> SquareFootageResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        let sqft = lengthFt * widthFt
        return SquareFootageResult(
            squareFeet: roundTo(sqft, 2),
            squareYards: roundTo(sqft / 9.0, 3),
            squareMeters: roundTo(sqft / sqftPerSqM, 3),
            acres: roundTo(sqft / sqftPerAcre, 5)
        )
    }

    public struct CubicYardsResult: Codable, Equatable, Sendable {
        public let cubicFeet: Double
        public let cubicYards: Double
        public let cubicMeters: Double
    }

    public static func cubicYards(lengthFt: Double, widthFt: Double, depthFt: Double) throws -> CubicYardsResult {
        try requirePos(lengthFt, "lengthFt")
        try requirePos(widthFt, "widthFt")
        try requirePos(depthFt, "depthFt")
        let cuft = lengthFt * widthFt * depthFt
        return CubicYardsResult(
            cubicFeet: roundTo(cuft, 3),
            cubicYards: roundTo(cuft / cuftPerCuYd, 3),
            cubicMeters: roundTo(cuft / cuftPerCuM, 3)
        )
    }

    public struct PipeVolumeResult: Codable, Equatable, Sendable {
        public let cubicFeet: Double
        public let usGallons: Double
        public let liters: Double
    }

    public static func pipeVolume(innerDiameterIn: Double, lengthFt: Double) throws -> PipeVolumeResult {
        try requirePos(innerDiameterIn, "innerDiameterIn")
        try requirePos(lengthFt, "lengthFt")
        let dFt = innerDiameterIn / 12.0
        let cuft = Double.pi * pow(dFt / 2.0, 2.0) * lengthFt
        let gal = cuft * galPerCuFt
        return PipeVolumeResult(
            cubicFeet: roundTo(cuft, 4),
            usGallons: roundTo(gal, 3),
            liters: roundTo(gal * litersPerGal, 3)
        )
    }

    public struct TankVolumeResult: Codable, Equatable, Sendable {
        public let cubicFeet: Double
        public let usGallons: Double
        public let liters: Double
    }

    public static func tankVolumeCylinder(diameterFt: Double, heightFt: Double) throws -> TankVolumeResult {
        try requirePos(diameterFt, "diameterFt")
        try requirePos(heightFt, "heightFt")
        let cuft = Double.pi * pow(diameterFt / 2.0, 2.0) * heightFt
        let gal = cuft * galPerCuFt
        return TankVolumeResult(
            cubicFeet: roundTo(cuft, 2),
            usGallons: roundTo(gal, 2),
            liters: roundTo(gal * litersPerGal, 2)
        )
    }
}
