/// Ein Feld auf dem Spielfeld (x nach rechts, y nach unten).
public struct Punkt: Hashable, Sendable, CustomStringConvertible {
    public var x: Int
    public var y: Int

    public init(_ x: Int, _ y: Int) {
        self.x = x
        self.y = y
    }

    public func plus(_ r: Richtung) -> Punkt {
        Punkt(x + r.dx, y + r.dy)
    }

    public var description: String { "(\(x),\(y))" }
}

public enum Richtung: CaseIterable, Hashable, Sendable {
    case hoch, runter, links, rechts

    public var dx: Int {
        switch self {
        case .links: return -1
        case .rechts: return 1
        default: return 0
        }
    }

    public var dy: Int {
        switch self {
        case .hoch: return -1
        case .runter: return 1
        default: return 0
        }
    }

    /// Kurzbuchstabe für Lösungswege (H = hoch, U = runter, L = links, R = rechts).
    public var buchstabe: Character {
        switch self {
        case .hoch: return "H"
        case .runter: return "U"
        case .links: return "L"
        case .rechts: return "R"
        }
    }

    /// Die entgegengesetzte Richtung
    public var gegenteil: Richtung {
        switch self {
        case .hoch: return .runter
        case .runter: return .hoch
        case .links: return .rechts
        case .rechts: return .links
        }
    }

    public init?(buchstabe: Character) {
        guard let r = Richtung.allCases.first(where: { $0.buchstabe == buchstabe }) else { return nil }
        self = r
    }
}

public enum Farbe: Hashable, Sendable, CaseIterable {
    case rot, blau, gruen
}

/// Der feste Untergrund eines Feldes.
public enum Gelaende: Hashable, Sendable {
    case wand
    case boden
    case ausgang
    /// See: nur die Kugel in derselben Farbe versinkt darin (danach schwimmt dort eine Seerose).
    case see(Farbe)
    case grube
    case tuer
    case einbahn(Richtung)
    /// Tunnelöffnung; Öffnungen mit derselben Nummer gehören zusammen.
    case tunnel(Int)
    /// Farbtopf: wer hineinläuft, bemalt danach einige Felder (sperren die andere Figur).
    case farbtopf
    /// Druckplatte: hält die Gittertore offen, solange etwas darauf steht (alle Platten zusammen).
    case druckplatte
    /// Gittertor: offen, wenn alle Druckplatten belegt sind oder etwas im Tor steht.
    case plattenTor
    /// Knopf: jedes Betreten schaltet die Knopftore um.
    case knopf
    /// Knopftor: `offenAmAnfang` = offen, solange der Knopf nicht (oder zweimal) gedrückt wurde.
    case knopfTor(offenAmAnfang: Bool)
    /// Trampolin: die Figur springt über das nächste Feld (Kugeln auch); Kisten passen nicht drauf.
    case trampolin
    /// Eis: Figuren und Kisten rutschen weiter, bis etwas im Weg ist oder das Eis endet.
    case eis
    /// Bröckelboden: bricht hinter der Figur zur Grube ein.
    case broeckel
    /// Farbpfütze: eine Kugel, die hindurchrollt, bekommt diese Farbe.
    case pfuetze(Farbe)
    /// Felsbrocken: nur mit einem Blitz wegzusprengen.
    case fels

    /// Felder, die Figuren und Objekte ohne Weiteres betreten (wie FLACH im Python-Modell).
    public var flach: Bool {
        switch self {
        case .boden, .eis, .druckplatte, .knopf, .broeckel, .pfuetze: return true
        default: return false
        }
    }
}

public enum ObjektArt: Hashable, Sendable {
    case kiste
    case kugel(Farbe)
}

/// Ein Käfer: läuft nach jedem Zug ein Feld weiter und dreht an Hindernissen um.
public struct Kaefer: Hashable, Sendable {
    public var pos: Punkt
    public var richtung: Richtung

    public init(pos: Punkt, richtung: Richtung) {
        self.pos = pos
        self.richtung = richtung
    }
}

/// Ein verschiebbares Ding. Die `id` bleibt über alle Züge gleich (wichtig für Animationen).
public struct Objekt: Hashable, Sendable {
    public let id: Int
    public var art: ObjektArt
    public var pos: Punkt

    public init(id: Int, art: ObjektArt, pos: Punkt) {
        self.id = id
        self.art = art
        self.pos = pos
    }
}
