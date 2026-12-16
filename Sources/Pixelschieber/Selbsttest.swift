import AppKit
import SchiebeKern

/// Prüft Grafik und Klang ohne Fenster (läuft auch in GitHub Actions):
/// rendert jedes Bild als PNG, ein ganzes Level als Vorschau, schreibt alle Klänge als WAV
/// und lädt sie in AVAudioPlayer. Rückgabe: alles in Ordnung?
@MainActor
enum Selbsttest {
    static func laufe(ordner: URL) -> Bool {
        var fehler: [String] = []
        let fm = FileManager.default
        let grafikOrdner = ordner.appendingPathComponent("grafik")
        let klangOrdner = ordner.appendingPathComponent("klang")
        do {
            try fm.createDirectory(at: grafikOrdner, withIntermediateDirectories: true)
            try fm.createDirectory(at: klangOrdner, withIntermediateDirectories: true)
        } catch {
            print("Ordner lässt sich nicht anlegen: \(error)")
            return false
        }

        // Grafik
        fehler += Grafik.pruefe()
        for name in Grafik.bilder.keys.sorted() {
            guard let bild = Grafik.bild(name), let png = png(bild) else {
                fehler.append("Bild „\(name)“ lässt sich nicht rendern")
                continue
            }
            try? png.write(to: grafikOrdner.appendingPathComponent("\(name).png"))
        }
        if let erstes = EingebauteLevel.zuZweit.first, let bild = levelBild(erstes), let png = png(bild) {
            try? png.write(to: ordner.appendingPathComponent("zuZweit1.png"))
        }
        for nummer in [1, 26, 61, 80] where nummer <= EingebauteLevel.alle.count {
            let thema = Thema.fuer(index: nummer - 1, in: EingebauteLevel.kapitel)
            if let bild = levelBild(EingebauteLevel.alle[nummer - 1], thema: thema), let png = png(bild) {
                try? png.write(to: ordner.appendingPathComponent("level\(nummer).png"))
            } else {
                fehler.append("Level \(nummer) lässt sich nicht rendern")
            }
        }
        if let symbol = Grafik.symbolPNG(kante: 256) {
            try? symbol.write(to: ordner.appendingPathComponent("symbol.png"))
        }
        print("Grafik: \(Grafik.bilder.count) Bilder gerendert")

        // Klang
        for e in Klang.Effekt.allCases {
            let werte = Klang.synthetisiere(Klang.teile(e, variante: 0), rate: Klang.rate)
            if werte.allSatisfy({ abs($0) < 0.01 }) { fehler.append("Klang „\(e.rawValue)“ ist stumm") }
            try? Klang.wav(werte, rate: Klang.rate).write(to: klangOrdner.appendingPathComponent("\(e.rawValue).wav"))
        }
        let musik = Klang.musikProben()
        print("Musik: \(String(format: "%.1f", Double(musik.count) / Klang.musikRate)) Sekunden")
        try? Klang.wav(musik, rate: Klang.musikRate).write(to: klangOrdner.appendingPathComponent("musik.wav"))
        fehler += Klang.shared.pruefeAlles()
        print("Klang: \(Klang.Effekt.allCases.count) Geräusche + Musik erzeugt und geladen")

        for f in fehler { print("FEHLER: \(f)") }
        print(fehler.isEmpty ? "Selbsttest bestanden" : "Selbsttest: \(fehler.count) Fehler")
        return fehler.isEmpty
    }

    private static func png(_ bild: CGImage) -> Data? {
        NSBitmapImageRep(cgImage: bild).representation(using: .png, properties: [:])
    }

    /// Ein Level so zusammengesetzt wie in der SpielSzene (ohne Animationen).
    private static func levelBild(_ level: Level, thema: Thema = .sommergarten) -> CGImage? {
        let feld = 64
        guard let ctx = CGContext(data: nil, width: level.breite * feld, height: level.hoehe * feld, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: Grafik.farbraum,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        let spiel = Spiel(level: level)
        func male(_ name: String, _ p: Punkt, drehung: CGFloat = 0) {
            guard let bild = Grafik.bild(name, pixel: feld) else { return }
            let x: Int = p.x * feld
            let y: Int = (level.hoehe - 1 - p.y) * feld
            let r = CGRect(x: x, y: y, width: feld, height: feld)
            ctx.saveGState()
            ctx.translateBy(x: r.midX, y: r.midY)
            ctx.rotate(by: drehung)
            let halb: Int = feld / 2
            ctx.draw(bild, in: CGRect(x: -halb, y: -halb, width: feld, height: feld))
            ctx.restoreGState()
        }
        for p in level.alleFelder {
            let g = level.gelaende(p)
            if g == .wand {
                male(thema.wand(front: level.gelaende(Punkt(p.x, p.y + 1)) != .wand), p)
                continue
            }
            male(thema.boden(p), p)
            if level.gelaende(Punkt(p.x, p.y - 1)) == .wand { male(thema.schatten, p) }
            switch g {
            case .ausgang: male(spiel.ausgangOffen ? "portal1" : "ausgangZu", p)
            case .loch(.rot): male("lochRot", p)
            case .loch(.blau): male("lochBlau", p)
            case .grube: male("grube", p)
            case .tuer: male("tuer", p)
            case .einbahn(let r): male("pfeil", p, drehung: Grafik.drehung(r))
            case .tunnel(let n): male(Grafik.tunnelName(n), p)
            case .farbtopf: male("farbtopf", p)
            default: break
            }
        }
        for p in level.startSchluessel { male("schluessel", p) }
        for o in level.startObjekte {
            male("objektSchatten", o.pos)
            switch o.art {
            case .kiste: male("kiste", o.pos)
            case .kugel(.rot): male("kugelRot", o.pos)
            case .kugel(.blau): male("kugelBlau", o.pos)
            }
        }
        for (f, p) in level.starts.enumerated() { male(f == 0 ? "pixiVorne1" : "pixaVorne1", p) }
        return ctx.makeImage()
    }
}
