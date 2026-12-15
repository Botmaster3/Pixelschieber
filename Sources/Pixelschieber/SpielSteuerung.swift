import AppKit
import SchiebeKern
import SwiftUI

/// Verbindet Spiellogik, Szene und Oberfläche für ein laufendes Level.
/// Läuft komplett auf dem Hauptthread; nur die Tipp-Suche rechnet im Hintergrund.
@MainActor
final class SpielSteuerung: ObservableObject {
    let alleLevel: [Level]
    let fortschritt: Fortschritt
    let szene: SpielSzene
    @Published private(set) var index: Int
    @Published private(set) var spiel: Spiel
    @Published private(set) var neuerBestwert = false
    @Published var tipp: String?
    @Published private(set) var suchtTipp = false

    init(alleLevel: [Level], index: Int, fortschritt: Fortschritt) {
        self.alleLevel = alleLevel
        self.fortschritt = fortschritt
        self.index = index
        let s = Spiel(level: alleLevel[index])
        spiel = s
        szene = SpielSzene(spiel: s)
    }

    var level: Level { spiel.level }
    var hatNaechstes: Bool { index + 1 < alleLevel.count }

    func bewege(_ r: Richtung) {
        let ereignisse = spiel.bewege(r)
        guard !ereignisse.isEmpty else {
            NSSound.beep()
            return
        }
        tipp = nil
        szene.animiere(spiel, ereignisse)
        if spiel.gewonnen {
            neuerBestwert = fortschritt.melde(level, zuege: spiel.zuege)
        }
    }

    func rueckgaengig() {
        if spiel.rueckgaengig() {
            tipp = nil
            szene.zeige(spiel)
        }
    }

    func neustart() {
        spiel.neustart()
        tipp = nil
        neuerBestwert = false
        szene.zeige(spiel)
    }

    func lade(_ neuerIndex: Int) {
        guard alleLevel.indices.contains(neuerIndex) else { return }
        index = neuerIndex
        spiel = Spiel(level: alleLevel[neuerIndex])
        tipp = nil
        neuerBestwert = false
        szene.zeige(spiel)
    }

    func naechstes() {
        if hatNaechstes { lade(index + 1) }
    }

    /// Sucht vom aktuellen Stand aus den kürzesten Weg und verrät den nächsten Zug.
    func zeigeTipp() {
        guard !spiel.gewonnen, !suchtTipp else { return }
        suchtTipp = true
        tipp = "Ich überlege …"
        let level = spiel.level
        let zustand = spiel.zustand
        Task {
            let weg = await Task.detached(priority: .userInitiated) {
                Loeser.loese(level, ab: zustand, grenze: 1_500_000)
            }.value
            self.suchtTipp = false
            guard self.spiel.zustand == zustand else { self.tipp = nil; return }
            if let weg = weg, let erster = weg.first {
                self.tipp = "Tipp: \(SpielSteuerung.wort(erster)) (noch \(weg.count) Züge)"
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
        case 51: rueckgaengig(); return true
        case 36, 76:
            if spiel.gewonnen { hatNaechstes ? naechstes() : zumMenue() }
            return true
        default: break
        }
        switch event.charactersIgnoringModifiers?.lowercased() ?? "" {
        case "w": bewege(.hoch)
        case "a": bewege(.links)
        case "s": bewege(.runter)
        case "d": bewege(.rechts)
        case "z", "u": rueckgaengig()
        case "r": neustart()
        case "t", "h": zeigeTipp()
        case "n": if spiel.gewonnen { naechstes() }
        default: return false
        }
        return true
    }
}
