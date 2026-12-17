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
    /// Schlüssel, Äpfel und Blitze am Boden
    private var schluesselKnoten: [Punkt: SKSpriteNode] = [:]
    /// Pfeile und Fußspuren des Tipps
    private let tippEbene = SKNode()
    private var objektKnoten: [Int: SKSpriteNode] = [:]
    private var objektArten: [Int: ObjektArt] = [:]
    /// Ein Knoten je Käfer (Index wie im Zustand)
    private var kaeferKnoten: [SKSpriteNode] = []
    /// Farbkleckse auf bemalten Feldern
    private var farbKnoten: [Punkt: SKSpriteNode] = [:]
    /// Ein Knoten je Figur (Pixi, Pixa)
    private var figurKnoten: [SKSpriteNode] = []
    /// Wohin jede Figur gerade schaut.
    private var blick: [Richtung] = [.runter, .runter]
    /// Aussehen aus dem Shop (Skin, Hut) je Figur und Farben der Spur
    var aussehen: [FigurAussehen] = [.pixi, .pixa]
    /// Farben der Spur je Figur (leer = keine Spur)
    var spurFarben: [[NSColor]] = []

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
        tippEbene.removeAllChildren()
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

        var aufnahmen: [(Punkt, String)] = []
        for p in spiel.zustand.schluesselAmBoden { aufnahmen.append((p, "schluessel")) }
        for p in spiel.zustand.aepfel { aufnahmen.append((p, "apfel")) }
        for p in spiel.zustand.blitzeAmBoden { aufnahmen.append((p, "blitz")) }
        for (p, bild) in aufnahmen {
            let s = knoten(Grafik.textur(bild))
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

        kaeferKnoten = []
        for k in spiel.zustand.kaefer {
            let kn = knoten(Grafik.textur("kaefer"))
            kn.position = position(k.pos)
            kn.zRotation = Grafik.drehung(k.richtung)
            kn.zPosition = 3.5
            addChild(kn)
            kaeferKnoten.append(kn)
        }

        tippEbene.zPosition = 7
        addChild(tippEbene)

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
            // gefüllter See: Seerose statt Boden
            if case .see(let f) = spiel.level.gelaende(p), g == .boden {
                knoten.removeAction(forKey: "portal")
                knoten.zRotation = 0
                knoten.texture = Grafik.textur("see" + Grafik.farbTeil(f) + "Voll")
                knoten.isHidden = false
                continue
            }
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
                t = Grafik.textur(fuer: g, ausgangOffen: offen, an: Regeln.istAn(spiel.level, spiel.zustand, p))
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

    /// Bewegung eines Objekts: rollt geradeaus, durch Tunnel (verschwindet, taucht am Partner auf),
    /// springt über Trampoline und wechselt in Farbpfützen die Farbe.
    private func rollWeg(id: Int, von: Punkt, nach: Punkt, ereignisse: [Ereignis], schritt: Double) -> (SKAction, Double) {
        func strecke(_ a: Punkt, _ b: Punkt) -> Double {
            let felder: Int = max(1, abs(b.x - a.x) + abs(b.y - a.y))
            return schritt * Double(felder) * 0.7
        }
        var aktionen: [SKAction] = []
        var gesamt = 0.0
        var pos = von
        func hin(_ p: Punkt) {
            guard p != pos else { return }
            let d = strecke(pos, p)
            aktionen.append(.move(to: position(p), duration: d))
            gesamt += d
            pos = p
        }
        for e in ereignisse {
            switch e {
            case .objektTunnel(let tid, let ein, let aus) where tid == id:
                hin(ein)
                aktionen.append(.fadeOut(withDuration: 0.06))
                aktionen.append(.move(to: position(aus), duration: 0))
                aktionen.append(.fadeIn(withDuration: 0.06))
                gesamt += 0.12
                pos = aus
            case .objektSprung(let tid, let trampolin, let landung) where tid == id:
                hin(trampolin)
                let d = 0.24
                aktionen.append(.group([
                    .move(to: position(landung), duration: d),
                    .sequence([.scale(to: 1.4, duration: d / 2), .scale(to: 1, duration: d / 2)]),
                ]))
                gesamt += d
                pos = landung
            case .kugelUmgefaerbt(let tid, let farbe, let bei) where tid == id:
                hin(bei)
                aktionen.append(.setTexture(Grafik.textur(fuer: .kugel(farbe))))
            default:
                break
            }
        }
        hin(nach)
        if aktionen.isEmpty { aktionen.append(.move(to: position(nach), duration: schritt)) }
        return (.sequence(aktionen), gesamt)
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

    /// Schlüssel, Apfel oder Blitz einsammeln: schwebt hoch und verschwindet.
    private func aufheben(_ p: Punkt, schritt: Double, farben: [String]) {
        if let s = schluesselKnoten.removeValue(forKey: p) {
            s.removeAllActions()
            s.run(.sequence([
                .wait(forDuration: schritt * 0.5),
                .group([.moveBy(x: 0, y: 8 * px, duration: 0.2), .fadeOut(withDuration: 0.2)]),
                .removeFromParent(),
            ]))
        }
        funkenSpaeter(schritt, bei: position(p), farben: farben.map(Grafik.ui), anzahl: 12)
    }

    /// Tipp auf dem Spielfeld: Fußspuren der Figur bis zum Schieben, ein Ring um das Objekt
    /// und ein Pfeil dorthin, wo es hin muss. Verschwindet beim nächsten Zug.
    func zeigeTipp(_ a: Tipp.Anzeige) {
        tippEbene.removeAllChildren()
        let farbe = a.figur == 0 ? Grafik.ui("#ffd23c") : Grafik.ui("#ff78b4")
        for (i, p) in a.laufweg.enumerated() {
            let punkt = SKShapeNode(circleOfRadius: feld * 0.09)
            punkt.fillColor = farbe
            punkt.strokeColor = Grafik.ui("#5a4010")
            punkt.lineWidth = 2
            punkt.position = position(p)
            punkt.alpha = 0
            punkt.run(.sequence([.wait(forDuration: 0.04 * Double(i)), .fadeAlpha(to: 0.9, duration: 0.15)]))
            tippEbene.addChild(punkt)
        }
        guard let von = a.objekt, let nach = a.ziel else {
            // nichts mehr zu schieben: Ziel des Weges markieren
            if let letzter = a.laufweg.last { tippEbene.addChild(ring(bei: position(letzter), farbe: farbe)) }
            return
        }
        tippEbene.addChild(ring(bei: position(von), farbe: Grafik.ui("#ffffff")))
        tippEbene.addChild(pfeil(von: position(von), nach: position(nach)))
    }

    private func ring(bei p: CGPoint, farbe: NSColor) -> SKNode {
        let r = SKShapeNode(circleOfRadius: feld * 0.46)
        r.strokeColor = farbe
        r.lineWidth = 5
        r.glowWidth = 3
        r.fillColor = .clear
        r.position = p
        r.run(.repeatForever(.sequence([.scale(to: 1.1, duration: 0.45), .scale(to: 0.95, duration: 0.45)])))
        return r
    }

    /// Dicker Pfeil mit dunklem Rand von a nach b (Feldmitten).
    private func pfeil(von a: CGPoint, nach b: CGPoint) -> SKNode {
        let knoten = SKNode()
        let dx = b.x - a.x, dy = b.y - a.y
        let laenge = max(1, sqrt(dx * dx + dy * dy))
        let ux = dx / laenge, uy = dy / laenge
        let start = CGPoint(x: a.x + ux * feld * 0.3, y: a.y + uy * feld * 0.3)
        let spitze = CGPoint(x: b.x + ux * feld * 0.15, y: b.y + uy * feld * 0.15)
        let kopf: CGFloat = feld * 0.36
        let basis = CGPoint(x: spitze.x - ux * kopf, y: spitze.y - uy * kopf)
        let pfad = CGMutablePath()
        pfad.move(to: start)
        pfad.addLine(to: basis)
        let schaft = SKShapeNode(path: pfad)
        schaft.lineCap = .round
        let kopfPfad = CGMutablePath()
        kopfPfad.move(to: spitze)
        kopfPfad.addLine(to: CGPoint(x: basis.x - uy * kopf * 0.6, y: basis.y + ux * kopf * 0.6))
        kopfPfad.addLine(to: CGPoint(x: basis.x + uy * kopf * 0.6, y: basis.y - ux * kopf * 0.6))
        kopfPfad.closeSubpath()
        // erst dunkler Rand, dann helle Füllung darüber
        for (farbe, breite) in [(Grafik.ui("#5a2a00"), CGFloat(18)), (Grafik.ui("#ffb020"), CGFloat(11))] {
            let s = schaft.copy() as! SKShapeNode
            s.strokeColor = farbe
            s.lineWidth = breite
            knoten.addChild(s)
            let k = SKShapeNode(path: kopfPfad)
            k.fillColor = Grafik.ui("#ffb020")
            k.strokeColor = farbe
            k.lineWidth = breite - 8
            k.lineJoin = .round
            knoten.addChild(k)
        }
        knoten.alpha = 0
        knoten.run(.sequence([
            .fadeIn(withDuration: 0.2),
            .repeatForever(.sequence([.fadeAlpha(to: 0.65, duration: 0.5), .fadeAlpha(to: 1, duration: 0.5)])),
        ]))
        return knoten
    }

    /// Einen ausgeführten Zug animieren.
    func animiere(_ neu: Spiel, _ ereignisse: [Ereignis]) {
        self.spiel = neu
        let schritt = 0.09
        let gelaendeSpaeter = SKAction.run { [weak self] in self?.aktualisiereGelaende() }
        tippEbene.removeAllChildren()
        // Tore und Platten sofort nach dem Schritt umstellen
        run(.sequence([.wait(forDuration: schritt), gelaendeSpaeter]))

        for e in ereignisse {
            switch e {
            case .spielerBewegt(let f, let von, let nach):
                guard f < figurKnoten.count else { continue }
                let figur = figurKnoten[f]
                let r = SpielSzene.richtung(von: von, nach: nach)
                blick[f] = r
                let bilder = Grafik.spielerTexturen(r, aussehen: aussehen(f))
                if f < spurFarben.count, !spurFarben[f].isEmpty {
                    funken(bei: position(von), farben: spurFarben[f], anzahl: 5, weite: 5, dauer: 0.6)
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
                var sprung: (trampolin: Punkt, landung: Punkt)?
                for e2 in ereignisse {
                    if case .sprung(let sf, let tr, let la) = e2, sf == f { sprung = (tr, la) }
                }
                let sx: CGFloat = r == .links ? -1 : 1
                if let s = sprung {
                    // aufs Trampolin, hoch in die Luft, landen – und vielleicht weiterrutschen
                    let d = 0.26
                    var aktionen: [SKAction] = [
                        .move(to: position(s.trampolin), duration: schritt),
                        .setTexture(bilder[0]),
                        .group([
                            .move(to: position(s.landung), duration: d),
                            .sequence([
                                .group([.scaleX(to: 1.45 * sx, duration: d / 2), .scaleY(to: 1.45, duration: d / 2)]),
                                .group([.scaleX(to: sx, duration: d / 2), .scaleY(to: 1, duration: d / 2)]),
                            ]),
                        ]),
                    ]
                    if s.landung != nach {
                        let felder = abs(nach.x - s.landung.x) + abs(nach.y - s.landung.y)
                        aktionen.append(.move(to: position(nach), duration: 0.07 * Double(felder)))
                    }
                    figur.run(.sequence(aktionen), withKey: "laufen")
                    funkenSpaeter(schritt, bei: position(s.trampolin), farben: [Grafik.ui("#ff6a5a"), Grafik.ui("#ffffff")],
                                  anzahl: 8, weite: 8)
                    continue
                }
                let felder = abs(nach.x - von.x) + abs(nach.y - von.y)
                if felder > 1 {
                    // Eis: ein Schritt, dann rutschen
                    figur.run(.sequence([
                        .move(to: position(von.plus(r)), duration: schritt),
                        .setTexture(bilder[0]),
                        .move(to: position(nach), duration: 0.07 * Double(felder - 1)),
                    ]), withKey: "laufen")
                    funkenSpaeter(schritt, bei: position(von.plus(r)), farben: [Grafik.ui("#ffffff"), Grafik.ui("#c8ecff")],
                                  anzahl: 6, weite: 6)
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
                aufheben(p, schritt: schritt, farben: ["#ffe27a", "#ffffff", "#f0a020"])

            case .apfelGegessen(let p):
                aufheben(p, schritt: schritt, farben: ["#ff7a6a", "#c0202a", "#5cc04a", "#ffffff"])

            case .blitzGenommen(let p):
                aufheben(p, schritt: schritt, farben: ["#ffe070", "#ffffff", "#f0a020"])

            case .felsGesprengt(let p):
                aktualisiereGelaende()
                funken(bei: position(p), farben: [Grafik.ui("#b8b4ac"), Grafik.ui("#77736c"), Grafik.ui("#ffe070"),
                                                  Grafik.ui("#ff9a40")], anzahl: 28, weite: 20, dauer: 0.6)
                let blitz = SKSpriteNode(color: .white, size: size)
                blitz.anchorPoint = .zero
                blitz.alpha = 0.5
                blitz.zPosition = 8
                addChild(blitz)
                blitz.run(.sequence([.fadeOut(withDuration: 0.2), .removeFromParent()]))

            case .knopfGedrueckt(let p):
                run(.sequence([.wait(forDuration: schritt), gelaendeSpaeter]))
                funkenSpaeter(schritt, bei: position(p), farben: [Grafik.ui("#ff6a5a"), Grafik.ui("#ffffff")], anzahl: 8, weite: 7)

            case .zerbroeckelt(let p):
                run(.sequence([.wait(forDuration: schritt), gelaendeSpaeter]))
                funkenSpaeter(schritt, bei: position(p), farben: [Grafik.ui("#c8a878"), Grafik.ui("#6a5030"), Grafik.ui("#9a7a50")],
                              anzahl: 16, weite: 10)

            case .kugelUmgefaerbt(let id, let farbe, _):
                objektArten[id] = .kugel(farbe)

            case .sprung, .objektSprung:
                break // schon bei der Bewegung animiert

            case .kaeferBewegt(let id, let von, let nach):
                // der Käfer krabbelt kurz nach der Figur los
                guard id < kaeferKnoten.count else { continue }
                let k = kaeferKnoten[id]
                k.removeAllActions()
                k.position = position(von)
                k.run(.sequence([
                    .wait(forDuration: schritt * 0.6),
                    .group([
                        .move(to: position(nach), duration: schritt * 1.4),
                        .sequence([.scaleY(to: 0.88, duration: schritt * 0.7), .scaleY(to: 1, duration: schritt * 0.7)]),
                    ]),
                ]))

            case .kaeferDreht(let id, let richtung):
                guard id < kaeferKnoten.count else { continue }
                kaeferKnoten[id].run(.sequence([
                    .wait(forDuration: schritt * 0.6),
                    .rotate(toAngle: Grafik.drehung(richtung), duration: 0.18, shortestUnitArc: true),
                ]))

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
