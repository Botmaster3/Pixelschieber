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
    /// Ein Knoten je Figur (Pixi, Pixa)
    private var figurKnoten: [SKSpriteNode] = []
    /// Wohin jede Figur gerade schaut.
    private var blick: [Richtung] = [.runter, .runter]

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
            let k = knoten(Grafik.spielerTexturen(blick[f], figur: f)[0])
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
            .setTexture(Grafik.blinzelTextur(figur: f)),
            .wait(forDuration: 0.12),
            .setTexture(Grafik.spielerTexturen(.runter, figur: f)[0]),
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
                let bilder = Grafik.spielerTexturen(r, figur: f)
                figur.removeAction(forKey: "laufen")
                figur.removeAction(forKey: "blinzeln")
                figur.position = position(von)
                figur.xScale = r == .links ? -1 : 1
                figur.texture = bilder[1]
                figur.run(.group([
                    .move(to: position(nach), duration: schritt),
                    .sequence([.wait(forDuration: schritt * 0.6), .setTexture(bilder[0])]),
                ]), withKey: "laufen")

            case .objektBewegt(let id, let von, let nach):
                guard let k = objektKnoten[id] else { continue }
                k.removeAllActions()
                k.position = position(von)
                let dauer = schritt * Double(max(1, abs(nach.x - von.x) + abs(nach.y - von.y))) * 0.7
                k.run(.move(to: position(nach), duration: dauer))
                if objektArten[id] == .kiste {
                    // etwas Staub, wo die Kiste ankommt
                    funkenSpaeter(dauer, bei: position(nach), farben: [Grafik.ui("#c8b48a"), Grafik.ui("#9a8660")], anzahl: 6, weite: 7)
                }

            case .objektVersenkt(let id, let von, let nach):
                guard let k = objektKnoten.removeValue(forKey: id) else { continue }
                k.removeAllActions()
                k.position = position(von)
                let dauer = schritt * Double(max(1, abs(nach.x - von.x) + abs(nach.y - von.y))) * 0.7
                k.run(.sequence([
                    .move(to: position(nach), duration: dauer),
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
