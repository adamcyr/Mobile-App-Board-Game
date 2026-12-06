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

    static func playTime(min: Int, max: Int) -> String {
        min == max ? "\(min) min" : "\(min)–\(max) min"
    }

    static func playTimeAccessibility(min: Int, max: Int) -> String {
        min == max ? "\(min) minutes" : "De \(min) à \(max) minutes"
    }

    static func minimumAge(_ age: Int) -> String {
        "\(age) ans et +"
    }

    static func minimumAgeAccessibility(_ age: Int) -> String {
        "À partir de \(age) ans"
    }
}
