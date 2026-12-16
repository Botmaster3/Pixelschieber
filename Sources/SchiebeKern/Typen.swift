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

    public init?(buchstabe: Character) {
        guard let r = Richtung.allCases.first(where: { $0.buchstabe == buchstabe }) else { return nil }
        self = r
    }
}

public enum Farbe: Hashable, Sendable, CaseIterable {
    case rot, blau
}

/// Der feste Untergrund eines Feldes.
public enum Gelaende: Hashable, Sendable {
    case wand
    case boden
    case ausgang
    case loch(Farbe)
    case grube
    case tuer
    case einbahn(Richtung)
    /// Tunnelöffnung; Öffnungen mit derselben Nummer gehören zusammen.
    case tunnel(Int)
    /// Farbtopf: wer hineinläuft, bemalt danach einige Felder (sperren die andere Figur).
    case farbtopf
}

public enum ObjektArt: Hashable, Sendable {
    case kiste
    case kugel(Farbe)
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
