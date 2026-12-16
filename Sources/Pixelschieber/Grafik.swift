import AppKit
import SchiebeKern
import SpriteKit

/// Alle Grafiken, im Code aus Formen gezeichnet (keine Bilddateien) und in hoher Auflösung gerendert.
///
/// Jedes Bild ist 64×64 Einheiten groß (x nach rechts, y nach unten). Befehle, je Zeile einer:
///   rechteck x y breite höhe [r=radius] FÜLLUNG [rand FARBE breite]
///   kreis mx my radius FÜLLUNG [rand …]
///   ellipse mx my rx ry FÜLLUNG [rand …]
///   vieleck x,y x,y x,y … FÜLLUNG [rand …]
///   linie x1 y1 x2 y2 FARBE breite
///   kopie bildname [dx dy]        (zeichnet ein anderes Bild, verschoben)
/// FÜLLUNG: #rrggbb, #rrggbbaa (mit Deckkraft), "a>b" Verlauf von oben nach unten,
///          "a*b" runder Verlauf mit Licht von oben links, "-" keine Füllung.
/// "= name" beginnt ein Bild, ";" leitet einen Kommentar ein.
/// Prüfen und als PNG ansehen: python3 tools/vorschau.py
enum Grafik {
    /// Kantenlänge eines Feldes in Szenen-Einheiten
    static let kante: CGFloat = 64
    /// Gerenderte Pixel je Feld (scharf bis etwa dreifacher Vergrößerung)
    static let aufloesung = 192

    static let beschreibung = #"""
; ---------- Wiese ----------
= wiese
rechteck 0 0 64 64 #6cb84a
ellipse 14 18 9 5 #75c252
ellipse 46 44 11 6 #75c252
ellipse 50 12 7 4 #64ad44
ellipse 20 50 8 4 #64ad44
= halme1
vieleck 9,30 11,22 13,30 #4f9a35
vieleck 12,30 15,24 16,30 #5aa63d
vieleck 41,54 43,46 45,54 #4f9a35
vieleck 44,54 47,48 48,54 #5aa63d
vieleck 50,22 52,15 54,22 #58a33b
= wiese1
kopie wiese
kopie halme1
= wiese2
kopie wiese
vieleck 26,40 28,32 30,40 #4f9a35
vieleck 29,40 32,34 33,40 #5aa63d
vieleck 52,58 54,51 56,58 #58a33b
; Gänseblümchen
kreis 14 14 2.2 #ffffff
kreis 18 14 2.2 #ffffff
kreis 16 12 2.2 #ffffff
kreis 16 16 2.2 #ffffff
kreis 16 14 1.8 #f6c445
= wiese3
kopie wiese
kopie halme1 6 4
; Butterblume
kreis 44 22 2.2 #ffd93b
kreis 48 22 2.2 #ffd93b
kreis 46 20 2.2 #ffd93b
kreis 46 24 2.2 #ffd93b
kreis 46 22 1.6 #e8a317

= wiese4
kopie wiese
vieleck 34,14 36,6 38,14 #4f9a35
vieleck 37,14 40,8 41,14 #5aa63d
vieleck 8,52 10,45 12,52 #58a33b
= wiese5
kopie wiese
kopie halme1 -4 -6
; Kleeblatt
kreis 30 46 2.6 #4f9a35
kreis 34 46 2.6 #4f9a35
kreis 32 43 2.6 #4f9a35

; Schatten der Hecke auf der Wiese
= schatten
rechteck 0 0 64 14 #1d3d1460>#1d3d1400

; ---------- Hecke (Wand) ----------
= hecke
rechteck 0 0 64 64 #2e6b28
kreis 8 10 12 #3b8a33
kreis 30 6 13 #3b8a33
kreis 54 12 13 #3b8a33
kreis 18 30 13 #3b8a33
kreis 44 32 14 #3b8a33
kreis 8 52 12 #3b8a33
kreis 32 56 13 #3b8a33
kreis 58 54 11 #3b8a33
kreis 6 8 6 #4ea443
kreis 28 4 7 #4ea443
kreis 52 9 6 #4ea443
kreis 15 27 7 #4ea443
kreis 41 28 7 #4ea443
kreis 6 49 6 #4ea443
kreis 29 52 7 #4ea443
kreis 56 51 5 #4ea443
kreis 25 22 2 #6cc35c
kreis 48 46 2 #6cc35c
kreis 12 40 1.6 #6cc35c
kreis 40 12 1.6 #6cc35c
= heckeFront
kopie hecke
rechteck 0 50 64 14 #24521f>#1a3b16
kreis 10 50 9 #357d2e
kreis 32 52 10 #357d2e
kreis 54 50 9 #357d2e
kreis 8 47 4 #449938
kreis 30 49 4 #449938
kreis 52 47 4 #449938

; ---------- Kiste ----------
= kiste
rechteck 6 6 52 52 r=4 #c08040>#9a5f2a rand #5a3414 3
rechteck 11 11 42 42 r=2 #b8763a>#94592a rand #6e4219 2
linie 13 14 51 50 #6e4219 6
linie 13 14 51 50 #c98a4b 3
rechteck 6 6 52 6 r=3 #d49a5c
kreis 10 10 1.8 #3a2210
kreis 54 10 1.8 #3a2210
kreis 10 54 1.8 #3a2210
kreis 54 54 1.8 #3a2210

= objektSchatten
ellipse 32 57 22 5 #10300a55

; ---------- Kugeln ----------
= kugelRot
kreis 32 31 21 #ff9a8a*#a8231b rand #5e100c 2.5
ellipse 25 22 7 5 #ffffffb0
kreis 22 20 2 #ffffff
= kugelBlau
kreis 32 31 21 #9ad0ff*#1d54b8 rand #0d2a66 2.5
ellipse 25 22 7 5 #ffffffb0
kreis 22 20 2 #ffffff

; ---------- Löcher ----------
= lochRot
ellipse 32 33 24 20 #e05a48 rand #7a1c14 2
ellipse 32 34 19 15 #1c120c>#3a2416
ellipse 32 30 19 9 #0e0906a0
= lochBlau
ellipse 32 33 24 20 #4a8ee8 rand #163c80 2
ellipse 32 34 19 15 #1c120c>#3a2416
ellipse 32 30 19 9 #0e0906a0

; ---------- Grube ----------
= grube
ellipse 32 33 27 23 #8a6236 rand #5a3c1c 2
ellipse 32 35 21 17 #3c2712>#6b4a28
ellipse 32 29 20 10 #1e140aa0
kreis 12 18 2.5 #a07848
kreis 54 46 2 #a07848
kreis 50 14 1.5 #a07848

; ---------- Schlüssel ----------
= schluessel
kreis 20 32 10 #ffe27a*#c98a12 rand #6e4a08 2
kreis 20 32 4 #6cb84a rand #6e4a08 1.5
rechteck 28 29 28 7 r=2 #ffd54a>#c98a12 rand #6e4a08 1.5
rechteck 42 35 5 8 r=1 #e0a820 rand #6e4a08 1.2
rechteck 50 35 5 6 r=1 #e0a820 rand #6e4a08 1.2
ellipse 17 27 3 2 #ffffffc0

; ---------- Gartentor (Tür) ----------
= tuer
rechteck 4 8 8 54 r=2 #a46a34>#7a4a20 rand #4a2a10 2
rechteck 52 8 8 54 r=2 #a46a34>#7a4a20 rand #4a2a10 2
rechteck 14 14 10 44 r=1 #c88a4c>#9c6430 rand #5a3414 2
rechteck 27 14 10 44 r=1 #c88a4c>#9c6430 rand #5a3414 2
rechteck 40 14 10 44 r=1 #c88a4c>#9c6430 rand #5a3414 2
rechteck 10 20 44 6 r=1 #8c5a2a rand #4a2a10 1.5
rechteck 10 44 44 6 r=1 #8c5a2a rand #4a2a10 1.5
rechteck 24 28 16 14 r=3 #e8c050>#b8861c rand #5a4008 2
kreis 32 33 2.4 #2a1a08
rechteck 31 34 2 5 #2a1a08

; ---------- Ausgang: Holztür im gemauerten Rundbogen ----------
= ausgangRahmen
ellipse 32 60 26 4 #10300a50
kreis 32 25 21 #c8c0b0>#8a8478 rand #4a463e 2
rechteck 11 25 42 34 #b8b0a0>#7a746a rand #4a463e 2
rechteck 12.5 24 39 6 #b8b0a0
; Mauersteine
linie 11 36 17 36 #6a655c 1.2
linie 47 36 53 36 #6a655c 1.2
linie 11 48 17 48 #6a655c 1.2
linie 47 48 53 48 #6a655c 1.2
kreis 32 25 16 #2a1a10
rechteck 16 25 32 34 #2a1a10
= ausgangZu
kopie ausgangRahmen
kreis 32 25 15 #a86a34>#7a4a20
rechteck 17 25 30 33 #a86a34>#7a4a20
linie 24 12 24 57 #5a3414 1.4
linie 32 10 32 57 #5a3414 1.4
linie 40 12 40 57 #5a3414 1.4
rechteck 17 22 30 4 #6a4018
rechteck 17 44 30 4 #6a4018
kreis 42 37 2.6 #ffd54a rand #6e4a08 1
; rote Lampe: noch zu
kreis 32 5.5 3.6 #ffb0a0*#d02a20 rand #5a1008 1
= ausgangLicht
kreis 32 25 16 #fff6d0*#f0a030
rechteck 16 25 32 34 #fff0b8>#f0a030
ellipse 32 58 14 3 #fff6d0c0
; aufgeschwungener Türflügel links
vieleck 16,12 9,16 9,60 16,59 #8a5428 rand #4a2a10 1.2
kreis 11.5 38 1.4 #ffd54a
; grüne Lampe: offen
kreis 32 5.5 3.6 #d8ffc0*#3ab030 rand #1a5a10 1
= portal1
kopie ausgangRahmen
kopie ausgangLicht
kreis 26 30 1.6 #ffffff
kreis 38 42 1.2 #ffffff
= portal2
kopie ausgangRahmen
kopie ausgangLicht
kreis 30 22 1.6 #ffffff
kreis 36 34 1.2 #ffffff
kreis 24 46 1 #ffffff
= portal3
kopie ausgangRahmen
kopie ausgangLicht
kreis 38 26 1.6 #ffffff
kreis 27 38 1.2 #ffffff

; ---------- Einbahnfeld (zeigt nach rechts, wird gedreht) ----------
= pfeil
rechteck 6 6 52 52 r=8 #b8b4a8>#8c887c rand #5a564c 2
vieleck 14,26 34,26 34,16 52,32 34,48 34,38 14,38 #ffd23f rand #8a5a00 2

; ---------- Pixi (ein sonnengelber Ball mit Pflänzchen) ----------
= pixiSpross
linie 32 17 32 9 #3a7a24 2.2
vieleck 32,11 27,5 20,6 24,11 #6cc84a rand #2a6a1e 1.2
vieleck 32,11 37,3 45,4 40,10 #7ad458 rand #2a6a1e 1.2
= pixiBall
kreis 32 37 20 #fff6b0*#f0a418 rand #9a5a08 2.2
ellipse 25 28 6 4 #ffffffb0
= pixiBallGedrueckt
ellipse 32 39 22 18 #fff6b0*#f0a418 rand #9a5a08 2.2
ellipse 25 31 6 3.5 #ffffffb0
= pixiAugen
ellipse 25 35 4.2 5.2 #ffffff rand #5a3408 1
ellipse 39 35 4.2 5.2 #ffffff rand #5a3408 1
kreis 25.6 36.4 2.5 #2a1a10
kreis 39.6 36.4 2.5 #2a1a10
kreis 24.6 35 0.9 #ffffff
kreis 38.6 35 0.9 #ffffff
= pixiMund
ellipse 19.5 42.5 3.4 2.2 #ff7a5a90
ellipse 44.5 42.5 3.4 2.2 #ff7a5a90
vieleck 27,43 37,43 35.5,46.5 32,47.8 28.5,46.5 #8a2a10 rand #5a1a08 0.8
ellipse 32 46.6 2.6 1.2 #ff8a8a
= pixiAugenZu
linie 21.5 36 28.5 36 #2a1a10 1.8
linie 35.5 36 42.5 36 #2a1a10 1.8
= pixiAugenSeite
ellipse 37 35 3.6 5.2 #ffffff rand #5a3408 1
ellipse 47 35 2.8 5 #ffffff rand #5a3408 1
kreis 38.4 36.4 2.3 #2a1a10
kreis 48 36.4 1.9 #2a1a10
kreis 37.6 35 0.8 #ffffff
= pixiMundSeite
ellipse 45 43 2.8 2 #ff7a5a90
vieleck 37,43 45,43 43.5,46 40.5,47 38.5,45.5 #8a2a10 rand #5a1a08 0.8
= pixiSchatten
ellipse 32 58 15 3.5 #10300a50

= pixiVorne1
kopie pixiSchatten
kopie pixiBall
kopie pixiSpross
kopie pixiAugen
kopie pixiMund
= pixiVorne2
kopie pixiSchatten
kopie pixiBallGedrueckt
kopie pixiSpross 0 4
kopie pixiAugen 0 2.5
kopie pixiMund 0 2.5
= pixiBlinzeln
kopie pixiSchatten
kopie pixiBall
kopie pixiSpross
kopie pixiAugenZu
kopie pixiMund
= pixiHinten1
kopie pixiSchatten
kopie pixiBall
kopie pixiSpross
= pixiHinten2
kopie pixiSchatten
kopie pixiBallGedrueckt
kopie pixiSpross 0 4
= pixiSeite1
kopie pixiSchatten
kopie pixiBall
kopie pixiSpross -2 0
kopie pixiAugenSeite
kopie pixiMundSeite
= pixiSeite2
kopie pixiSchatten
kopie pixiBallGedrueckt
kopie pixiSpross -2 4
kopie pixiAugenSeite 0 2.5
kopie pixiMundSeite 0 2.5
; ---------- Pixa (zweite Figur: rosa Ball mit Blümchen) ----------
= pixaBlume
linie 32 17 32 11 #3a7a24 2
kreis 32 5 3.2 #ffffff rand #c0608a 0.8
kreis 27 8.5 3.2 #ffffff rand #c0608a 0.8
kreis 37 8.5 3.2 #ffffff rand #c0608a 0.8
kreis 29 13 3.2 #ffffff rand #c0608a 0.8
kreis 35 13 3.2 #ffffff rand #c0608a 0.8
kreis 32 9.5 2.8 #ffd93b rand #c08a10 0.8
= pixaBall
kreis 32 37 20 #ffe0ec*#e8508a rand #8a1a4a 2.2
ellipse 25 28 6 4 #ffffffb0
= pixaBallGedrueckt
ellipse 32 39 22 18 #ffe0ec*#e8508a rand #8a1a4a 2.2
ellipse 25 31 6 3.5 #ffffffb0
= pixaVorne1
kopie pixiSchatten
kopie pixaBall
kopie pixaBlume
kopie pixiAugen
kopie pixiMund
= pixaVorne2
kopie pixiSchatten
kopie pixaBallGedrueckt
kopie pixaBlume 0 4
kopie pixiAugen 0 2.5
kopie pixiMund 0 2.5
= pixaBlinzeln
kopie pixiSchatten
kopie pixaBall
kopie pixaBlume
kopie pixiAugenZu
kopie pixiMund
= pixaHinten1
kopie pixiSchatten
kopie pixaBall
kopie pixaBlume
= pixaHinten2
kopie pixiSchatten
kopie pixaBallGedrueckt
kopie pixaBlume 0 4
= pixaSeite1
kopie pixiSchatten
kopie pixaBall
kopie pixaBlume -2 0
kopie pixiAugenSeite
kopie pixiMundSeite
= pixaSeite2
kopie pixiSchatten
kopie pixaBallGedrueckt
kopie pixaBlume -2 4
kopie pixiAugenSeite 0 2.5
kopie pixiMundSeite 0 2.5
"""#

    // MARK: - Einlesen

    enum Fuellung {
        case farbe(CGColor)
        case linear(CGColor, CGColor) // von oben nach unten
        case radial(CGColor, CGColor) // Licht oben links
    }

    enum Form {
        case rechteck(CGRect, radius: CGFloat)
        case ellipse(CGRect)
        case vieleck([CGPoint])
        case linie(CGPoint, CGPoint, breite: CGFloat)
        case kopie(String, dx: CGFloat, dy: CGFloat)
    }

    struct Befehl {
        var form: Form
        var fuellung: Fuellung?
        var rand: (farbe: CGColor, breite: CGFloat)?
    }

    static let farbraum = CGColorSpace(name: CGColorSpace.sRGB)!

    /// Alle Bilder, einmal eingelesen.
    static let bilder: [String: [Befehl]] = {
        var fehler: [String] = []
        return lies(beschreibung, fehler: &fehler)
    }()

    /// Fehler in der Beschreibung (für den Selbsttest).
    static func pruefe() -> [String] {
        var fehler: [String] = []
        let b = lies(beschreibung, fehler: &fehler)
        for (name, befehle) in b {
            for case .kopie(let ziel, _, _) in befehle.map(\.form) where b[ziel] == nil {
                fehler.append("\(name): kopie von unbekanntem Bild „\(ziel)“")
            }
        }
        for n in benoetigt where b[n] == nil {
            fehler.append("Bild „\(n)“ fehlt")
        }
        return fehler
    }

    /// Bilder, die das Spiel direkt benutzt.
    static let benoetigt = [
        "wiese1", "wiese2", "wiese3", "wiese4", "wiese5", "schatten", "hecke", "heckeFront",
        "kiste", "objektSchatten", "kugelRot", "kugelBlau", "lochRot", "lochBlau", "grube", "schluessel",
        "tuer", "ausgangZu", "portal1", "portal2", "portal3", "pfeil",
        "pixiVorne1", "pixiVorne2", "pixiBlinzeln", "pixiHinten1", "pixiHinten2", "pixiSeite1", "pixiSeite2",
        "pixaVorne1", "pixaVorne2", "pixaBlinzeln", "pixaHinten1", "pixaHinten2", "pixaSeite1", "pixaSeite2",
    ]

    static func lies(_ text: String, fehler: inout [String]) -> [String: [Befehl]] {
        var ergebnis: [String: [Befehl]] = [:]
        var name: String?
        for (nr, roh) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            let ohneKommentar = roh.split(separator: ";", maxSplits: 1, omittingEmptySubsequences: false).first ?? ""
            let zeile = ohneKommentar.trimmingCharacters(in: .whitespaces)
            if zeile.isEmpty { continue }
            if zeile.hasPrefix("= ") {
                let n = String(zeile.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                name = n
                ergebnis[n] = []
                continue
            }
            guard let n = name else {
                fehler.append("Zeile \(nr + 1): Befehl vor dem ersten Bildnamen")
                continue
            }
            if let b = befehl(zeile) {
                ergebnis[n, default: []].append(b)
            } else {
                fehler.append("Zeile \(nr + 1) (\(n)): nicht verstanden: \(zeile)")
            }
        }
        return ergebnis
    }

    static func befehl(_ zeile: String) -> Befehl? {
        let woerter = zeile.split(separator: " ").map(String.init)
        guard let art = woerter.first else { return nil }
        var teile = Array(woerter.dropFirst())
        var rand: (farbe: CGColor, breite: CGFloat)?
        if let i = teile.firstIndex(of: "rand") {
            guard teile.count > i + 2, let f = farbe(hex: teile[i + 1]), let w = Double(teile[i + 2]) else { return nil }
            rand = (f, CGFloat(w))
            teile = Array(teile[..<i])
        }
        var radius: CGFloat = 0
        teile = teile.filter { t in
            if t.hasPrefix("r="), let r = Double(t.dropFirst(2)) {
                radius = CGFloat(r)
                return false
            }
            return true
        }
        func zahlen(_ n: Int) -> [CGFloat]? {
            guard teile.count >= n else { return nil }
            let z = teile.prefix(n).compactMap { Double($0) }.map { CGFloat($0) }
            return z.count == n ? z : nil
        }
        func letzteFuellung() -> Fuellung?? {
            guard let t = teile.last else { return nil }
            if t == "-" { return .some(nil) }
            guard let f = fuellung(t) else { return nil }
            return .some(f)
        }
        switch art {
        case "kopie":
            guard let ziel = teile.first else { return nil }
            let dx = teile.count > 1 ? Double(teile[1]) ?? 0 : 0
            let dy = teile.count > 2 ? Double(teile[2]) ?? 0 : 0
            return Befehl(form: .kopie(ziel, dx: CGFloat(dx), dy: CGFloat(dy)), fuellung: nil, rand: nil)
        case "linie":
            guard teile.count == 6, let z = zahlen(4), let f = farbe(hex: teile[4]), let w = Double(teile[5]) else { return nil }
            return Befehl(form: .linie(CGPoint(x: z[0], y: z[1]), CGPoint(x: z[2], y: z[3]), breite: CGFloat(w)),
                          fuellung: .farbe(f), rand: nil)
        case "rechteck":
            guard teile.count == 5, let z = zahlen(4), let f = letzteFuellung() else { return nil }
            return Befehl(form: .rechteck(CGRect(x: z[0], y: z[1], width: z[2], height: z[3]), radius: radius),
                          fuellung: f, rand: rand)
        case "kreis":
            guard teile.count == 4, let z = zahlen(3), let f = letzteFuellung() else { return nil }
            return Befehl(form: .ellipse(CGRect(x: z[0] - z[2], y: z[1] - z[2], width: 2 * z[2], height: 2 * z[2])),
                          fuellung: f, rand: rand)
        case "ellipse":
            guard teile.count == 5, let z = zahlen(4), let f = letzteFuellung() else { return nil }
            return Befehl(form: .ellipse(CGRect(x: z[0] - z[2], y: z[1] - z[3], width: 2 * z[2], height: 2 * z[3])),
                          fuellung: f, rand: rand)
        case "vieleck":
            guard teile.count >= 4, let f = letzteFuellung() else { return nil }
            var punkte: [CGPoint] = []
            for t in teile.dropLast() {
                let xy = t.split(separator: ",").compactMap { Double($0) }
                guard xy.count == 2 else { return nil }
                punkte.append(CGPoint(x: xy[0], y: xy[1]))
            }
            return Befehl(form: .vieleck(punkte), fuellung: f, rand: rand)
        default:
            return nil
        }
    }

    static func fuellung(_ t: String) -> Fuellung? {
        if t.contains(">") {
            let p = t.split(separator: ">").map(String.init)
            guard p.count == 2, let a = farbe(hex: p[0]), let b = farbe(hex: p[1]) else { return nil }
            return .linear(a, b)
        }
        if t.contains("*") {
            let p = t.split(separator: "*").map(String.init)
            guard p.count == 2, let a = farbe(hex: p[0]), let b = farbe(hex: p[1]) else { return nil }
            return .radial(a, b)
        }
        return farbe(hex: t).map { .farbe($0) }
    }

    /// "#rrggbb" oder "#rrggbbaa"
    static func farbe(hex: String) -> CGColor? {
        guard hex.hasPrefix("#") else { return nil }
        let ziffern = String(hex.dropFirst())
        guard ziffern.count == 6 || ziffern.count == 8, let v = UInt32(ziffern, radix: 16) else { return nil }
        let rgba = ziffern.count == 6 ? (v << 8) | 0xFF : v
        return CGColor(srgbRed: CGFloat((rgba >> 24) & 0xFF) / 255, green: CGFloat((rgba >> 16) & 0xFF) / 255,
                       blue: CGFloat((rgba >> 8) & 0xFF) / 255, alpha: CGFloat(rgba & 0xFF) / 255)
    }

    // MARK: - Zeichnen

    /// Zeichnet ein Bild in einen Kontext, dessen Koordinaten schon auf 64×64 (y nach unten) eingestellt sind.
    static func zeichne(_ name: String, in ctx: CGContext, dx: CGFloat = 0, dy: CGFloat = 0, tiefe: Int = 0) {
        guard tiefe < 8, let befehle = bilder[name] else { return }
        for b in befehle {
            switch b.form {
            case .kopie(let ziel, let x, let y):
                zeichne(ziel, in: ctx, dx: dx + x, dy: dy + y, tiefe: tiefe + 1)
            case .linie(let a, let e, let breite):
                guard case .farbe(let f)? = b.fuellung else { continue }
                ctx.move(to: CGPoint(x: a.x + dx, y: a.y + dy))
                ctx.addLine(to: CGPoint(x: e.x + dx, y: e.y + dy))
                ctx.setLineCap(.round)
                ctx.setStrokeColor(f)
                ctx.setLineWidth(breite)
                ctx.strokePath()
            default:
                let pfad = pfad(b.form, dx: dx, dy: dy)
                if let f = b.fuellung { fuelle(pfad, f, in: ctx) }
                if let r = b.rand {
                    ctx.addPath(pfad)
                    ctx.setStrokeColor(r.farbe)
                    ctx.setLineWidth(r.breite)
                    ctx.setLineJoin(.round)
                    ctx.strokePath()
                }
            }
        }
    }

    private static func pfad(_ form: Form, dx: CGFloat, dy: CGFloat) -> CGPath {
        let p = CGMutablePath()
        switch form {
        case .rechteck(let r, let radius):
            let q = r.offsetBy(dx: dx, dy: dy)
            let k = max(0, min(radius, q.width / 2, q.height / 2))
            p.addRoundedRect(in: q, cornerWidth: k, cornerHeight: k)
        case .ellipse(let r):
            p.addEllipse(in: r.offsetBy(dx: dx, dy: dy))
        case .vieleck(let punkte):
            p.addLines(between: punkte.map { CGPoint(x: $0.x + dx, y: $0.y + dy) })
            p.closeSubpath()
        case .linie, .kopie:
            break
        }
        return p
    }

    private static func fuelle(_ pfad: CGPath, _ f: Fuellung, in ctx: CGContext) {
        let box = pfad.boundingBoxOfPath
        switch f {
        case .farbe(let c):
            ctx.addPath(pfad)
            ctx.setFillColor(c)
            ctx.fillPath()
        case .linear(let a, let b):
            guard let verlauf = CGGradient(colorsSpace: farbraum, colors: [a, b] as CFArray, locations: [0, 1]) else { return }
            ctx.saveGState()
            ctx.addPath(pfad)
            ctx.clip()
            ctx.drawLinearGradient(verlauf, start: CGPoint(x: box.midX, y: box.minY), end: CGPoint(x: box.midX, y: box.maxY),
                                   options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
            ctx.restoreGState()
        case .radial(let a, let b):
            guard let verlauf = CGGradient(colorsSpace: farbraum, colors: [a, b] as CFArray, locations: [0, 1]) else { return }
            let mitte = CGPoint(x: box.minX + 0.35 * box.width, y: box.minY + 0.3 * box.height)
            ctx.saveGState()
            ctx.addPath(pfad)
            ctx.clip()
            ctx.drawRadialGradient(verlauf, startCenter: mitte, startRadius: 0, endCenter: mitte,
                                   endRadius: 0.85 * max(box.width, box.height), options: [.drawsAfterEndLocation])
            ctx.restoreGState()
        }
    }

    /// Kontext mit Koordinaten 0…64, y nach unten.
    private static func kontext(pixel: Int) -> CGContext? {
        guard let ctx = CGContext(data: nil, width: pixel, height: pixel, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: farbraum, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        let s = CGFloat(pixel) / kante
        ctx.translateBy(x: 0, y: CGFloat(pixel))
        ctx.scaleBy(x: s, y: -s)
        ctx.setShouldAntialias(true)
        ctx.interpolationQuality = .high
        return ctx
    }

    static func bild(_ name: String, pixel: Int = aufloesung) -> CGImage? {
        guard let ctx = kontext(pixel: pixel) else { return nil }
        zeichne(name, in: ctx)
        return ctx.makeImage()
    }

    // MARK: - Texturen und Bilder für die Oberfläche

    private static var cache: [String: SKTexture] = [:]

    static func textur(_ name: String) -> SKTexture {
        if let t = cache[name] { return t }
        let t = bild(name).map { SKTexture(cgImage: $0) } ?? SKTexture()
        t.filteringMode = .linear
        cache[name] = t
        return t
    }

    static func nsBild(_ name: String, groesse: CGFloat = 64) -> NSImage {
        let pixel = Int(groesse * 2)
        guard let cg = bild(name, pixel: max(16, pixel)) else { return NSImage(size: NSSize(width: groesse, height: groesse)) }
        return NSImage(cgImage: cg, size: NSSize(width: groesse, height: groesse))
    }

    /// Programmsymbol: Pixi auf einer Wiese mit abgerundeten Ecken.
    static func symbolPNG(kante k: Int = 1024) -> Data? {
        guard let ctx = kontext(pixel: k) else { return nil }
        let flaeche = CGPath(roundedRect: CGRect(x: 6, y: 6, width: 52, height: 52), cornerWidth: 12, cornerHeight: 12, transform: nil)
        if let hell = farbe(hex: "#8ad66a"), let dunkel = farbe(hex: "#3f8a2e") {
            fuelle(flaeche, .linear(hell, dunkel), in: ctx)
        }
        ctx.saveGState()
        ctx.translateBy(x: 9, y: 7)
        ctx.scaleBy(x: 46.0 / 64, y: 46.0 / 64)
        zeichne("pixiVorne1", in: ctx)
        ctx.restoreGState()
        guard let cg = ctx.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:])
    }

    // MARK: - Zuordnung Spielelement → Textur

    static func textur(fuer g: Gelaende, ausgangOffen offen: Bool) -> SKTexture? {
        switch g {
        case .boden: return nil
        case .wand: return textur("hecke")
        case .ausgang: return offen ? portalTexturen[0] : textur("ausgangZu")
        case .loch(.rot): return textur("lochRot")
        case .loch(.blau): return textur("lochBlau")
        case .grube: return textur("grube")
        case .tuer: return textur("tuer")
        case .einbahn: return textur("pfeil")
        }
    }

    /// Das Pfeilbild zeigt nach rechts; so weit wird es für die Richtung gedreht (gegen den Uhrzeigersinn).
    static func drehung(_ r: Richtung) -> CGFloat {
        switch r {
        case .rechts: return 0
        case .hoch: return .pi / 2
        case .links: return .pi
        case .runter: return -.pi / 2
        }
    }

    static func textur(fuer art: ObjektArt) -> SKTexture {
        switch art {
        case .kiste: return textur("kiste")
        case .kugel(.rot): return textur("kugelRot")
        case .kugel(.blau): return textur("kugelBlau")
        }
    }

    /// Eine der fünf Wiesenvarianten, fest je Feld (sieht zufällig aus, flackert aber nicht).
    static func bodenTextur(_ p: Punkt) -> SKTexture {
        textur(wiesenName(p))
    }

    /// "wiese1" … "wiese5", fest je Feld.
    static func wiesenName(_ p: Punkt) -> String {
        let a: Int = p.x * 7
        let b: Int = p.y * 13
        let c: Int = p.x * p.y
        let nummer: Int = (a + b + c) % 5 + 1
        return "wiese" + String(nummer)
    }

    static func wandTextur(front: Bool) -> SKTexture {
        textur(front ? "heckeFront" : "hecke")
    }

    static var portalTexturen: [SKTexture] {
        [textur("portal1"), textur("portal2"), textur("portal3")]
    }

    /// Bildname der Figur: 0 = Pixi, 1 = Pixa
    static func figurName(_ figur: Int) -> String {
        figur == 0 ? "pixi" : "pixa"
    }

    /// Zwei Laufbilder je Blickrichtung (links = rechts gespiegelt).
    static func spielerTexturen(_ r: Richtung, figur: Int = 0) -> [SKTexture] {
        let n = figurName(figur)
        switch r {
        case .runter: return [textur(n + "Vorne1"), textur(n + "Vorne2")]
        case .hoch: return [textur(n + "Hinten1"), textur(n + "Hinten2")]
        case .links, .rechts: return [textur(n + "Seite1"), textur(n + "Seite2")]
        }
    }

    static func blinzelTextur(figur: Int) -> SKTexture {
        textur(figurName(figur) + "Blinzeln")
    }

    /// Farben für Funken je Objekt.
    static func funkenFarben(_ art: ObjektArt) -> [NSColor] {
        switch art {
        case .kiste: return [ui("#c08040"), ui("#7a4a20"), ui("#e0b070")]
        case .kugel(.rot): return [ui("#ff8a7a"), ui("#d0342a"), ui("#ffd0c0")]
        case .kugel(.blau): return [ui("#8ac8ff"), ui("#2a64d0"), ui("#d0ecff")]
        }
    }

    static var schattenTextur: SKTexture { textur("schatten") }
    static var objektSchattenTextur: SKTexture { textur("objektSchatten") }
    static var schluesselTextur: SKTexture { textur("schluessel") }

    /// Farbe für Oberfläche und Funken aus "#rrggbb".
    static func ui(_ hex: String) -> NSColor {
        guard let c = farbe(hex: hex), let n = NSColor(cgColor: c) else { return .magenta }
        return n
    }
}
