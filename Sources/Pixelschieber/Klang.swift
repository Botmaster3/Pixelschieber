import AVFoundation

/// Retro-Soundeffekte, zur Laufzeit synthetisiert (Rechteck-, Dreieck- und Rauschwellen
/// wie bei alten Spielkonsolen) – es gibt keine Sounddateien.
@MainActor
final class Klang {
    static let shared = Klang()

    enum Effekt: CaseIterable {
        case schritt, schieben, rollen, plumps, schluessel, tuer, ausgang, sieg
        case stoss, zurueck, neustart, tipp
    }

    /// Ton an/aus, wird in den Benutzereinstellungen gespeichert.
    var an: Bool {
        didSet { UserDefaults.standard.set(an, forKey: "tonAn") }
    }

    private let engine = AVAudioEngine()
    private var spieler: [AVAudioPlayerNode] = []
    private var naechster = 0
    private let format: AVAudioFormat
    private var puffer: [String: AVAudioPCMBuffer] = [:]
    private var schrittWechsel = false
    private static let rate = 44_100.0

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: Klang.rate, channels: 1)!
        an = UserDefaults.standard.object(forKey: "tonAn") as? Bool ?? true
        // Mehrere Abspieler, damit sich Effekte überlagern können
        for _ in 0..<6 {
            let p = AVAudioPlayerNode()
            engine.attach(p)
            engine.connect(p, to: engine.mainMixerNode, format: format)
            spieler.append(p)
        }
        engine.mainMixerNode.outputVolume = 0.5
    }

    /// Spielt einen Effekt, auf Wunsch etwas später (z. B. wenn die Kugel im Loch ankommt).
    func spiele(_ e: Effekt, nach verzoegerung: Double = 0) {
        guard an else { return }
        if verzoegerung > 0 {
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(verzoegerung * 1_000_000_000))
                self?.spiele(e)
            }
            return
        }
        guard laeuft(), let b = buffer(fuer: e) else { return }
        let p = spieler[naechster]
        naechster = (naechster + 1) % spieler.count
        p.stop()
        p.scheduleBuffer(b, at: nil, options: [], completionHandler: nil)
        p.play()
    }

    /// Startet die Audio-Engine bei Bedarf (auch nach einem Gerätewechsel, z. B. Kopfhörer).
    private func laeuft() -> Bool {
        if engine.isRunning { return true }
        do {
            try engine.start()
            return true
        } catch {
            return false
        }
    }

    private func buffer(fuer e: Effekt) -> AVAudioPCMBuffer? {
        // Schritte abwechselnd etwas höher und tiefer – klingt lebendiger
        var variante = 0
        if e == .schritt {
            schrittWechsel.toggle()
            variante = schrittWechsel ? 1 : 0
        }
        let name = "\(e)-\(variante)"
        if let b = puffer[name] { return b }
        let b = erzeuge(Klang.teile(e, variante: variante))
        puffer[name] = b
        return b
    }

    private func erzeuge(_ teile: [Teil]) -> AVAudioPCMBuffer? {
        let werte = Klang.synthetisiere(teile)
        let n = AVAudioFrameCount(werte.count)
        guard n > 0, let b = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: n),
              let kanal = b.floatChannelData?[0] else { return nil }
        b.frameLength = n
        for i in 0..<werte.count { kanal[i] = werte[i] }
        return b
    }

    // MARK: - Klangerzeugung

    enum Welle {
        case rechteck(Double) // Tastverhältnis 0…1
        case dreieck
        case rauschen
    }

    /// Ein Ton: Frequenz gleitet von `von` nach `bis`, klingt über `dauer` Sekunden ab.
    struct Teil {
        var welle: Welle
        var von: Double
        var bis: Double
        var start: Double
        var dauer: Double
        var laut: Double
    }

    static func teile(_ e: Effekt, variante: Int) -> [Teil] {
        switch e {
        case .schritt:
            let f = variante == 0 ? 190.0 : 220.0
            return [Teil(welle: .dreieck, von: f, bis: f * 0.8, start: 0, dauer: 0.045, laut: 0.25)]
        case .schieben:
            return [
                Teil(welle: .rechteck(0.5), von: 110, bis: 70, start: 0, dauer: 0.11, laut: 0.22),
                Teil(welle: .rauschen, von: 2_000, bis: 800, start: 0, dauer: 0.08, laut: 0.10),
            ]
        case .rollen:
            return [
                Teil(welle: .rechteck(0.25), von: 260, bis: 140, start: 0, dauer: 0.28, laut: 0.12),
                Teil(welle: .rauschen, von: 600, bis: 300, start: 0, dauer: 0.28, laut: 0.06),
            ]
        case .plumps:
            return [
                Teil(welle: .dreieck, von: 700, bis: 110, start: 0, dauer: 0.22, laut: 0.35),
                Teil(welle: .rauschen, von: 3_000, bis: 1_000, start: 0.05, dauer: 0.15, laut: 0.08),
            ]
        case .schluessel:
            return [988.0, 1_319, 1_976].enumerated().map { e in
                Teil(welle: .rechteck(0.25), von: e.element, bis: e.element, start: Double(e.offset) * 0.06, dauer: 0.09, laut: 0.14)
            }
        case .tuer:
            return [
                Teil(welle: .rauschen, von: 1_500, bis: 400, start: 0, dauer: 0.09, laut: 0.14),
                Teil(welle: .rechteck(0.5), von: 160, bis: 95, start: 0.03, dauer: 0.18, laut: 0.18),
                Teil(welle: .rechteck(0.5), von: 140, bis: 140, start: 0.2, dauer: 0.05, laut: 0.12),
            ]
        case .ausgang:
            return [523.0, 659, 784, 1_047].enumerated().map { e in
                Teil(welle: .dreieck, von: e.element, bis: e.element, start: Double(e.offset) * 0.07, dauer: 0.14, laut: 0.3)
            }
        case .sieg:
            let melodie: [(Double, Double, Double)] = [
                (523, 0.00, 0.10), (659, 0.10, 0.10), (784, 0.20, 0.10),
                (1_047, 0.30, 0.18), (784, 0.48, 0.08), (1_047, 0.56, 0.45),
            ]
            return melodie.flatMap { (m: (Double, Double, Double)) -> [Teil] in
                [
                    Teil(welle: .rechteck(0.25), von: m.0, bis: m.0, start: m.1, dauer: m.2, laut: 0.14),
                    Teil(welle: .dreieck, von: m.0 / 2, bis: m.0 / 2, start: m.1, dauer: m.2, laut: 0.22),
                ]
            }
        case .stoss:
            return [Teil(welle: .rechteck(0.5), von: 95, bis: 80, start: 0, dauer: 0.07, laut: 0.16)]
        case .zurueck:
            return [Teil(welle: .dreieck, von: 620, bis: 310, start: 0, dauer: 0.09, laut: 0.18)]
        case .neustart:
            return [Teil(welle: .dreieck, von: 300, bis: 900, start: 0, dauer: 0.16, laut: 0.2)]
        case .tipp:
            return [
                Teil(welle: .dreieck, von: 880, bis: 880, start: 0, dauer: 0.1, laut: 0.22),
                Teil(welle: .dreieck, von: 1_175, bis: 1_175, start: 0.09, dauer: 0.16, laut: 0.22),
            ]
        }
    }

    static func synthetisiere(_ teile: [Teil]) -> [Float] {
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
            for i in 0..<n where s0 + i < aus.count {
                let anteil = Double(i) / Double(n)
                let freq = t.von * pow(t.bis / t.von, anteil)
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
                let anschlag = min(1, Double(i) / (0.003 * rate))
                let abklingen = pow(1 - anteil, 1.6)
                aus[s0 + i] += Float(wert * t.laut * anschlag * abklingen)
            }
        }
        return aus.map { max(-1, min(1, $0)) }
    }
}
