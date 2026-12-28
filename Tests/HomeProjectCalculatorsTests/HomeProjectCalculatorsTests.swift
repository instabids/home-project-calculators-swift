import XCTest
@testable import HomeProjectCalculators

final class HomeProjectCalculatorsTests: XCTestCase {

    func testListCalculatorsHas36UniqueSlugs() {
        let items = HomeCalculators.listCalculators()
        XCTAssertEqual(items.count, 36)
        XCTAssertEqual(Set(items.map(\.slug)).count, 36)
        XCTAssertTrue(items.allSatisfy { item in item.webURL.hasPrefix("https://instabids.ai/us/calculators") })
    }

    func testAll36CalculatorsParity() throws {
        let rp = try HomeCalculators.roofPitch(riseIn: 6, runIn: 12)
        XCTAssertEqual(rp.risePer12, 6.0)
        XCTAssertEqual(rp.angleDegrees, 26.57)
        XCTAssertEqual(rp.slopePercent, 50.0)
        XCTAssertEqual(rp.pitchMultiplier, 1.118)

        let rs = try HomeCalculators.roofSquares(footprintSqFt: 2000, pitchRisePer12: 6, wastePercent: 10)
        XCTAssertEqual(rs.roofingSquares, 24.6)
        XCTAssertEqual(rs.shingleBundles, 74)
        XCTAssertEqual(rs.underlaymentRolls, 7)

        let sm = try HomeCalculators.sidingMaterials(wallAreaSqFt: 1200, openingsSqFt: 150)
        XCTAssertEqual(sm.netSqFt, 1050.0)
        XCTAssertEqual(sm.sidingSquares, 11.55)
        XCTAssertEqual(sm.panelsNeeded, 116)

        let gd = try HomeCalculators.gutterDownspoutSizing(roofDrainageSqFt: 1500)
        XCTAssertEqual(gd.peakRunoffGPM, 62.34)
        XCTAssertEqual(gd.recommendedDownspouts, 3)

        let cs = try HomeCalculators.concreteSlab(lengthFt: 20, widthFt: 10)
        XCTAssertEqual(cs.areaSqFt, 200.0)
        XCTAssertEqual(cs.totalCubicYards, 2.716)
        XCTAssertEqual(cs.bags80lb, 123)

        let sc = try HomeCalculators.sonotubeConcrete(diameterIn: 12, depthIn: 36, tubeCount: 4)
        XCTAssertEqual(sc.tubeCount, 4)
        XCTAssertEqual(sc.bags80lb, 18)

        let at = try HomeCalculators.asphaltTonnage(lengthFt: 40, widthFt: 12)
        XCTAssertEqual(at.areaSqFt, 480.0)
        XCTAssertEqual(at.estimatedTons, 9.14)

        let db = try HomeCalculators.deckBoards(deckLengthFt: 16, deckWidthFt: 12)
        XCTAssertEqual(db.boardRows, 26)
        XCTAssertEqual(db.boardsNeeded, 39)

        let rb = try HomeCalculators.railingBalusters(railingLengthFt: 10)
        XCTAssertEqual(rb.balustersNeeded, 22)
        XCTAssertLessThanOrEqual(rb.actualClearSpacingIn, 4.0)

        let fm = try HomeCalculators.fenceMaterials(runLengthFt: 100)
        XCTAssertEqual(fm.sections, 13)
        XCTAssertEqual(fm.postsNeeded, 14)
        XCTAssertEqual(fm.railsNeeded, 39)
        XCTAssertEqual(fm.concreteBagsNeeded, 28)

        let bf = try HomeCalculators.boardFeet(thicknessIn: 2, widthIn: 6, lengthFt: 10, quantity: 8)
        XCTAssertEqual(bf.boardFeetPerPiece, 10.0)
        XCTAssertEqual(bf.totalBoardFeet, 80.0)

        let sg = try HomeCalculators.stairGeometry(totalRiseIn: 108)
        XCTAssertEqual(sg.riserCount, 15)
        XCTAssertEqual(sg.treadCount, 14)
        XCTAssertEqual(sg.totalRunIn, 147.0)

        let wr = try HomeCalculators.wheelchairRampSlope(riseIn: 24)
        XCTAssertEqual(wr.runFeet, 24.0)
        XCTAssertEqual(wr.intermediateLandings, 0)

        let pc = try HomeCalculators.paintCoverage(wallAreaSqFt: 800, coats: 2, openingsSqFt: 100)
        XCTAssertEqual(pc.netAreaSqFt, 700.0)
        XCTAssertEqual(pc.gallonsToBuy, 4)

        let ds = try HomeCalculators.drywallSheets(surfaceAreaSqFt: 640)
        XCTAssertEqual(ds.sheetsNeeded, 22)
        XCTAssertEqual(ds.screwsEstimated, 704)

        let tm = try HomeCalculators.tileAndMortar(areaSqFt: 200)
        XCTAssertEqual(tm.tilesNeeded, 220)
        XCTAssertEqual(tm.thinset50lbBags, 3)
        XCTAssertEqual(tm.grout10lbBags, 3)

        let bt = try HomeCalculators.backsplashTile(widthIn: 120, heightIn: 18)
        XCTAssertEqual(bt.netAreaSqFt, 15.0)
        XCTAssertEqual(bt.tilesNeeded, 138)

        let hf = try HomeCalculators.hardwoodFlooring(lengthFt: 20, widthFt: 15)
        XCTAssertEqual(hf.netAreaSqFt, 300.0)
        XCTAssertEqual(hf.boxesNeeded, 17)

        let ca = try HomeCalculators.carpetArea(lengthFt: 15, widthFt: 12)
        XCTAssertEqual(ca.totalSqFt, 198.0)
        XCTAssertEqual(ca.totalSqYd, 22.0)
        XCTAssertEqual(ca.linearFeetOfRoll, 16.5)

        let ai = try HomeCalculators.atticInsulation(atticAreaSqFt: 1200, targetRValue: 49, existingRValue: 14)
        XCTAssertEqual(ai.addedRValue, 35.0)
        XCTAssertEqual(ai.addedDepthIn, 10.0)
        XCTAssertEqual(ai.bagsNeeded, 30)

        let hv = try HomeCalculators.btuHVACSizing(conditionedSqFt: 2000)
        XCTAssertEqual(hv.estimatedBTUPerHr, 50000)
        XCTAssertEqual(hv.nominalHalfTonStep, 4.5)

        let cfm = try HomeCalculators.cfmAirflow(lengthFt: 20, widthFt: 15)
        XCTAssertEqual(cfm.roomVolumeCuFt, 2400.0)
        XCTAssertEqual(cfm.requiredCFM, 240.0)

        let fan = try HomeCalculators.bathroomExhaustFan(areaSqFt: 80, ceilingHeightFt: 9)
        XCTAssertEqual(fan.recommendedMinCFM, 96)

        let deh = try HomeCalculators.dehumidifierSizing(areaSqFt: 1000, dampness: "moderate")
        XCTAssertEqual(deh.recommendedPintsPerDay, 35)

        let wh = try HomeCalculators.waterHeaterSizing(occupants: 4)
        XCTAssertEqual(wh.peakDemandGPM, 5.0)
        XCTAssertEqual(wh.recommendedTankFHRGallons, 88)

        let ep = try HomeCalculators.electricalPanelLoad(conditionedSqFt: 2000, fixedAppliancesVA: 10000)
        XCTAssertEqual(ep.generalConnectedVA, 10500)
        XCTAssertEqual(ep.generalDemandVA, 5625)
        XCTAssertEqual(ep.totalDemandVA, 15625)

        let sb = try HomeCalculators.solarBatterySizing(dailyLoadKWh: 30)
        XCTAssertEqual(sb.usableKWhRequired, 30.0)
        XCTAssertEqual(sb.nominalBatteryKWh, 39.22)

        let mv = try HomeCalculators.mulchVolume(areaSqFt: 400)
        XCTAssertEqual(mv.cubicFeet, 100.0)
        XCTAssertEqual(mv.bagsNeeded, 50)

        let gv = try HomeCalculators.gravelVolume(lengthFt: 20, widthFt: 10)
        XCTAssertEqual(gv.cubicYards, 2.716)
        XCTAssertEqual(gv.estimatedTons, 3.8)

        let atf = try HomeCalculators.artificialTurfArea(lengthFt: 30, widthFt: 15)
        XCTAssertEqual(atf.netAreaSqFt, 450.0)
        XCTAssertEqual(atf.rollLinearFeet, 33.0)
        XCTAssertEqual(atf.infillPounds, 675.0)

        let gs = try HomeCalculators.grassSeed(areaSqFt: 5000)
        XCTAssertEqual(gs.seedPounds, 25.0)

        let pp = try HomeCalculators.poolPumpSizing(poolGallons: 15000)
        XCTAssertEqual(pp.requiredGPM, 31.25)

        let sf = try HomeCalculators.squareFootage(lengthFt: 40, widthFt: 25)
        XCTAssertEqual(sf.squareFeet, 1000.0)
        XCTAssertEqual(sf.squareYards, 111.111)

        let cy = try HomeCalculators.cubicYards(lengthFt: 9, widthFt: 6, depthFt: 3)
        XCTAssertEqual(cy.cubicFeet, 162.0)
        XCTAssertEqual(cy.cubicYards, 6.0)

        let pv = try HomeCalculators.pipeVolume(innerDiameterIn: 4, lengthFt: 100)
        XCTAssertGreaterThan(pv.usGallons, 65.0)
        XCTAssertGreaterThan(pv.liters, 245.0)

        let tv = try HomeCalculators.tankVolumeCylinder(diameterFt: 6, heightFt: 8)
        XCTAssertGreaterThan(tv.usGallons, 1690.0)
        XCTAssertGreaterThan(tv.liters, 6400.0)
    }

    func testValidationErrors() {
        XCTAssertThrowsError(try HomeCalculators.concreteSlab(lengthFt: -1, widthFt: 10))
        XCTAssertThrowsError(try HomeCalculators.concreteSlab(lengthFt: .nan, widthFt: 10))
        XCTAssertThrowsError(try HomeCalculators.sidingMaterials(wallAreaSqFt: 100, openingsSqFt: 100))
        XCTAssertThrowsError(try HomeCalculators.dehumidifierSizing(areaSqFt: 500, dampness: "flooded"))
        XCTAssertThrowsError(try HomeCalculators.solarBatterySizing(dailyLoadKWh: 20, depthOfDischarge: 1.2))
        XCTAssertThrowsError(try HomeCalculators.waterHeaterSizing(occupants: 0))
    }

    func testOHQSFormAndBilingualBranching() throws {
        let form = OHQSForm(
            packID: "water_heater.repair",
            packVersion: 1,
            jobMode: "repair",
            reviewedOn: "2026-12-28",
            trade: TradeRef(publicSlug: "plumber"),
            questions: [
                OHQSQuestion(
                    id: "repair_symptom",
                    order: 10,
                    priority: "changes_scope",
                    label: LocalizedText(en: "Symptom", es: "Síntoma"),
                    ask: LocalizedText(en: "What symptom are you seeing?", es: "¿Qué síntoma observa?"),
                    answer: AnswerSpec(
                        type: "choice",
                        unsureOK: true,
                        options: [
                            LocalizedText(en: "Leaking water", es: "Fuga de agua"),
                            LocalizedText(en: "No hot water", es: "Sin agua caliente"),
                        ]
                    )
                ),
                OHQSQuestion(
                    id: "leak_source_area",
                    order: 20,
                    priority: "changes_scope",
                    label: LocalizedText(en: "Leak area", es: "Área de fuga"),
                    ask: LocalizedText(en: "Where is the water coming from?", es: "¿De dónde sale el agua?"),
                    answer: AnswerSpec(type: "text", unsureOK: true),
                    when: WhenRule(question: "repair_symptom", anyOf: ["leaking water", "leak", "water on the floor"])
                ),
            ]
        )
        try OHQSValidator.validateForm(form)

        // Spanish option triggers conditional follow-up
        let visES = OHQSValidator.visibleQuestions(form: form, answers: ["repair_symptom": "Fuga de agua"])
        XCTAssertEqual(visES.map(\.id), ["repair_symptom", "leak_source_area"])

        // Substring trap ("bleak") must NOT trigger "leak"
        let visTrap = OHQSValidator.visibleQuestions(form: form, answers: ["repair_symptom": "bleak"])
        XCTAssertEqual(visTrap.map(\.id), ["repair_symptom"])

        // Valid city overlay passes; non-.gov host and dollar prices fail
        let overlay = CityOverlay(
            overlayID: "wa-seattle__deck",
            city: "Seattle",
            state: "WA",
            county: "King",
            tradeSlug: "deck-builder",
            packIDs: ["deck.installation"],
            localBuildingDepartment: "Seattle Department of Construction & Inspections (SDCI)",
            ordinanceOrPacket: "SDCI Tip 312",
            checkedOn: "2026-12-28",
            permitRequiredSummary: LocalizedText(en: "Decks over 18 inches require a permit.", es: "Tarimas de más de 18 pulgadas requieren permiso."),
            sourceURLs: ["https://www.seattle.gov/sdci/permits"],
            publicDisclaimer: "Local permit and code examples are provided for general informational context as of 2026-12-28 and are not legal advice."
        )
        try OHQSValidator.validateCityOverlay(overlay)

        let badHostOverlay = CityOverlay(
            overlayID: "wa-seattle__deck",
            city: "Seattle",
            state: "WA",
            county: "King",
            tradeSlug: "deck-builder",
            packIDs: ["deck.installation"],
            localBuildingDepartment: "SDCI",
            ordinanceOrPacket: "Tip 312",
            checkedOn: "2026-12-28",
            permitRequiredSummary: LocalizedText(en: "Permit needed.", es: "Permiso requerido."),
            sourceURLs: ["https://example.com/permits"],
            publicDisclaimer: "Informational context only and not legal advice."
        )
        XCTAssertThrowsError(try OHQSValidator.validateCityOverlay(badHostOverlay))
    }
}
