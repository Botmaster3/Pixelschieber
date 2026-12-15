/// Findet den kürzesten Lösungsweg per Breitensuche (für Tests und die Tipp-Funktion).
public enum Loeser {
    /// Lösung als Folge von Richtungen, oder `nil`, wenn keine gefunden wurde.
    public static func loese(_ level: Level, ab start: Zustand? = nil, grenze: Int = 2_000_000) -> [Richtung]? {
        let s0 = start ?? Zustand(level: level)
        var vorher: [Zustand: (Zustand, Richtung)] = [:]
        var gesehen: Set<Zustand> = [s0]
        var schlange = [s0]
        var kopf = 0
        while kopf < schlange.count {
            let s = schlange[kopf]
            kopf += 1
            for r in Richtung.allCases {
                guard let (n, ereignisse) = Regeln.zug(level, s, r) else { continue }
                if ereignisse.contains(.gewonnen) {
                    var weg = [r]
                    var aktuell = s
                    while let (v, rv) = vorher[aktuell] {
                        weg.append(rv)
                        aktuell = v
                    }
                    return weg.reversed()
                }
                if gesehen.insert(n).inserted {
                    vorher[n] = (s, r)
                    schlange.append(n)
                    if gesehen.count > grenze { return nil }
                }
            }
        }
        return nil
    }
}
