import AppKit
import SchiebeKern
import SwiftUI

/// Verbindet Spiellogik, Szene und Oberfläche für ein laufendes Level.
/// Läuft komplett auf dem Hauptthread; nur die Tipp-Suche rechnet im Hintergrund.
@MainActor
final class SpielSteuerung: ObservableObject {
    let alleLevel: [Level]
    /// Kapitel der Levelliste (bestimmen das Design)
    let kapitel: [EingebauteLevel.Kapitel]
    let fortschritt: Fortschritt
    let szene: SpielSzene
    let klang: Klang
    @Published private(set) var index: Int
    @Published private(set) var spiel: Spiel
    /// Ergebnis nach dem Gewinnen (Sterne, Münzen, Bestwert)
    @Published private(set) var ergebnis: Fortschritt.Ergebnis?
    @Published var tipp: String?
    @Published private(set) var suchtTipp = false
    /// Legende der Symbole (öffnet sich von selbst, wenn ein Level neue Symbole hat)
    @Published var legendeOffen = false
    /// Symbole, die in diesem Level zum ersten Mal vorkommen (nur die erklärt die Legende von selbst)
    @Published private(set) var neueSymbole: [LegendenEintrag] = []

    /// Legende von Hand öffnen/schließen: dann mit allen Symbolen des Levels
    func schalteLegende() {
        neueSymbole = []
        legendeOffen.toggle()
    }

    private func pruefeNeueSymbole() {
        neueSymbole = Legende.neueSymbole(level)
        legendeOffen = !neueSymbole.isEmpty
    }
    /// Gerade freigeschaltete Erfolge (für die Einblendung)
    @Published var neueErfolge: [Erfolg] = []
    /// Tipps in diesem Level (der erste ist gratis)
    private var tippsImLevel = 0
    private var levelStart = Date()

    var neuerBestwert: Bool { ergebnis?.neuerBestwert ?? false }

    init(alleLevel: [Level], kapitel: [EingebauteLevel.Kapitel], index: Int, fortschritt: Fortschritt) {
        self.alleLevel = alleLevel
        self.kapitel = kapitel
        self.fortschritt = fortschritt
        self.index = index
        let s = Spiel(level: alleLevel[index])
        spiel = s
        szene = SpielSzene(spiel: s, thema: Thema.fuer(index: index, in: kapitel))
        klang = Klang.shared
        ladeZwischenstand()
        uebernimmAussehen()
        pruefeNeueSymbole()
    }

    /// Ein angefangenes Level dort fortsetzen, wo man aufgehört hat.
    private func ladeZwischenstand() {
        guard let zuege = fortschritt.zwischenstand(level), !zuege.isEmpty else { return }
        var s = Spiel(level: level)
        if s.spieleNach(zuege) && !s.gewonnen {
            spiel = s
            tipp = "Weiter, wo du aufgehört hast (\(s.zuege) Züge) – R fängt neu an."
        } else {
            fortschritt.merkeZwischenstand(level, "")
        }
    }

    private func merkeZwischenstand() {
        fortschritt.merkeZwischenstand(level, spiel.gewonnen ? "" : spiel.protokollText)
    }

    /// Skins, Hüte und Spur aus dem Shop an die Szene geben (und neu zeichnen).
    func uebernimmAussehen() {
        szene.aussehen = fortschritt.aussehen
        var farben: [[NSColor]] = []
        for f in 0..<2 {
            let namen: [String] = Artikel.spurFarben(fortschritt.spur(f))
            farben.append(namen.map(Grafik.ui))
        }
        szene.spurFarben = farben
        szene.zeige(spiel)
    }

    /// Text für den Tipp-Knopf: gratis oder Preis
    var tippBeschriftung: String {
        tippsImLevel == 0 ? "? Tipp (T)" : "? Tipp \(Artikel.tippPreis)🪙"
    }

    var level: Level { spiel.level }
    var hatNaechstes: Bool { index + 1 < alleLevel.count }

    /// Spielen zwei Figuren mit?
    var zuZweit: Bool { spiel.anzahlFiguren == 2 }

    /// Übrige Farbe, z. B. "🎨 Pixi 3 · Pixa 0"
    var farbAnzeige: String {
        let farbe = spiel.zustand.farbe
        var text = "🎨 Pixi " + String(farbe.first ?? 0)
        if farbe.count > 1 { text += " · Pixa " + String(farbe[1]) }
        return text
    }

    /// Räume einer großen Welt (durch Einbahnfelder getrennt): Feld -> Raumnummer (ab 1)
    private var raumKarte: (name: String, felder: [Punkt: Int], anzahl: Int) = ("", [:], 0)

    private func raeume() -> (felder: [Punkt: Int], anzahl: Int) {
        if raumKarte.name == level.name { return (raumKarte.felder, raumKarte.anzahl) }
        var felder: [Punkt: Int] = [:]
        var anzahl = 0
        // Räume in Spielreihenfolge nummerieren: beim Start beginnen, dann über die Einbahnfelder weiter
        var offen: [Punkt] = [level.start]
        while let start = offen.first {
            offen.removeFirst()
            guard felder[start] == nil else { continue }
            anzahl += 1
            var stapel = [start]
            felder[start] = anzahl
            while let p = stapel.popLast() {
                for r in Richtung.allCases {
                    let n = p.plus(r)
                    let g = level.gelaende(n)
                    if g == .wand || felder[n] != nil { continue }
                    if case .einbahn(let e) = g {
                        // dahinter beginnt der nächste Raum
                        offen.append(n.plus(e))
                        continue
                    }
                    felder[n] = anzahl
                    stapel.append(n)
                }
            }
        }
        raumKarte = (level.name, felder, anzahl)
        return (felder, anzahl)
    }

    /// "Raum 2 / 4" in großen Welten, sonst nil
    var raumAnzeige: String? {
        guard level.loesung != nil else { return nil }
        let (felder, anzahl) = raeume()
        guard anzahl > 1 else { return nil }
        let nummern = spiel.zustand.figuren.compactMap { $0.flatMap { felder[$0] } }
        guard let aktuell = nummern.min() else { return nil }
        return "Raum " + String(aktuell) + " / " + String(anzahl)
    }

    /// Gefüllte Seen, z. B. "2 / 3" (nil, wenn es keine Seen gibt)
    var seeAnzeige: String? {
        let alle: Int = level.loecher.count
        guard alle > 0 else { return nil }
        let voll: Int = level.loecher.filter { spiel.zustand.geaendert.contains($0) }.count
        return String(voll) + " / " + String(alle)
    }

    /// Gegessene Äpfel, z. B. "3 / 5"
    var apfelAnzeige: String {
        let alle: Int = level.startAepfel.count
        let gegessen: Int = alle - spiel.zustand.aepfel.count
        return String(gegessen) + " / " + String(alle)
    }

    /// Gibt es Farbtöpfe im Level? (dann zeigt die Kopfzeile die übrige Farbe)
    var hatFarbtoepfe: Bool {
        level.alleFelder.contains { level.gelaende($0) == .farbtopf }
    }

    func bewege(_ r: Richtung, figur: Int = 0) {
        guard !spiel.gewonnen else { return }
        let vorher = spiel.zustand
        let ereignisse = spiel.bewege(r, figur: figur)
        guard !ereignisse.isEmpty else {
            klang.spiele(.stoss)
            return
        }
        tipp = nil
        szene.animiere(spiel, ereignisse)
        spieleKlaenge(ereignisse, vorher: vorher)
        zaehle(ereignisse, vorher: vorher)
        merkeZwischenstand()
        if spiel.gewonnen && EigeneLevel.istEigenes(level) {
            // eigene Level bringen keine Sterne und Münzen (sonst könnte man sich welche bauen)
            fortschritt.merkeZwischenstand(level, "")
            return
        }
        if spiel.gewonnen {
            ergebnis = fortschritt.melde(level, zuege: spiel.zuege)
            fortschritt.zaehle(.sekunden, Int(Date().timeIntervalSince(levelStart)))
            if tippsImLevel == 0 { fortschritt.zaehle(.ohneTipp) }
            zeigeErfolge()
        }
    }

    /// Statistik für Erfolge mitzählen.
    private func zaehle(_ ereignisse: [Ereignis], vorher: Zustand) {
        func art(_ id: Int) -> ObjektArt? { vorher.objekte.first { $0.id == id }?.art }
        fortschritt.zaehle(.zuege)
        for e in ereignisse {
            switch e {
            case .objektBewegt(let id, _, _):
                if art(id) == .kiste { fortschritt.zaehle(.kisten) }
            case .objektVersenkt(let id, _, _):
                fortschritt.zaehle(art(id) == .kiste ? .kisten : .kugeln)
            case .tuerGeoeffnet: fortschritt.zaehle(.tueren)
            case .schluesselGenommen: fortschritt.zaehle(.schluessel)
            case .durchTunnel: fortschritt.zaehle(.tunnel)
            case .bemalt: fortschritt.zaehle(.bemalt)
            case .apfelGegessen: fortschritt.zaehle(.aepfel)
            case .felsGesprengt: fortschritt.zaehle(.felsen)
            case .sprung: fortschritt.zaehle(.spruenge)
            default: break
            }
        }
    }

    /// Neue Erfolge prüfen und einblenden.
    func zeigeErfolge() {
        let neu = fortschritt.pruefeErfolge()
        guard !neu.isEmpty else { return }
        neueErfolge += neu
        klang.spiele(.ausgang, nach: 0.8)
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            self?.neueErfolge.removeAll()
        }
    }

    /// Level mit einem Joker überspringen.
    func ueberspringen() {
        guard fortschritt.ueberspringe(level) else { return }
        zeigeErfolge()
        if hatNaechstes { naechstes() }
    }

    /// Passende Geräusche zu einem Zug (zeitlich auf die Animation abgestimmt).
    private func spieleKlaenge(_ ereignisse: [Ereignis], vorher: Zustand) {
        func art(_ id: Int) -> ObjektArt? { vorher.objekte.first { $0.id == id }?.art }
        func dauer(_ von: Punkt, _ nach: Punkt) -> Double {
            0.09 * Double(max(1, abs(nach.x - von.x) + abs(nach.y - von.y))) * 0.7
        }
        var geschoben = false
        for e in ereignisse {
            switch e {
            case .objektBewegt(let id, _, _):
                geschoben = true
                klang.spiele(art(id) == .kiste ? .schieben : .rollen)
            case .objektVersenkt(let id, let von, let nach):
                geschoben = true
                klang.spiele(art(id) == .kiste ? .schieben : .rollen)
                klang.spiele(.plumps, nach: dauer(von, nach))
            case .schluesselGenommen:
                klang.spiele(.schluessel)
            case .tuerGeoeffnet:
                klang.spiele(.tuer)
            case .ausgangGeoeffnet:
                klang.spiele(.ausgang, nach: 0.4)
            case .figurImZiel:
                if !ereignisse.contains(.gewonnen) { klang.spiele(.ausgang) }
            case .gewonnen:
                klang.spiele(.sieg, nach: 0.1)
            case .durchTunnel, .objektTunnel:
                klang.spiele(.tunnel)
            case .farbeAufgenommen:
                klang.spiele(.farbe)
            case .bemalt:
                klang.spiele(.klecks)
            case .apfelGegessen:
                klang.spiele(.apfel)
            case .blitzGenommen:
                klang.spiele(.farbe)
            case .felsGesprengt:
                klang.spiele(.knall)
            case .knopfGedrueckt:
                klang.spiele(.klick)
            case .zerbroeckelt:
                klang.spiele(.broeckeln, nach: 0.1)
            case .sprung, .objektSprung:
                klang.spiele(.sprung)
            case .kaeferBewegt, .kaeferDreht:
                break
            case .kugelUmgefaerbt(_, _, let bei):
                if case .objektBewegt(_, let von, _)? = ereignisse.first(where: {
                    if case .objektBewegt = $0 { return true }
                    return false
                }) {
                    klang.spiele(.klecks, nach: dauer(von, bei))
                } else {
                    klang.spiele(.klecks)
                }
            case .spielerBewegt(_, let von, let nach):
                if abs(nach.x - von.x) + abs(nach.y - von.y) > 1 && !ereignisse.contains(where: {
                    if case .sprung = $0 { return true }
                    if case .durchTunnel = $0 { return true }
                    return false
                }) {
                    klang.spiele(.rutschen)
                }
            }
        }
        if !geschoben { klang.spiele(.schritt) }
    }

    func schalteMusik() {
        klang.musikAn.toggle()
    }

    func schalteEffekte() {
        klang.effekteAn.toggle()
        if klang.effekteAn { klang.spiele(.tipp) }
    }

    /// `schritte` > 1 beim Gedrückthalten der Taste: spult schneller zurück.
    func rueckgaengig(schritte: Int = 1) {
        var zurueck = 0
        while zurueck < schritte && spiel.rueckgaengig() { zurueck += 1 }
        if zurueck > 0 {
            tipp = nil
            szene.zeige(spiel)
            klang.spiele(.zurueck)
            merkeZwischenstand()
        }
    }

    func neustart() {
        klang.spiele(.neustart)
        spiel.neustart()
        tipp = nil
        ergebnis = nil
        levelStart = Date()
        szene.zeige(spiel)
        merkeZwischenstand()
    }

    func lade(_ neuerIndex: Int) {
        guard alleLevel.indices.contains(neuerIndex) else { return }
        index = neuerIndex
        spiel = Spiel(level: alleLevel[neuerIndex])
        tipp = nil
        ergebnis = nil
        tippsImLevel = 0
        levelStart = Date()
        ladeZwischenstand()
        szene.zeige(spiel, thema: Thema.fuer(index: neuerIndex, in: kapitel))
        pruefeNeueSymbole()
    }

    func naechstes() {
        if hatNaechstes { lade(index + 1) }
    }

    /// Sucht vom aktuellen Stand aus den kürzesten Weg und verrät den nächsten Zug.
    func zeigeTipp() {
        guard !spiel.gewonnen, !suchtTipp else { return }
        // der erste Tipp je Level ist gratis, danach kostet er Münzen
        if tippsImLevel > 0 {
            guard fortschritt.bezahle(Artikel.tippPreis) else {
                tipp = "Nicht genug Münzen – ein Tipp kostet \(Artikel.tippPreis) 🪙."
                klang.spiele(.stoss)
                return
            }
        }
        tippsImLevel += 1
        fortschritt.zaehle(.tipps)
        suchtTipp = true
        tipp = "Ich überlege …"
        let level = spiel.level
        let zustand = spiel.zustand
        Task {
            let anzeige = await Task.detached(priority: .userInitiated) { () -> Tipp.Anzeige? in
                guard let weg = Tipp.weg(level, ab: zustand) else { return nil }
                return Tipp.anzeige(level, ab: zustand, weg: weg)
            }.value
            self.suchtTipp = false
            guard self.spiel.zustand == zustand else { self.tipp = nil; return }
            if let a = anzeige {
                self.klang.spiele(.tipp)
                self.szene.zeigeTipp(a)
                let wer = self.zuZweit ? (a.figur == 0 ? "Pixi" : "Pixa") : "Du"
                if a.objekt != nil {
                    self.tipp = "Tipp: \(wer) schiebt das markierte Teil dem Pfeil nach (noch \(a.zuegeGesamt) Züge)"
                } else {
                    self.tipp = "Tipp: \(wer) folgt den Punkten (noch \(a.zuegeGesamt) Züge)"
                }
            } else {
                self.tipp = "Von hier aus geht es nicht mehr weiter – Rückgängig (Z) oder Neustart (R)."
            }
        }
    }

    static func wort(_ r: Richtung) -> String {
        switch r {
        case .hoch: return "nach oben ↑"
        case .runter: return "nach unten ↓"
        case .links: return "nach links ←"
        case .rechts: return "nach rechts →"
        }
    }

    /// Tastatur. Gibt `true` zurück, wenn die Taste verarbeitet wurde.
    func taste(_ event: NSEvent, zumMenue: () -> Void) -> Bool {
        if event.modifierFlags.contains(.command) { return false }
        switch event.keyCode {
        case 123: bewege(.links); return true
        case 124: bewege(.rechts); return true
        case 125: bewege(.runter); return true
        case 126: bewege(.hoch); return true
        case 53: zumMenue(); return true
        case 51: rueckgaengig(schritte: event.isARepeat ? 3 : 1); return true
        case 36, 76:
            if spiel.gewonnen { hatNaechstes ? naechstes() : zumMenue() }
            return true
        default: break
        }
        // Zu zweit steuert WASD die zweite Figur (Pixa), sonst ebenfalls Pixi
        let wasd = zuZweit ? 1 : 0
        switch event.charactersIgnoringModifiers?.lowercased() ?? "" {
        case "w": bewege(.hoch, figur: wasd)
        case "a": bewege(.links, figur: wasd)
        case "s": bewege(.runter, figur: wasd)
        case "d": bewege(.rechts, figur: wasd)
        case "z", "u": rueckgaengig(schritte: event.isARepeat ? 3 : 1)
        case "r": neustart()
        case "t", "h": zeigeTipp()
        case "l": schalteLegende()
        case "n": if spiel.gewonnen { naechstes() }
        case "m": schalteMusik()
        case "g": schalteEffekte()
        default: return false
        }
        return true
    }
}
