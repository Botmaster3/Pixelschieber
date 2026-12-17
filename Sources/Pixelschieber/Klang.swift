import AVFoundation

/// Musik und Geräusche im Stil alter Spielkonsolen. Alles wird beim Start im Speicher als WAV
/// erzeugt (Rechteck-, Dreieck- und Rauschwellen) und mit AVAudioPlayer abgespielt – keine Sounddateien.
@MainActor
final class Klang: ObservableObject {
    static let shared = Klang()

    enum Effekt: String, CaseIterable {
        case schritt, schieben, rollen, plumps, schluessel, tuer, ausgang, sieg
        case stoss, zurueck, neustart, tipp
        case tunnel, farbe, klecks
        case apfel, sprung, knall, klick, broeckeln, rutschen
    }

    /// Geräusche an/aus (gespeichert).
    @Published var effekteAn: Bool {
        didSet { UserDefaults.standard.set(effekteAn, forKey: "effekteAn") }
    }

    /// Hintergrundmusik an/aus (gespeichert).
    @Published var musikAn: Bool {
        didSet {
            UserDefaults.standard.set(musikAn, forKey: "musikAn")
            if musikAn {
                starteMusik()
            } else {
                musik?.pause()
            }
        }
    }

    /// Lautstärke der Musik, 0…1 (gespeichert).
    @Published var musikLautstaerke: Double {
        didSet {
            UserDefaults.standard.set(musikLautstaerke, forKey: "musikLautstaerke")
            musik?.volume = Float(0.6 * musikLautstaerke)
        }
    }

    /// Lautstärke der Geräusche, 0…1 (gespeichert).
    @Published var effekteLautstaerke: Double {
        didSet { UserDefaults.standard.set(effekteLautstaerke, forKey: "effekteLautstaerke") }
    }

    /// Was beim Erzeugen oder Abspielen schiefging (Selbsttest, Konsole).
    private(set) var fehler: [String] = []

    private var spieler: [String: [AVAudioPlayer]] = [:]
    private var schrittWechsel = false
    private var musik: AVAudioPlayer?

    static let rate = 44_100.0
    static let musikRate = 22_050.0

    private init() {
        effekteAn = UserDefaults.standard.object(forKey: "effekteAn") as? Bool ?? true
        musikAn = UserDefaults.standard.object(forKey: "musikAn") as? Bool ?? true
        musikLautstaerke = UserDefaults.standard.object(forKey: "musikLautstaerke") as? Double ?? 0.75
        effekteLautstaerke = UserDefaults.standard.object(forKey: "effekteLautstaerke") as? Double ?? 0.8
    }

    // MARK: - Abspielen

    /// Spielt ein Geräusch, auf Wunsch etwas später (z. B. wenn die Kugel im Loch ankommt).
    func spiele(_ e: Effekt, nach verzoegerung: Double = 0) {
        guard effekteAn else { return }
        if verzoegerung > 0 {
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(verzoegerung * 1_000_000_000))
                self?.spiele(e)
            }
            return
        }
        var variante = 0
        if e == .schritt {
            schrittWechsel.toggle()
            variante = schrittWechsel ? 1 : 0
        }
        let liste = abspieler(e, variante: variante)
        // einen freien Abspieler nehmen, damit sich Geräusche überlagern dürfen
        guard let p = liste.first(where: { !$0.isPlaying }) ?? liste.first else { return }
        p.currentTime = 0
        p.volume = Float(effekteLautstaerke)
        if !p.play() { melde("Abspielen von „\(e.rawValue)“ fehlgeschlagen") }
    }

    func starteMusik() {
        guard musikAn else { return }
        if musik == nil {
            musik = erzeugeSpieler(Klang.wav(Klang.musikProben(), rate: Klang.musikRate), name: "musik")
            musik?.numberOfLoops = -1
            musik?.volume = Float(0.6 * musikLautstaerke)
        }
        guard let m = musik, !m.isPlaying else { return }
        if !m.play() { melde("Abspielen der Musik fehlgeschlagen") }
    }

    private func abspieler(_ e: Effekt, variante: Int) -> [AVAudioPlayer] {
        let name = "\(e.rawValue)-\(variante)"
        if let l = spieler[name] { return l }
        let daten = Klang.wav(Klang.synthetisiere(Klang.teile(e, variante: variante), rate: Klang.rate), rate: Klang.rate)
        let liste = (0..<3).compactMap { _ in erzeugeSpieler(daten, name: name) }
        spieler[name] = liste
        return liste
    }

    private func erzeugeSpieler(_ daten: Data, name: String) -> AVAudioPlayer? {
        do {
            let p = try AVAudioPlayer(data: daten, fileTypeHint: AVFileType.wav.rawValue)
            p.volume = 0.8
            if !p.prepareToPlay() { melde("„\(name)“: prepareToPlay fehlgeschlagen") }
            return p
        } catch {
            melde("„\(name)“ lässt sich nicht laden: \(error.localizedDescription)")
            return nil
        }
    }

    private func melde(_ text: String) {
        fehler.append(text)
        NSLog("Pixelschieber Klang: %@", text)
    }

    /// Für den Selbsttest: alle Klänge erzeugen und laden, Fehler zurückgeben.
    func pruefeAlles() -> [String] {
        for e in Effekt.allCases {
            for v in 0...1 where abspieler(e, variante: v).isEmpty {
                melde("„\(e.rawValue)-\(v)“: kein Abspieler")
            }
        }
        if erzeugeSpieler(Klang.wav(Klang.musikProben(), rate: Klang.musikRate), name: "musik") == nil {
            melde("Musik: kein Abspieler")
        }
        return fehler
    }

    // MARK: - Klangerzeugung

    enum Welle {
        case rechteck(Double) // Tastverhältnis 0…1
        case dreieck
        case rauschen
    }

    /// Ein Ton: Frequenz gleitet von `von` nach `bis` und klingt über `dauer` Sekunden ab.
    struct Teil {
        var welle: Welle
        var von: Double
        var bis: Double
        var start: Double
        var dauer: Double
        var laut: Double
        /// Wie schnell der Ton abklingt (größer = kürzer)
        var abklingen: Double = 1.6
    }

    static func teile(_ e: Effekt, variante: Int) -> [Teil] {
        switch e {
        case .schritt:
            let f = variante == 0 ? 190.0 : 220.0
            return [Teil(welle: .dreieck, von: f, bis: f * 0.8, start: 0, dauer: 0.05, laut: 0.35)]
        case .schieben:
            return [
                Teil(welle: .rechteck(0.5), von: 110, bis: 70, start: 0, dauer: 0.12, laut: 0.3),
                Teil(welle: .rauschen, von: 2_000, bis: 800, start: 0, dauer: 0.09, laut: 0.14),
            ]
        case .rollen:
            return [
                Teil(welle: .rechteck(0.25), von: 260, bis: 140, start: 0, dauer: 0.3, laut: 0.2),
                Teil(welle: .rauschen, von: 600, bis: 300, start: 0, dauer: 0.3, laut: 0.1),
            ]
        case .plumps:
            return [
                Teil(welle: .dreieck, von: 700, bis: 110, start: 0, dauer: 0.24, laut: 0.5),
                Teil(welle: .rauschen, von: 3_000, bis: 1_000, start: 0.05, dauer: 0.16, laut: 0.12),
            ]
        case .schluessel:
            return [988.0, 1_319, 1_976].enumerated().map { n in
                Teil(welle: .rechteck(0.25), von: n.element, bis: n.element, start: Double(n.offset) * 0.06,
                     dauer: 0.1, laut: 0.22)
            }
        case .tuer:
            return [
                Teil(welle: .rauschen, von: 1_500, bis: 400, start: 0, dauer: 0.1, laut: 0.2),
                Teil(welle: .rechteck(0.5), von: 160, bis: 95, start: 0.03, dauer: 0.2, laut: 0.26),
                Teil(welle: .rechteck(0.5), von: 140, bis: 140, start: 0.22, dauer: 0.06, laut: 0.18),
            ]
        case .ausgang:
            return [523.0, 659, 784, 1_047].enumerated().map { n in
                Teil(welle: .dreieck, von: n.element, bis: n.element, start: Double(n.offset) * 0.07,
                     dauer: 0.16, laut: 0.45)
            }
        case .sieg:
            let melodie: [(Double, Double, Double)] = [
                (523, 0.00, 0.10), (659, 0.10, 0.10), (784, 0.20, 0.10),
                (1_047, 0.30, 0.18), (784, 0.48, 0.08), (1_047, 0.56, 0.5),
            ]
            return melodie.flatMap { (m: (Double, Double, Double)) -> [Teil] in
                [
                    Teil(welle: .rechteck(0.25), von: m.0, bis: m.0, start: m.1, dauer: m.2, laut: 0.2),
                    Teil(welle: .dreieck, von: m.0 / 2, bis: m.0 / 2, start: m.1, dauer: m.2, laut: 0.3),
                ]
            }
        case .stoss:
            return [Teil(welle: .rechteck(0.5), von: 95, bis: 80, start: 0, dauer: 0.08, laut: 0.22)]
        case .zurueck:
            return [Teil(welle: .dreieck, von: 620, bis: 310, start: 0, dauer: 0.1, laut: 0.3)]
        case .neustart:
            return [Teil(welle: .dreieck, von: 300, bis: 900, start: 0, dauer: 0.18, laut: 0.3)]
        case .tunnel:
            return [
                Teil(welle: .dreieck, von: 200, bis: 900, start: 0, dauer: 0.13, laut: 0.35, abklingen: 0.4),
                Teil(welle: .dreieck, von: 900, bis: 260, start: 0.12, dauer: 0.16, laut: 0.35),
            ]
        case .farbe:
            return [620.0, 830, 1_050].enumerated().map { n in
                Teil(welle: .rechteck(0.25), von: n.element, bis: n.element * 1.1, start: Double(n.offset) * 0.05,
                     dauer: 0.08, laut: 0.2)
            }
        case .klecks:
            return [
                Teil(welle: .rauschen, von: 1_400, bis: 500, start: 0, dauer: 0.06, laut: 0.12),
                Teil(welle: .dreieck, von: 320, bis: 160, start: 0, dauer: 0.07, laut: 0.2),
            ]
        case .tipp:
            return [
                Teil(welle: .dreieck, von: 880, bis: 880, start: 0, dauer: 0.12, laut: 0.3),
                Teil(welle: .dreieck, von: 1_175, bis: 1_175, start: 0.1, dauer: 0.18, laut: 0.3),
            ]
        case .apfel:
            // knackiger Biss und ein kleines „Mmh“
            return [
                Teil(welle: .rauschen, von: 4_000, bis: 2_000, start: 0, dauer: 0.05, laut: 0.22),
                Teil(welle: .dreieck, von: 660, bis: 660, start: 0.07, dauer: 0.08, laut: 0.28),
                Teil(welle: .dreieck, von: 880, bis: 880, start: 0.14, dauer: 0.12, laut: 0.28),
            ]
        case .sprung:
            return [Teil(welle: .rechteck(0.25), von: 180, bis: 760, start: 0, dauer: 0.22, laut: 0.24, abklingen: 0.5)]
        case .knall:
            return [
                Teil(welle: .rauschen, von: 3_500, bis: 300, start: 0, dauer: 0.45, laut: 0.45, abklingen: 1.2),
                Teil(welle: .dreieck, von: 120, bis: 40, start: 0, dauer: 0.35, laut: 0.5),
            ]
        case .klick:
            return [
                Teil(welle: .rechteck(0.5), von: 1_400, bis: 1_400, start: 0, dauer: 0.03, laut: 0.2),
                Teil(welle: .rechteck(0.5), von: 700, bis: 700, start: 0.05, dauer: 0.04, laut: 0.18),
            ]
        case .broeckeln:
            return [
                Teil(welle: .rauschen, von: 900, bis: 200, start: 0, dauer: 0.3, laut: 0.25),
                Teil(welle: .dreieck, von: 160, bis: 70, start: 0.05, dauer: 0.25, laut: 0.25),
            ]
        case .rutschen:
            return [Teil(welle: .rauschen, von: 6_000, bis: 3_000, start: 0, dauer: 0.25, laut: 0.12, abklingen: 0.6)]
        }
    }

    /// Eigene, fröhliche Melodie in C-Dur (16 Takte, läuft in Schleife).
    static func musikProben() -> [Float] {
        let achtel = 60.0 / 116.0 / 2
        // (Ton als MIDI-Nummer, Länge in Achteln); 0 = Pause
        let melodie: [[(Int, Int)]] = [
            [(76, 2), (79, 2), (84, 2), (79, 2)],
            [(81, 3), (79, 1), (76, 2), (72, 2)],
            [(77, 2), (81, 2), (84, 2), (81, 2)],
            [(79, 3), (77, 1), (76, 2), (74, 2)],
            [(76, 2), (79, 2), (84, 2), (86, 2)],
            [(88, 3), (86, 1), (84, 2), (81, 2)],
            [(77, 2), (81, 1), (84, 1), (86, 2), (84, 2)],
            [(83, 4), (79, 4)],
            [(81, 2), (77, 2), (81, 2), (84, 2)],
            [(83, 2), (79, 2), (83, 2), (86, 2)],
            [(88, 2), (86, 2), (83, 2), (79, 2)],
            [(81, 4), (76, 4)],
            [(77, 2), (81, 2), (84, 2), (89, 2)],
            [(88, 2), (86, 2), (83, 2), (79, 2)],
            [(84, 3), (79, 1), (76, 2), (79, 2)],
            [(84, 6), (0, 2)],
        ]
        // Grundton der Begleitung je Takt: C Am F G | C Am F G | F G Em Am | F G C C
        let bass = [48, 45, 41, 43, 48, 45, 41, 43, 41, 43, 40, 45, 41, 43, 48, 48]
        func hz(_ midi: Int) -> Double { 440 * pow(2, Double(midi - 69) / 12) }

        var teile: [Teil] = []
        for (takt, noten) in melodie.enumerated() {
            let taktStart = Double(takt * 8) * achtel
            var pos = 0
            for (ton, laenge) in noten {
                if ton > 0 {
                    teile.append(Teil(welle: .rechteck(0.25), von: hz(ton), bis: hz(ton), start: taktStart + Double(pos) * achtel,
                                      dauer: Double(laenge) * achtel * 0.95, laut: 0.13, abklingen: 0.7))
                }
                pos += laenge
            }
            // Bass: Grundton, Oktave, Quinte, Oktave …
            let muster = [0, 12, 7, 12, 0, 12, 7, 12]
            for (i, intervall) in muster.enumerated() {
                let f = hz(bass[takt] + intervall)
                teile.append(Teil(welle: .dreieck, von: f, bis: f, start: taktStart + Double(i) * achtel,
                                  dauer: achtel * 0.9, laut: 0.28, abklingen: 1.2))
            }
            // leises Schlagzeug: Pauke auf 1 und 3, Becken auf den Zwischenschlägen
            for schlag in [0, 4] {
                teile.append(Teil(welle: .dreieck, von: 150, bis: 45, start: taktStart + Double(schlag) * achtel,
                                  dauer: 0.12, laut: 0.35, abklingen: 2))
            }
            for schlag in [1, 3, 5, 7] {
                teile.append(Teil(welle: .rauschen, von: 8_000, bis: 8_000, start: taktStart + Double(schlag) * achtel,
                                  dauer: 0.04, laut: 0.05, abklingen: 2))
            }
        }
        let laenge = Double(melodie.count * 8) * achtel
        let werte = synthetisiere(teile, rate: musikRate)
        return Array(werte.prefix(Int(laenge * musikRate)))
    }

    static func synthetisiere(_ teile: [Teil], rate: Double) -> [Float] {
        let ende = teile.map { $0.start + $0.dauer }.max() ?? 0
        var aus = [Float](repeating: 0, count: Int(ende * rate) + 1)
        var zufall: UInt32 = 0x1234_5678
        for t in teile {
            let n = Int(t.dauer * rate)
            let s0 = Int(t.start * rate)
            guard n > 0, t.von > 0, t.bis > 0 else { continue }
            var phase = 0.0
            var rausch = 0.0
            var bisNeu = 0
            let gleitet = t.von != t.bis
            for i in 0..<n where s0 + i < aus.count {
                let anteil = Double(i) / Double(n)
                let freq = gleitet ? t.von * pow(t.bis / t.von, anteil) : t.von
                phase += freq / rate
                phase -= phase.rounded(.down)
                let wert: Double
                switch t.welle {
                case .rechteck(let tast):
                    wert = phase < tast ? 1 : -1
                case .dreieck:
                    wert = 4 * abs(phase - 0.5) - 1
                case .rauschen:
                    // neuer Zufallswert im Takt der Frequenz – klingt nach 8-Bit-Rauschen
                    if bisNeu <= 0 {
                        zufall ^= zufall << 13
                        zufall ^= zufall >> 17
                        zufall ^= zufall << 5
                        rausch = Double(zufall % 2_001) / 1_000 - 1
                        bisNeu = max(1, Int(rate / freq))
                    }
                    bisNeu -= 1
                    wert = rausch
                }
                let anschlag = min(1, Double(i) / (0.004 * rate))
                let huelle = pow(1 - anteil, t.abklingen)
                aus[s0 + i] += Float(wert * t.laut * anschlag * huelle)
            }
        }
        return aus.map { max(-1, min(1, $0)) }
    }

    /// 16-Bit-PCM-WAV (mono) im Speicher.
    static func wav(_ werte: [Float], rate: Double) -> Data {
        let r = UInt32(rate)
        let anzahlBytes = UInt32(werte.count * 2)
        var d = Data()
        func text(_ s: String) { d.append(contentsOf: Array(s.utf8)) }
        func u32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { d.append(contentsOf: $0) } }
        func u16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { d.append(contentsOf: $0) } }
        text("RIFF"); u32(36 + anzahlBytes); text("WAVE")
        text("fmt "); u32(16); u16(1); u16(1); u32(r); u32(r * 2); u16(2); u16(16)
        text("data"); u32(anzahlBytes)
        let proben = werte.map { Int16(max(-1, min(1, $0)) * 32_767).littleEndian }
        proben.withUnsafeBytes { d.append(contentsOf: $0) }
        return d
    }
}
