import Foundation

/// Ein Artikel im Shop.
struct Artikel: Identifiable, Equatable {
    enum Art: Equatable {
        /// Körperfarbe einer Figur
        case skin
        /// Hut oder Zubehör (ersetzt Pflänzchen bzw. Blümchen)
        case hut
        /// Effekt hinter der Figur beim Laufen (für beide)
        case spur
        /// Verbrauchbar: ein Level überspringen
        case joker
    }

    let id: String
    let name: String
    let art: Art
    let preis: Int
    /// Bild für die Vorschau (Name aus der Grafik-Beschreibung) bzw. Symbol
    let bild: String

    static let alle: [Artikel] = [
        Artikel(id: "skin.gelb", name: "Sonnengelb", art: .skin, preis: 0, bild: "koerper_gelb"),
        Artikel(id: "skin.rosa", name: "Rosa", art: .skin, preis: 0, bild: "koerper_rosa"),
        Artikel(id: "skin.minze", name: "Minze", art: .skin, preis: 40, bild: "koerper_minze"),
        Artikel(id: "skin.ozean", name: "Ozean", art: .skin, preis: 40, bild: "koerper_ozean"),
        Artikel(id: "skin.erdbeere", name: "Erdbeere", art: .skin, preis: 50, bild: "koerper_erdbeere"),
        Artikel(id: "skin.lila", name: "Lavendel", art: .skin, preis: 60, bild: "koerper_lila"),
        Artikel(id: "skin.nacht", name: "Sternennacht", art: .skin, preis: 90, bild: "koerper_nacht"),
        Artikel(id: "skin.gold", name: "Pures Gold", art: .skin, preis: 250, bild: "koerper_gold"),

        Artikel(id: "hut.spross", name: "Pflänzchen", art: .hut, preis: 0, bild: "pixiSpross"),
        Artikel(id: "hut.blume", name: "Blümchen", art: .hut, preis: 0, bild: "pixaBlume"),
        Artikel(id: "hut.muetze", name: "Bommelmütze", art: .hut, preis: 50, bild: "hutMuetze"),
        Artikel(id: "hut.schleife", name: "Schleife", art: .hut, preis: 50, bild: "hutSchleife"),
        Artikel(id: "hut.brille", name: "Sonnenbrille", art: .hut, preis: 70, bild: "brilleSonne"),
        Artikel(id: "hut.zylinder", name: "Zylinder", art: .hut, preis: 90, bild: "hutZylinder"),
        Artikel(id: "hut.krone", name: "Krone", art: .hut, preis: 180, bild: "hutKrone"),

        Artikel(id: "spur.keine", name: "Keine Spur", art: .spur, preis: 0, bild: "–"),
        Artikel(id: "spur.blaetter", name: "Blätter", art: .spur, preis: 60, bild: "🍃"),
        Artikel(id: "spur.glitzer", name: "Glitzer", art: .spur, preis: 60, bild: "✨"),
        Artikel(id: "spur.herzen", name: "Herzchen", art: .spur, preis: 80, bild: "💖"),
        Artikel(id: "spur.regenbogen", name: "Regenbogen", art: .spur, preis: 120, bild: "🌈"),

        Artikel(id: "joker.ueberspringen", name: "Joker: Level überspringen", art: .joker, preis: 60, bild: "⏭"),
    ]

    static func mit(id: String) -> Artikel? { alle.first { $0.id == id } }

    /// Farben der Spur-Funken (leer = keine Spur)
    static func spurFarben(_ id: String) -> [String] {
        switch id {
        case "spur.blaetter": return ["#5cc04a", "#8ad66a", "#3a8a2e"]
        case "spur.glitzer": return ["#ffffff", "#fff2a0", "#ffe27a"]
        case "spur.herzen": return ["#ff5a8a", "#ff9ab8", "#ff2a6a"]
        case "spur.regenbogen": return ["#ff4a4a", "#ffa030", "#ffe040", "#4ad060", "#3a9aff", "#a060ff"]
        default: return []
        }
    }

    /// Kosten eines Tipps, nachdem der Gratis-Tipp des Levels verbraucht ist
    static let tippPreis = 15
}
