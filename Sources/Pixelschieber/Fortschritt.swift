import Foundation
import SchiebeKern

/// Der Spielstand: gelöste Level und Bestwerte, Sterne, Münzen, Statistik, Erfolge
/// und alles aus dem Shop. Gespeichert in den Benutzereinstellungen. Wird nur vom Hauptthread benutzt.
final class Fortschritt: ObservableObject {
    private let speicher: UserDefaults
    @Published private(set) var bestwerte: [String: Int]
    @Published private(set) var muenzen: Int
    /// Mit dem Joker übersprungene Level (gelten als freigeschaltet, nicht als gelöst)
    @Published private(set) var uebersprungen: Set<String>
    /// Zähler für Statistik und Erfolge (Schlüssel siehe `Zaehler`)
    @Published private(set) var statistik: [String: Int]
    @Published private(set) var erfolge: Set<String>
    /// Gekaufte Artikel (IDs aus dem Shop)
    @Published private(set) var besitz: Set<String>
    /// Ausgewähltes Aussehen von Pixi (0) und Pixa (1)
    @Published private(set) var aussehen: [FigurAussehen]
    /// Spur je Figur: Pixi (0) und Pixa (1) können verschiedene Spuren haben
    @Published private(set) var spuren: [String]
    @Published private(set) var joker: Int
    /// Angefangene Level: Levelname -> bisherige Züge (z. B. "RRHUl")
    private var zwischenstaende: [String: String]

    /// Schlüssel der Statistik
    enum Zaehler: String, CaseIterable {
        case zuege, kisten, kugeln, tueren, schluessel, tunnel, bemalt, tipps, ohneTipp, sekunden, joker
        case aepfel, felsen, spruenge
    }

    init(speicher: UserDefaults = .standard) {
        self.speicher = speicher
        bestwerte = speicher.dictionary(forKey: "bestwerte") as? [String: Int] ?? [:]
        muenzen = speicher.object(forKey: "muenzen") as? Int ?? 20
        uebersprungen = Set(speicher.stringArray(forKey: "uebersprungen") ?? [])
        statistik = speicher.dictionary(forKey: "statistik") as? [String: Int] ?? [:]
        erfolge = Set(speicher.stringArray(forKey: "erfolge") ?? [])
        besitz = Set(speicher.stringArray(forKey: "besitz") ?? [])
        let gespeichert = speicher.stringArray(forKey: "aussehen") ?? []
        aussehen = [FigurAussehen.lies(gespeichert.first, standard: .pixi),
                    FigurAussehen.lies(gespeichert.count > 1 ? gespeichert[1] : nil, standard: .pixa)]
        // früher gab es eine Spur für beide: die gilt dann für beide als Start
        let alteSpur = speicher.string(forKey: "spur") ?? "spur.keine"
        let gespeicherteSpuren = speicher.stringArray(forKey: "spuren") ?? []
        spuren = [gespeicherteSpuren.first ?? alteSpur,
                  gespeicherteSpuren.count > 1 ? gespeicherteSpuren[1] : alteSpur]
        joker = speicher.object(forKey: "joker") as? Int ?? 0
        zwischenstaende = speicher.dictionary(forKey: "zwischenstaende") as? [String: String] ?? [:]
    }

    /// Gespeicherter Zwischenstand eines angefangenen Levels
    func zwischenstand(_ level: Level) -> String? {
        zwischenstaende[level.name]
    }

    /// Zwischenstand merken (leer = löschen, z. B. nach dem Gewinnen oder Neustart)
    func merkeZwischenstand(_ level: Level, _ zuege: String) {
        if zuege.isEmpty {
            guard zwischenstaende.removeValue(forKey: level.name) != nil else { return }
        } else {
            zwischenstaende[level.name] = zuege
        }
        speicher.set(zwischenstaende, forKey: "zwischenstaende")
    }

    // MARK: - Level und Sterne

    func geloest(_ level: Level) -> Bool { bestwerte[level.name] != nil }

    func bestwert(_ level: Level) -> Int? { bestwerte[level.name] }

    /// 3 Sterne: höchstens 10 % (mindestens 1 Zug) über der kürzesten Lösung,
    /// 2 Sterne: höchstens ein Drittel (mindestens 4 Züge) darüber, sonst 1 Stern.
    static func sterne(zuege: Int, optimal: Int?) -> Int {
        guard let o = optimal, o > 0 else { return 1 }
        if zuege <= o + max(1, o / 10) { return 3 }
        if zuege <= o + max(4, o / 3) { return 2 }
        return 1
    }

    /// Erreichte Sterne (0 = noch nicht gelöst)
    func sterne(_ level: Level) -> Int {
        guard let b = bestwert(level) else { return 0 }
        return Fortschritt.sterne(zuege: b, optimal: level.optimal)
    }

    func sterne(in level: [Level]) -> Int {
        level.reduce(0) { $0 + sterne($1) }
    }

    /// Alle Sterne aus allen Spielarten
    var sterneGesamt: Int {
        sterne(in: EingebauteLevel.alle) + sterne(in: EingebauteLevel.zuZweit) + sterne(in: EingebauteLevel.bonus)
    }

    /// Spielbar, wenn es das erste ist oder das vorherige gelöst bzw. übersprungen wurde.
    func freigeschaltet(_ index: Int, in level: [Level]) -> Bool {
        if index == 0 || geloest(level[index]) || uebersprungen.contains(level[index].name) { return true }
        let vorher = level[index - 1]
        return geloest(vorher) || uebersprungen.contains(vorher.name)
    }

    /// Erstes ungelöstes Level (oder das letzte, wenn alles gelöst ist).
    func weiterspielen(in level: [Level]) -> Int {
        level.firstIndex { !geloest($0) } ?? max(0, level.count - 1)
    }

    /// Ergebnis eines geschafften Levels
    struct Ergebnis {
        var neuerBestwert = false
        var sterne = 0
        var muenzen = 0
    }

    /// Speichert das Ergebnis und zahlt Münzen aus: 5 beim ersten Mal, 10 je neuem Stern.
    func melde(_ level: Level, zuege: Int) -> Ergebnis {
        var e = Ergebnis()
        let alteSterne = sterne(level)
        let erstesMal = !geloest(level)
        if let alt = bestwerte[level.name], alt <= zuege {
            e.sterne = Fortschritt.sterne(zuege: zuege, optimal: level.optimal)
            return e
        }
        bestwerte[level.name] = zuege
        speicher.set(bestwerte, forKey: "bestwerte")
        e.neuerBestwert = true
        e.sterne = sterne(level)
        e.muenzen = max(0, e.sterne - alteSterne) * 10 + (erstesMal ? 5 : 0)
        verdiene(e.muenzen)
        return e
    }

    // MARK: - Münzen

    func verdiene(_ n: Int) {
        guard n > 0 else { return }
        muenzen += n
        speicher.set(muenzen, forKey: "muenzen")
    }

    /// Bezahlt, wenn genug Münzen da sind.
    func bezahle(_ n: Int) -> Bool {
        guard muenzen >= n else { return false }
        muenzen -= n
        speicher.set(muenzen, forKey: "muenzen")
        return true
    }

    // MARK: - Statistik

    func zaehle(_ z: Zaehler, _ n: Int = 1) {
        guard n != 0 else { return }
        statistik[z.rawValue, default: 0] += n
        speicher.set(statistik, forKey: "statistik")
    }

    func wert(_ z: Zaehler) -> Int { statistik[z.rawValue] ?? 0 }

    // MARK: - Erfolge

    /// Prüft alle Erfolge; neu erreichte werden gespeichert, belohnt und zurückgegeben.
    func pruefeErfolge() -> [Erfolg] {
        var neu: [Erfolg] = []
        for e in Erfolg.alle where !erfolge.contains(e.id) && e.erreicht(self) {
            erfolge.insert(e.id)
            neu.append(e)
            verdiene(e.belohnung)
        }
        if !neu.isEmpty { speicher.set(Array(erfolge), forKey: "erfolge") }
        return neu
    }

    // MARK: - Shop

    func besitzt(_ artikel: Artikel) -> Bool { artikel.preis == 0 || besitz.contains(artikel.id) }

    /// Kauft einen Artikel. Joker werden gezählt, alles andere gehört einem danach.
    func kaufe(_ artikel: Artikel) -> Bool {
        if artikel.art != .joker && besitzt(artikel) { return true }
        guard bezahle(artikel.preis) else { return false }
        if artikel.art == .joker {
            joker += 1
            speicher.set(joker, forKey: "joker")
        } else {
            besitz.insert(artikel.id)
            speicher.set(Array(besitz), forKey: "besitz")
        }
        return true
    }

    /// Spur einer Figur (0 = Pixi, 1 = Pixa)
    func spur(_ figur: Int) -> String {
        spuren.indices.contains(figur) ? spuren[figur] : "spur.keine"
    }

    /// Legt einen gekauften Skin, Hut oder eine Spur an (alles je Figur).
    func waehle(_ artikel: Artikel, figur: Int) {
        guard besitzt(artikel) else { return }
        switch artikel.art {
        case .skin: aussehen[figur].skin = artikel.id
        case .hut: aussehen[figur].hut = artikel.id
        case .spur:
            spuren[figur] = artikel.id
            speicher.set(spuren, forKey: "spuren")
            return
        case .joker: return
        }
        speicher.set(aussehen.map(\.text), forKey: "aussehen")
    }

    /// Überspringt ein Level mit einem Joker.
    func ueberspringe(_ level: Level) -> Bool {
        guard joker > 0, !geloest(level) else { return false }
        joker -= 1
        speicher.set(joker, forKey: "joker")
        uebersprungen.insert(level.name)
        speicher.set(Array(uebersprungen), forKey: "uebersprungen")
        zaehle(.joker)
        return true
    }

    func zuruecksetzen() {
        bestwerte = [:]
        speicher.removeObject(forKey: "bestwerte")
    }
}

/// Wie eine Figur aussieht: Körperfarbe und Hut/Zubehör (IDs aus dem Shop).
struct FigurAussehen: Equatable {
    var skin: String
    var hut: String

    static let pixi = FigurAussehen(skin: "skin.gelb", hut: "hut.spross")
    static let pixa = FigurAussehen(skin: "skin.rosa", hut: "hut.blume")

    /// Zum Speichern: "skin|hut"
    var text: String { skin + "|" + hut }

    static func lies(_ text: String?, standard: FigurAussehen) -> FigurAussehen {
        guard let t = text else { return standard }
        let teile = t.split(separator: "|").map(String.init)
        guard teile.count == 2 else { return standard }
        return FigurAussehen(skin: teile[0], hut: teile[1])
    }
}
