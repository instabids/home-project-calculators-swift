# Home Project Calculators & OHQS Validator for Swift (`HomeProjectCalculators`)

A zero-dependency **Swift 5.9+** package providing **36 pure-math residential trade geometry, sizing, and material-quantity calculators** alongside **Open Home Quote Standard (OHQS `v1.4.0`)** `Codable`/`Sendable` structs, RFC 0001 bilingual conditional branching, and offline validators for iOS, macOS, watchOS, tvOS, and Linux.

Maintained openly by **InstaBids Labs, Inc.** ([instabids.ai](https://instabids.ai)) under the **MIT License**.

- **Physical Quantities & Sizing Only:** Every calculator computes physical dimensions, engineering sizing, or material counts strictly from published geometry and engineering formulas — **zero dollar prices or cost estimates**.
- **Zero Dependencies & Zero Telemetry:** Foundation only — zero third-party packages, zero network requests, zero cookies, zero API keys.
- **Cross-Language Parity:** Matches all 36 formulas in [home-project-calculators-py](https://github.com/instabids/home-project-calculators-py) (Python), [home-project-calculators-js](https://github.com/instabids/home-project-calculators-js) (TypeScript/ESM), and [home-project-calculators-go](https://github.com/instabids/home-project-calculators-go) (Go).

## Swift Package Manager Installation

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/instabids/home-project-calculators-swift.git", from: "1.0.0")
]
```

## Quick Start

```swift
import HomeProjectCalculators

let slab = try HomeCalculators.concreteSlab(lengthFt: 20, widthFt: 10, thicknessIn: 4, wastePercent: 10)
print(slab.totalCubicYards, slab.bags80lb) // 2.716, 123

let roof = try HomeCalculators.roofSquares(footprintSqFt: 2000, pitchRisePer12: 6, wastePercent: 10)
print(roof.roofingSquares, roof.shingleBundles) // 24.6, 74

let hvac = try HomeCalculators.btuHVACSizing(conditionedSqFt: 2000)
print(hvac.estimatedBTUPerHr, hvac.nominalHalfTonStep) // 50000, 4.5
```

## OHQS `v1.4.0` Codable Structs & Offline Validator

Decode and validate [Open Home Quote Standard (OHQS `v1.4.0`)](https://github.com/instabids/open-home-quote-standard) bilingual scope forms (`47` packs) and flagship municipal permit overlays (`40` overlays across `19` states), and resolve RFC 0001 bilingual conditional branching locally:

```swift
try OHQSValidator.validateForm(form)
let visible = OHQSValidator.visibleQuestions(
    form: form,
    answers: ["repair_symptom": "Fuga de agua"]
)
```

## Included 36 Calculators

| Category | Static Methods on `HomeCalculators` |
| --- | --- |
| **Roofing & Exterior** | `roofPitch`, `roofSquares`, `sidingMaterials`, `gutterDownspoutSizing` |
| **Concrete, Masonry & Paving** | `concreteSlab`, `sonotubeConcrete`, `asphaltTonnage` |
| **Decking, Fencing & Carpentry** | `deckBoards`, `railingBalusters`, `fenceMaterials`, `boardFeet`, `stairGeometry`, `wheelchairRampSlope` |
| **Interior Finishes & Insulation** | `paintCoverage`, `drywallSheets`, `tileAndMortar`, `backsplashTile`, `hardwoodFlooring`, `carpetArea`, `atticInsulation` |
| **HVAC, Plumbing & Electrical** | `btuHVACSizing`, `cfmAirflow`, `bathroomExhaustFan`, `dehumidifierSizing`, `waterHeaterSizing`, `electricalPanelLoad`, `solarBatterySizing` |
| **Landscaping, Grading & Pool** | `mulchVolume`, `gravelVolume`, `artificialTurfArea`, `grassSeed`, `poolPumpSizing` |
| **Universal Geometry & Volume** | `squareFootage`, `cubicYards`, `pipeVolume`, `tankVolumeCylinder` |

## Testing

```bash
swift package dump-package
swift test
```

## Related Repositories & Web Directory

- **Full Interactive Web Directory (217 Calculators):** [instabids.ai/us/calculators](https://instabids.ai/us/calculators) · [`index.json`](https://instabids.ai/us/calculators/index.json)
- **Open Home Quote Standard (`v1.4.0`):** [instabids/open-home-quote-standard](https://github.com/instabids/open-home-quote-standard) · [Interactive Explorer](https://instabids.github.io/open-home-quote-standard/)
- **Go Parity Module (`pkg.go.dev`):** [instabids/home-project-calculators-go](https://github.com/instabids/home-project-calculators-go)
- **TypeScript & Python Parity Libraries:** [home-project-calculators-js](https://github.com/instabids/home-project-calculators-js) · [home-project-calculators-py](https://github.com/instabids/home-project-calculators-py)
- **InstaBids Open Source Hub:** [instabids.github.io](https://instabids.github.io/)

## License

[MIT License](LICENSE) — © InstaBids Labs, Inc.
