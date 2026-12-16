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
