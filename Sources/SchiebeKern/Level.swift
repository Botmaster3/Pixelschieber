import Foundation

/// Ein Level im Ausgangszustand.
public struct Level: Sendable {
    public let name: String
    public let breite: Int
    public let hoehe: Int
    /// Kürzeste Lösung in Zügen (aus der Leveldatei, "; optimal N") – Grundlage für die Sterne.
    public let optimal: Int?
    /// true, wenn `optimal` nur die Länge der Musterlösung ist ("; muster N") und nicht bewiesen die kürzeste
    public let optimalGeschaetzt: Bool
    /// Gespeicherte Musterlösung (aus "; loesung …"), für Tipps in großen Welten und für die Tests.
    public let loesung: [Zug]?

    /// Startfeld von Pixi (Figur 0)
    public var start: Punkt { starts[0] }
    /// Startfelder aller Figuren: "@" = Pixi, "&" = Pixa (zweite Figur, Spiel zu zweit)
    public let starts: [Punkt]
    public let startObjekte: [Objekt]
    public let startSchluessel: Set<Punkt>
    /// Äpfel: alle müssen gegessen sein, bevor der Ausgang aufgeht.
    public let startAepfel: Set<Punkt>
    /// Blitze zum Aufsammeln (sprengen je einen Felsbrocken).
    public let startBlitze: Set<Punkt>
    /// Käfer am Anfang ("Q" läuft waagerecht, "W" senkrecht)
    public let startKaefer: [Kaefer]
    private let felder: [Gelaende]

    public func gelaende(_ p: Punkt) -> Gelaende {
        guard p.x >= 0, p.y >= 0, p.x < breite, p.y < hoehe else { return .wand }
        return felder[p.y * breite + p.x]
    }

    /// Tunnel: zu jeder Öffnung die Partneröffnung.
    public let tunnelPartner: [Punkt: Punkt]

    /// Alle Seen – der Ausgang öffnet sich, wenn sie gefüllt sind (und alle Äpfel gegessen).
    public let loecher: [Punkt]
    /// Alle Druckplatten – die Gittertore sind offen, wenn auf jeder etwas steht.
    public let platten: [Punkt]

    public var alleFelder: [Punkt] {
        (0..<hoehe).flatMap { y in (0..<breite).map { x in Punkt(x, y) } }
    }

    public enum Fehler: Error, Equatable {
        case leer
        case keineSpielfigur(String)
        case mehrereSpielfiguren(String)
        case keinAusgang(String)
        case unbekanntesZeichen(String, Character)
        /// Zu einer Tunnelnummer gibt es nicht genau zwei Öffnungen.
        case tunnelOhnePartner(String, Int)
    }

    /// Liest ein Level aus Textzeilen (Zeichen siehe EingebauteLevel.swift).
    public init(name: String, zeilen: [String], optimal: Int? = nil, loesung: String? = nil,
                optimalGeschaetzt: Bool = false) throws {
        var zeilen = zeilen
        while let letzte = zeilen.last, letzte.trimmingCharacters(in: .whitespaces).isEmpty {
            zeilen.removeLast()
        }
        guard !zeilen.isEmpty else { throw Fehler.leer }
        let breite = zeilen.map(\.count).max() ?? 0
        var felder: [Gelaende] = []
        var objekte: [Objekt] = []
        var schluessel = Set<Punkt>()
        var aepfel = Set<Punkt>()
        var blitze = Set<Punkt>()
        var platten: [Punkt] = []
        var kaefer: [Kaefer] = []
        var start: Punkt?
        var start2: Punkt?
        var tunnel: [Int: [Punkt]] = [:]
        var ausgaenge = 0
        var loecher: [Punkt] = []

        for (y, zeile) in zeilen.enumerated() {
            let zeichen = Array(zeile) + Array(repeating: " ", count: breite - zeile.count)
            for (x, c) in zeichen.enumerated() {
                let p = Punkt(x, y)
                var g = Gelaende.boden
                switch c {
                case "#": g = .wand
                case " ", ".": break
                case "@":
                    if start != nil { throw Fehler.mehrereSpielfiguren(name) }
                    start = p
                case "&":
                    if start2 != nil { throw Fehler.mehrereSpielfiguren(name) }
                    start2 = p
                case "X": g = .ausgang; ausgaenge += 1
                case "R": g = .see(.rot); loecher.append(p)
                case "B": g = .see(.blau); loecher.append(p)
                case "G": g = .see(.gruen); loecher.append(p)
                case "P": g = .druckplatte; platten.append(p)
                case "D": g = .plattenTor
                case "N": g = .knopf
                case "M": g = .knopfTor(offenAmAnfang: false)
                case "H": g = .knopfTor(offenAmAnfang: true)
                case "J": g = .trampolin
                case "E": g = .eis
                case "C": g = .broeckel
                case "S": g = .fels
                case "u": g = .pfuetze(.rot)
                case "w": g = .pfuetze(.blau)
                case "y": g = .pfuetze(.gruen)
                case "A": aepfel.insert(p)
                case "Z": blitze.insert(p)
                case "Q": kaefer.append(Kaefer(pos: p, richtung: .rechts))
                case "W": kaefer.append(Kaefer(pos: p, richtung: .runter))
                case "O": g = .grube
                case "T": g = .tuer
                case ">": g = .einbahn(.rechts)
                case "<": g = .einbahn(.links)
                case "^": g = .einbahn(.hoch)
                case "v": g = .einbahn(.runter)
                case "F": g = .farbtopf
                case "1"..."9":
                    let nummer = Int(String(c)) ?? 0
                    g = .tunnel(nummer)
                    tunnel[nummer, default: []].append(p)
                case "K": objekte.append(Objekt(id: objekte.count, art: .kiste, pos: p))
                case "r": objekte.append(Objekt(id: objekte.count, art: .kugel(.rot), pos: p))
                case "b": objekte.append(Objekt(id: objekte.count, art: .kugel(.blau), pos: p))
                case "g": objekte.append(Objekt(id: objekte.count, art: .kugel(.gruen), pos: p))
                case "k": schluessel.insert(p)
                default: throw Fehler.unbekanntesZeichen(name, c)
                }
                felder.append(g)
            }
        }
        guard let s = start else { throw Fehler.keineSpielfigur(name) }
        guard ausgaenge > 0 else { throw Fehler.keinAusgang(name) }
        self.name = name
        self.optimal = optimal
        self.optimalGeschaetzt = optimalGeschaetzt
        self.loesung = loesung.map(Level.zuege(aus:))
        self.breite = breite
        self.hoehe = zeilen.count
        self.starts = start2.map { [s, $0] } ?? [s]
        var partner: [Punkt: Punkt] = [:]
        for (nummer, oeffnungen) in tunnel {
            guard oeffnungen.count == 2 else { throw Fehler.tunnelOhnePartner(name, nummer) }
            partner[oeffnungen[0]] = oeffnungen[1]
            partner[oeffnungen[1]] = oeffnungen[0]
        }
        self.tunnelPartner = partner
        self.startObjekte = objekte
        self.startSchluessel = schluessel
        self.startAepfel = aepfel
        self.startBlitze = blitze
        self.platten = platten
        self.startKaefer = kaefer
        self.felder = felder
        self.loecher = loecher
    }

    /// Zerlegt eine Leveldatei: "= Name" beginnt ein Level, "---" beendet es, ";" ist Kommentar.
    public static func ladeAlle(aus text: String) throws -> [Level] {
        var ergebnis: [Level] = []
        var name: String?
        var zeilen: [String] = []
        var optimal: Int?
        var loesung: String?
        var geschaetzt = false
        for roh in text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) {
            if roh.hasPrefix("= ") {
                name = String(roh.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                zeilen = []
                optimal = nil
                loesung = nil
                geschaetzt = false
            } else if roh.trimmingCharacters(in: .whitespaces) == "---" {
                if let n = name {
                    ergebnis.append(try Level(name: n, zeilen: zeilen, optimal: optimal, loesung: loesung,
                                              optimalGeschaetzt: geschaetzt))
                }
                name = nil
            } else if roh.hasPrefix("; optimal ") {
                optimal = Int(roh.dropFirst("; optimal ".count).trimmingCharacters(in: .whitespaces))
            } else if roh.hasPrefix("; muster ") {
                optimal = Int(roh.dropFirst("; muster ".count).trimmingCharacters(in: .whitespaces))
                geschaetzt = true
            } else if roh.hasPrefix("; loesung ") {
                loesung = roh.dropFirst("; loesung ".count).trimmingCharacters(in: .whitespaces)
            } else if roh.hasPrefix(";") {
                continue
            } else if name != nil {
                zeilen.append(roh)
            }
        }
        if let n = name {
            ergebnis.append(try Level(name: n, zeilen: zeilen, optimal: optimal, loesung: loesung, optimalGeschaetzt: geschaetzt))
        }
        return ergebnis
    }

    /// "HURl…" -> Züge (Großbuchstaben = Pixi, Kleinbuchstaben = Pixa)
    public static func zuege(aus text: String) -> [Zug] {
        text.compactMap { c in
            guard let r = Richtung(buchstabe: Character(c.uppercased())) else { return nil }
            return Zug(figur: c.isUppercase ? 0 : 1, r)
        }
    }
}
