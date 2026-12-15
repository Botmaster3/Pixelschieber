import SchiebeKern
import SpriteKit

/// Zeichnet das Spielfeld. Ein Feld ist 16×16 Szenen-Punkte groß; skaliert wird pixelgenau.
final class SpielSzene: SKScene {
    private let feld = CGFloat(PixelKunst.groesse)
    private var spiel: Spiel
    private var gelaendeKnoten: [Punkt: SKSpriteNode] = [:]
    private var schluesselKnoten: [Punkt: SKSpriteNode] = [:]
    private var objektKnoten: [Int: SKSpriteNode] = [:]
    private var objektArten: [Int: ObjektArt] = [:]
    private let spielerKnoten = SKSpriteNode(texture: PixelKunst.spielerTexturen(.runter)[0])
    /// Wohin Pixi gerade schaut.
    private var blick = Richtung.runter

    init(spiel: Spiel) {
        self.spiel = spiel
        super.init(size: SpielSzene.groesse(fuer: spiel.level))
        scaleMode = .aspectFit
        backgroundColor = PixelKunst.farbe("k")
        baueAuf()
    }

    /// Szenengröße in Punkten: 16 je Feld.
    static func groesse(fuer level: Level) -> CGSize {
        CGSize(width: CGFloat(level.breite * PixelKunst.groesse), height: CGFloat(level.hoehe * PixelKunst.groesse))
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { fatalError("nicht unterstützt") }

    func position(_ p: Punkt) -> CGPoint {
        CGPoint(x: CGFloat(p.x) * feld + feld / 2, y: CGFloat(spiel.level.hoehe - 1 - p.y) * feld + feld / 2)
    }

    /// Alles neu aufbauen (Levelstart, Neustart, Rückgängig).
    func zeige(_ spiel: Spiel) {
        self.spiel = spiel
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
                let b = SKSpriteNode(texture: PixelKunst.bodenTextur(p))
                b.position = position(p)
                b.zPosition = 0
                addChild(b)
                // Schatten der Wand darüber fällt auf den Boden
                if level.gelaende(Punkt(p.x, p.y - 1)) == .wand {
                    let s = SKSpriteNode(texture: PixelKunst.schattenTextur)
                    s.position = position(p)
                    s.zPosition = 0.5
                    addChild(s)
                }
            }
            let g = SKSpriteNode(texture: nil, size: CGSize(width: feld, height: feld))
            g.position = position(p)
            g.zPosition = 1
            addChild(g)
            gelaendeKnoten[p] = g
        }
        aktualisiereGelaende()

        for p in spiel.zustand.schluesselAmBoden {
            let s = SKSpriteNode(texture: PixelKunst.schluesselTextur)
            s.position = position(p)
            s.zPosition = 2
            s.run(.repeatForever(.sequence([
                .moveBy(x: 0, y: 1, duration: 0.5), .moveBy(x: 0, y: -1, duration: 0.5),
            ])))
            addChild(s)
            schluesselKnoten[p] = s
        }

        for o in spiel.zustand.objekte {
            let k = SKSpriteNode(texture: PixelKunst.textur(fuer: o.art))
            k.position = position(o.pos)
            k.zPosition = 3
            let schatten = SKSpriteNode(texture: PixelKunst.objektSchattenTextur)
            schatten.zPosition = -0.5
            k.addChild(schatten)
            addChild(k)
            objektKnoten[o.id] = k
            objektArten[o.id] = o.art
        }

        spielerKnoten.removeAllActions()
        spielerKnoten.removeFromParent()
        spielerKnoten.position = position(spiel.zustand.spieler)
        spielerKnoten.zPosition = 4
        spielerKnoten.texture = PixelKunst.spielerTexturen(blick)[0]
        spielerKnoten.xScale = blick == .links ? -1 : 1
        spielerKnoten.yScale = 1
        spielerKnoten.zRotation = 0
        spielerKnoten.alpha = 1
        addChild(spielerKnoten)
        // Im Stillstand blinzelt Pixi ab und zu
        spielerKnoten.run(.repeatForever(.sequence([
            .wait(forDuration: 3.5, withRange: 3),
            .run { [weak self] in self?.blinzle() },
        ])), withKey: "leerlauf")
    }

    private func blinzle() {
        guard blick == .runter, spielerKnoten.action(forKey: "laufen") == nil, !spiel.gewonnen else { return }
        let offen = PixelKunst.spielerTexturen(.runter)[0]
        spielerKnoten.run(.sequence([
            .setTexture(PixelKunst.blinzelTextur),
            .wait(forDuration: 0.12),
            .setTexture(offen),
        ]), withKey: "blinzeln")
    }

    private func aktualisiereGelaende() {
        let offen = spiel.ausgangOffen
        for (p, knoten) in gelaendeKnoten {
            let g = spiel.gelaende(p)
            if g == .ausgang && offen {
                // Offener Ausgang: wirbelndes Portal
                if knoten.action(forKey: "portal") == nil {
                    knoten.texture = PixelKunst.portalTexturen[0]
                    knoten.isHidden = false
                    knoten.run(.repeatForever(.animate(with: PixelKunst.portalTexturen, timePerFrame: 0.14)),
                               withKey: "portal")
                }
                continue
            }
            knoten.removeAction(forKey: "portal")
            let t: SKTexture?
            if g == .wand {
                t = PixelKunst.wandTextur(front: spiel.level.gelaende(Punkt(p.x, p.y + 1)) != .wand)
            } else {
                t = PixelKunst.textur(fuer: g, ausgangOffen: offen)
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
    private func funken(bei punkt: CGPoint, farben: [Character], anzahl: Int, weite: CGFloat = 10, dauer: Double = 0.45) {
        guard !farben.isEmpty else { return }
        for i in 0..<anzahl {
            let groesse: CGFloat = i % 3 == 0 ? 2 : 1
            let t = SKSpriteNode(color: PixelKunst.farbe(farben[i % farben.count]),
                                 size: CGSize(width: groesse, height: groesse))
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
    private func funkenSpaeter(_ warten: Double, bei punkt: CGPoint, farben: [Character], anzahl: Int, weite: CGFloat = 10) {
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
            case .spielerBewegt(let von, let nach):
                let r = SpielSzene.richtung(von: von, nach: nach)
                blick = r
                let bilder = PixelKunst.spielerTexturen(r)
                spielerKnoten.removeAction(forKey: "laufen")
                spielerKnoten.removeAction(forKey: "blinzeln")
                spielerKnoten.position = position(von)
                spielerKnoten.xScale = r == .links ? -1 : 1
                spielerKnoten.texture = bilder[1]
                spielerKnoten.run(.group([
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
                    funkenSpaeter(dauer, bei: position(nach), farben: ["s", "S"], anzahl: 5, weite: 7)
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
                    funkenSpaeter(dauer, bei: position(nach), farben: PixelKunst.funkenFarben(art), anzahl: 14)
                }

            case .schluesselGenommen(let p):
                if let s = schluesselKnoten.removeValue(forKey: p) {
                    s.removeAllActions()
                    s.run(.sequence([
                        .group([.moveBy(x: 0, y: 8, duration: 0.2), .fadeOut(withDuration: 0.2)]),
                        .removeFromParent(),
                    ]))
                }
                funkenSpaeter(schritt, bei: position(p), farben: ["y", "w", "o"], anzahl: 12)

            case .tuerGeoeffnet(let p):
                aktualisiereGelaende()
                funken(bei: position(p), farben: ["m", "M", "y"], anzahl: 16, weite: 12)

            case .ausgangGeoeffnet:
                // erst wenn die Kugel im Loch angekommen ist
                run(.sequence([.wait(forDuration: 0.35), gelaendeSpaeter]))
                for p in spiel.level.alleFelder where spiel.level.gelaende(p) == .ausgang {
                    funkenSpaeter(0.35, bei: position(p), farben: ["a", "c", "w"], anzahl: 18, weite: 14)
                }

            case .gewonnen:
                spielerKnoten.removeAction(forKey: "leerlauf")
                spielerKnoten.run(.sequence([
                    .wait(forDuration: schritt),
                    .group([.scale(to: 0.1, duration: 0.3), .rotate(byAngle: .pi * 2, duration: 0.3)]),
                ]))
                if case .spielerBewegt(_, let nach)? = ereignisse.first {
                    funkenSpaeter(schritt + 0.2, bei: position(nach), farben: ["y", "g", "a", "w", "o", "r", "c"],
                                  anzahl: 36, weite: 26)
                }
            }
        }
        // Gelände nach einer gefüllten Grube / Loch auch ohne Versenk-Animation stimmig halten
        run(.sequence([.wait(forDuration: 0.6), gelaendeSpaeter]))
    }
}
