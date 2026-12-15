import AppKit
import SchiebeKern
import SpriteKit

/// Alle Grafiken als 16×16-Pixelbilder, direkt im Code gezeichnet (keine Bilddateien nötig).
/// Jedes Zeichen ist ein Pixel; "." ist durchsichtig.
enum PixelKunst {
    static let groesse = 16

    /// Eigene 18-Farben-Palette (16 Grundfarben + Braun und Dunkelbraun).
    static let palette: [Character: UInt32] = [
        "k": 0x1A1C2C, // fast schwarz (Umrisse)
        "p": 0x5D275D, // lila
        "r": 0xB13E53, // rot
        "o": 0xEF7D57, // orange
        "y": 0xFFCD75, // gelb
        "g": 0xA7F070, // hellgrün
        "G": 0x38B764, // grün
        "t": 0x257179, // petrol
        "n": 0x29366F, // dunkelblau
        "b": 0x3B5DC9, // blau
        "c": 0x41A6F6, // hellblau
        "a": 0x73EFF7, // türkis
        "w": 0xF4F4F4, // weiß
        "s": 0x94B0C2, // hellgrau
        "S": 0x566C86, // grau
        "d": 0x333C57, // dunkelgrau
        "m": 0x8B5A2B, // braun
        "M": 0x5C3A1E, // dunkelbraun
    ]

    static func farbe(_ c: Character) -> NSColor {
        let v = palette[c] ?? 0
        return NSColor(
            srgbRed: CGFloat((v >> 16) & 0xFF) / 255,
            green: CGFloat((v >> 8) & 0xFF) / 255,
            blue: CGFloat(v & 0xFF) / 255,
            alpha: 1)
    }

    // MARK: - Spielfeld

    /// Bodenplatten in drei Varianten, damit die Fläche nicht wie gekachelt aussieht.
    static let boden1 = [
        "dddddddddddddddn",
        "dddddddddddddddn",
        "ddSddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddSdddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddSdddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddddSdn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "nnnnnnnnnnnnnnnn",
    ]

    static let boden2 = [
        "dddddddddddddddn",
        "dddddddddSdddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dSdddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "ddddddddSddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddSdddddddddddn",
        "dddddddddddddddn",
        "ddddddddddSddddn",
        "dddddddddddddddn",
        "nnnnnnnnnnnnnnnn",
    ]

    static let boden3 = [
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddSSddddddddn",
        "ddddddSddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "ddddddddddddSddn",
        "dddddddddddddddn",
        "dSdddddddddddddn",
        "dddddddddddddddn",
        "dddddddddddddddn",
        "dddddddSdddddddn",
        "dddddddddddddddn",
        "nnnnnnnnnnnnnnnn",
    ]

    /// Schatten auf dem Boden direkt unter einer Wand (wird über den Boden gelegt).
    static let schatten = [
        "nnnnnnnnnnnnnnnn",
        "nnnnnnnnnnnnnnnn",
        "n.n.n.n.n.n.n.n.",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
    ]

    static let wand = [
        "ssssssskssssssss",
        "wsssssSkwsssssSk",
        "SSSSSSSkSSSSSSSk",
        "kkkkkkkkkkkkkkkk",
        "ssskssssssskssss",
        "SsSkwsssssSkwsSS",
        "SSSkSSSSSSSkSSSS",
        "kkkkkkkkkkkkkkkk",
        "ssssssskssssssss",
        "wsssssSkwsssssSk",
        "SSSSSSSkSSSSSSSk",
        "kkkkkkkkkkkkkkkk",
        "ssskssssssskssss",
        "SsSkwsssssSkwsSS",
        "SSSkSSSSSSSkSSSS",
        "kkkkkkkkkkkkkkkk",
    ]

    /// Wand mit dunkler Vorderkante – für Wände, unter denen Boden liegt.
    static let wandFront = [
        "ssssssskssssssss",
        "wsssssSkwsssssSk",
        "SSSSSSSkSSSSSSSk",
        "kkkkkkkkkkkkkkkk",
        "ssskssssssskssss",
        "SsSkwsssssSkwsSS",
        "SSSkSSSSSSSkSSSS",
        "kkkkkkkkkkkkkkkk",
        "ssssssskssssssss",
        "SSSSSSSkSSSSSSSk",
        "SSSSSSSkSSSSSSSk",
        "kkkkkkkkkkkkkkkk",
        "dddkdddddddkdddd",
        "dddkdddddddkdddd",
        "nnnknnnnnnnknnnn",
        "kkkkkkkkkkkkkkkk",
    ]

    static let kiste = [
        ".kkkkkkkkkkkkkk.",
        "kyoooooooooooomk",
        "kommmmmmmmmmmmMk",
        "kmkkkkkkkkkkkkMk",
        "kmkoMmmmmmmMokMk",
        "kmkmoMmmmmMmmkMk",
        "kmkmmoMmmMmmmkMk",
        "kmkmmmoMMmmmmkMk",
        "kmkmmmMoMmmmmkMk",
        "kmkmmMmmoMmmmkMk",
        "kmkmMmmmmoMmmkMk",
        "kmkoMmmmmmoMokMk",
        "kmkkkkkkkkkkkkMk",
        "kmMMMMMMMMMMMMMk",
        "kMMMMMMMMMMMMMMk",
        ".kkkkkkkkkkkkkk.",
    ]

    /// X = Grundfarbe, Y = hell, Z = dunkel (wird je Farbe ersetzt)
    static let kugel = [
        "................",
        "................",
        ".....kkkkkk.....",
        "....kXXXXXXk....",
        "...kYwwXXXXXk...",
        "..kYwwYXXXXXZk..",
        "..kYwYXXXXXXZk..",
        "..kXYXXXXXXXZk..",
        "..kXXXXXXXXXZk..",
        "..kXXXXXXXXZZk..",
        "..kZXXXXXXZZZk..",
        "...kZZXXZZZZk...",
        "....kZZZZZZk....",
        ".....kkkkkk.....",
        "................",
        "................",
    ]

    /// Schatten unter Kisten und Kugeln.
    static let objektSchatten = [
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "................",
        "...nnnnnnnnnn...",
        ".....nnnnnn.....",
        "................",
    ]

    /// X = Grundfarbe, Y = hell, Z = dunkel (wird je Farbe ersetzt)
    static let loch = [
        "................",
        "....kkkkkkkk....",
        "...kYXXXXXXYk...",
        "..kXZZZZZZZZXk..",
        "..kXZkkkkkkZXk..",
        "..kXkkkkkkkkXk..",
        "..kXkkkkkkkkXk..",
        "..kXkkkkkkkkXk..",
        "..kXkkkkkkkkXk..",
        "..kXkkkkkkkkXk..",
        "..kXkkkkkkkkXk..",
        "..kXZkkkkkkZXk..",
        "..kXZZZZZZZZXk..",
        "...kYXXXXXXYk...",
        "....kkkkkkkk....",
        "................",
    ]

    static let grube = [
        "................",
        ".kkkkkkkkkkkkkk.",
        ".kSSSSSSSSSSSSk.",
        ".kSkkkkkkkkkkdk.",
        ".kSknnnnnnnnkdk.",
        ".kSknkkkkkkkkdk.",
        ".kSknkkkkkkkkdk.",
        ".kSknkkkkkkkkdk.",
        ".kSknkkkkkkkkdk.",
        ".kSknkkkkkkkkdk.",
        ".kSknkkkkkkkkdk.",
        ".kSkkkkkkkkkkdk.",
        ".kSkkkkkkkkkkdk.",
        ".kddddddddddddk.",
        ".kkkkkkkkkkkkkk.",
        "................",
    ]

    static let schluessel = [
        "................",
        "................",
        "................",
        "...kkkk.........",
        "..kwyyyk........",
        ".kwykkyok.......",
        ".kyk..kokkkkkkk.",
        ".kyk..kyyyyyyyok",
        ".koykkyokkokkok.",
        "..kooook.kok.kk.",
        "...kkkk...k.....",
        "................",
        "................",
        "................",
        "................",
        "................",
    ]

    static let tuer = [
        "kkkkkkkkkkkkkkkk",
        "kmmmmmmmmmmmmmMk",
        "kmkkkkkkkkkkkkMk",
        "kmkmmMkmmMkmmkMk",
        "kmkmmMkmmMkmmkMk",
        "kmkmmMkmmMkmmkMk",
        "kmkmmMkyykkmmkMk",
        "kmkmmMkyykkmmkMk",
        "kmkmmMkkykmmmkMk",
        "kmkmmMkkykmmmkMk",
        "kmkmmMkmmMkmmkMk",
        "kmkmmMkmmMkmmkMk",
        "kmkmmMkmmMkmmkMk",
        "kmkkkkkkkkkkkkMk",
        "kMMMMMMMMMMMMMMk",
        "kkkkkkkkkkkkkkkk",
    ]

    static let ausgangZu = [
        "....kkkkkkkk....",
        "...kppppppppk...",
        "..kpprrrrrrppk..",
        ".kprkkkkkkkkrpk.",
        ".kprknSnSnSkrpk.",
        ".kpkSnSnSnSnkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpkSnSnSnSnkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpkSnSnSnSnkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpkSnSnSnSnkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpkkkkkkkkkkpk.",
        ".kppppppppppppk.",
        ".kkkkkkkkkkkkkk.",
    ]

    /// Offener Ausgang: wirbelndes Portal (3 Bilder).
    static let portal1 = [
        "....kkkkkkkk....",
        "...kppppppppk...",
        "..kppggggggppk..",
        ".kpgkkkkkkkkgpk.",
        ".kpkaacwaacakpk.",
        ".kpkawacaacckpk.",
        ".kpkacwaawackpk.",
        ".kpkcawaacwakpk.",
        ".kpkccaawacakpk.",
        ".kpkacaacwaakpk.",
        ".kpkwaacawaakpk.",
        ".kpkcaaccaawkpk.",
        ".kpkaawacaackpk.",
        ".kpkkkkkkkkkkpk.",
        ".kppppppppppppk.",
        ".kkkkkkkkkkkkkk.",
    ]

    static let portal2 = [
        "....kkkkkkkk....",
        "...kppppppppk...",
        "..kppggggggppk..",
        ".kpgkkkkkkkkgpk.",
        ".kpkaawacaackpk.",
        ".kpkaacwaawakpk.",
        ".kpkacawaacwkpk.",
        ".kpkaccaawackpk.",
        ".kpkwacaacwakpk.",
        ".kpkcwaacawakpk.",
        ".kpkacaaccaakpk.",
        ".kpkwaawacaakpk.",
        ".kpkwaacwaackpk.",
        ".kpkkkkkkkkkkpk.",
        ".kppppppppppppk.",
        ".kkkkkkkkkkkkkk.",
    ]

    static let portal3 = [
        "....kkkkkkkk....",
        "...kppppppppk...",
        "..kppggggggppk..",
        ".kpgkkkkkkkkgpk.",
        ".kpkcaacwaawkpk.",
        ".kpkaacawaackpk.",
        ".kpkaaccaawakpk.",
        ".kpkawacaacwkpk.",
        ".kpkacwaacawkpk.",
        ".kpkwacaaccakpk.",
        ".kpkcwaawacakpk.",
        ".kpkawaacwaakpk.",
        ".kpkcaawacaakpk.",
        ".kpkkkkkkkkkkpk.",
        ".kppppppppppppk.",
        ".kkkkkkkkkkkkkk.",
    ]

    static var ausgangOffen: [String] { portal1 }

    /// Zeigt nach rechts; die anderen Richtungen werden gedreht.
    static let pfeil = [
        "................",
        "................",
        "........k.......",
        "........kk......",
        "........kyk.....",
        "........kyyk....",
        "..kkkkkkkyyok...",
        "..kyyyyyyyyyok..",
        "..koooooooooMk..",
        "..kkkkkkkooMk...",
        "........koMk....",
        "........kMk.....",
        "........kk......",
        "........k.......",
        "................",
        "................",
    ]

    // MARK: - Pixi

    /// Die Spielfigur „Pixi“, ein kleiner Roboter. Blick nach unten, zwei Laufbilder.
    static let pixiVorne1 = [
        ".......kk.......",
        "......kyok......",
        ".......kk.......",
        "....kkkSkkkk....",
        "...kwwwssssSk...",
        "..kwwsssssssSk..",
        "..kwkkkkkkkkSk..",
        "..kskawkkawkSk..",
        "..kskaakkaakSk..",
        "..kSskkkkkksSk..",
        "...kSSSSSSSSk...",
        "..kkGgggggGGkk..",
        ".kgkGgyyGGGGkGk.",
        ".kkkGGyyGGGtkkk.",
        "...kktGkkGtkk...",
        "...kkkk..kkkk...",
    ]

    static let pixiVorne2 = [
        "................",
        ".......kk.......",
        "......kyok......",
        "....kkkkkkkk....",
        "...kwwwssssSk...",
        "..kwwsssssssSk..",
        "..kwkkkkkkkkSk..",
        "..kskawkkawkSk..",
        "..kskaakkaakSk..",
        "..kSskkkkkksSk..",
        "...kSSSSSSSSk...",
        "..kkGgggggGGkk..",
        ".kgkGgyyGGGGkGk.",
        ".kkkGGyyGGGtkkk.",
        "...kktGkkGtkk...",
        "...kkkk.........",
    ]

    static let pixiBlinzeln = [
        ".......kk.......",
        "......kyok......",
        ".......kk.......",
        "....kkkSkkkk....",
        "...kwwwssssSk...",
        "..kwwsssssssSk..",
        "..kwkkkkkkkkSk..",
        "..kskkkkkkkkSk..",
        "..kskaakkaakSk..",
        "..kSskkkkkksSk..",
        "...kSSSSSSSSk...",
        "..kkGgggggGGkk..",
        ".kgkGgyyGGGGkGk.",
        ".kkkGGyyGGGtkkk.",
        "...kktGkkGtkk...",
        "...kkkk..kkkk...",
    ]

    /// Blick nach oben (Rücken mit Akku-Anzeige).
    static let pixiHinten1 = [
        ".......kk.......",
        "......kyok......",
        ".......kk.......",
        "....kkkSkkkk....",
        "...kwwwssssSk...",
        "..kwwsssssssSk..",
        "..kwssssssssSk..",
        "..kssSSSSSSsSk..",
        "..kssSkkkkSsSk..",
        "..kSsSSSSSSsSk..",
        "...kSSSSSSSSk...",
        "..kkGGGGGGGGkk..",
        ".kgkGtttttGGkGk.",
        ".kkkGtrrotGtkkk.",
        "...kktGkkGtkk...",
        "...kkkk..kkkk...",
    ]

    static let pixiHinten2 = [
        "................",
        ".......kk.......",
        "......kyok......",
        "....kkkkkkkk....",
        "...kwwwssssSk...",
        "..kwwsssssssSk..",
        "..kwssssssssSk..",
        "..kssSSSSSSsSk..",
        "..kssSkkkkSsSk..",
        "..kSsSSSSSSsSk..",
        "...kSSSSSSSSk...",
        "..kkGGGGGGGGkk..",
        ".kgkGtttttGGkGk.",
        ".kkkGtrrotGtkkk.",
        "...kktGkkGtkk...",
        ".........kkkk...",
    ]

    /// Blick nach rechts; nach links wird gespiegelt.
    static let pixiSeite1 = [
        "......kk........",
        ".....kyok.......",
        "......kk........",
        "....kkkSkkkk....",
        "...kwwwsssssk...",
        "..kwwssssssssk..",
        "..kwsssskkkkkk..",
        "..ksssskawkawk..",
        "..ksssskaakaak..",
        "..kSsssskkkkkk..",
        "...kSSSSSSSSk...",
        "...kkGgggGGkk...",
        "...kGkgyyGGk....",
        "...kGkGyyGtk....",
        "...kktGkkGtk....",
        "...kkkk.kkkk....",
    ]

    static let pixiSeite2 = [
        "................",
        "......kk........",
        ".....kyok.......",
        "....kkkkkkkk....",
        "...kwwwsssssk...",
        "..kwwssssssssk..",
        "..kwsssskkkkkk..",
        "..ksssskawkawk..",
        "..ksssskaakaak..",
        "..kSsssskkkkkk..",
        "...kSSSSSSSSk...",
        "...kkGgggGGkk...",
        "...kGkgyyGGk....",
        "...kGkGyyGtk....",
        "....ktGkGtk.....",
        "....kkkkkkk.....",
    ]

    /// Standardbild (Titel, Anleitung, Programmsymbol)
    static var spieler: [String] { pixiVorne1 }

    // MARK: - Umwandlung

    static func ersetze(_ bild: [String], _ tausch: [Character: Character]) -> [String] {
        bild.map { String($0.map { tausch[$0] ?? $0 }) }
    }

    static func farbTausch(_ f: Farbe) -> [Character: Character] {
        switch f {
        case .rot: return ["X": "r", "Y": "o", "Z": "p"]
        case .blau: return ["X": "b", "Y": "c", "Z": "n"]
        }
    }

    /// Dreht ein Bild im Uhrzeigersinn (vierteldrehungen-mal).
    static func drehe(_ bild: [String], vierteldrehungen: Int) -> [String] {
        var g = bild.map(Array.init)
        for _ in 0..<(vierteldrehungen % 4) {
            let n = g.count
            var neu = g
            for y in 0..<n {
                for x in 0..<n {
                    neu[x][n - 1 - y] = g[y][x]
                }
            }
            g = neu
        }
        return g.map { String($0) }
    }

    static func cgBild(_ bild: [String]) -> CGImage {
        let n = groesse
        var pixel = [UInt8](repeating: 0, count: n * n * 4)
        for (y, zeile) in bild.enumerated() where y < n {
            for (x, c) in zeile.enumerated() where x < n {
                guard c != ".", let v = palette[c] else { continue }
                let i = (y * n + x) * 4
                pixel[i] = UInt8((v >> 16) & 0xFF)
                pixel[i + 1] = UInt8((v >> 8) & 0xFF)
                pixel[i + 2] = UInt8(v & 0xFF)
                pixel[i + 3] = 255
            }
        }
        let daten = CFDataCreate(nil, pixel, pixel.count)!
        let anbieter = CGDataProvider(data: daten)!
        return CGImage(
            width: n, height: n, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: n * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: anbieter, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }

    private static var cache: [String: SKTexture] = [:]

    static func textur(_ name: String, _ bild: @autoclosure () -> [String]) -> SKTexture {
        if let t = cache[name] { return t }
        let t = SKTexture(cgImage: cgBild(bild()))
        t.filteringMode = .nearest
        cache[name] = t
        return t
    }

    static func nsBild(_ bild: [String], skala: Int = 4) -> NSImage {
        NSImage(cgImage: cgBild(bild), size: NSSize(width: groesse * skala, height: groesse * skala))
    }

    /// Programmsymbol: Spielfigur auf dunkler, abgerundeter Fläche, pixelgenau vergrößert.
    static func symbolPNG(kante: Int = 1024) -> Data? {
        guard let ctx = CGContext(
            data: nil, width: kante, height: kante, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        let k = CGFloat(kante)
        let rand = k * 0.1
        let flaeche = CGRect(x: rand, y: rand, width: k - 2 * rand, height: k - 2 * rand)
        ctx.addPath(CGPath(roundedRect: flaeche, cornerWidth: k * 0.18, cornerHeight: k * 0.18, transform: nil))
        ctx.setFillColor(farbe("n").cgColor)
        ctx.fillPath()
        ctx.interpolationQuality = .none
        let figur = flaeche.insetBy(dx: flaeche.width * 0.12, dy: flaeche.height * 0.12)
        ctx.draw(cgBild(spieler), in: figur)
        guard let bild = ctx.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: bild).representation(using: .png, properties: [:])
    }

    // MARK: - Zuordnung Spielelement → Textur

    static func textur(fuer g: Gelaende, ausgangOffen offen: Bool) -> SKTexture? {
        switch g {
        case .boden: return nil
        case .wand: return textur("wand", wand)
        case .ausgang: return offen ? portalTexturen[0] : textur("ausgangZu", ausgangZu)
        case .loch(let f): return textur("loch\(f)", ersetze(loch, farbTausch(f)))
        case .grube: return textur("grube", grube)
        case .tuer: return textur("tuer", tuer)
        case .einbahn(let r): return textur("pfeil\(r)", drehe(pfeil, vierteldrehungen: drehungen(r)))
        }
    }

    static func drehungen(_ r: Richtung) -> Int {
        switch r {
        case .rechts: return 0
        case .runter: return 1
        case .links: return 2
        case .hoch: return 3
        }
    }

    static func textur(fuer art: ObjektArt) -> SKTexture {
        switch art {
        case .kiste: return textur("kiste", kiste)
        case .kugel(let f): return textur("kugel\(f)", ersetze(kugel, farbTausch(f)))
        }
    }

    /// Eine der drei Bodenvarianten, fest je Feld (sieht zufällig aus, flackert aber nicht).
    static func bodenTextur(_ p: Punkt) -> SKTexture {
        switch (p.x * 7 + p.y * 13) % 3 {
        case 0: return textur("boden1", boden1)
        case 1: return textur("boden2", boden2)
        default: return textur("boden3", boden3)
        }
    }

    static func wandTextur(front: Bool) -> SKTexture {
        front ? textur("wandFront", wandFront) : textur("wand", wand)
    }

    static var portalTexturen: [SKTexture] {
        [textur("portal1", portal1), textur("portal2", portal2), textur("portal3", portal3)]
    }

    /// Zwei Laufbilder je Blickrichtung (links = rechts gespiegelt).
    static func spielerTexturen(_ r: Richtung) -> [SKTexture] {
        switch r {
        case .runter: return [textur("pixiVorne1", pixiVorne1), textur("pixiVorne2", pixiVorne2)]
        case .hoch: return [textur("pixiHinten1", pixiHinten1), textur("pixiHinten2", pixiHinten2)]
        case .links, .rechts: return [textur("pixiSeite1", pixiSeite1), textur("pixiSeite2", pixiSeite2)]
        }
    }

    /// Farben für Pixel-Funken je Objekt.
    static func funkenFarben(_ art: ObjektArt) -> [Character] {
        switch art {
        case .kiste: return ["m", "M", "o"]
        case .kugel(.rot): return ["r", "o", "p"]
        case .kugel(.blau): return ["b", "c", "n"]
        }
    }

    static var schattenTextur: SKTexture { textur("schatten", schatten) }
    static var objektSchattenTextur: SKTexture { textur("objektSchatten", objektSchatten) }
    static var blinzelTextur: SKTexture { textur("pixiBlinzeln", pixiBlinzeln) }
    static var schluesselTextur: SKTexture { textur("schluessel", schluessel) }
}
