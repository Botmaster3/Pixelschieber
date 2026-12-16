import Foundation

/// Ein Level im Ausgangszustand.
public struct Level: Sendable {
    public let name: String
    public let breite: Int
    public let hoehe: Int
    /// Kürzeste Lösung in Zügen (aus der Leveldatei, "; optimal N") – Grundlage für die Sterne.
    public let optimal: Int?

    /// Startfeld von Pixi (Figur 0)
    public var start: Punkt { starts[0] }
    /// Startfelder aller Figuren: "@" = Pixi, "&" = Pixa (zweite Figur, Spiel zu zweit)
    public let starts: [Punkt]
    public let startObjekte: [Objekt]
    public let startSchluessel: Set<Punkt>
    private let felder: [Gelaende]

    public func gelaende(_ p: Punkt) -> Gelaende {
        guard p.x >= 0, p.y >= 0, p.x < breite, p.y < hoehe else { return .wand }
        return felder[p.y * breite + p.x]
    }

    /// Tunnel: zu jeder Öffnung die Partneröffnung.
    public let tunnelPartner: [Punkt: Punkt]

    /// Alle Löcher – der Ausgang öffnet sich, wenn sie gefüllt sind.
    public let loecher: [Punkt]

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
    public init(name: String, zeilen: [String], optimal: Int? = nil) throws {
        var zeilen = zeilen
        while let letzte = zeilen.last, letzte.trimmingCharacters(in: .whitespaces).isEmpty {
            zeilen.removeLast()
        }
        guard !zeilen.isEmpty else { throw Fehler.leer }
        let breite = zeilen.map(\.count).max() ?? 0
        var felder: [Gelaende] = []
        var objekte: [Objekt] = []
        var schluessel = Set<Punkt>()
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
                case "R": g = .loch(.rot); loecher.append(p)
                case "B": g = .loch(.blau); loecher.append(p)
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
        self.felder = felder
        self.loecher = loecher
    }

    /// Zerlegt eine Leveldatei: "= Name" beginnt ein Level, "---" beendet es, ";" ist Kommentar.
    public static func ladeAlle(aus text: String) throws -> [Level] {
        var ergebnis: [Level] = []
        var name: String?
        var zeilen: [String] = []
        var optimal: Int?
        for roh in text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) {
            if roh.hasPrefix("= ") {
                name = String(roh.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                zeilen = []
                optimal = nil
            } else if roh.trimmingCharacters(in: .whitespaces) == "---" {
                if let n = name { ergebnis.append(try Level(name: n, zeilen: zeilen, optimal: optimal)) }
                name = nil
            } else if roh.hasPrefix("; optimal ") {
                optimal = Int(roh.dropFirst("; optimal ".count).trimmingCharacters(in: .whitespaces))
            } else if roh.hasPrefix(";") {
                continue
            } else if name != nil {
                zeilen.append(roh)
            }
        }
        if let n = name { ergebnis.append(try Level(name: n, zeilen: zeilen, optimal: optimal)) }
        return ergebnis
    }
}
