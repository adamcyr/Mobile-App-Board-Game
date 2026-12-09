import Foundation

/// Turns a French request into collection criteria with fixed rules. Used when Apple Intelligence
/// is not available, and as its fallback. Understands player counts ("pour 5", "à deux", "seul"),
/// durations ("30 min", "1h30", "une heure et demie", "rapide"), complexity ("facile",
/// "très facile", "difficile"), play styles, favorites and status. Other words become keywords.
enum SmartSearchParser {
    /// True when the text has at least two words: worth offering a smart search.
    static func isSentence(_ text: String) -> Bool {
        CollectionSearch.terms(in: text).count >= 2
    }

    static func parse(_ text: String) -> SmartSearchInterpretation {
        var filter = CollectionFilter()
        var keywords: [String] = []
        let tokens = tokenize(text)
        var index = 0

        func token(_ offset: Int) -> String? {
            let position = index + offset
            return tokens.indices.contains(position) ? tokens[position] : nil
        }
        func setTime(_ minutes: Int) {
            filter.availableTime = min(filter.availableTime ?? minutes, minutes)
        }

        while index < tokens.count {
            let current = tokens[index]

            // Durations: "30min", "1h30", "2h", "30 min", "1 h 30", "1 heure et demie", "demi heure".
            if let minutes = compactDuration(current) {
                setTime(minutes)
                index += 1
                continue
            }
            if current == "demi", let next = token(1), hourUnits.contains(next) {
                setTime(30)
                index += 2
                continue
            }
            if let count = number(current, next: token(1)) {
                if let next = token(1), minuteUnits.contains(next) {
                    setTime(count)
                    index += 2
                    continue
                }
                if let next = token(1), hourUnits.contains(next) {
                    var minutes = count * 60
                    var consumed = 2
                    if let extra = token(2).flatMap({ Int($0) }), extra < 60 {
                        minutes += extra
                        consumed = 3
                    } else if token(2) == "et", token(3) == "demie" || token(3) == "demi" {
                        minutes += 30
                        consumed = 4
                    }
                    setTime(minutes)
                    index += consumed
                    continue
                }
                if let next = token(1), playerUnits.contains(next) {
                    filter.playerCount = count
                    index += 2
                    continue
                }
                if count <= 12 {
                    filter.playerCount = count
                }
                index += 1
                continue
            }

            // Two-word expressions.
            if current == "semi", token(1)?.hasPrefix("coop") == true {
                filter.playStyles.insert(.semiCooperative)
                index += 2
                continue
            }
            if (current == "tres" || current == "tout"), let next = token(1), next.hasPrefix("facile") || next.hasPrefix("simple") {
                filter.complexities.insert(.veryEasy)
                index += 2
                continue
            }
            if current == "pas", let next = token(1), next.hasPrefix("long") || (next == "trop" && token(2)?.hasPrefix("long") == true) {
                setTime(60)
                index += next == "trop" ? 3 : 2
                continue
            }

            if let rule = wordRules[current] {
                rule(&filter)
            } else if current.count >= 3, !stopWords.contains(current), !keywords.contains(current) {
                keywords.append(current)
            }
            index += 1
        }

        return SmartSearchInterpretation(filter: filter, keywords: keywords, engine: .builtIn)
    }

    // MARK: - Tokens

    /// Lowercased words without accents; apostrophes and hyphens split words ("l'île" → "l", "ile").
    static func tokenize(_ text: String) -> [String] {
        CollectionSearch.normalized(text)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    private static let playerUnits: Set<String> = ["joueur", "joueurs", "joueuse", "joueuses", "personne", "personnes", "pers", "j"]
    private static let minuteUnits: Set<String> = ["min", "mn", "minute", "minutes"]
    private static let hourUnits: Set<String> = ["h", "heure", "heures"]

    private static let numberWords: [String: Int] = [
        "deux": 2, "trois": 3, "quatre": 4, "cinq": 5, "six": 6, "sept": 7,
        "huit": 8, "neuf": 9, "dix": 10, "onze": 11, "douze": 12,
    ]

    /// A number written in digits or words. "un" / "une" only count before a unit
    /// ("un joueur", "une heure"), not as an article ("un jeu").
    private static func number(_ token: String, next: String?) -> Int? {
        if let value = Int(token) {
            return value
        }
        if let value = numberWords[token] {
            return value
        }
        if token == "un" || token == "une", let next, playerUnits.contains(next) || hourUnits.contains(next) {
            return 1
        }
        return nil
    }

    /// "30min", "45mn", "2h", "1h30".
    private static func compactDuration(_ token: String) -> Int? {
        let digits = token.prefix { $0.isNumber }
        guard let value = Int(digits), digits.count < token.count else { return nil }
        let rest = token.dropFirst(digits.count)
        if rest == "min" || rest == "mn" {
            return value
        }
        if rest == "h" {
            return value * 60
        }
        if rest.hasPrefix("h"), let extra = Int(rest.dropFirst()), extra < 60 {
            return value * 60 + extra
        }
        return nil
    }

    // MARK: - Vocabulary

    private typealias Rule = (inout CollectionFilter) -> Void

    private static let wordRules: [String: Rule] = {
        var rules: [String: Rule] = [:]
        func add(_ words: [String], _ rule: @escaping Rule) {
            for word in words {
                rules[word] = rule
            }
        }
        add(["coop", "coops", "cooperatif", "cooperatifs", "cooperative", "cooperatives", "ensemble"]) {
            $0.playStyles.insert(.cooperative)
        }
        add(["semicoop", "semicooperatif"]) { $0.playStyles.insert(.semiCooperative) }
        add(["competitif", "competitifs", "competitive", "competitives", "affrontement", "adversaires"]) {
            $0.playStyles.insert(.competitive)
        }
        add(["equipe", "equipes"]) { $0.playStyles.insert(.teams) }
        add(["solo"]) { $0.playStyles.insert(.solo) }
        add(["seul", "seule"]) { $0.playerCount = 1 }
        add(["duo", "duel", "couple"]) { $0.playerCount = 2 }
        add(["rapide", "rapides", "court", "courts", "courte", "courtes", "vite", "express"]) {
            $0.availableTime = min($0.availableTime ?? 30, 30)
        }
        add(["facile", "faciles", "simple", "simples", "familial", "familiale", "familiaux", "famille",
             "enfant", "enfants", "leger", "legers", "legere", "legeres"]) {
            $0.complexities.formUnion([.veryEasy, .easy])
        }
        add(["intermediaire", "intermediaires", "moyen", "moyenne", "moyens", "moyennes"]) {
            $0.complexities.insert(.medium)
        }
        add(["difficile", "difficiles", "complexe", "complexes", "complique", "compliques", "compliquee",
             "compliquees", "exigeant", "exigeants", "exigeante", "exigeantes", "costaud", "costauds", "gros"]) {
            $0.complexities.formUnion([.hard, .expert])
        }
        add(["expert", "experts", "experte", "expertes"]) { $0.complexities.insert(.expert) }
        add(["favori", "favoris", "favorite", "favorites", "prefere", "preferes", "preferee", "preferees",
             "chouchou", "chouchous"]) {
            $0.favoritesOnly = true
        }
        add(["souhait", "souhaits", "wishlist"]) { $0.statuses.insert(.wishlist) }
        add(["prete", "pretes", "pretee", "pretees"]) { $0.statuses.insert(.loaned) }
        add(["possede", "possedes", "possedee", "possedees"]) { $0.statuses.insert(.owned) }
        return rules
    }()

    /// Words that carry no criterion; never used as keywords.
    private static let stopWords: Set<String> = [
        "une", "des", "les", "aux", "pour", "avec", "qui", "que", "quoi", "est", "sont", "jeu", "jeux",
        "joue", "jouer", "jouons", "jouable", "jouables", "partie", "parties", "soir", "soiree", "cette",
        "truc", "chose", "quelque", "moi", "nous", "vous", "veux", "voudrais", "aimerais", "cherche",
        "trouve", "propose", "donne", "bon", "bonne", "bien", "plutot", "tres", "trop", "pas", "plus",
        "moins", "max", "maximum", "minimum", "environ", "sur", "dans", "entre", "par", "sans", "joueur",
        "joueurs", "joueuse", "joueuses", "personne", "personnes", "pers", "min", "minute", "minutes",
        "heure", "heures", "long", "longue", "longs", "longues", "liste", "mes", "mon", "tes", "ton",
        "nos", "notre", "avoir", "peux", "peut", "faire", "envie", "tout", "tous", "toute", "toutes",
        "quel", "quelle", "quels", "quelles", "assez", "vraiment", "super", "genre", "style", "type",
        "mais", "aussi", "encore", "deja", "autre", "autres", "petit", "petite", "petits", "petites",
        "grand", "grande", "demi", "demie", "ici", "maintenant", "ce", "ces", "son", "ses", "leur",
        "faut", "fait", "dure", "duree", "temps", "jusqu", "comme", "niveau",
    ]
}
