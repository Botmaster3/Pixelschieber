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

    public init(level: Level) {
        figuren = level.starts.map { Optional($0) }
        objekte = level.startObjekte
        schluesselAmBoden = level.startSchluessel
        schluessel = 0
        geaendert = []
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

/// Die Spielregeln. Müssen exakt `tools/modell.py` entsprechen.
public enum Regeln {
    public static func gelaende(_ level: Level, _ z: Zustand, _ p: Punkt) -> Gelaende {
        z.geaendert.contains(p) ? .boden : level.gelaende(p)
    }

    public static func ausgangOffen(_ level: Level, _ z: Zustand) -> Bool {
        level.loecher.allSatisfy { z.geaendert.contains($0) }
    }

    /// Kann ein geschobenes Objekt das Feld betreten (ohne hineinzufallen)?
    static func freiFuerObjekt(_ level: Level, _ z: Zustand, _ p: Punkt, _ r: Richtung) -> Bool {
        if z.objekt(bei: p) != nil || z.schluesselAmBoden.contains(p) || z.figur(bei: p) != nil { return false }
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

        if let o = z.objekt(bei: ziel), let index = z.objekte.firstIndex(of: o) {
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
                while true {
                    let n = pos.plus(r)
                    let gn = gelaende(level, z, n)
                    let frei = z.objekt(bei: n) == nil && !z.schluesselAmBoden.contains(n) && z.figur(bei: n) == nil
                    if frei && (gn == .loch(farbe) || gn == .grube) {
                        z.geaendert.insert(n)
                        pos = n
                        versenkt = true
                        break
                    }
                    if freiFuerObjekt(level, z, n, r) {
                        pos = n
                        continue
                    }
                    break
                }
                if pos == ziel { return nil }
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

        if z.schluesselAmBoden.remove(ziel) != nil {
            z.schluessel += 1
            ereignisse.append(.schluesselGenommen(ziel))
        }
        z.figuren[figur] = ziel
        ereignisse.insert(.spielerBewegt(figur: figur, von: start, nach: ziel), at: 0)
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
