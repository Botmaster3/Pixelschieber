/// Ein Zug: welche Figur in welche Richtung.
public struct Zug: Hashable, Sendable {
    public let figur: Int
    public let richtung: Richtung

    public init(figur: Int = 0, _ richtung: Richtung) {
        self.figur = figur
        self.richtung = richtung
    }
}

/// Findet den kürzesten Lösungsweg per Breitensuche (für Tests und die Tipp-Funktion).
public enum Loeser {
    /// Lösung als Folge von Zügen, oder `nil`, wenn keine gefunden wurde.
    public static func loese(_ level: Level, ab start: Zustand? = nil, grenze: Int = 2_000_000) -> [Zug]? {
        let s0 = start ?? Zustand(level: level)
        var vorher: [Zustand: (Zustand, Zug)] = [:]
        var gesehen: Set<Zustand> = [s0]
        var schlange = [s0]
        var kopf = 0
        let figuren = Array(0..<level.starts.count)
        while kopf < schlange.count {
            let s = schlange[kopf]
            kopf += 1
            for f in figuren where s.figuren[f] != nil {
                for r in Richtung.allCases {
                    guard let (n, ereignisse) = Regeln.zug(level, s, r, figur: f) else { continue }
                    let zug = Zug(figur: f, r)
                    if ereignisse.contains(.gewonnen) {
                        var weg = [zug]
                        var aktuell = s
                        while let (v, zv) = vorher[aktuell] {
                            weg.append(zv)
                            aktuell = v
                        }
                        return weg.reversed()
                    }
                    if gesehen.insert(n).inserted {
                        vorher[n] = (s, zug)
                        schlange.append(n)
                        if gesehen.count > grenze { return nil }
                    }
                }
            }
        }
        return nil
    }
}

/// Tipp: der weitere Weg vom aktuellen Stand aus.
public enum Tipp {
    /// Sucht per Breitensuche entweder den Sieg oder einen Zustand der Musterlösung
    /// (dann geht es mit deren restlichen Zügen weiter). So klappt der Tipp auch in großen Welten.
    public static func weg(_ level: Level, ab start: Zustand, grenze: Int = 1_500_000) -> [Zug]? {
        // Zustände der Musterlösung -> wie viele Züge danach noch kommen
        var muster: [Zustand: Int] = [:]
        var rest: [Zug] = []
        if let l = level.loesung {
            var s = Zustand(level: level)
            muster[s] = 0
            for (i, z) in l.enumerated() {
                guard let (n, _) = Regeln.zug(level, s, z.richtung, figur: z.figur) else { break }
                s = n
                if i < l.count - 1 { muster[s] = i + 1 }
            }
            rest = l
        }
        if let i = muster[start] { return Array(rest[i...]) }
        var vorher: [Zustand: (Zustand, Zug)] = [:]
        var gesehen: Set<Zustand> = [start]
        var schlange = [start]
        var kopf = 0
        func zurueck(_ s: Zustand) -> [Zug] {
            var weg: [Zug] = []
            var aktuell = s
            while let (v, zv) = vorher[aktuell] {
                weg.append(zv)
                aktuell = v
            }
            return weg.reversed()
        }
        while kopf < schlange.count {
            let s = schlange[kopf]
            kopf += 1
            for f in s.figuren.indices where s.figuren[f] != nil {
                for r in Richtung.allCases {
                    guard let (n, ereignisse) = Regeln.zug(level, s, r, figur: f) else { continue }
                    let zug = Zug(figur: f, r)
                    if ereignisse.contains(.gewonnen) { return zurueck(s) + [zug] }
                    guard gesehen.insert(n).inserted else { continue }
                    vorher[n] = (s, zug)
                    if let i = muster[n] { return zurueck(n) + rest[i...] }
                    schlange.append(n)
                    if gesehen.count > grenze { return nil }
                }
            }
        }
        return nil
    }

    /// Was der Tipp auf dem Spielfeld zeigt: welches Objekt wohin geschoben wird
    /// und der Weg der Figur bis dorthin.
    public struct Anzeige: Equatable, Sendable {
        public var figur: Int
        /// Felder, über die die Figur bis zum Schieben läuft (ohne Startfeld)
        public var laufweg: [Punkt]
        /// Objekt (vorher) und Ziel (nachher); nil, wenn nichts mehr geschoben werden muss
        public var objekt: Punkt?
        public var ziel: Punkt?
        /// Züge bis zum Ende
        public var zuegeGesamt: Int
    }

    public static func anzeige(_ level: Level, ab start: Zustand, weg: [Zug]) -> Anzeige? {
        guard let erster = weg.first else { return nil }
        var s = start
        // Laufweg je Figur bis zum ersten Schieben
        var laufwege: [Int: [Punkt]] = [:]
        for z in weg {
            guard let (n, ereignisse) = Regeln.zug(level, s, z.richtung, figur: z.figur) else { return nil }
            for e in ereignisse {
                switch e {
                case .objektBewegt(_, let von, let nach), .objektVersenkt(_, let von, let nach):
                    return Anzeige(figur: z.figur, laufweg: laufwege[z.figur] ?? [], objekt: von, ziel: nach,
                                   zuegeGesamt: weg.count)
                default:
                    break
                }
            }
            if let p = n.figuren[z.figur] ?? nil {
                laufwege[z.figur, default: []].append(p)
            } else if let p = s.figuren[z.figur] ?? nil {
                laufwege[z.figur, default: []].append(p.plus(z.richtung)) // durch den Ausgang
            }
            s = n
        }
        return Anzeige(figur: erster.figur, laufweg: laufwege[erster.figur] ?? [], objekt: nil, ziel: nil,
                       zuegeGesamt: weg.count)
    }
}
