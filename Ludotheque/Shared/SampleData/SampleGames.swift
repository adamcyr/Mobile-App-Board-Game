import Foundation

/// Example games inserted on first launch. All games and rules are invented.
enum SampleGames {
    static func makeAll() -> [BoardGame] {
        [moonGardeners(), portBrumeSmugglers(), aldoriaBuilders(), abyssDuo()]
    }

    private static func steps(_ texts: [String]) -> [SetupStep] {
        texts.map { SetupStep(text: $0) }
    }

    static func moonGardeners() -> BoardGame {
        BoardGame(
            name: "Les Jardiniers de la Lune",
            minPlayers: 1,
            maxPlayers: 4,
            bestPlayerCount: 3,
            minPlayTime: 30,
            maxPlayTime: 45,
            minAge: 8,
            complexity: .easy,
            playStyles: [.cooperative, .solo],
            mechanics: ["Gestion de main", "Placement de tuiles"],
            publisher: "Éditions Imaginaires",
            year: 2024,
            rulesOverview: """
            ## But du jeu
            Ensemble, faites fleurir le jardin lunaire avant que la **marée d'ombre** ne recouvre toutes les parcelles.

            ## Déroulement d'un tour
            1. **Piochez** une carte Graine.
            2. **Plantez** : posez une tuile Jardin adjacente à une tuile déjà en jeu.
            3. **Arrosez** une tuile de la même couleur que votre carte pour la faire fleurir.
            4. **L'ombre avance** : révélez une carte Marée et recouvrez la parcelle indiquée.

            ## Fin de partie
            - **Victoire** dès que 12 fleurs sont écloses.
            - **Défaite** si la pioche Marée est vide ou si l'ombre atteint la Fontaine.
            """,
            setupSteps: steps([
                "Placer la tuile Fontaine au centre de la table.",
                "Mélanger les tuiles Jardin et former une pile face cachée.",
                "Distribuer 3 cartes Graine à chaque joueur.",
                "Mélanger les cartes Marée et en retirer 2 par joueur en moins de 4.",
                "Le joueur qui a vu la lune le plus récemment commence.",
            ]),
            notes: "Très bon pour initier les enfants.",
            isFavorite: true,
            isSample: true
        )
    }

    static func portBrumeSmugglers() -> BoardGame {
        BoardGame(
            name: "Contrebande à Port-Brume",
            minPlayers: 3,
            maxPlayers: 6,
            bestPlayerCount: 5,
            minPlayTime: 20,
            maxPlayTime: 30,
            minAge: 10,
            complexity: .veryEasy,
            playStyles: [.competitive],
            mechanics: ["Bluff", "Enchères"],
            publisher: "Ludo Brumes",
            year: 2023,
            rulesOverview: """
            ## But du jeu
            Soyez le contrebandier le plus riche en faisant passer vos marchandises sous le nez du **capitaine du port**.

            ## Déroulement d'un tour
            1. Chaque joueur glisse secrètement 1 à 4 cartes Marchandise dans sa cale.
            2. Chacun **annonce** ce que contient sa cale, en disant la vérité… ou pas.
            3. Le capitaine du port peut **fouiller** une cale :
               - si le joueur mentait, il paie une amende au capitaine ;
               - s'il disait vrai, c'est le capitaine qui le dédommage.
            4. Les marchandises passées rapportent leur valeur en pièces.
            5. Le rôle de capitaine passe au joueur suivant.

            ## Fin de partie
            Quand chaque joueur a été capitaine deux fois, le plus riche l'emporte.
            """,
            setupSteps: steps([
                "Donner 10 pièces à chaque joueur.",
                "Mélanger les cartes Marchandise et en distribuer 6 à chacun.",
                "Donner un paravent Cale à chaque joueur.",
                "Le plus jeune joueur reçoit le chapeau de capitaine.",
            ]),
            status: .loaned,
            loanedTo: "Camille",
            loanedSince: Calendar.current.date(byAdding: .day, value: -10, to: .now),
            isSample: true
        )
    }

    static func aldoriaBuilders() -> BoardGame {
        BoardGame(
            name: "Les Bâtisseurs d'Aldoria",
            minPlayers: 2,
            maxPlayers: 4,
            bestPlayerCount: 3,
            minPlayTime: 90,
            maxPlayTime: 120,
            minAge: 14,
            complexity: .hard,
            playStyles: [.competitive],
            mechanics: ["Placement d'ouvriers", "Deck-building", "Gestion de ressources"],
            publisher: "Éditions Imaginaires",
            year: 2025,
            rulesOverview: """
            ## But du jeu
            Bâtissez le quartier le plus prestigieux d'Aldoria en **5 saisons**. Les points de prestige viennent des bâtiments, des contrats remplis et des faveurs du conseil.

            ## Déroulement d'un tour
            Une saison se joue en trois phases :
            1. **Ouvriers** : à tour de rôle, placez un ouvrier sur un lieu libre pour gagner des ressources, recruter une carte ou construire.
            2. **Cartes** : jouez les cartes de votre main pour activer des effets ; les cartes recrutées rejoignent votre défausse.
            3. **Entretien** : nourrissez vos ouvriers, récupérez-les et piochez 5 cartes.

            ## Fin de partie
            Après la 5ᵉ saison, ajoutez :
            - le prestige de vos bâtiments ;
            - les bonus de contrats remplis ;
            - 1 point par lot de 3 ressources restantes.

            Le plus grand total l'emporte. En cas d'égalité, le joueur avec le plus d'ouvriers gagne.
            """,
            setupSteps: steps([
                "Déplier le plateau principal du côté correspondant au nombre de joueurs.",
                "Trier les bâtiments par saison et former 5 piles.",
                "Placer les ressources (bois, pierre, or, blé) dans la réserve.",
                "Chaque joueur prend 3 ouvriers, 2 blés, 1 or et son paquet de départ de 10 cartes.",
                "Mélanger son paquet de départ et piocher 5 cartes.",
                "Révéler 4 contrats publics à côté du plateau.",
                "Le premier joueur reçoit le sceau du conseil ; les suivants reçoivent 1 bois de compensation.",
            ]),
            notes: "Prévoir une soirée entière la première fois.",
            isSample: true
        )
    }

    static func abyssDuo() -> BoardGame {
        BoardGame(
            name: "Duo des Abysses",
            minPlayers: 4,
            maxPlayers: 8,
            bestPlayerCount: 6,
            minPlayTime: 30,
            maxPlayTime: 30,
            minAge: 10,
            complexity: .medium,
            playStyles: [.teams, .competitive],
            mechanics: ["Draft", "Communication limitée"],
            publisher: "Studio Grand Large",
            year: 2022,
            rulesOverview: """
            ## But du jeu
            Par équipes de deux, explorez les fonds marins et rapportez les créatures les plus rares, **sans pouvoir parler** à votre coéquipier.

            ## Déroulement d'un tour
            1. **Draft** : prenez une carte Créature dans votre main et passez le reste à gauche.
            2. **Signal** : posez face cachée un jeton Signal pour indiquer à votre partenaire la profondeur visée.
            3. **Plongée** : révélez les signaux. Si les deux membres d'une équipe visent la même profondeur, ils capturent ensemble la créature la plus rare de cette zone.

            ## Fin de partie
            Après 3 manches de draft, chaque équipe additionne la valeur de ses créatures. *Les collections complètes rapportent un bonus.*
            """,
            setupSteps: steps([
                "Former des équipes de deux, les partenaires assis face à face.",
                "Placer les 3 plateaux Profondeur au centre.",
                "Donner à chaque joueur 3 jetons Signal de sa couleur.",
                "Mélanger les cartes Créature et en distribuer 7 à chaque joueur.",
            ]),
            status: .wishlist,
            isSample: true
        )
    }
}
