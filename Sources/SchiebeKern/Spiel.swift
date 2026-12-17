/// Was bei einem Zug passiert ist – die Oberfläche animiert danach.
public enum Ereignis: Equatable, Sendable {
    /// Figur 0 = Pixi, Figur 1 = Pixa (nur in Leveln für zwei)
    case spielerBewegt(figur: Int, von: Punkt, nach: Punkt)
    case objektBewegt(id: Int, von: Punkt, nach: Punkt)
    /// Objekt ist in einen See oder eine Grube gefallen und damit verschwunden.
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
    case apfelGegessen(Punkt)
    case blitzGenommen(Punkt)
    /// Ein Felsbrocken wurde gesprengt (die Figur bleibt stehen).
    case felsGesprengt(Punkt)
    case knopfGedrueckt(Punkt)
    /// Bröckelboden ist hinter der Figur zur Grube eingebrochen.
    case zerbroeckelt(Punkt)
    /// Eine Figur ist vom Trampolin über ein Feld gesprungen.
    case sprung(figur: Int, trampolin: Punkt, landung: Punkt)
    /// Eine Kugel ist über ein Trampolin gesprungen.
    case objektSprung(id: Int, trampolin: Punkt, landung: Punkt)
    /// Eine Kugel ist durch eine Farbpfütze gerollt und hat jetzt deren Farbe.
    case kugelUmgefaerbt(id: Int, farbe: Farbe, bei: Punkt)
    /// Käfer Nummer `id` ist ein Feld gelaufen.
    case kaeferBewegt(id: Int, von: Punkt, nach: Punkt)
    /// Käfer Nummer `id` stand vor einem Hindernis und hat umgedreht.
    case kaeferDreht(id: Int, richtung: Richtung)
}

/// Der veränderliche Teil eines Levels. Hashbar, damit der Löser Zustände wiedererkennt.
public struct Zustand: Hashable, Sendable {
    /// Position je Figur; `nil`, wenn sie schon durch den Ausgang gegangen ist.
    public var figuren: [Punkt?]
    /// Nach id sortiert; versenkte Objekte sind entfernt.
    public var objekte: [Objekt]
    public var schluesselAmBoden: Set<Punkt>
    public var schluessel: Int
    /// Felder, deren Gelände jetzt Boden ist (gefüllter See, gefüllte Grube, geöffnete Tür, gesprengter Fels).
    public var geaendert: Set<Punkt>
    /// Bemalte Felder und welche Figur sie bemalt hat (gesperrt für die jeweils andere).
    public var bemalt: [Punkt: Int]
    /// Übrige Farbe je Figur (Anzahl Felder).
    public var farbe: [Int]
    /// Äpfel, die noch nicht gegessen sind.
    public var aepfel: Set<Punkt>
    public var blitzeAmBoden: Set<Punkt>
    /// Gesammelte, noch nicht benutzte Blitze.
    public var blitze: Int
    /// Wurde der Knopf ungerade oft gedrückt?
    public var schalter: Bool
    /// Bröckelfelder, die zur Grube eingebrochen sind.
    public var zerbrochen: Set<Punkt>
    /// Käfer in fester Reihenfolge (Index = Nummer für die Animation)
    public var kaefer: [Kaefer]

    public init(level: Level) {
        figuren = level.starts.map { Optional($0) }
        objekte = level.startObjekte
        schluesselAmBoden = level.startSchluessel
        schluessel = 0
        geaendert = []
        bemalt = [:]
        farbe = Array(repeating: 0, count: level.starts.count)
        aepfel = level.startAepfel
        blitzeAmBoden = level.startBlitze
        blitze = 0
        schalter = false
        zerbrochen = []
        kaefer = level.startKaefer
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

    public func kaefer(bei p: Punkt) -> Int? {
        kaefer.firstIndex { $0.pos == p }
    }

    /// Steht eine Figur, ein Objekt oder ein Käfer auf p?
    public func belegt(_ p: Punkt) -> Bool {
        figur(bei: p) != nil || objekt(bei: p) != nil || kaefer(bei: p) != nil
    }

    /// Liegt auf p etwas zum Aufsammeln (Schlüssel, Apfel, Blitz)? Das hält Objekte auf.
    public func aufnahme(_ p: Punkt) -> Bool {
        schluesselAmBoden.contains(p) || aepfel.contains(p) || blitzeAmBoden.contains(p)
    }
}

/// Die Spielregeln. Müssen exakt `tools/modell.py` (und tools/schnellloeser.c) entsprechen.
public enum Regeln {
    /// So viele Felder bemalt eine Figur nach einem Farbtopf.
    public static let farbmenge = 4

    /// Gelände mit den Änderungen des Spielverlaufs (gefüllt/geöffnet -> Boden, eingebrochen -> Grube).
    /// Tore bleiben Tore – ob sie offen sind, sagt `torOffen`.
    public static func gelaende(_ level: Level, _ z: Zustand, _ p: Punkt) -> Gelaende {
        if z.geaendert.contains(p) { return .boden }
        if z.zerbrochen.contains(p) { return .grube }
        return level.gelaende(p)
    }

    /// Ist das Tor auf p gerade offen? (Für andere Felder: true.)
    public static func torOffen(_ level: Level, _ z: Zustand, _ p: Punkt) -> Bool {
        switch gelaende(level, z, p) {
        case .plattenTor:
            return z.belegt(p) || level.platten.allSatisfy { z.belegt($0) }
        case .knopfTor(let offenAmAnfang):
            return z.belegt(p) || z.schalter != offenAmAnfang
        default:
            return true
        }
    }

    /// Für die Anzeige: Tor offen, Druckplatte belegt, Knopf gedrückt (Schalter umgelegt).
    public static func istAn(_ level: Level, _ z: Zustand, _ p: Punkt) -> Bool {
        switch gelaende(level, z, p) {
        case .plattenTor, .knopfTor: return torOffen(level, z, p)
        case .druckplatte: return z.belegt(p)
        case .knopf: return z.schalter
        default: return false
        }
    }

    /// Gelände, wie es gerade wirkt: offene Tore sind Boden, geschlossene Wand.
    static func wirksam(_ level: Level, _ z: Zustand, _ p: Punkt) -> Gelaende {
        let g = gelaende(level, z, p)
        switch g {
        case .plattenTor, .knopfTor:
            return torOffen(level, z, p) ? .boden : .wand
        default:
            return g
        }
    }

    public static func ausgangOffen(_ level: Level, _ z: Zustand) -> Bool {
        z.aepfel.isEmpty && level.loecher.allSatisfy { z.geaendert.contains($0) }
    }

    /// Kann ein geschobenes Objekt das Feld betreten (ohne hineinzufallen)?
    /// `kugel`: bemalte Felder stoppen Kugeln (Kisten nicht).
    static func freiFuerObjekt(_ level: Level, _ z: Zustand, _ p: Punkt, _ r: Richtung, kugel: Bool = false) -> Bool {
        if z.belegt(p) || z.aufnahme(p) { return false }
        if kugel && z.bemalt[p] != nil { return false }
        let g = wirksam(level, z, p)
        if g.flach { return true }
        if case .einbahn(let e) = g { return e == r }
        return false
    }

    static func fremdeFarbe(_ z: Zustand, _ p: Punkt, figur: Int) -> Bool {
        if let maler = z.bemalt[p], maler != figur { return true }
        return false
    }

    /// Darf eine Figur hier landen oder hinrutschen (ohne etwas zu schieben)?
    static func einfachBegehbar(_ level: Level, _ z: Zustand, _ p: Punkt, _ r: Richtung, figur: Int, ausgangOffen: Bool) -> Bool {
        if z.belegt(p) || fremdeFarbe(z, p, figur: figur) { return false }
        let g = wirksam(level, z, p)
        if g.flach { return true }
        if case .einbahn(let e) = g { return e == r }
        return g == .ausgang && ausgangOffen
    }

    /// Führt einen Zug der Figur `figur` aus. `nil`, wenn der Zug nicht möglich ist.
    public static func zug(_ level: Level, _ alt: Zustand, _ r: Richtung, figur: Int = 0) -> (Zustand, [Ereignis])? {
        guard alt.figuren.indices.contains(figur), let start = alt.figuren[figur] else { return nil }
        var z = alt
        var ereignisse: [Ereignis] = []
        let warOffen = ausgangOffen(level, alt)
        let ziel = start.plus(r)
        // Figuren und Käfer können nicht durcheinander hindurch
        if alt.figur(bei: ziel) != nil || alt.kaefer(bei: ziel) != nil { return nil }
        let g = wirksam(level, z, ziel)

        if g == .fels {
            // Felsbrocken: mit einem Blitz sprengen, die Figur bleibt stehen
            guard z.blitze > 0 else { return nil }
            z.blitze -= 1
            z.geaendert.insert(ziel)
            var e: [Ereignis] = [.felsGesprengt(ziel)]
            kaeferLaufen(level, &z, &e)
            return (z, e)
        }
        switch g {
        case .wand, .see, .grube:
            return nil
        case .einbahn(let e) where e != r:
            return nil
        default:
            break
        }
        // Farbe der anderen Figur sperrt das Feld
        if fremdeFarbe(z, ziel, figur: figur) { return nil }
        if g == .tuer {
            if z.schluessel == 0 || z.objekt(bei: ziel) != nil { return nil }
            z.schluessel -= 1
            z.geaendert.insert(ziel)
            ereignisse.append(.tuerGeoeffnet(ziel))
        }
        if g == .ausgang && !warOffen { return nil }

        var landung = ziel
        var pfad = [ziel]
        var sprungLandung: Punkt?
        if case .tunnel = g {
            // durch den Tunnel: die Figur kommt an der Partneröffnung heraus
            guard let aus = level.tunnelPartner[ziel], z.figur(bei: aus) == nil, z.objekt(bei: aus) == nil,
                  z.kaefer(bei: aus) == nil else { return nil }
            landung = aus
            pfad = [aus]
            ereignisse.append(.durchTunnel(figur: figur, eingang: ziel, ausgang: aus))
        } else if let o = z.objekt(bei: ziel), let index = z.objekte.firstIndex(of: o) {
            z.objekte.remove(at: index)
            switch o.art {
            case .kiste:
                var pos = ziel.plus(r)
                var versenkt = false
                if wirksam(level, z, pos) == .grube && z.objekt(bei: pos) == nil && z.kaefer(bei: pos) == nil {
                    z.geaendert.insert(pos)
                    versenkt = true
                } else if freiFuerObjekt(level, z, pos, r) {
                    // auf Eis rutscht die Kiste weiter
                    while wirksam(level, z, pos) == .eis {
                        let n = pos.plus(r)
                        if wirksam(level, z, n) == .grube && !z.belegt(n) {
                            z.geaendert.insert(n)
                            pos = n
                            versenkt = true
                            break
                        }
                        if !freiFuerObjekt(level, z, n, r) { break }
                        pos = n
                    }
                } else {
                    return nil
                }
                if versenkt {
                    ereignisse.append(.objektVersenkt(id: o.id, von: ziel, nach: pos))
                } else {
                    var neu = o
                    neu.pos = pos
                    z.objekte.insert(neu, at: index)
                    ereignisse.append(.objektBewegt(id: o.id, von: ziel, nach: pos))
                }
            case .kugel(let startFarbe):
                // Die Kugel rollt, bis sie anstößt oder in einen passenden See / eine Grube fällt.
                var kf = startFarbe
                var pos = ziel
                var versenkt = false
                var bewegt = false
                var benutzt = Set<Punkt>()
                var unterwegs: [Ereignis] = []
                func faellt(_ p: Punkt) -> Bool {
                    let gp = wirksam(level, z, p)
                    let frei = !z.belegt(p) && !z.aufnahme(p)
                    return frei && (gp == .see(kf) || gp == .grube)
                }
                func pfuetze(_ p: Punkt) {
                    if case .pfuetze(let f) = wirksam(level, z, p), f != kf {
                        kf = f
                        unterwegs.append(.kugelUmgefaerbt(id: o.id, farbe: f, bei: p))
                    }
                }
                while true {
                    let n = pos.plus(r)
                    let gn = wirksam(level, z, n)
                    if faellt(n) {
                        z.geaendert.insert(n)
                        pos = n
                        versenkt = true
                        bewegt = true
                        break
                    }
                    if gn == .trampolin && !z.belegt(n) {
                        // Trampolin: die Kugel springt über das nächste Feld, wenn es dahinter weitergeht
                        let l = n.plus(r).plus(r)
                        if faellt(l) {
                            z.geaendert.insert(l)
                            unterwegs.append(.objektSprung(id: o.id, trampolin: n, landung: l))
                            pos = l
                            versenkt = true
                            bewegt = true
                            break
                        }
                        if freiFuerObjekt(level, z, l, r, kugel: true) {
                            unterwegs.append(.objektSprung(id: o.id, trampolin: n, landung: l))
                            pos = l
                            bewegt = true
                            pfuetze(l)
                            continue
                        }
                        break
                    }
                    if case .tunnel = gn, !benutzt.contains(n), z.figur(bei: n) == nil {
                        // durch den Tunnel, wenn es am anderen Ende mindestens ein Feld weitergeht
                        guard let aus = level.tunnelPartner[n], !z.belegt(aus) else { break }
                        let danach = aus.plus(r)
                        guard faellt(danach) || freiFuerObjekt(level, z, danach, r, kugel: true) else { break }
                        benutzt.insert(n)
                        benutzt.insert(aus)
                        unterwegs.append(.objektTunnel(id: o.id, eingang: n, ausgang: aus))
                        pos = aus
                        bewegt = true
                        continue
                    }
                    if freiFuerObjekt(level, z, n, r, kugel: true) {
                        pos = n
                        bewegt = true
                        pfuetze(n)
                        continue
                    }
                    break
                }
                if !bewegt { return nil }
                ereignisse += unterwegs
                if versenkt {
                    ereignisse.append(.objektVersenkt(id: o.id, von: ziel, nach: pos))
                } else {
                    var neu = o
                    neu.pos = pos
                    neu.art = .kugel(kf)
                    z.objekte.insert(neu, at: index)
                    ereignisse.append(.objektBewegt(id: o.id, von: ziel, nach: pos))
                }
            }
        } else if g == .trampolin {
            // Trampolin: die Figur springt über das nächste Feld, wenn sie dahinter landen kann
            let l = ziel.plus(r).plus(r)
            if einfachBegehbar(level, z, l, r, figur: figur, ausgangOffen: warOffen) {
                landung = l
                pfad.append(l)
                sprungLandung = l
            }
        }

        // Eis: die Figur rutscht weiter, bis etwas im Weg ist oder das Eis endet
        if level.tunnelPartner[landung] == nil {
            while wirksam(level, z, landung) == .eis {
                let n = landung.plus(r)
                if !einfachBegehbar(level, z, n, r, figur: figur, ausgangOffen: warOffen) { break }
                landung = n
                pfad.append(n)
            }
        }

        for p in pfad {
            if z.schluesselAmBoden.remove(p) != nil {
                z.schluessel += 1
                ereignisse.append(.schluesselGenommen(p))
            }
            if z.aepfel.remove(p) != nil {
                ereignisse.append(.apfelGegessen(p))
            }
            if z.blitzeAmBoden.remove(p) != nil {
                z.blitze += 1
                ereignisse.append(.blitzGenommen(p))
            }
            if level.gelaende(p) == .knopf && !z.geaendert.contains(p) {
                z.schalter.toggle()
                ereignisse.append(.knopfGedrueckt(p))
            }
        }
        // Bröckelboden bricht hinter der Figur ein
        for p in [start] + pfad.dropLast() where level.gelaende(p) == .broeckel && !z.geaendert.contains(p) {
            if z.zerbrochen.insert(p).inserted {
                ereignisse.append(.zerbroeckelt(p))
            }
        }
        // Farbspur: das verlassene Feld wird bemalt, solange Farbe da ist
        if z.farbe[figur] > 0, gelaende(level, z, start) == .boden, z.bemalt[start] != figur {
            z.bemalt[start] = figur
            z.farbe[figur] -= 1
            ereignisse.append(.bemalt(start, figur: figur))
        }
        if level.gelaende(landung) == .farbtopf && !z.geaendert.contains(landung) {
            z.farbe[figur] = farbmenge
            ereignisse.append(.farbeAufgenommen(figur: figur))
        }
        z.figuren[figur] = landung
        ereignisse.insert(.spielerBewegt(figur: figur, von: start, nach: landung), at: 0)
        if let l = sprungLandung {
            ereignisse.insert(.sprung(figur: figur, trampolin: ziel, landung: l), at: 1)
        }
        if !warOffen && ausgangOffen(level, z) {
            ereignisse.append(.ausgangGeoeffnet)
        }
        if wirksam(level, z, landung) == .ausgang {
            // durch den Ausgang: die Figur verlässt das Spielfeld
            z.figuren[figur] = nil
            ereignisse.append(.figurImZiel(figur))
            if z.figuren.allSatisfy({ $0 == nil }) {
                ereignisse.append(.gewonnen)
            }
        }
        kaeferLaufen(level, &z, &ereignisse)
        return (z, ereignisse)
    }

    /// Nach jedem Zug läuft jeder Käfer (der Reihe nach) ein Feld weiter. Ist das Feld nicht frei,
    /// dreht er um und bleibt diesen Zug stehen. Käfer laufen nur über flaches Gelände.
    static func kaeferLaufen(_ level: Level, _ z: inout Zustand, _ ereignisse: inout [Ereignis]) {
        for i in z.kaefer.indices {
            let k = z.kaefer[i]
            let n = k.pos.plus(k.richtung)
            var frei = !z.belegt(n) && !z.aufnahme(n)
            if frei {
                let g = wirksam(level, z, n)
                if case .einbahn(let e) = g {
                    frei = e == k.richtung
                } else {
                    frei = g.flach
                }
            }
            if frei {
                z.kaefer[i].pos = n
                ereignisse.append(.kaeferBewegt(id: i, von: k.pos, nach: n))
            } else {
                z.kaefer[i].richtung = k.richtung.gegenteil
                ereignisse.append(.kaeferDreht(id: i, richtung: k.richtung.gegenteil))
            }
        }
    }
}

/// Ein laufendes Spiel mit Zugzähler und Rückgängig-Verlauf.
public struct Spiel: Sendable {
    public let level: Level
    public private(set) var zustand: Zustand
    public private(set) var zuege = 0
    public private(set) var gewonnen = false
    private var verlauf: [Zustand] = []
    /// Alle bisherigen Züge (für den gespeicherten Zwischenstand)
    public private(set) var protokoll: [Zug] = []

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
        protokoll.append(Zug(figur: figur, r))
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
        protokoll.removeLast()
        return true
    }

    public mutating func neustart() {
        zustand = Zustand(level: level)
        verlauf = []
        protokoll = []
        zuege = 0
        gewonnen = false
    }

    /// Züge als Text, z. B. "RRHUl" (Großbuchstaben = Pixi, Kleinbuchstaben = Pixa)
    public var protokollText: String {
        String(protokoll.map { $0.figur == 0 ? $0.richtung.buchstabe : Character($0.richtung.buchstabe.lowercased()) })
    }

    /// Spielt gespeicherte Züge nach (Zwischenstand laden). Gibt false zurück, wenn ein Zug nicht passt.
    @discardableResult
    public mutating func spieleNach(_ text: String) -> Bool {
        for z in Level.zuege(aus: text) where bewege(z.richtung, figur: z.figur).isEmpty {
            return false
        }
        return true
    }
}
