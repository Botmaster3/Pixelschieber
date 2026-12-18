import Foundation
import SchiebeKern

/// Ein Abzeichen, das man durch Spielen freischaltet (mit Münzbelohnung).
struct Erfolg: Identifiable {
    let id: String
    let titel: String
    let beschreibung: String
    let symbol: String
    let belohnung: Int
    let erreicht: (Fortschritt) -> Bool

    static func geloest(_ f: Fortschritt, _ level: [Level]) -> Int {
        level.filter { f.geloest($0) }.count
    }

    static func alleGeloest(_ f: Fortschritt) -> Int {
        geloest(f, EingebauteLevel.alle) + geloest(f, EingebauteLevel.zuZweit) + geloest(f, EingebauteLevel.bonus)
    }

    static func dreiSterne(_ f: Fortschritt) -> Int {
        let alle = EingebauteLevel.alle + EingebauteLevel.zuZweit + EingebauteLevel.bonus
        return alle.filter { f.sterne($0) == 3 }.count
    }

    static let alle: [Erfolg] = [
        Erfolg(id: "erste", titel: "Erster Sieg", beschreibung: "Ein Level geschafft", symbol: "🎉", belohnung: 10) {
            alleGeloest($0) >= 1
        },
        Erfolg(id: "zehn", titel: "Fleißig", beschreibung: "10 Level geschafft", symbol: "💪", belohnung: 25) {
            alleGeloest($0) >= 10
        },
        Erfolg(id: "fuenfzig", titel: "Ausdauer", beschreibung: "50 Level geschafft", symbol: "🏃", belohnung: 75) {
            alleGeloest($0) >= 50
        },
        Erfolg(id: "alleAllein", titel: "Meister allein", beschreibung: "Alle Einzelspieler-Level geschafft",
               symbol: "🏆", belohnung: 200) {
            geloest($0, EingebauteLevel.alle) == EingebauteLevel.alle.count
        },
        Erfolg(id: "team", titel: "Teamgeist", beschreibung: "5 Level zu zweit geschafft", symbol: "🤝", belohnung: 30) {
            geloest($0, EingebauteLevel.zuZweit) >= 5
        },
        Erfolg(id: "teamAlle", titel: "Dream-Team", beschreibung: "Alle Level zu zweit geschafft",
               symbol: "👑", belohnung: 200) {
            geloest($0, EingebauteLevel.zuZweit) == EingebauteLevel.zuZweit.count
        },
        Erfolg(id: "perfekt10", titel: "Perfektionist", beschreibung: "10 Level mit drei Sternen",
               symbol: "⭐", belohnung: 50) {
            dreiSterne($0) >= 10
        },
        Erfolg(id: "perfekt50", titel: "Sternenhimmel", beschreibung: "50 Level mit drei Sternen",
               symbol: "🌟", belohnung: 150) {
            dreiSterne($0) >= 50
        },
        Erfolg(id: "ohneTipp", titel: "Ganz ohne Hilfe", beschreibung: "10 Level ohne Tipp geschafft",
               symbol: "🧠", belohnung: 40) {
            $0.wert(.ohneTipp) >= 10
        },
        Erfolg(id: "kisten", titel: "Kistenschieber", beschreibung: "200 Kisten geschoben", symbol: "📦", belohnung: 40) {
            $0.wert(.kisten) >= 200
        },
        Erfolg(id: "kugeln", titel: "Kugelblitz", beschreibung: "50 Kugeln versenkt", symbol: "🔴", belohnung: 40) {
            $0.wert(.kugeln) >= 50
        },
        Erfolg(id: "tueren", titel: "Schlüsseldienst", beschreibung: "25 Tore aufgeschlossen", symbol: "🔑", belohnung: 30) {
            $0.wert(.tueren) >= 25
        },
        Erfolg(id: "sprungprofi", titel: "Sprungprofi", beschreibung: "200-mal vom Trampolin gesprungen", symbol: "🦘",
               belohnung: 60) {
            $0.wert(.spruenge) >= 200
        },
        Erfolg(id: "maler", titel: "Künstler", beschreibung: "100 Felder bemalt", symbol: "🎨", belohnung: 30) {
            $0.wert(.bemalt) >= 100
        },
        Erfolg(id: "aepfel", titel: "Apfelernte", beschreibung: "100 Äpfel gegessen", symbol: "🍎", belohnung: 30) {
            $0.wert(.aepfel) >= 100
        },
        Erfolg(id: "felsen", titel: "Sprengmeister", beschreibung: "20 Felsen gesprengt", symbol: "⚡", belohnung: 30) {
            $0.wert(.felsen) >= 20
        },
        Erfolg(id: "spruenge", titel: "Hüpfball", beschreibung: "50-mal vom Trampolin gesprungen", symbol: "🤸",
               belohnung: 30) {
            $0.wert(.spruenge) >= 50
        },
        Erfolg(id: "reich", titel: "Sparfuchs", beschreibung: "500 Münzen auf einmal", symbol: "💰", belohnung: 50) {
            $0.muenzen >= 500
        },
        Erfolg(id: "shopper", titel: "Schick!", beschreibung: "Etwas im Shop gekauft", symbol: "🛍", belohnung: 20) {
            !$0.besitz.isEmpty || $0.joker > 0 || $0.wert(.joker) > 0
        },
        Erfolg(id: "bonus", titel: "Bonusjäger", beschreibung: "Ein Bonuslevel geschafft", symbol: "💎", belohnung: 50) {
            geloest($0, EingebauteLevel.bonus) >= 1
        },
    ]
}
