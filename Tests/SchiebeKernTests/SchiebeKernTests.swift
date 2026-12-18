import XCTest
@testable import SchiebeKern

final class SchiebeKernTests: XCTestCase {
    private func level(_ zeilen: String) throws -> Level {
        try Level(name: "Test", zeilen: zeilen.split(separator: "\n", omittingEmptySubsequences: false).map(String.init))
    }

    func testAlleEingebautenLevelSindLoesbar() {
        XCTAssertGreaterThan(EingebauteLevel.alle.count, 80)
        for (i, l) in EingebauteLevel.alle.enumerated() {
            if let muster = l.loesung {
                // Große Welten: Musterlösung nachspielen (die kürzeste Zugzahl kommt aus tools/schnellloeser.c)
                var spiel = Spiel(level: l)
                for z in muster { XCTAssertFalse(spiel.bewege(z.richtung, figur: z.figur).isEmpty, "Level \(i + 1)") }
                XCTAssertTrue(spiel.gewonnen, "Level \(i + 1) „\(l.name)“: Musterlösung geht nicht auf")
                XCTAssertEqual(l.optimal, muster.count, "Level \(i + 1): Zugzahl der Musterlösung stimmt nicht")
                continue
            }
            let weg = Loeser.loese(l)
            XCTAssertNotNil(weg, "Level \(i + 1) „\(l.name)“ ist nicht lösbar")
            XCTAssertEqual(l.optimal, weg?.count, "Level \(i + 1): gespeicherte optimale Zugzahl stimmt nicht")
            // Lösung nachspielen
            var spiel = Spiel(level: l)
            for z in weg ?? [] { XCTAssertFalse(spiel.bewege(z.richtung, figur: z.figur).isEmpty) }
            XCTAssertTrue(spiel.gewonnen, "Level \(i + 1)")
        }
    }

    func testAlleLevelZuZweitSindLoesbar() {
        XCTAssertFalse(EingebauteLevel.zuZweit.isEmpty)
        for (i, l) in EingebauteLevel.zuZweit.enumerated() {
            XCTAssertEqual(l.starts.count, 2, "Level zu zweit \(i + 1) braucht zwei Figuren")
            if let muster = l.loesung {
                // Große Welten zu zweit: Musterlösung nachspielen
                var spiel = Spiel(level: l)
                for z in muster { XCTAssertFalse(spiel.bewege(z.richtung, figur: z.figur).isEmpty, "Level zu zweit \(i + 1)") }
                XCTAssertTrue(spiel.gewonnen, "Level zu zweit \(i + 1) „\(l.name)“: Musterlösung geht nicht auf")
                XCTAssertEqual(l.optimal, muster.count, "Level zu zweit \(i + 1): Zugzahl der Musterlösung stimmt nicht")
                XCTAssertEqual(Set(muster.map(\.figur)), [0, 1])
                continue
            }
            let weg = Loeser.loese(l)
            XCTAssertNotNil(weg, "Level zu zweit \(i + 1) „\(l.name)“ ist nicht lösbar")
            XCTAssertEqual(l.optimal, weg?.count, "Level zu zweit \(i + 1): gespeicherte optimale Zugzahl stimmt nicht")
            var spiel = Spiel(level: l)
            for z in weg ?? [] { XCTAssertFalse(spiel.bewege(z.richtung, figur: z.figur).isEmpty) }
            XCTAssertTrue(spiel.gewonnen, "Level zu zweit \(i + 1)")
            // beide Figuren müssen etwas tun
            XCTAssertEqual(Set((weg ?? []).map(\.figur)), [0, 1])
        }
        let alleNamen = (EingebauteLevel.alle + EingebauteLevel.zuZweit).map(\.name)
        XCTAssertEqual(Set(alleNamen).count, alleNamen.count, "Levelnamen müssen eindeutig sein")
        XCTAssertEqual(EingebauteLevel.kapitelZuZweit.last?.level.upperBound, EingebauteLevel.zuZweit.count)
    }

    func testBonuslevelSindLoesbar() {
        for (i, l) in EingebauteLevel.bonus.enumerated() {
            if let muster = l.loesung {
                var spiel = Spiel(level: l)
                for z in muster { XCTAssertFalse(spiel.bewege(z.richtung, figur: z.figur).isEmpty, "Bonuslevel \(i + 1)") }
                XCTAssertTrue(spiel.gewonnen, "Bonuslevel \(i + 1) „\(l.name)“: Musterlösung geht nicht auf")
                XCTAssertEqual(l.optimal, muster.count, "Bonuslevel \(i + 1): Zugzahl der Musterlösung stimmt nicht")
                continue
            }
            let weg = Loeser.loese(l, grenze: 3_000_000)
            XCTAssertNotNil(weg, "Bonuslevel \(i + 1) „\(l.name)“ ist nicht lösbar")
            XCTAssertEqual(l.optimal, weg?.count, "Bonuslevel \(i + 1): gespeicherte optimale Zugzahl stimmt nicht")
        }
        let alleNamen = (EingebauteLevel.alle + EingebauteLevel.zuZweit + EingebauteLevel.bonus).map(\.name)
        XCTAssertEqual(Set(alleNamen).count, alleNamen.count, "Levelnamen müssen über alle Spielarten eindeutig sein")
    }

    func testFigurenBlockierenSichGegenseitig() throws {
        var s = Spiel(level: try level("#######\n#@&  X#\n#######"))
        XCTAssertEqual(s.anzahlFiguren, 2)
        XCTAssertTrue(s.bewege(.rechts, figur: 0).isEmpty, "Pixi kann nicht durch Pixa")
        XCTAssertFalse(s.bewege(.rechts, figur: 1).isEmpty)
        XCTAssertFalse(s.bewege(.rechts, figur: 0).isEmpty)
    }

    func testKugelBleibtVorFigurStehen() throws {
        var s = Spiel(level: try level("########\n#@r  &X#\n########"))
        let e = s.bewege(.rechts, figur: 0)
        XCTAssertTrue(e.contains(.objektBewegt(id: 0, von: Punkt(2, 1), nach: Punkt(4, 1))))
    }

    func testBeideMuessenDurchDenAusgang() throws {
        var s = Spiel(level: try level("######\n#@ X&#\n######"))
        s.bewege(.rechts, figur: 0)
        let e = s.bewege(.rechts, figur: 0)
        XCTAssertTrue(e.contains(.figurImZiel(0)))
        XCTAssertFalse(e.contains(.gewonnen))
        XCTAssertNil(s.zustand.figuren[0])
        XCTAssertFalse(s.gewonnen)
        let e2 = s.bewege(.links, figur: 1)
        XCTAssertTrue(e2.contains(.gewonnen))
        XCTAssertTrue(s.gewonnen)
    }

    func testKapitelDeckenAlleLevelAb() {
        let kapitel = EingebauteLevel.kapitel
        XCTAssertEqual(kapitel.count, 14)
        XCTAssertEqual(kapitel.first?.level.lowerBound, 0)
        XCTAssertEqual(kapitel.last?.level.upperBound, EingebauteLevel.alle.count)
        for (a, b) in zip(kapitel, kapitel.dropFirst()) {
            XCTAssertEqual(a.level.upperBound, b.level.lowerBound)
        }
        XCTAssertTrue(kapitel.allSatisfy { !$0.titel.isEmpty && !$0.level.isEmpty })
    }

    func testKapitelOhneUeberschrift() {
        let k = EingebauteLevel.leseKapitel(aus: "= A\n#\n---\n; Kapitel: Zwei\n= B\n---\n= C\n---")
        XCTAssertEqual(k, [.init(titel: "", level: 0..<1), .init(titel: "Zwei", level: 1..<3)])
    }

    func testLevelnamenSindEindeutig() {
        let namen = EingebauteLevel.alle.map(\.name)
        XCTAssertEqual(Set(namen).count, namen.count)
    }

    func testKugelRolltBisZurWand() throws {
        var s = Spiel(level: try level("#######\n#@r  X#\n#######"))
        let e = s.bewege(.rechts)
        XCTAssertTrue(e.contains(.objektBewegt(id: 0, von: Punkt(2, 1), nach: Punkt(4, 1))))
        XCTAssertEqual(s.zustand.spieler, Punkt(2, 1))
    }

    func testKugelFaelltInsPassendeLochUndOeffnetAusgang() throws {
        var s = Spiel(level: try level("#######\n#@r R #\n#X    #\n#######"))
        XCTAssertFalse(s.ausgangOffen)
        let e = s.bewege(.rechts)
        XCTAssertTrue(e.contains(.objektVersenkt(id: 0, von: Punkt(2, 1), nach: Punkt(4, 1))))
        XCTAssertTrue(e.contains(.ausgangGeoeffnet))
        XCTAssertTrue(s.ausgangOffen)
        XCTAssertEqual(s.gelaende(Punkt(4, 1)), .boden)
    }

    func testFalscheFarbeIstHindernis() throws {
        var s = Spiel(level: try level("#######\n#@b R #\n#X    #\n#######"))
        s.bewege(.rechts)
        XCTAssertEqual(s.zustand.objekte.first?.pos, Punkt(3, 1))
        XCTAssertFalse(s.ausgangOffen)
    }

    func testKisteFuelltGrube() throws {
        var s = Spiel(level: try level("#######\n#@KO X#\n#######"))
        s.bewege(.rechts)
        XCTAssertTrue(s.zustand.objekte.isEmpty)
        XCTAssertEqual(s.gelaende(Punkt(3, 1)), .boden)
        s.bewege(.rechts)
        s.bewege(.rechts)
        s.bewege(.rechts)
        XCTAssertTrue(s.gewonnen)
    }

    func testZweiKistenLassenSichNichtSchieben() throws {
        var s = Spiel(level: try level("#######\n#@KK X#\n#######"))
        XCTAssertTrue(s.bewege(.rechts).isEmpty)
        XCTAssertEqual(s.zuege, 0)
    }

    func testTuerBrauchtSchluessel() throws {
        var s = Spiel(level: try level("########\n#@ T kX#\n########"))
        s.bewege(.rechts)
        XCTAssertTrue(s.bewege(.rechts).isEmpty, "ohne Schlüssel zu")
        var t = Spiel(level: try level("########\n#@kT X #\n########"))
        t.bewege(.rechts)
        XCTAssertEqual(t.zustand.schluessel, 1)
        XCTAssertTrue(t.bewege(.rechts).contains(.tuerGeoeffnet(Punkt(3, 1))))
        XCTAssertEqual(t.zustand.schluessel, 0)
    }

    func testEinbahnfeld() throws {
        var s = Spiel(level: try level("#######\n#X <@ #\n#######"))
        XCTAssertFalse(s.bewege(.links).isEmpty)
        var t = Spiel(level: try level("#######\n#X >@ #\n#######"))
        XCTAssertTrue(t.bewege(.links).isEmpty)
    }

    func testRueckgaengigUndNeustart() throws {
        var s = Spiel(level: try level("#######\n#@K  X#\n#######"))
        s.bewege(.rechts)
        s.bewege(.rechts)
        XCTAssertEqual(s.zuege, 2)
        XCTAssertTrue(s.rueckgaengig())
        XCTAssertEqual(s.zuege, 1)
        XCTAssertEqual(s.zustand.objekte.first?.pos, Punkt(3, 1))
        s.neustart()
        XCTAssertEqual(s.zuege, 0)
        XCTAssertEqual(s.zustand.spieler, Punkt(1, 1))
    }

    func testFigurGehtDurchTunnel() throws {
        var s = Spiel(level: try level("#########\n#@1 #1 X#\n#########"))
        let e = s.bewege(.rechts)
        XCTAssertTrue(e.contains(.durchTunnel(figur: 0, eingang: Punkt(2, 1), ausgang: Punkt(5, 1))))
        XCTAssertEqual(s.zustand.figuren[0], Punkt(5, 1))
        s.bewege(.rechts)
        XCTAssertTrue(s.bewege(.rechts).contains(.gewonnen))
    }

    func testKugelRolltDurchTunnel() throws {
        var s = Spiel(level: try level("##########\n#@r1#1  X#\n##########"))
        let e = s.bewege(.rechts)
        XCTAssertTrue(e.contains(.objektTunnel(id: 0, eingang: Punkt(3, 1), ausgang: Punkt(5, 1))))
        XCTAssertTrue(e.contains(.objektBewegt(id: 0, von: Punkt(2, 1), nach: Punkt(7, 1))))
    }

    func testKugelBleibtVorTunnelOhneAuslauf() throws {
        // hinter der Partneröffnung ist sofort eine Wand: der Tunnel ist für die Kugel ein Hindernis
        var s = Spiel(level: try level("########\n#@ r1 X#\n#####1##\n########"))
        XCTAssertTrue(s.bewege(.rechts).isEmpty == false)
        XCTAssertTrue(s.bewege(.rechts).isEmpty, "Kugel kann nicht weiter")
    }

    func testKisteNichtInTunnel() throws {
        var s = Spiel(level: try level("#########\n#@K1 1 X#\n#########"))
        XCTAssertTrue(s.bewege(.rechts).isEmpty)
    }

    func testFarbeSperrtNurDieAndereFigur() throws {
        var s = Spiel(level: try level("##########\n#@F   & X#\n##########"))
        s.bewege(.rechts) // in den Farbtopf
        XCTAssertEqual(s.zustand.farbe[0], Regeln.farbmenge)
        let e = s.bewege(.rechts) // verlässt den Topf (kein Boden) – noch kein Klecks
        XCTAssertFalse(e.contains { if case .bemalt = $0 { return true } else { return false } })
        let e2 = s.bewege(.rechts) // verlässt (3,1): wird bemalt
        XCTAssertTrue(e2.contains(.bemalt(Punkt(3, 1), figur: 0)))
        XCTAssertEqual(s.zustand.farbe[0], Regeln.farbmenge - 1)
        // Pixi darf zurück auf die eigene Farbe (und bemalt dabei (4,1))
        XCTAssertFalse(s.bewege(.links).isEmpty)
        XCTAssertEqual(s.zustand.bemalt[Punkt(4, 1)], 0)
        // Pixa kommt bis (5,1), aber nicht über Pixis Farbe auf (4,1)
        XCTAssertFalse(s.bewege(.links, figur: 1).isEmpty)
        XCTAssertTrue(s.bewege(.links, figur: 1).isEmpty)
    }

    func testFarbeStopptKugeln() throws {
        let l = try level("##########\n#@r     X#\n##########")
        // ohne Farbe rollt die Kugel bis vor den Ausgang
        let (_, ohne) = try XCTUnwrap(Regeln.zug(l, Zustand(level: l), .rechts))
        XCTAssertTrue(ohne.contains(.objektBewegt(id: 0, von: Punkt(2, 1), nach: Punkt(7, 1))))
        // ein bemaltes Feld stoppt sie davor – egal, welche Figur es bemalt hat
        var z = Zustand(level: l)
        z.bemalt[Punkt(5, 1)] = 1
        let (_, mit) = try XCTUnwrap(Regeln.zug(l, z, .rechts))
        XCTAssertTrue(mit.contains(.objektBewegt(id: 0, von: Punkt(2, 1), nach: Punkt(4, 1))))
        // Kisten werden über bemalte Felder geschoben
        let k = try level("########\n#@K   X#\n########")
        var zk = Zustand(level: k)
        zk.bemalt[Punkt(3, 1)] = 1
        XCTAssertNotNil(Regeln.zug(k, zk, .rechts))
    }

    func testFarbeIstBegrenzt() throws {
        var s = Spiel(level: try level("############\n#@F       X#\n############"))
        for _ in 0..<9 { s.bewege(.rechts) }
        XCTAssertEqual(s.zustand.bemalt.count, Regeln.farbmenge)
        XCTAssertEqual(s.zustand.farbe[0], 0)
    }

    func testTunnelOhnePartnerIstFehler() {
        XCTAssertThrowsError(try level("#####\n#@1X#\n#####"))
    }

    func testFehlerhaftesLevel() {
        XCTAssertThrowsError(try level("####\n#  #\n####"))
    }

    // MARK: - Neue Elemente der großen Welten

    private func spiele(_ text: String, _ zuege: String) throws -> Spiel {
        var s = Spiel(level: try level(text))
        for z in Level.zuege(aus: zuege) { _ = s.bewege(z.richtung, figur: z.figur) }
        return s
    }

    func testDruckplatteOeffnetGittertor() throws {
        let text = "##########\n#@ P  DX #\n#  K     #\n#        #\n##########"
        var s = Spiel(level: try level(text))
        for _ in 0..<5 { s.bewege(.rechts) }
        XCTAssertEqual(s.zustand.spieler, Punkt(5, 1), "Tor zu: Pixi bleibt davor stehen")
        s.neustart()
        // Kiste auf die Platte: Tor geht auf
        for r: Richtung in [.runter, .runter, .rechts, .rechts, .hoch] { s.bewege(r) }
        XCTAssertNotNil(s.zustand.objekt(bei: Punkt(3, 1)))
        XCTAssertTrue(Regeln.torOffen(s.level, s.zustand, Punkt(6, 1)))
        for r: Richtung in [.rechts, .rechts, .rechts, .hoch, .rechts] { s.bewege(r) }
        XCTAssertTrue(s.gewonnen)
    }

    func testFigurAufPlatteHaeltTorOffenUndKugelRolltDurch() throws {
        // Pixi steht beim Schieben auf der Platte: die Kugel rollt durch das offene Tor in den See
        let s = try spiele("###########\n#@Pr  D R #\n#   X     #\n###########", "RR")
        XCTAssertTrue(s.zustand.objekte.isEmpty, "Kugel im See")
        XCTAssertTrue(s.ausgangOffen)
    }

    func testAepfelOeffnenDenAusgang() throws {
        var s = Spiel(level: try level("#######\n#@ X A#\n#######"))
        s.bewege(.rechts)
        XCTAssertTrue(s.bewege(.rechts).isEmpty, "Ausgang zu, solange ein Apfel liegt")
        s.neustart()
        s = try spiele("#######\n#@ A X#\n#######", "RRRR")
        XCTAssertTrue(s.gewonnen)
    }

    func testPfuetzeFaerbtKugelUm() throws {
        let s = try spiele("#########\n#@r  y R#\n#X      #\n#########", "R")
        XCTAssertEqual(s.zustand.objekte.first?.art, .kugel(.gruen))
        XCTAssertEqual(s.zustand.objekte.first?.pos, Punkt(6, 1), "grüne Kugel stoppt vor dem roten See")
        let s2 = try spiele("#########\n#@g  u R#\n#X      #\n#########", "R")
        XCTAssertTrue(s2.zustand.objekte.isEmpty, "jetzt rot: versinkt im roten See")
    }

    func testEisLaesstRutschen() throws {
        XCTAssertEqual(try spiele("#########\n#@EEE  X#\n#########", "R").zustand.spieler, Punkt(5, 1))
        XCTAssertEqual(try spiele("#########\n#@EEK  X#\n#########", "R").zustand.spieler, Punkt(3, 1))
        let kiste = try spiele("#########\n#@KEE  X#\n#########", "R")
        XCTAssertEqual(kiste.zustand.objekte.first?.pos, Punkt(5, 1), "Kiste rutscht übers Eis")
    }

    func testTrampolin() throws {
        XCTAssertEqual(try spiele("#########\n#@J#  X #\n#########", "R").zustand.spieler, Punkt(4, 1), "über die Mauer")
        XCTAssertEqual(try spiele("#########\n#@J#K X #\n#########", "R").zustand.spieler, Punkt(2, 1), "kein Platz: bleibt oben")
        XCTAssertTrue(try spiele("#########\n#@KJ#  R#\n#  r   X#\n#########", "R").zustand.objekte.contains { $0.pos == Punkt(2, 1) },
                      "Kiste passt nicht aufs Trampolin")
        let kugel = try spiele("##########\n#@rJ#  R #\n#     X  #\n##########", "R")
        XCTAssertTrue(kugel.zustand.objekte.isEmpty, "Kugel springt und versinkt im See")
    }

    func testKnopfSchaltetTore() throws {
        XCTAssertTrue(try spiele("#########\n#@N M  X#\n#########", "RRRRRR").gewonnen)
        XCTAssertFalse(try spiele("#########\n#@N H  X#\n#########", "RRRRRR").gewonnen)
        XCTAssertTrue(try spiele("#########\n#@N H  X#\n#########", "RLRRRRRR").gewonnen, "zweimal gedrückt: wieder offen")
    }

    func testBroeckelbodenBrichtEin() throws {
        let s = try spiele("########\n#@C   X#\n########", "RR")
        XCTAssertEqual(s.gelaende(Punkt(2, 1)), .grube)
        var s2 = s
        XCTAssertTrue(s2.bewege(.links).isEmpty, "in die Grube kann man nicht laufen")
    }

    func testBlitzSprengtFels() throws {
        XCTAssertEqual(try spiele("########\n#@S Z X#\n########", "R").zuege, 0, "ohne Blitz geht nichts")
        let s = try spiele("########\n#@Z S X#\n########", "RRR")
        XCTAssertEqual(s.zustand.spieler, Punkt(3, 1), "Pixi bleibt beim Sprengen stehen")
        XCTAssertEqual(s.gelaende(Punkt(4, 1)), .boden)
        XCTAssertTrue(try spiele("########\n#@Z S X#\n########", "RRRRRR").gewonnen)
    }

    func testTippZeigtSchiebeziel() throws {
        let l = try level("########\n#@  KOX#\n########")
        let s = Zustand(level: l)
        let weg = try XCTUnwrap(Tipp.weg(l, ab: s))
        let a = try XCTUnwrap(Tipp.anzeige(l, ab: s, weg: weg))
        XCTAssertEqual(a.objekt, Punkt(4, 1))
        XCTAssertEqual(a.ziel, Punkt(5, 1))
        XCTAssertEqual(a.laufweg, [Punkt(2, 1), Punkt(3, 1)])
    }

    func testTippNutztMusterloesung() throws {
        let l = try Level(name: "Muster", zeilen: ["#######", "#@ A X#", "#######"], optimal: 4, loesung: "RRRR")
        var s = Zustand(level: l)
        XCTAssertEqual(Tipp.weg(l, ab: s, grenze: 1)?.count, 4, "Start liegt auf der Musterlösung")
        s = Regeln.zug(l, s, .rechts)!.0
        XCTAssertEqual(Tipp.weg(l, ab: s, grenze: 1)?.count, 3)
    }

    func testZwischenstandProtokoll() throws {
        var s = Spiel(level: try level("#########\n#@  K O #\n#&     X#\n#########"))
        s.bewege(.rechts)
        s.bewege(.rechts, figur: 1)
        s.bewege(.rechts)
        s.rueckgaengig()
        XCTAssertEqual(s.protokollText, "Rr")
        var neu = Spiel(level: s.level)
        XCTAssertTrue(neu.spieleNach(s.protokollText))
        XCTAssertEqual(neu.zustand, s.zustand)
        XCTAssertEqual(neu.zuege, 2)
    }

    func testKaeferLaeuftUndDrehtUm() throws {
        var s = Spiel(level: try level("#########\n#@  Q  #X\n#      ##\n#########"))
        s.bewege(.runter)
        XCTAssertEqual(s.zustand.kaefer.first?.pos, Punkt(5, 1))
        s.bewege(.rechts)
        XCTAssertEqual(s.zustand.kaefer.first?.pos, Punkt(6, 1))
        let e = s.bewege(.rechts)
        XCTAssertEqual(s.zustand.kaefer.first?.pos, Punkt(6, 1), "Mauer: dreht um und bleibt stehen")
        XCTAssertTrue(e.contains(.kaeferDreht(id: 0, richtung: .links)))
        s.bewege(.rechts)
        XCTAssertEqual(s.zustand.kaefer.first?.pos, Punkt(5, 1))
    }

    func testKaeferBlockiertUndDrueckPlatte() throws {
        // Käfer pendelt über die Druckplatte: das Tor ist nur offen, wenn er draufsteht
        let l = try level("#########\n#@  D  X#\n#  WP   #\n#  # #  #\n#########")
        var s = Zustand(level: l)
        XCTAssertFalse(Regeln.torOffen(l, s, Punkt(4, 1)))
        s = Regeln.zug(l, s, .runter)!.0  // Käfer W läuft nach unten
        s = Regeln.zug(l, s, .hoch)!.0
        XCTAssertNotNil(Loeser.loese(l))
        // in den Käfer hineinlaufen geht nicht
        let l2 = try level("######\n#@QX #\n######")
        XCTAssertNil(Regeln.zug(l2, Zustand(level: l2), .rechts))
    }
}
