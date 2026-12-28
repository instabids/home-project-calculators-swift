import Foundation

/// Validation errors returned by OHQS v1.4.0 offline validators.
public enum OHQSValidationError: Error, Equatable, Sendable {
    case invalidField(String)
    case forbiddenDollarFigure(String)
    case invalidSourceURL(String)
}

/// Paired English and Spanish text required by OHQS v1.
public struct LocalizedText: Codable, Equatable, Sendable {
    public let en: String
    public let es: String

    public init(en: String, es: String) {
        self.en = en
        self.es = es
    }
}

/// Public trade slug reference on an OHQS form or 5-module pack.
public struct TradeRef: Codable, Equatable, Sendable {
    public let publicSlug: String

    public init(publicSlug: String) {
        self.publicSlug = publicSlug
    }

    enum CodingKeys: String, CodingKey {
        case publicSlug = "public_slug"
    }
}

/// Conditional branching rule referencing a strictly earlier question.
public struct WhenRule: Codable, Equatable, Sendable {
    public let question: String
    public let anyOf: [String]

    public init(question: String, anyOf: [String]) {
        self.question = question
        self.anyOf = anyOf
    }

    enum CodingKeys: String, CodingKey {
        case question
        case anyOf = "any_of"
    }
}

/// Answer input specification for an OHQS v1 question.
public struct AnswerSpec: Codable, Equatable, Sendable {
    public let type: String
    public let unsureOK: Bool
    public let options: [LocalizedText]?

    public init(type: String, unsureOK: Bool = true, options: [LocalizedText]? = nil) {
        self.type = type
        self.unsureOK = unsureOK
        self.options = options
    }

    enum CodingKeys: String, CodingKey {
        case type, options
        case unsureOK = "unsure_ok"
    }
}

/// Single ordered bilingual OHQS v1 form prompt.
public struct OHQSQuestion: Codable, Equatable, Sendable {
    public let id: String
    public let order: Int
    public let priority: String
    public let label: LocalizedText
    public let ask: LocalizedText
    public let answer: AnswerSpec
    public let when: WhenRule?

    public init(
        id: String,
        order: Int,
        priority: String,
        label: LocalizedText,
        ask: LocalizedText,
        answer: AnswerSpec,
        when: WhenRule? = nil
    ) {
        self.id = id
        self.order = order
        self.priority = priority
        self.label = label
        self.ask = ask
        self.answer = answer
        self.when = when
    }
}

/// Open Home Quote Standard (OHQS) v1 bilingual scope form.
public struct OHQSForm: Codable, Equatable, Sendable {
    public let schemaVersion: String
    public let packID: String
    public let packVersion: Int
    public let license: String
    public let jobMode: String
    public let reviewedOn: String
    public let trade: TradeRef
    public let questions: [OHQSQuestion]

    public init(
        schemaVersion: String = "1.0",
        packID: String,
        packVersion: Int,
        license: String = "CC-BY-4.0",
        jobMode: String,
        reviewedOn: String,
        trade: TradeRef,
        questions: [OHQSQuestion]
    ) {
        self.schemaVersion = schemaVersion
        self.packID = packID
        self.packVersion = packVersion
        self.license = license
        self.jobMode = jobMode
        self.reviewedOn = reviewedOn
        self.trade = trade
        self.questions = questions
    }

    enum CodingKeys: String, CodingKey {
        case license, trade, questions
        case schemaVersion = "schema_version"
        case packID = "pack_id"
        case packVersion = "pack_version"
        case jobMode = "job_mode"
        case reviewedOn = "reviewed_on"
    }
}

/// Verbatim official primary-source quote attached to a municipal permit overlay.
public struct VerbatimQuote: Codable, Equatable, Sendable {
    public let sourceID: String
    public let quote: String

    public init(sourceID: String, quote: String) {
        self.sourceID = sourceID
        self.quote = quote
    }

    enum CodingKeys: String, CodingKey {
        case quote
        case sourceID = "source_id"
    }
}

/// OHQS v1.4.0 flagship municipal permit overlay record.
public struct CityOverlay: Codable, Equatable, Sendable {
    public let overlayID: String
    public let city: String
    public let state: String
    public let county: String
    public let tradeSlug: String
    public let packIDs: [String]
    public let localBuildingDepartment: String
    public let ordinanceOrPacket: String
    public let checkedOn: String
    public let permitRequiredSummary: LocalizedText
    public let submittalChecklist: [String]
    public let technicalRules: [String]
    public let prohibitedAreas: [String]
    public let verbatimQuotes: [VerbatimQuote]
    public let sourceURLs: [String]
    public let captureSHA256s: [String: String]
    public let publicDisclaimer: String
    public let license: String

    public init(
        overlayID: String,
        city: String,
        state: String,
        county: String,
        tradeSlug: String,
        packIDs: [String],
        localBuildingDepartment: String,
        ordinanceOrPacket: String,
        checkedOn: String,
        permitRequiredSummary: LocalizedText,
        submittalChecklist: [String] = [],
        technicalRules: [String] = [],
        prohibitedAreas: [String] = [],
        verbatimQuotes: [VerbatimQuote] = [],
        sourceURLs: [String],
        captureSHA256s: [String: String] = [:],
        publicDisclaimer: String,
        license: String = "CC-BY-4.0"
    ) {
        self.overlayID = overlayID
        self.city = city
        self.state = state
        self.county = county
        self.tradeSlug = tradeSlug
        self.packIDs = packIDs
        self.localBuildingDepartment = localBuildingDepartment
        self.ordinanceOrPacket = ordinanceOrPacket
        self.checkedOn = checkedOn
        self.permitRequiredSummary = permitRequiredSummary
        self.submittalChecklist = submittalChecklist
        self.technicalRules = technicalRules
        self.prohibitedAreas = prohibitedAreas
        self.verbatimQuotes = verbatimQuotes
        self.sourceURLs = sourceURLs
        self.captureSHA256s = captureSHA256s
        self.publicDisclaimer = publicDisclaimer
        self.license = license
    }

    enum CodingKeys: String, CodingKey {
        case city, state, county, license
        case overlayID = "overlay_id"
        case tradeSlug = "trade_slug"
        case packIDs = "pack_ids"
        case localBuildingDepartment = "local_building_department"
        case ordinanceOrPacket = "ordinance_or_packet"
        case checkedOn = "checked_on"
        case permitRequiredSummary = "permit_required_summary"
        case submittalChecklist = "submittal_checklist"
        case technicalRules = "technical_rules"
        case prohibitedAreas = "prohibited_areas"
        case verbatimQuotes = "verbatim_quotes"
        case sourceURLs = "source_urls"
        case captureSHA256s = "capture_sha256s"
        case publicDisclaimer = "public_disclaimer"
    }
}

/// Offline OHQS v1.4.0 RFC 0001 conditional resolver and structural validator.
public enum OHQSValidator {
    private static let validJobModes: Set<String> = [
        "repair", "replacement", "installation", "renovation", "maintenance",
    ]
    private static let validAnswerTypes: Set<String> = [
        "choice", "text", "measurement", "yes_no",
    ]

    private static func normalizeTokens(_ value: String) -> String {
        var result = " "
        var inSpace = true
        for scalar in value.lowercased().unicodeScalars {
            if CharacterSet.alphanumerics.contains(scalar) {
                result.unicodeScalars.append(scalar)
                inSpace = false
            } else if !inSpace {
                result.append(" ")
                inSpace = true
            }
        }
        if !inSpace { result.append(" ") }
        return result
    }

    private static func hasDollarFigure(_ text: String) -> Bool {
        text.range(of: #"\$\d[\d,\.]*"#, options: .regularExpression) != nil
    }

    private static func isISODate(_ value: String) -> Bool {
        value.range(of: #"^\d{4}-\d{2}-\d{2}$"#, options: .regularExpression) != nil
    }

    /// Evaluates RFC 0001 conditional `when` rules in memory across English or Spanish answers.
    public static func visibleQuestions(form: OHQSForm, answers: [String: String]) -> [OHQSQuestion] {
        var seen: [String: OHQSQuestion] = [:]
        var visible: [OHQSQuestion] = []
        for q in form.questions {
            if let rule = q.when {
                guard let parent = seen[rule.question],
                      let raw = answers[rule.question]?.trimmingCharacters(in: .whitespacesAndNewlines),
                      !raw.isEmpty else {
                    continue
                }
                var canonical = raw
                if let opts = parent.answer.options {
                    for opt in opts where raw == opt.en || raw == opt.es {
                        canonical = opt.en
                        break
                    }
                }
                let haystack = normalizeTokens(canonical)
                let matched = rule.anyOf.contains { phrase in
                    let needle = normalizeTokens(phrase)
                    return needle.count > 2 && haystack.contains(needle)
                }
                if !matched { continue }
            }
            seen[q.id] = q
            visible.append(q)
        }
        return visible
    }

    /// Validates an OHQS v1 form against RFC 0001 bilingual, ordering, and parent-reference rules.
    public static func validateForm(_ form: OHQSForm) throws {
        guard form.schemaVersion == "1.0" else {
            throw OHQSValidationError.invalidField("schema_version must be 1.0")
        }
        guard validJobModes.contains(form.jobMode) else {
            throw OHQSValidationError.invalidField("invalid job_mode: \(form.jobMode)")
        }
        guard form.packID.hasSuffix(".\(form.jobMode)") else {
            throw OHQSValidationError.invalidField("pack_id must end with .\(form.jobMode)")
        }
        guard isISODate(form.reviewedOn) else {
            throw OHQSValidationError.invalidField("reviewed_on must be YYYY-MM-DD")
        }
        guard !form.questions.isEmpty else {
            throw OHQSValidationError.invalidField("questions must not be empty")
        }

        var seen: Set<String> = []
        var prevOrder = 0
        for q in form.questions {
            guard !q.id.isEmpty, !seen.contains(q.id) else {
                throw OHQSValidationError.invalidField("duplicate or empty question id: \(q.id)")
            }
            guard q.order > prevOrder else {
                throw OHQSValidationError.invalidField("question \(q.id) order must strictly increase")
            }
            guard !q.label.en.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  !q.label.es.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  !q.ask.en.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  !q.ask.es.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw OHQSValidationError.invalidField("question \(q.id) requires both en and es text")
            }
            guard validAnswerTypes.contains(q.answer.type) else {
                throw OHQSValidationError.invalidField("unsupported answer type \(q.answer.type)")
            }
            if q.answer.type == "choice" {
                guard let opts = q.answer.options, opts.count >= 2 else {
                    throw OHQSValidationError.invalidField("choice question \(q.id) requires >= 2 options")
                }
            } else if let opts = q.answer.options, !opts.isEmpty {
                throw OHQSValidationError.invalidField("non-choice question \(q.id) must not declare options")
            }
            if let rule = q.when {
                guard seen.contains(rule.question), !rule.anyOf.isEmpty else {
                    throw OHQSValidationError.invalidField("question \(q.id) when rule must reference an earlier question")
                }
            }
            seen.insert(q.id)
            prevOrder = q.order
        }
    }

    /// Validates an OHQS v1.4.0 municipal permit overlay (official HTTPS URLs, disclaimer, zero pricing).
    public static func validateCityOverlay(_ overlay: CityOverlay) throws {
        guard !overlay.overlayID.isEmpty, !overlay.city.isEmpty, overlay.state.count == 2 else {
            throw OHQSValidationError.invalidField("overlay requires overlay_id, city, and 2-letter state")
        }
        guard isISODate(overlay.checkedOn) else {
            throw OHQSValidationError.invalidField("checked_on must be YYYY-MM-DD")
        }
        guard !overlay.permitRequiredSummary.en.isEmpty, !overlay.permitRequiredSummary.es.isEmpty else {
            throw OHQSValidationError.invalidField("overlay requires bilingual permit_required_summary")
        }
        guard !overlay.sourceURLs.isEmpty else {
            throw OHQSValidationError.invalidSourceURL("overlay requires at least one source_url")
        }
        for raw in overlay.sourceURLs {
            guard let url = URL(string: raw),
                  url.scheme?.lowercased() == "https",
                  let host = url.host?.lowercased(),
                  host.hasSuffix(".gov") || host.hasSuffix(".fl.us") || host == "flrules.org" else {
                throw OHQSValidationError.invalidSourceURL("official HTTPS .gov/.fl.us/flrules.org URL required: \(raw)")
            }
        }
        guard overlay.publicDisclaimer.contains("not legal advice") else {
            throw OHQSValidationError.invalidField("overlay requires informational non-legal-advice public_disclaimer")
        }
        let data = try JSONEncoder().encode(overlay)
        if let serialized = String(data: data, encoding: .utf8), hasDollarFigure(serialized) {
            throw OHQSValidationError.forbiddenDollarFigure("overlay must not contain dollar price figures")
        }
    }
}
