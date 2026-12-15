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

    // MARK: - Bilder

    static let boden = [
        "dddddddndddddddn",
        "dSdddddndddddSdn",
        "dddddddndddddddn",
        "ddddSddndddddddn",
        "dddddddndSdddddn",
        "dddddddndddddddn",
        "dddddddndddddddn",
        "nnnnnnnnnnnnnnnn",
        "dddddddndddddddn",
        "ddSddddnddddSddn",
        "dddddddndddddddn",
        "dddddSdndddddddn",
        "dddddddnddSddddn",
        "dSdddddndddddddn",
        "dddddddndddddddn",
        "nnnnnnnnnnnnnnnn",
    ]

    static let wand = [
        "sssssssksssssssk",
        "SSSSSSSkSSSSSSSk",
        "SSSSSSSkSSSSSSSk",
        "kkkkkkkkkkkkkkkk",
        "ssskssssssskssss",
        "SSSkSSSSSSSkSSSS",
        "SSSkSSSSSSSkSSSS",
        "kkkkkkkkkkkkkkkk",
        "sssssssksssssssk",
        "SSSSSSSkSSSSSSSk",
        "SSSSSSSkSSSSSSSk",
        "kkkkkkkkkkkkkkkk",
        "ssskssssssskssss",
        "SSSkSSSSSSSkSSSS",
        "SSSkSSSSSSSkSSSS",
        "kkkkkkkkkkkkkkkk",
    ]

    static let kiste = [
        ".kkkkkkkkkkkkkk.",
        "koooooooooooooMk",
        "komkkkkkkkkkkmMk",
        "komkmMMMMMMmkmMk",
        "komkMmMMMMmMkmMk",
        "komkMMmMMmMMkmMk",
        "komkMMMmmMMMkmMk",
        "komkMMMmmMMMkmMk",
        "komkMMmMMmMMkmMk",
        "komkMmMMMMmMkmMk",
        "komkmMMMMMMmkmMk",
        "komkkkkkkkkkkmMk",
        "kommmmmmmmmmmmMk",
        "koMMMMMMMMMMMMMk",
        "kMMMMMMMMMMMMMMk",
        ".kkkkkkkkkkkkkk.",
    ]

    /// X = Grundfarbe, Y = hell, Z = dunkel (wird je Farbe ersetzt)
    static let kugel = [
        "................",
        "................",
        ".....kkkkkk.....",
        "....kXXXXXXk....",
        "...kXwwXXXXXk...",
        "..kXwwXXXXXXZk..",
        "..kXwXXXXXXXZk..",
        "..kXXXXXXXXXZk..",
        "..kXXXXXXXXXZk..",
        "..kXXXXXXXXZZk..",
        "..kZXXXXXXZZZk..",
        "...kZZXXZZZZk...",
        "....kZZZZZZk....",
        ".....kkkkkk.....",
        "................",
        "................",
    ]

    static let loch = [
        "................",
        "................",
        "....YXXXXXXY....",
        "...XZZZZZZZZX...",
        "..XZkkkkkkkkZX..",
        "..XZkkkkkkkkZX..",
        "..XZkkkkkkkkZX..",
        "..XZkkkkkkkkZX..",
        "..XZkkkkkkkkZX..",
        "..XZkkkkkkkkZX..",
        "..XZkkkkkkkkZX..",
        "..XZkkkkkkkkZX..",
        "...XZZZZZZZZX...",
        "....YXXXXXXY....",
        "................",
        "................",
    ]

    static let grube = [
        "................",
        "..kkkkkkkkkkkk..",
        ".kkkkkkkkkkkkkk.",
        ".knnnnnnnnnnnnk.",
        ".knkkkkkkkkkknk.",
        ".knkkkkkkkkkknk.",
        ".knkkkkkkkkkknk.",
        ".knkkkkkkkkkknk.",
        ".knkkkkkkkkkknk.",
        ".knkkkkkkkkkknk.",
        ".knkkkkkkkkkknk.",
        ".knkkkkkkkkkknk.",
        ".knkkkkkkkkkknk.",
        ".kkkkkkkkkkkkkk.",
        "..kkkkkkkkkkkk..",
        "................",
    ]

    static let schluessel = [
        "................",
        "................",
        "................",
        "...kkkk.........",
        "..kyyyyk........",
        ".kyykkyyk.......",
        ".kyk..kykkkkkkk.",
        ".kyk..kyyyyyyyyk",
        ".kyykkyykkykkyk.",
        "..kyyyyk.kyk.kk.",
        "...kkkk...k.....",
        "................",
        "................",
        "................",
        "................",
        "................",
    ]

    static let tuer = [
        "kkkkkkkkkkkkkkkk",
        "kSSSSSSSSSSSSSSk",
        "kSssssssssssssSk",
        "kSsSSSSSSSSSSsSk",
        "kSsSSSSSSSSSSsSk",
        "kSsSSSSyySSSSsSk",
        "kSsSSSyyyySSSsSk",
        "kSsSSSykkySSSsSk",
        "kSsSSSykkySSSsSk",
        "kSsSSSyyyySSSsSk",
        "kSsSSSSSSSSSSsSk",
        "kSsSSSSSSSSSSsSk",
        "kSsSSSSSSSSSSsSk",
        "kSssssssssssssSk",
        "kSSSSSSSSSSSSSSk",
        "kkkkkkkkkkkkkkkk",
    ]

    static let ausgangZu = [
        "....kkkkkkkk....",
        "...kppppppppk...",
        "..kppkkkkkkppk..",
        ".kppknSnSnSkppk.",
        ".kpknSnSnSnSkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpknSnSnSnSkpk.",
        ".kpkkkkkkkkkkpk.",
        ".kppppppppppppk.",
        ".kkkkkkkkkkkkkk.",
    ]

    static let ausgangOffen = [
        "....kkkkkkkk....",
        "...kppppppppk...",
        "..kppkkkkkkppk..",
        ".kppkaawaaakppk.",
        ".kpkaaaaaacakpk.",
        ".kpkacaaaaaakpk.",
        ".kpkaaaawaaakpk.",
        ".kpkaaaaaaaakpk.",
        ".kpkaawaaacakpk.",
        ".kpkaaaaaaaakpk.",
        ".kpkacaaaaaakpk.",
        ".kpkaaaaawaakpk.",
        ".kpkaaaaaaaakpk.",
        ".kpkkkkkkkkkkpk.",
        ".kppppppppppppk.",
        ".kkkkkkkkkkkkkk.",
    ]

    /// Zeigt nach rechts; die anderen Richtungen werden gedreht.
    static let pfeil = [
        "................",
        "................",
        "................",
        "........k.......",
        "........kk......",
        "........kok.....",
        "..kkkkkkkook....",
        "..kooooooooook..",
        "..kooooooooook..",
        "..kkkkkkkook....",
        "........kok.....",
        "........kk......",
        "........k.......",
        "................",
        "................",
        "................",
    ]

    /// Die Spielfigur „Pixi“, ein kleiner Roboter.
    static let spieler = [
        ".......k........",
        "......kyk.......",
        ".......k........",
        "...kkkkkkkkkk...",
        "..kssssssssssk..",
        "..kskkkkkkkksk..",
        "..kskaawaaaksk..",
        "..kskaaaaaaksk..",
        "..kskkkkkkkksk..",
        "..kssssssssssk..",
        "...kkkkkkkkkk...",
        "..kGGGGGGGGGGk..",
        ".kGkGGGGGGGGkGk.",
        "...kGGGGGGGGk...",
        "...kSSk..kSSk...",
        "...kkkk..kkkk...",
    ]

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
        case .ausgang: return offen ? textur("ausgangOffen", ausgangOffen) : textur("ausgangZu", ausgangZu)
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

    static var bodenTextur: SKTexture { textur("boden", boden) }
    static var schluesselTextur: SKTexture { textur("schluessel", schluessel) }
    static var spielerTextur: SKTexture { textur("spieler", spieler) }
}
