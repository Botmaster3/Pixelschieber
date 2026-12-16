import SchiebeKern
import SpriteKit

/// Zeichnet das Spielfeld. Ein Feld ist 64×64 Szenen-Einheiten groß; die Szene wird stufenlos eingepasst.
final class SpielSzene: SKScene {
    private let feld = Grafik.kante
    /// Maßstab gegenüber den alten 16er-Feldern (für Bewegungen und Funken)
    private var px: CGFloat { feld / 16 }
    private var spiel: Spiel
    private(set) var thema: Thema
    private var gelaendeKnoten: [Punkt: SKSpriteNode] = [:]
    private var schluesselKnoten: [Punkt: SKSpriteNode] = [:]
    private var objektKnoten: [Int: SKSpriteNode] = [:]
    private var objektArten: [Int: ObjektArt] = [:]
    /// Farbkleckse auf bemalten Feldern
    private var farbKnoten: [Punkt: SKSpriteNode] = [:]
    /// Ein Knoten je Figur (Pixi, Pixa)
    private var figurKnoten: [SKSpriteNode] = []
    /// Wohin jede Figur gerade schaut.
    private var blick: [Richtung] = [.runter, .runter]
    /// Aussehen aus dem Shop (Skin, Hut) je Figur und Farben der Spur
    var aussehen: [FigurAussehen] = [.pixi, .pixa]
    var spurFarben: [NSColor] = []

    private func aussehen(_ f: Int) -> FigurAussehen {
        f < aussehen.count ? aussehen[f] : (f == 0 ? .pixi : .pixa)
    }

    init(spiel: Spiel, thema: Thema) {
        self.spiel = spiel
        self.thema = thema
        super.init(size: SpielSzene.groesse(fuer: spiel.level))
        scaleMode = .aspectFit
        backgroundColor = Grafik.ui(thema.rahmen.innen)
        baueAuf()
    }

    /// Szenengröße: 64 Einheiten je Feld.
    static func groesse(fuer level: Level) -> CGSize {
        CGSize(width: CGFloat(level.breite) * Grafik.kante, height: CGFloat(level.hoehe) * Grafik.kante)
    }

    private func knoten(_ t: SKTexture?) -> SKSpriteNode {
        SKSpriteNode(texture: t, size: CGSize(width: feld, height: feld))
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { fatalError("nicht unterstützt") }

    func position(_ p: Punkt) -> CGPoint {
        CGPoint(x: CGFloat(p.x) * feld + feld / 2, y: CGFloat(spiel.level.hoehe - 1 - p.y) * feld + feld / 2)
    }

    /// Alles neu aufbauen (Levelstart, Neustart, Rückgängig).
    func zeige(_ spiel: Spiel, thema: Thema? = nil) {
        self.spiel = spiel
        if let t = thema {
            self.thema = t
            backgroundColor = Grafik.ui(t.rahmen.innen)
        }
        removeAllActions()
        removeAllChildren()
        let neueGroesse = SpielSzene.groesse(fuer: spiel.level)
        if size != neueGroesse { size = neueGroesse }
        gelaendeKnoten = [:]
        schluesselKnoten = [:]
        objektKnoten = [:]
        objektArten = [:]
        farbKnoten = [:]
        baueAuf()
    }

    private func baueAuf() {
        let level = spiel.level
        for p in level.alleFelder {
            if level.gelaende(p) != .wand {
                let b = knoten(Grafik.textur(thema.boden(p)))
                b.position = position(p)
                b.zPosition = 0
                addChild(b)
                // Schatten der Wand darüber fällt auf den Boden
                if level.gelaende(Punkt(p.x, p.y - 1)) == .wand {
                    let s = knoten(Grafik.textur(thema.schatten))
                    s.position = position(p)
                    s.zPosition = 0.5
                    addChild(s)
                }
            }
            let g = knoten(nil)
            g.position = position(p)
            g.zPosition = 1
            addChild(g)
            gelaendeKnoten[p] = g
        }
        aktualisiereGelaende()

        for (p, f) in spiel.zustand.bemalt {
            male(p, figur: f, animiert: false)
        }

        for p in spiel.zustand.schluesselAmBoden {
            let s = knoten(Grafik.schluesselTextur)
            s.position = position(p)
            s.zPosition = 2
            s.run(.repeatForever(.sequence([
                .moveBy(x: 0, y: px, duration: 0.5), .moveBy(x: 0, y: -px, duration: 0.5),
            ])))
            addChild(s)
            schluesselKnoten[p] = s
        }

        for o in spiel.zustand.objekte {
            let k = knoten(Grafik.textur(fuer: o.art))
            k.position = position(o.pos)
            k.zPosition = 3
            let schatten = knoten(Grafik.objektSchattenTextur)
            schatten.zPosition = -0.5
            k.addChild(schatten)
            addChild(k)
            objektKnoten[o.id] = k
            objektArten[o.id] = o.art
        }

        figurKnoten = []
        for (f, pos) in spiel.zustand.figuren.enumerated() {
            let k = knoten(Grafik.spielerTexturen(blick[f], aussehen: aussehen(f))[0])
            k.zPosition = 4
            k.xScale = blick[f] == .links ? -1 : 1
            figurKnoten.append(k)
            // schon durch den Ausgang? Dann nicht mehr zeigen
            guard let p = pos else { continue }
            k.position = position(p)
            addChild(k)
            // Im Stillstand blinzeln die Figuren ab und zu
            k.run(.repeatForever(.sequence([
                .wait(forDuration: 3.5, withRange: 3),
                .run { [weak self] in self?.blinzle(f) },
            ])), withKey: "leerlauf")
        }
    }

    private func blinzle(_ f: Int) {
        guard f < figurKnoten.count, blick[f] == .runter, figurKnoten[f].action(forKey: "laufen") == nil,
              spiel.zustand.figuren[f] != nil else { return }
        figurKnoten[f].run(.sequence([
            .setTexture(Grafik.blinzelTextur(aussehen: aussehen(f))),
            .wait(forDuration: 0.12),
            .setTexture(Grafik.spielerTexturen(.runter, aussehen: aussehen(f))[0]),
        ]), withKey: "blinzeln")
    }

    private func aktualisiereGelaende() {
        let offen = spiel.ausgangOffen
        for (p, knoten) in gelaendeKnoten {
            let g = spiel.gelaende(p)
            if g == .ausgang && offen {
                // Offener Ausgang: wirbelndes Portal
                if knoten.action(forKey: "portal") == nil {
                    knoten.texture = Grafik.portalTexturen[0]
                    knoten.zRotation = 0
                    knoten.isHidden = false
                    knoten.run(.repeatForever(.animate(with: Grafik.portalTexturen, timePerFrame: 0.14)),
                               withKey: "portal")
                }
                continue
            }
            knoten.removeAction(forKey: "portal")
            let t: SKTexture?
            if g == .wand {
                t = Grafik.textur(thema.wand(front: spiel.level.gelaende(Punkt(p.x, p.y + 1)) != .wand))
            } else {
                t = Grafik.textur(fuer: g, ausgangOffen: offen)
            }
            if case .einbahn(let r) = g {
                knoten.zRotation = Grafik.drehung(r)
            } else {
                knoten.zRotation = 0
            }
            knoten.texture = t
            knoten.isHidden = (t == nil)
        }
    }

    /// Farbklecks einer Figur auf ein Feld legen.
    private func male(_ p: Punkt, figur f: Int, animiert: Bool) {
        farbKnoten[p]?.removeFromParent()
        let k = knoten(Grafik.textur(Grafik.farbName(f)))
        k.position = position(p)
        k.zPosition = 0.8
        addChild(k)
        farbKnoten[p] = k
        if animiert {
            k.setScale(0.2)
            k.alpha = 0
            k.run(.group([.scale(to: 1, duration: 0.18), .fadeIn(withDuration: 0.18)]))
        }
    }

    /// Bewegung eines Objekts, auch durch Tunnel: rollt zur Öffnung, verschwindet, taucht am Partner auf.
    private func rollWeg(id: Int, von: Punkt, nach: Punkt, ereignisse: [Ereignis], schritt: Double) -> (SKAction, Double) {
        var abschnitte: [(ein: Punkt, aus: Punkt)] = []
        for e in ereignisse {
            if case .objektTunnel(let tid, let ein, let aus) = e, tid == id { abschnitte.append((ein, aus)) }
        }
        func strecke(_ a: Punkt, _ b: Punkt) -> Double {
            let felder: Int = max(1, abs(b.x - a.x) + abs(b.y - a.y))
            return schritt * Double(felder) * 0.7
        }
        var aktionen: [SKAction] = []
        var gesamt = 0.0
        var pos = von
        for t in abschnitte {
            let d = strecke(pos, t.ein)
            aktionen.append(.move(to: position(t.ein), duration: d))
            aktionen.append(.fadeOut(withDuration: 0.06))
            aktionen.append(.move(to: position(t.aus), duration: 0))
            aktionen.append(.fadeIn(withDuration: 0.06))
            gesamt += d + 0.12
            pos = t.aus
        }
        let d = strecke(pos, nach)
        aktionen.append(.move(to: position(nach), duration: d))
        return (.sequence(aktionen), gesamt + d)
    }

    private static func richtung(von: Punkt, nach: Punkt) -> Richtung {
        if nach.x > von.x { return .rechts }
        if nach.x < von.x { return .links }
        return nach.y < von.y ? .hoch : .runter
    }

    /// Kleine Pixel, die auseinanderfliegen und verblassen.
    /// `weite` in alten 16er-Pixeln (wird auf die Feldgröße umgerechnet).
    private func funken(bei punkt: CGPoint, farben: [NSColor], anzahl: Int, weite: CGFloat = 10, dauer: Double = 0.45) {
        guard !farben.isEmpty else { return }
        let weite = weite * px
        for i in 0..<anzahl {
            let groesse: CGFloat = (i % 3 == 0 ? 2 : 1.3) * px
            let t = SKShapeNode(circleOfRadius: groesse / 2)
            t.fillColor = farben[i % farben.count]
            t.strokeColor = .clear
            t.position = punkt
            t.zPosition = 6
            let winkel = CGFloat.random(in: 0..<(2 * .pi))
            let w = CGFloat.random(in: (weite * 0.4)...weite)
            let weg = CGVector(dx: cos(winkel) * w, dy: sin(winkel) * w)
            t.run(.sequence([
                .group([.move(by: weg, duration: dauer), .fadeOut(withDuration: dauer)]),
                .removeFromParent(),
            ]))
            addChild(t)
        }
    }

    /// Funken nach einer kurzen Wartezeit (z. B. wenn die Kugel angekommen ist).
    private func funkenSpaeter(_ warten: Double, bei punkt: CGPoint, farben: [NSColor], anzahl: Int, weite: CGFloat = 10) {
        run(.sequence([
            .wait(forDuration: warten),
            .run { [weak self] in self?.funken(bei: punkt, farben: farben, anzahl: anzahl, weite: weite) },
        ]))
    }

    /// Einen ausgeführten Zug animieren.
    func animiere(_ neu: Spiel, _ ereignisse: [Ereignis]) {
        self.spiel = neu
        let schritt = 0.09
        let gelaendeSpaeter = SKAction.run { [weak self] in self?.aktualisiereGelaende() }

        for e in ereignisse {
            switch e {
            case .spielerBewegt(let f, let von, let nach):
                guard f < figurKnoten.count else { continue }
                let figur = figurKnoten[f]
                let r = SpielSzene.richtung(von: von, nach: nach)
                blick[f] = r
                let bilder = Grafik.spielerTexturen(r, aussehen: aussehen(f))
                if !spurFarben.isEmpty {
                    funken(bei: position(von), farben: spurFarben, anzahl: 5, weite: 5, dauer: 0.6)
                }
                figur.removeAction(forKey: "laufen")
                figur.removeAction(forKey: "blinzeln")
                figur.position = position(von)
                // eine abgebrochene Tunnel-Animation darf keine kleine, blasse Figur hinterlassen
                figur.alpha = 1
                figur.yScale = 1
                figur.xScale = r == .links ? -1 : 1
                figur.texture = bilder[1]
                var tunnel: (ein: Punkt, aus: Punkt)?
                for e2 in ereignisse {
                    if case .durchTunnel(let tf, let ein, let aus) = e2, tf == f { tunnel = (ein, aus) }
                }
                if let t = tunnel {
                    // in die Röhre hinein, am Partner wieder heraus
                    let sx: CGFloat = r == .links ? -1 : 1
                    figur.run(.sequence([
                        .group([.move(to: position(t.ein), duration: schritt), .scaleX(to: 0.3 * sx, duration: schritt),
                                .scaleY(to: 0.3, duration: schritt), .fadeOut(withDuration: schritt)]),
                        .move(to: position(t.aus), duration: 0),
                        .group([.scaleX(to: sx, duration: 0.15), .scaleY(to: 1, duration: 0.15), .fadeIn(withDuration: 0.15)]),
                        .setTexture(bilder[0]),
                    ]), withKey: "laufen")
                    funkenSpaeter(schritt, bei: position(t.aus), farben: [Grafik.ui("#ffffff"), Grafik.ui("#c8c8d8")],
                                  anzahl: 8, weite: 8)
                    continue
                }
                figur.run(.group([
                    .move(to: position(nach), duration: schritt),
                    .sequence([.wait(forDuration: schritt * 0.6), .setTexture(bilder[0])]),
                ]), withKey: "laufen")

            case .objektBewegt(let id, let von, let nach):
                guard let k = objektKnoten[id] else { continue }
                k.removeAllActions()
                k.position = position(von)
                let (weg, dauer) = rollWeg(id: id, von: von, nach: nach, ereignisse: ereignisse, schritt: schritt)
                k.run(weg)
                if objektArten[id] == .kiste {
                    // etwas Staub, wo die Kiste ankommt
                    funkenSpaeter(dauer, bei: position(nach), farben: [Grafik.ui("#c8b48a"), Grafik.ui("#9a8660")], anzahl: 6, weite: 7)
                }

            case .objektVersenkt(let id, let von, let nach):
                guard let k = objektKnoten.removeValue(forKey: id) else { continue }
                k.removeAllActions()
                k.position = position(von)
                let (weg, dauer) = rollWeg(id: id, von: von, nach: nach, ereignisse: ereignisse, schritt: schritt)
                k.run(.sequence([
                    weg,
                    gelaendeSpaeter,
                    .group([.scale(to: 0.2, duration: 0.15), .fadeOut(withDuration: 0.15)]),
                    .removeFromParent(),
                ]))
                if let art = objektArten.removeValue(forKey: id) {
                    funkenSpaeter(dauer, bei: position(nach), farben: Grafik.funkenFarben(art), anzahl: 14)
                }

            case .schluesselGenommen(let p):
                if let s = schluesselKnoten.removeValue(forKey: p) {
                    s.removeAllActions()
                    s.run(.sequence([
                        .group([.moveBy(x: 0, y: 8 * px, duration: 0.2), .fadeOut(withDuration: 0.2)]),
                        .removeFromParent(),
                    ]))
                }
                funkenSpaeter(schritt, bei: position(p), farben: [Grafik.ui("#ffe27a"), Grafik.ui("#ffffff"), Grafik.ui("#f0a020")], anzahl: 12)

            case .tuerGeoeffnet(let p):
                aktualisiereGelaende()
                funken(bei: position(p), farben: [Grafik.ui("#c88a4c"), Grafik.ui("#7a4a20"), Grafik.ui("#e8c050")], anzahl: 16, weite: 12)

            case .ausgangGeoeffnet:
                // erst wenn die Kugel im Loch angekommen ist
                run(.sequence([.wait(forDuration: 0.35), gelaendeSpaeter]))
                for p in spiel.level.alleFelder where spiel.level.gelaende(p) == .ausgang {
                    funkenSpaeter(0.35, bei: position(p), farben: [Grafik.ui("#fff0b8"), Grafik.ui("#f0a030"), Grafik.ui("#ffffff")], anzahl: 18, weite: 14)
                }

            case .figurImZiel(let f):
                // die Figur geht durch die Tür: wird kleiner, rückt ins Licht und verblasst
                guard f < figurKnoten.count else { continue }
                let figur = figurKnoten[f]
                figur.removeAction(forKey: "leerlauf")
                figur.run(.sequence([
                    .wait(forDuration: schritt),
                    .group([.scale(to: 0.35, duration: 0.35), .moveBy(x: 0, y: 4 * px, duration: 0.35),
                            .fadeOut(withDuration: 0.35)]),
                    .removeFromParent(),
                ]))
                if case .spielerBewegt(_, _, let nach)? = ereignisse.first {
                    funkenSpaeter(schritt + 0.1, bei: position(nach), farben: [Grafik.ui("#fff0b8"), Grafik.ui("#ffffff")],
                                  anzahl: 12, weite: 12)
                }

            case .durchTunnel, .objektTunnel:
                break // schon bei der Bewegung animiert

            case .bemalt(let p, let f):
                male(p, figur: f, animiert: true)

            case .farbeAufgenommen(let f):
                if case .spielerBewegt(_, _, let nach)? = ereignisse.first {
                    let farben = f == 0 ? ["#ffd23c", "#fff2a0"] : ["#ff78b4", "#ffd0e4"]
                    funkenSpaeter(schritt, bei: position(nach), farben: farben.map(Grafik.ui), anzahl: 12, weite: 10)
                }

            case .gewonnen:
                if case .spielerBewegt(_, _, let nach)? = ereignisse.first {
                    let farben = ["#ffd93b", "#8ae05a", "#7ff0ff", "#ffffff", "#ff9a40", "#ff5a6a", "#6aa8ff"].map(Grafik.ui)
                    funkenSpaeter(schritt + 0.2, bei: position(nach), farben: farben, anzahl: 36, weite: 26)
                }
            }
        }
        // Gelände nach einer gefüllten Grube / Loch auch ohne Versenk-Animation stimmig halten
        run(.sequence([.wait(forDuration: 0.6), gelaendeSpaeter]))
    }
}
