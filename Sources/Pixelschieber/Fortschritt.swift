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

    /// Welcher Spielstand geladen ist ("" = der erste, mit den alten Schlüsseln von früher)
    private(set) var stand: String

    /// Speicherschlüssel im aktuellen Spielstand
    private func k(_ name: String) -> String { Spielstaende.schluessel(name, stand: stand) }

    init(speicher: UserDefaults = .standard, stand: String? = nil) {
        self.speicher = speicher
        self.stand = stand ?? Spielstaende.aktiv(speicher)
        bestwerte = [:]; muenzen = 0; uebersprungen = []; statistik = [:]; erfolge = []; besitz = []
        aussehen = [.pixi, .pixa]; spuren = ["spur.keine", "spur.keine"]; joker = 0; zwischenstaende = [:]
        lade()
    }

    /// Liest alles aus dem aktuellen Spielstand (neue Spielstände beginnen leer mit 20 Münzen).
    private func lade() {
        bestwerte = speicher.dictionary(forKey: k("bestwerte")) as? [String: Int] ?? [:]
        muenzen = speicher.object(forKey: k("muenzen")) as? Int ?? 20
        uebersprungen = Set(speicher.stringArray(forKey: k("uebersprungen")) ?? [])
        statistik = speicher.dictionary(forKey: k("statistik")) as? [String: Int] ?? [:]
        erfolge = Set(speicher.stringArray(forKey: k("erfolge")) ?? [])
        besitz = Set(speicher.stringArray(forKey: k("besitz")) ?? [])
        let gespeichert = speicher.stringArray(forKey: k("aussehen")) ?? []
        aussehen = [FigurAussehen.lies(gespeichert.first, standard: .pixi),
                    FigurAussehen.lies(gespeichert.count > 1 ? gespeichert[1] : nil, standard: .pixa)]
        // früher gab es eine Spur für beide: die gilt dann für beide als Start
        let alteSpur = speicher.string(forKey: k("spur")) ?? "spur.keine"
        let gespeicherteSpuren = speicher.stringArray(forKey: k("spuren")) ?? []
        spuren = [gespeicherteSpuren.first ?? alteSpur,
                  gespeicherteSpuren.count > 1 ? gespeicherteSpuren[1] : alteSpur]
        joker = speicher.object(forKey: k("joker")) as? Int ?? 0
        zwischenstaende = speicher.dictionary(forKey: k("zwischenstaende")) as? [String: String] ?? [:]
    }

    /// Wechselt zu einem anderen Spielstand und lädt ihn.
    func wechsle(zu neuerStand: String) {
        stand = neuerStand
        Spielstaende.setzeAktiv(neuerStand, speicher)
        lade()
    }

    /// Lädt den aktuellen Spielstand neu (z. B. nachdem er gelöscht wurde).
    func neuLaden() {
        stand = Spielstaende.aktiv(speicher)
        lade()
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
        speicher.set(zwischenstaende, forKey: k("zwischenstaende"))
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
        speicher.set(bestwerte, forKey: k("bestwerte"))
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
        speicher.set(muenzen, forKey: k("muenzen"))
    }

    /// Bezahlt, wenn genug Münzen da sind.
    func bezahle(_ n: Int) -> Bool {
        guard muenzen >= n else { return false }
        muenzen -= n
        speicher.set(muenzen, forKey: k("muenzen"))
        return true
    }

    // MARK: - Statistik

    func zaehle(_ z: Zaehler, _ n: Int = 1) {
        guard n != 0 else { return }
        statistik[z.rawValue, default: 0] += n
        speicher.set(statistik, forKey: k("statistik"))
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
        if !neu.isEmpty { speicher.set(Array(erfolge), forKey: k("erfolge")) }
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
            speicher.set(joker, forKey: k("joker"))
        } else {
            besitz.insert(artikel.id)
            speicher.set(Array(besitz), forKey: k("besitz"))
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
            speicher.set(spuren, forKey: k("spuren"))
            return
        case .joker: return
        }
        speicher.set(aussehen.map(\.text), forKey: k("aussehen"))
    }

    /// Überspringt ein Level mit einem Joker.
    func ueberspringe(_ level: Level) -> Bool {
        guard joker > 0, !geloest(level) else { return false }
        joker -= 1
        speicher.set(joker, forKey: k("joker"))
        uebersprungen.insert(level.name)
        speicher.set(Array(uebersprungen), forKey: k("uebersprungen"))
        zaehle(.joker)
        return true
    }

}

/// Mehrere Spielstände: Liste (ID + Name), welcher aktiv ist, anlegen, umbenennen, löschen.
/// Jeder Spielstand speichert seine Werte unter "stand.<ID>.<Name>"; der erste (ID "") unter den alten Schlüsseln.
enum Spielstaende {
    struct Eintrag: Identifiable, Equatable {
        let id: String
        var name: String
    }

    static let hoechstens = 6
    /// Alle Werte, die zu einem Spielstand gehören
    static let werte = ["bestwerte", "muenzen", "uebersprungen", "statistik", "erfolge", "besitz", "aussehen",
                        "spur", "spuren", "joker", "zwischenstaende"]

    static func schluessel(_ name: String, stand: String) -> String {
        stand.isEmpty ? name : "stand." + stand + "." + name
    }

    static func liste(_ speicher: UserDefaults = .standard) -> [Eintrag] {
        let gespeichert = (speicher.stringArray(forKey: "spielstaende") ?? []).compactMap { t -> Eintrag? in
            let teile = t.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            return teile.count == 2 ? Eintrag(id: teile[0], name: teile[1]) : nil
        }
        return gespeichert.isEmpty ? [Eintrag(id: "", name: "Spielstand 1")] : gespeichert
    }

    private static func speichere(_ l: [Eintrag], _ speicher: UserDefaults) {
        speicher.set(l.map { $0.id + "|" + $0.name }, forKey: "spielstaende")
    }

    static func aktiv(_ speicher: UserDefaults = .standard) -> String {
        let a = speicher.string(forKey: "aktiverSpielstand") ?? ""
        return liste(speicher).contains { $0.id == a } ? a : (liste(speicher).first?.id ?? "")
    }

    static func setzeAktiv(_ id: String, _ speicher: UserDefaults = .standard) {
        speicher.set(id, forKey: "aktiverSpielstand")
    }

    /// Legt einen neuen, leeren Spielstand an und gibt seine ID zurück (nil, wenn schon zu viele da sind).
    static func neu(name: String, _ speicher: UserDefaults = .standard) -> String? {
        var l = liste(speicher)
        guard l.count < hoechstens else { return nil }
        let id = String(UUID().uuidString.prefix(8))
        let n = name.trimmingCharacters(in: .whitespaces)
        l.append(Eintrag(id: id, name: n.isEmpty ? "Spielstand " + String(l.count + 1) : n))
        speichere(l, speicher)
        return id
    }

    static func umbenennen(_ id: String, in name: String, _ speicher: UserDefaults = .standard) {
        let n = name.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty else { return }
        var l = liste(speicher)
        guard let i = l.firstIndex(where: { $0.id == id }) else { return }
        l[i].name = String(n.prefix(24))
        speichere(l, speicher)
    }

    private static func leere(_ id: String, _ speicher: UserDefaults) {
        for w in werte { speicher.removeObject(forKey: schluessel(w, stand: id)) }
    }

    /// Löscht einen Spielstand. Ist es der letzte, bleibt ein leerer „Spielstand 1“ übrig.
    static func loesche(_ id: String, _ speicher: UserDefaults = .standard) {
        leere(id, speicher)
        var l = liste(speicher).filter { $0.id != id }
        if l.isEmpty { l = [Eintrag(id: "", name: "Spielstand 1")] }
        speichere(l, speicher)
        if aktiv(speicher) == id || !l.contains(where: { $0.id == aktiv(speicher) }) {
            setzeAktiv(l[0].id, speicher)
        }
    }

    /// Löscht alle Spielstände (auch welche Symbole schon erklärt wurden). Eigene Level und Ton bleiben.
    static func alleLoeschen(_ speicher: UserDefaults = .standard) {
        for e in liste(speicher) { leere(e.id, speicher) }
        leere("", speicher)
        speicher.removeObject(forKey: "spielstaende")
        speicher.removeObject(forKey: "aktiverSpielstand")
        speicher.removeObject(forKey: Legende.gesehenSchluessel)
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
