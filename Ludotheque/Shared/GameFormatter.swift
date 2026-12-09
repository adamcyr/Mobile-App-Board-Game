import Foundation

/// Display strings for game characteristics, with spoken variants for VoiceOver.
enum GameFormatter {
    static func playerCount(min: Int, max: Int) -> String {
        if min == max {
            return min == 1 ? "1 joueur" : "\(min) joueurs"
        }
        return "\(min)–\(max) joueurs"
    }

    static func playerCountAccessibility(min: Int, max: Int) -> String {
        if min == max {
            return playerCount(min: min, max: max)
        }
        return "De \(min) à \(max) joueurs"
    }

    /// A bare range for stat tiles: "1–4", or "30" when both bounds are equal.
    static func range(min: Int, max: Int) -> String {
        min == max ? "\(min)" : "\(min)–\(max)"
    }

    static func playerUnit(max: Int) -> String {
        max <= 1 ? "joueur" : "joueurs"
    }

    static func playTime(min: Int, max: Int) -> String {
        min == max ? "\(min) min" : "\(min)–\(max) min"
    }

    static func playTimeAccessibility(min: Int, max: Int) -> String {
        min == max ? "\(min) minutes" : "De \(min) à \(max) minutes"
    }

    /// "12 jeux", or "12 jeux sur 118" when only part of the collection is shown.
    static func gameCount(_ count: Int, of total: Int? = nil) -> String {
        let shown = switch count {
        case 0: "Aucun jeu"
        case 1: "1 jeu"
        default: "\(count) jeux"
        }
        guard let total, total != count else { return shown }
        return "\(shown) sur \(total)"
    }

    static func minimumAge(_ age: Int) -> String {
        "\(age) ans et +"
    }

    static func minimumAgeAccessibility(_ age: Int) -> String {
        "À partir de \(age) ans"
    }

    /// Describes the game's status, e.g. "Prêté à Camille depuis le 3 décembre 2026".
    static func status(_ status: GameStatus, loanedTo borrower: String?, since date: Date? = nil) -> String {
        guard status == .loaned else { return status.label }
        var text = status.label
        if let borrower = borrower?.trimmingCharacters(in: .whitespaces), !borrower.isEmpty {
            text += " à \(borrower)"
        }
        if let date {
            text += " depuis le \(date.formatted(date: .long, time: .omitted))"
        }
        return text
    }
}
