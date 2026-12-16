/// Was bei einem Zug passiert ist – die Oberfläche animiert danach.
public enum Ereignis: Equatable, Sendable {
    /// Figur 0 = Pixi, Figur 1 = Pixa (nur in Leveln für zwei)
    case spielerBewegt(figur: Int, von: Punkt, nach: Punkt)
    case objektBewegt(id: Int, von: Punkt, nach: Punkt)
    /// Objekt ist in ein Loch oder eine Grube gefallen und damit verschwunden.
    case objektVersenkt(id: Int, von: Punkt, nach: Punkt)
    case schluesselGenommen(Punkt)
    case tuerGeoeffnet(Punkt)
    case ausgangGeoeffnet
    /// Eine Figur ist durch den Ausgang gegangen (verschwindet vom Feld).
    case figurImZiel(Int)
    /// Alle Figuren sind durch den Ausgang.
    case gewonnen
    /// Eine Figur ist in `eingang` hinein- und aus `ausgang` herausgekommen.
    case durchTunnel(figur: Int, eingang: Punkt, ausgang: Punkt)
    /// Eine Kugel ist durch einen Tunnel gerollt.
    case objektTunnel(id: Int, eingang: Punkt, ausgang: Punkt)
    /// Eine Figur hat ein Feld bemalt (sperrt es für die andere Figur).
    case bemalt(Punkt, figur: Int)
    /// Eine Figur hat Farbe aus einem Farbtopf aufgenommen.
    case farbeAufgenommen(figur: Int)
}

/// Der veränderliche Teil eines Levels. Hashbar, damit der Löser Zustände wiedererkennt.
public struct Zustand: Hashable, Sendable {
    /// Position je Figur; `nil`, wenn sie schon durch den Ausgang gegangen ist.
    public var figuren: [Punkt?]
    /// Nach id sortiert; versenkte Objekte sind entfernt.
    public var objekte: [Objekt]
    public var schluesselAmBoden: Set<Punkt>
    public var schluessel: Int
    /// Felder, deren Gelände jetzt Boden ist (gefülltes Loch, gefüllte Grube, geöffnete Tür).
    public var geaendert: Set<Punkt>
    /// Bemalte Felder und welche Figur sie bemalt hat (gesperrt für die jeweils andere).
    public var bemalt: [Punkt: Int]
    /// Übrige Farbe je Figur (Anzahl Felder).
    public var farbe: [Int]

    public init(level: Level) {
        figuren = level.starts.map { Optional($0) }
        objekte = level.startObjekte
        schluesselAmBoden = level.startSchluessel
        schluessel = 0
        geaendert = []
        bemalt = [:]
        farbe = Array(repeating: 0, count: level.starts.count)
    }

    /// Position von Pixi (Figur 0) – für Level mit nur einer Figur.
    public var spieler: Punkt { figuren.first.flatMap { $0 } ?? Punkt(-1, -1) }

    public func objekt(bei p: Punkt) -> Objekt? {
        objekte.first { $0.pos == p }
    }

    /// Welche Figur steht auf p?
    public func figur(bei p: Punkt) -> Int? {
        figuren.firstIndex { $0 == p }
    }
}

/// Die Spielregeln. Müssen exakt `tools/modell.py` (und tools/schnellloeser.c) entsprechen.
public enum Regeln {
    /// So viele Felder bemalt eine Figur nach einem Farbtopf.
    public static let farbmenge = 4

    public static func gelaende(_ level: Level, _ z: Zustand, _ p: Punkt) -> Gelaende {
        z.geaendert.contains(p) ? .boden : level.gelaende(p)
    }

    public static func ausgangOffen(_ level: Level, _ z: Zustand) -> Bool {
        level.loecher.allSatisfy { z.geaendert.contains($0) }
    }

    /// Kann ein geschobenes Objekt das Feld betreten (ohne hineinzufallen)?
    /// `kugel`: bemalte Felder stoppen Kugeln (Kisten nicht).
    static func freiFuerObjekt(_ level: Level, _ z: Zustand, _ p: Punkt, _ r: Richtung, kugel: Bool = false) -> Bool {
        if z.objekt(bei: p) != nil || z.schluesselAmBoden.contains(p) || z.figur(bei: p) != nil { return false }
        if kugel && z.bemalt[p] != nil { return false }
        switch gelaende(level, z, p) {
        case .boden: return true
        case .einbahn(let e): return e == r
        default: return false
        }
    }

    /// Führt einen Zug der Figur `figur` aus. `nil`, wenn der Zug nicht möglich ist.
    public static func zug(_ level: Level, _ alt: Zustand, _ r: Richtung, figur: Int = 0) -> (Zustand, [Ereignis])? {
        guard alt.figuren.indices.contains(figur), let start = alt.figuren[figur] else { return nil }
        var z = alt
        var ereignisse: [Ereignis] = []
        let warOffen = ausgangOffen(level, alt)
        let ziel = start.plus(r)
        // Die Figuren können nicht durcheinander hindurch
        if alt.figur(bei: ziel) != nil { return nil }
        let g = gelaende(level, z, ziel)

        switch g {
        case .wand, .loch, .grube:
            return nil
        case .einbahn(let e) where e != r:
            return nil
        case .tuer:
            if z.schluessel == 0 || z.objekt(bei: ziel) != nil { return nil }
            z.schluessel -= 1
            z.geaendert.insert(ziel)
            ereignisse.append(.tuerGeoeffnet(ziel))
        case .ausgang:
            if !warOffen { return nil }
        default:
            break
        }
        // Farbe der anderen Figur sperrt das Feld
        if let maler = z.bemalt[ziel], maler != figur { return nil }

        var landung = ziel
        if case .tunnel = g {
            // durch den Tunnel: die Figur kommt an der Partneröffnung heraus
            guard let aus = level.tunnelPartner[ziel], z.figur(bei: aus) == nil, z.objekt(bei: aus) == nil else { return nil }
            landung = aus
            ereignisse.append(.durchTunnel(figur: figur, eingang: ziel, ausgang: aus))
        } else if let o = z.objekt(bei: ziel), let index = z.objekte.firstIndex(of: o) {
            let weiter = ziel.plus(r)
            switch o.art {
            case .kiste:
                if gelaende(level, z, weiter) == .grube, z.objekt(bei: weiter) == nil {
                    z.objekte.remove(at: index)
                    z.geaendert.insert(weiter)
                    ereignisse.append(.objektVersenkt(id: o.id, von: ziel, nach: weiter))
                } else if freiFuerObjekt(level, z, weiter, r) {
                    z.objekte[index].pos = weiter
                    ereignisse.append(.objektBewegt(id: o.id, von: ziel, nach: weiter))
                } else {
                    return nil
                }
            case .kugel(let farbe):
                // Die Kugel rollt, bis sie anstößt oder in ein passendes Loch / eine Grube fällt.
                z.objekte.remove(at: index)
                var pos = ziel
                var versenkt = false
                var bewegt = false
                var benutzt = Set<Punkt>()
                var tunnelEreignisse: [Ereignis] = []
                func faellt(_ p: Punkt) -> Bool {
                    let gp = gelaende(level, z, p)
                    let frei = z.objekt(bei: p) == nil && !z.schluesselAmBoden.contains(p) && z.figur(bei: p) == nil
                    return frei && (gp == .loch(farbe) || gp == .grube)
                }
                while true {
                    let n = pos.plus(r)
                    let gn = gelaende(level, z, n)
                    if faellt(n) {
                        z.geaendert.insert(n)
                        pos = n
                        versenkt = true
                        bewegt = true
                        break
                    }
                    if case .tunnel = gn, !benutzt.contains(n), z.figur(bei: n) == nil {
                        // durch den Tunnel, wenn es am anderen Ende mindestens ein Feld weitergeht
                        guard let aus = level.tunnelPartner[n], z.figur(bei: aus) == nil, z.objekt(bei: aus) == nil else { break }
                        let danach = aus.plus(r)
                        guard faellt(danach) || freiFuerObjekt(level, z, danach, r, kugel: true) else { break }
                        benutzt.insert(n)
                        benutzt.insert(aus)
                        tunnelEreignisse.append(.objektTunnel(id: o.id, eingang: n, ausgang: aus))
                        pos = aus
                        bewegt = true
                        continue
                    }
                    if freiFuerObjekt(level, z, n, r, kugel: true) {
                        pos = n
                        bewegt = true
                        continue
                    }
                    break
                }
                if !bewegt { return nil }
                ereignisse += tunnelEreignisse
                if versenkt {
                    ereignisse.append(.objektVersenkt(id: o.id, von: ziel, nach: pos))
                } else {
                    var neu = o
                    neu.pos = pos
                    z.objekte.insert(neu, at: index)
                    ereignisse.append(.objektBewegt(id: o.id, von: ziel, nach: pos))
                }
            }
        }

        if z.schluesselAmBoden.remove(landung) != nil {
            z.schluessel += 1
            ereignisse.append(.schluesselGenommen(landung))
        }
        // Farbspur: das verlassene Feld wird bemalt, solange Farbe da ist
        if z.farbe[figur] > 0, gelaende(level, z, start) == .boden, z.bemalt[start] != figur {
            z.bemalt[start] = figur
            z.farbe[figur] -= 1
            ereignisse.append(.bemalt(start, figur: figur))
        }
        if g == .farbtopf {
            z.farbe[figur] = farbmenge
            ereignisse.append(.farbeAufgenommen(figur: figur))
        }
        z.figuren[figur] = landung
        ereignisse.insert(.spielerBewegt(figur: figur, von: start, nach: landung), at: 0)
        if !warOffen && ausgangOffen(level, z) {
            ereignisse.append(.ausgangGeoeffnet)
        }
        if g == .ausgang {
            // durch den Ausgang: die Figur verlässt das Spielfeld
            z.figuren[figur] = nil
            ereignisse.append(.figurImZiel(figur))
            if z.figuren.allSatisfy({ $0 == nil }) {
                ereignisse.append(.gewonnen)
            }
        }
        return (z, ereignisse)
    }
}

/// Ein laufendes Spiel mit Zugzähler und Rückgängig-Verlauf.
public struct Spiel: Sendable {
    public let level: Level
    public private(set) var zustand: Zustand
    public private(set) var zuege = 0
    public private(set) var gewonnen = false
    private var verlauf: [Zustand] = []

    public init(level: Level) {
        self.level = level
        zustand = Zustand(level: level)
    }

    public var ausgangOffen: Bool { Regeln.ausgangOffen(level, zustand) }
    /// 1 oder 2
    public var anzahlFiguren: Int { level.starts.count }
    public var kannRueckgaengig: Bool { !verlauf.isEmpty && !gewonnen }

    public func gelaende(_ p: Punkt) -> Gelaende { Regeln.gelaende(level, zustand, p) }

    /// Gibt die Ereignisse zurück (leer, wenn der Zug nicht ging).
    @discardableResult
    public mutating func bewege(_ r: Richtung, figur: Int = 0) -> [Ereignis] {
        guard !gewonnen, let (neu, ereignisse) = Regeln.zug(level, zustand, r, figur: figur) else { return [] }
        verlauf.append(zustand)
        zustand = neu
        zuege += 1
        if ereignisse.contains(.gewonnen) { gewonnen = true }
        return ereignisse
    }

    @discardableResult
    public mutating func rueckgaengig() -> Bool {
        guard kannRueckgaengig, let letzter = verlauf.popLast() else { return false }
        zustand = letzter
        zuege -= 1
        return true
    }

    public mutating func neustart() {
        zustand = Zustand(level: level)
        verlauf = []
        zuege = 0
        gewonnen = false
    }
}
