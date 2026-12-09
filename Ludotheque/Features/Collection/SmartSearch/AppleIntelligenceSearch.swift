#if canImport(FoundationModels)
import Foundation
import FoundationModels

/// Smart search with Apple's on-device language model: private, free, works offline.
/// Needs iOS 26+ on a device with Apple Intelligence turned on (iPhone 15 Pro or later).
@available(iOS 26.0, *)
enum AppleIntelligenceSearch {
    static var isAvailable: Bool {
        if case .available = SystemLanguageModel.default.availability {
            return true
        }
        return false
    }

    static func interpret(_ request: String) async throws -> SmartSearchInterpretation {
        let session = LanguageModelSession(instructions: instructions)
        let response = try await session.respond(to: request, generating: GeneratedGameQuery.self)
        return response.content.interpretation
    }

    private static let instructions = """
    You turn a request written in French into search criteria for a personal board game \
    collection. Fill a criterion only when the request states or clearly implies it; leave the \
    others empty. "rapide" or "court" means at most 30 minutes; "à deux" or "en duo" means 2 \
    players; "seul" means 1 player; "facile" or "familial" means very easy or easy; "difficile" \
    or "gros jeu" means hard or expert; "coop" means cooperative. Keywords are only the remaining \
    words naming a game, a mechanic or a theme (for example "bluff", "draft", "pirates"), in French, \
    without the words already turned into criteria and without filler words like "jeu" or "soir".
    """
}

@available(iOS 26.0, *)
@Generable
struct GeneratedGameQuery {
    @Guide(description: "Exact number of players asked for, or nil when not mentioned.")
    var playerCount: Int?

    @Guide(description: "Maximum play time in minutes, or nil when no duration is mentioned.")
    var maxMinutes: Int?

    @Guide(description: "Accepted complexity levels; empty when complexity is not mentioned.")
    var complexities: [GeneratedComplexity]

    @Guide(description: "Requested play styles; empty when not mentioned.")
    var playStyles: [GeneratedPlayStyle]

    @Guide(description: "Requested ownership status; empty when not mentioned.")
    var statuses: [GeneratedStatus]

    @Guide(description: "True only when the request asks for favorite games.")
    var favoritesOnly: Bool

    @Guide(description: "Remaining keywords (game name, mechanic or theme); usually empty.")
    var keywords: [String]
}

@available(iOS 26.0, *)
@Generable
enum GeneratedComplexity {
    case veryEasy, easy, medium, hard, expert
}

@available(iOS 26.0, *)
@Generable
enum GeneratedPlayStyle {
    case cooperative, competitive, semiCooperative, teams, solo
}

@available(iOS 26.0, *)
@Generable
enum GeneratedStatus {
    case owned, wishlist, loaned
}

@available(iOS 26.0, *)
extension GeneratedGameQuery {
    /// Converts the model's answer, discarding out-of-range values.
    var interpretation: SmartSearchInterpretation {
        var filter = CollectionFilter()
        if let playerCount, (1...30).contains(playerCount) {
            filter.playerCount = playerCount
        }
        if let maxMinutes, (5...600).contains(maxMinutes) {
            filter.availableTime = maxMinutes
        }
        filter.complexities = Set(complexities.map(\.complexity))
        filter.playStyles = Set(playStyles.map(\.playStyle))
        filter.statuses = Set(statuses.map(\.status))
        filter.favoritesOnly = favoritesOnly
        let cleanedKeywords = keywords
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return SmartSearchInterpretation(filter: filter, keywords: cleanedKeywords, engine: .appleIntelligence)
    }
}

@available(iOS 26.0, *)
private extension GeneratedComplexity {
    var complexity: Complexity {
        switch self {
        case .veryEasy: .veryEasy
        case .easy: .easy
        case .medium: .medium
        case .hard: .hard
        case .expert: .expert
        }
    }
}

@available(iOS 26.0, *)
private extension GeneratedPlayStyle {
    var playStyle: PlayStyle {
        switch self {
        case .cooperative: .cooperative
        case .competitive: .competitive
        case .semiCooperative: .semiCooperative
        case .teams: .teams
        case .solo: .solo
        }
    }
}

@available(iOS 26.0, *)
private extension GeneratedStatus {
    var status: GameStatus {
        switch self {
        case .owned: .owned
        case .wishlist: .wishlist
        case .loaned: .loaned
        }
    }
}
#endif
