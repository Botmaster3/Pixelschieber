import SchiebeKern
import SpriteKit

/// Zeichnet das Spielfeld. Ein Feld ist 16×16 Szenen-Punkte groß; skaliert wird pixelgenau.
final class SpielSzene: SKScene {
    private let feld = CGFloat(PixelKunst.groesse)
    private var spiel: Spiel
    private var gelaendeKnoten: [Punkt: SKSpriteNode] = [:]
    private var schluesselKnoten: [Punkt: SKSpriteNode] = [:]
    private var objektKnoten: [Int: SKSpriteNode] = [:]
    private let spielerKnoten = SKSpriteNode(texture: PixelKunst.spielerTextur)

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
        baueAuf()
    }

    private func baueAuf() {
        let level = spiel.level
        for p in level.alleFelder {
            if level.gelaende(p) != .wand {
                let b = SKSpriteNode(texture: PixelKunst.bodenTextur)
                b.position = position(p)
                b.zPosition = 0
                addChild(b)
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
            addChild(k)
            objektKnoten[o.id] = k
        }

        spielerKnoten.removeAllActions()
        spielerKnoten.removeFromParent()
        spielerKnoten.position = position(spiel.zustand.spieler)
        spielerKnoten.zPosition = 4
        spielerKnoten.xScale = 1
        spielerKnoten.yScale = 1
        spielerKnoten.alpha = 1
        addChild(spielerKnoten)
    }

    private func aktualisiereGelaende() {
        let offen = spiel.ausgangOffen
        for (p, knoten) in gelaendeKnoten {
            let t = PixelKunst.textur(fuer: spiel.gelaende(p), ausgangOffen: offen)
            knoten.texture = t
            knoten.isHidden = (t == nil)
        }
    }

    /// Einen ausgeführten Zug animieren.
    func animiere(_ neu: Spiel, _ ereignisse: [Ereignis]) {
        self.spiel = neu
        let schritt = 0.09
        let gelaendeSpaeter = SKAction.run { [weak self] in self?.aktualisiereGelaende() }

        for e in ereignisse {
            switch e {
            case .spielerBewegt(let von, let nach):
                spielerKnoten.removeAllActions()
                spielerKnoten.position = position(von)
                if nach.x < von.x { spielerKnoten.xScale = -1 } else if nach.x > von.x { spielerKnoten.xScale = 1 }
                spielerKnoten.run(.move(to: position(nach), duration: schritt))

            case .objektBewegt(let id, let von, let nach):
                guard let k = objektKnoten[id] else { continue }
                k.removeAllActions()
                k.position = position(von)
                let dauer = schritt * Double(max(1, abs(nach.x - von.x) + abs(nach.y - von.y))) * 0.7
                k.run(.move(to: position(nach), duration: dauer))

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

            case .schluesselGenommen(let p):
                if let s = schluesselKnoten.removeValue(forKey: p) {
                    s.removeAllActions()
                    s.run(.sequence([
                        .group([.moveBy(x: 0, y: 8, duration: 0.2), .fadeOut(withDuration: 0.2)]),
                        .removeFromParent(),
                    ]))
                }

            case .tuerGeoeffnet:
                aktualisiereGelaende()

            case .ausgangGeoeffnet:
                // erst wenn die Kugel im Loch angekommen ist
                run(.sequence([.wait(forDuration: 0.35), gelaendeSpaeter]))

            case .gewonnen:
                spielerKnoten.run(.sequence([
                    .wait(forDuration: schritt),
                    .group([.scale(to: 0.1, duration: 0.3), .rotate(byAngle: .pi * 2, duration: 0.3)]),
                ]))
            }
        }
        // Gelände nach einer gefüllten Grube / Loch auch ohne Versenk-Animation stimmig halten
        run(.sequence([.wait(forDuration: 0.6), gelaendeSpaeter]))
    }
}
