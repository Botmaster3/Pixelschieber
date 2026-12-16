import SchiebeKern
import SpriteKit
import SwiftUI

// MARK: - Stil

enum Stil {
    static func schrift(_ groesse: CGFloat) -> Font {
        .system(size: groesse, weight: .heavy, design: .monospaced)
    }

    static let hintergrund = Color(Grafik.ui("#1e4a1a"))
    static let flaeche = Color(Grafik.ui("#2f6b28"))
    static let text = Color(Grafik.ui("#ffffff"))
    static let gedimmt = Color(Grafik.ui("#bfe0b0"))
    static let akzent = Color(Grafik.ui("#ffd93b"))
    static let gruen = Color(Grafik.ui("#38b764"))
    static let rot = Color(Grafik.ui("#d0402a"))
    static let blau = Color(Grafik.ui("#3b6dc9"))
    static let lila = Color(Grafik.ui("#8a4aa8"))
    static let petrol = Color(Grafik.ui("#257179"))
}

/// Eckiger Knopf im Retro-Stil.
struct PixelKnopf: ButtonStyle {
    var farbe: Color = Stil.blau

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.schrift(15))
            .foregroundColor(Stil.text)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(configuration.isPressed ? farbe.opacity(0.7) : farbe)
            .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
            .offset(y: configuration.isPressed ? 2 : 0)
    }
}

/// Ein Bild aus der Grafik-Beschreibung, auf Wunsch mit Wiese darunter.
struct PixelBild: View {
    let name: String
    var groesse: CGFloat = 48
    var mitWiese = false

    var body: some View {
        ZStack {
            if mitWiese {
                bild("garten1")
            }
            bild(name)
        }
        .frame(width: groesse, height: groesse)
    }

    private func bild(_ n: String) -> some View {
        Image(nsImage: Grafik.nsBild(n, groesse: groesse))
            .interpolation(.high)
            .resizable()
            .frame(width: groesse, height: groesse)
    }
}

// MARK: - Hauptansicht

enum Bildschirm: Equatable {
    case titel, levelwahl, anleitung, spiel
}

/// Allein (80 Level) oder zu zweit (eigene Level, Pixi + Pixa).
enum Modus: Equatable {
    case allein, zuZweit

    var level: [Level] { self == .allein ? EingebauteLevel.alle : EingebauteLevel.zuZweit }
    var kapitel: [EingebauteLevel.Kapitel] { self == .allein ? EingebauteLevel.kapitel : EingebauteLevel.kapitelZuZweit }
}

@MainActor
struct Hauptansicht: View {
    @StateObject private var fortschritt = Fortschritt()
    @State private var bildschirm = Bildschirm.titel
    @State private var steuerung: SpielSteuerung?
    @State private var modus = Modus.allein

    private var alleLevel: [Level] { modus.level }

    var body: some View {
        ZStack {
            Stil.hintergrund.ignoresSafeArea()
            switch bildschirm {
            case .titel:
                TitelAnsicht(
                    allein: { modus = .allein; bildschirm = .levelwahl },
                    zuZweit: { modus = .zuZweit; bildschirm = .levelwahl },
                    weiter: {
                        modus = .allein
                        starte(fortschritt.weiterspielen(in: Modus.allein.level), level: Modus.allein.level,
                               kapitel: Modus.allein.kapitel)
                    },
                    anleitung: { bildschirm = .anleitung })
            case .levelwahl:
                LevelwahlAnsicht(alleLevel: alleLevel, kapitelListe: modus.kapitel, zuZweit: modus == .zuZweit,
                                 fortschritt: fortschritt,
                                 waehle: { starte($0, level: alleLevel, kapitel: modus.kapitel) }, zurueck: { bildschirm = .titel })
            case .anleitung:
                AnleitungAnsicht(zurueck: { bildschirm = .titel })
            case .spiel:
                if let s = steuerung {
                    SpielAnsicht(steuerung: s, zumMenue: { bildschirm = .levelwahl })
                }
            }
        }
        .foregroundColor(Stil.text)
        .onAppear { Klang.shared.starteMusik() }
    }

    private func starte(_ index: Int, level: [Level], kapitel: [EingebauteLevel.Kapitel]) {
        steuerung = SpielSteuerung(alleLevel: level, kapitel: kapitel, index: index, fortschritt: fortschritt)
        bildschirm = .spiel
    }
}

// MARK: - Titel

struct TitelAnsicht: View {
    let allein: () -> Void
    let zuZweit: () -> Void
    let weiter: () -> Void
    let anleitung: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            HStack(spacing: 6) {
                PixelBild(name: "kiste", groesse: 64)
                PixelBild(name: "pixiVorne1", groesse: 96)
                PixelBild(name: "pixaVorne1", groesse: 96)
                PixelBild(name: "kugelRot", groesse: 64)
            }
            Text("PIXELSCHIEBER")
                .font(Stil.schrift(48))
                .foregroundColor(Stil.akzent)
                .shadow(color: Stil.rot, radius: 0, x: 4, y: 4)
            Text("Schieben · Rollen · Rätseln")
                .font(Stil.schrift(16))
                .foregroundColor(Stil.gedimmt)
            VStack(spacing: 12) {
                Button("▶  Weiterspielen", action: weiter)
                    .buttonStyle(PixelKnopf(farbe: Stil.gruen))
                    .keyboardShortcut(.defaultAction)
                Button("Allein spielen", action: allein).buttonStyle(PixelKnopf())
                Button("Zu zweit spielen", action: zuZweit).buttonStyle(PixelKnopf(farbe: Stil.lila))
                Button("Anleitung", action: anleitung).buttonStyle(PixelKnopf())
                TonKnopf()
            }
            .padding(.top, 8)
        }
        .padding(40)
    }
}

// MARK: - Levelauswahl

struct LevelwahlAnsicht: View {
    let alleLevel: [Level]
    let kapitelListe: [EingebauteLevel.Kapitel]
    let zuZweit: Bool
    @ObservedObject var fortschritt: Fortschritt
    let waehle: (Int) -> Void
    let zurueck: () -> Void

    private let spalten = [GridItem(.adaptive(minimum: 190), spacing: 14)]

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Button("← Zurück", action: zurueck)
                    .buttonStyle(PixelKnopf())
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Text(zuZweit ? "ZU ZWEIT" : "LEVELAUSWAHL").font(Stil.schrift(26)).foregroundColor(Stil.akzent)
                Spacer()
                Text("\(alleLevel.filter(fortschritt.geloest).count)/\(alleLevel.count) gelöst")
                    .font(Stil.schrift(14)).foregroundColor(Stil.gedimmt)
            }
            if zuZweit {
                Text("Pixi läuft mit den Pfeiltasten, Pixa mit W A S D. Ihr schafft jedes Level nur gemeinsam!")
                    .font(Stil.schrift(13)).foregroundColor(Stil.gedimmt)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ForEach(kapitel.indices, id: \.self) { k in
                        VStack(alignment: .leading, spacing: 10) {
                            if !kapitel[k].titel.isEmpty {
                                Text("KAPITEL \(k + 1) · \(kapitel[k].titel.uppercased())")
                                    .font(Stil.schrift(16)).foregroundColor(Stil.akzent)
                            }
                            LazyVGrid(columns: spalten, spacing: 14) {
                                ForEach(Array(kapitel[k].level), id: \.self) { i in
                                    kachel(i)
                                }
                            }
                        }
                    }
                }
                .padding(4)
            }
        }
        .padding(28)
    }

    /// Kapitel aus der Leveldatei; nur gültige Indizes (falls die Liste von außen kommt).
    private var kapitel: [EingebauteLevel.Kapitel] {
        let k = kapitelListe.filter { $0.level.upperBound <= alleLevel.count }
        return k.isEmpty ? [EingebauteLevel.Kapitel(titel: "", level: alleLevel.indices)] : k
    }

    private func kachel(_ i: Int) -> some View {
        let offen = fortschritt.freigeschaltet(i, in: alleLevel)
        return Button { waehle(i) } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(String(format: "%02d", i + 1)).font(Stil.schrift(22))
                    Spacer()
                    Text(fortschritt.geloest(alleLevel[i]) ? "★" : (offen ? "" : "🔒"))
                        .font(Stil.schrift(18)).foregroundColor(Stil.akzent)
                }
                Text(alleLevel[i].name).font(Stil.schrift(13)).lineLimit(1)
                Text(fortschritt.bestwert(alleLevel[i]).map { "Bestwert: \($0) Züge" } ?? " ")
                    .font(Stil.schrift(11)).foregroundColor(Stil.gedimmt)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(offen ? Stil.flaeche : Stil.flaeche.opacity(0.4))
            .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
        }
        .buttonStyle(.plain)
        .disabled(!offen)
        .opacity(offen ? 1 : 0.5)
    }
}

// MARK: - Anleitung

struct AnleitungAnsicht: View {
    let zurueck: () -> Void

    private var eintraege: [(String, String, String)] {
        [
            ("pixiVorne1", "Pixi", "Das bist du – ein fröhlicher Ball. Pfeiltasten oder W A S D bewegen Pixi ein Feld weit."),
            ("pixaVorne1", "Pixa", "Spielt zu zweit mit (W A S D). Pixi und Pixa können nicht durcheinander hindurch – eine rollende Kugel bleibt vor ihnen stehen. Beide müssen zum Ausgang."),
            ("tunnel1", "Tunnel", "Wer in eine Röhre geht, kommt an der Röhre mit derselben Farbe wieder heraus. Kugeln rollen hindurch, Kisten nicht."),
            ("farbtopf", "Farbtopf", "Danach malt deine Figur die nächsten 4 Felder an, die sie verlässt. Über diese Farbe kann die andere Figur nicht mehr laufen."),
            ("portal1", "Ausgangstür", "Geh hindurch, um das Level zu schaffen. Sie öffnet sich erst, wenn alle Löcher gefüllt sind (die Lampe wird grün)."),
            ("kiste", "Kiste", "Lässt sich ein Feld weit schieben – aber nie zwei Dinge auf einmal."),
            ("kugelRot", "Kugel", "Rollt, bis sie gegen etwas stößt. Fällt in ein Loch ihrer Farbe und füllt es."),
            ("lochBlau", "Loch", "Nur die Kugel in derselben Farbe passt hinein. Für alles andere ist es ein Hindernis."),
            ("grube", "Grube", "Schiebe eine Kiste oder Kugel hinein, dann wird sie zu Boden."),
            ("schluessel", "Schlüssel", "Aufheben, indem du darüber läufst. Jeder Schlüssel öffnet genau ein Gartentor."),
            ("tuer", "Gartentor", "Geht nur mit einem Schlüssel auf."),
            ("pfeil", "Einbahnfeld", "Darf nur in Pfeilrichtung betreten werden – auch von Kisten und Kugeln."),
        ]
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button("← Zurück", action: zurueck)
                    .buttonStyle(PixelKnopf())
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Text("ANLEITUNG").font(Stil.schrift(26)).foregroundColor(Stil.akzent)
                Spacer()
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(eintraege.indices, id: \.self) { i in
                        let e = eintraege[i]
                        HStack(spacing: 14) {
                            PixelBild(name: e.0, groesse: 56, mitWiese: true)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(e.1).font(Stil.schrift(15)).foregroundColor(Stil.akzent)
                                Text(e.2).font(Stil.schrift(13)).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    Text("Tasten: Z oder ⌫ = Rückgängig · R = Neustart · T = Tipp · M = Musik an/aus · G = Geräusche an/aus · Esc = Levelauswahl · ⏎ = nächstes Level")
                        .font(Stil.schrift(12)).foregroundColor(Stil.gedimmt)
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(28)
    }
}

// MARK: - Spiel

@MainActor
struct SpielAnsicht: View {
    @ObservedObject var steuerung: SpielSteuerung
    let zumMenue: () -> Void
    @State private var monitor: Any?

    var body: some View {
        VStack(spacing: 0) {
            kopfzeile
            GeometryReader { platz in
                ZStack {
                    spielfeld(in: platz.size)
                    if steuerung.spiel.gewonnen {
                        gewonnenTafel
                    }
                }
                .frame(width: platz.size.width, height: platz.size.height)
                .background(Color(Grafik.ui(steuerung.szene.thema.hintergrund)))
            }
            fusszeile
        }
        .onAppear {
            // Nie zwei Tastatur-Monitore gleichzeitig (sonst würde jeder Tastendruck doppelt zählen)
            if let alt = monitor { NSEvent.removeMonitor(alt) }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                steuerung.taste(event, zumMenue: zumMenue) ? nil : event
            }
        }
        .onDisappear {
            if let m = monitor { NSEvent.removeMonitor(m) }
            monitor = nil
        }
    }

    /// Spielfeld stufenlos eingepasst (höchstens 1,5-fach, damit die Grafik scharf bleibt).
    /// Spielbrett im Holzrahmen auf dem Rasen (Farben je nach Design des Kapitels).
    private func spielfeld(in platz: CGSize) -> some View {
        let szene = SpielSzene.groesse(fuer: steuerung.level)
        let rand: CGFloat = 16
        let holz: CGFloat = 18
        let frei = CGSize(width: max(1, platz.width - 2 * (rand + holz)), height: max(1, platz.height - 2 * (rand + holz)))
        let passend = min(frei.width / szene.width, frei.height / szene.height)
        let faktor = min(passend, 1.5)
        let farben = steuerung.szene.thema.rahmen
        return SpriteView(scene: steuerung.szene)
            .frame(width: szene.width * faktor, height: szene.height * faktor)
            .padding(holz)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(Grafik.ui(farben.innen)))
                    .padding(6)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color(Grafik.ui(farben.aussen))))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(Grafik.ui(farben.kante)), lineWidth: 3))
            )
            .shadow(color: .black.opacity(0.35), radius: 8, x: 0, y: 4)
    }

    private var kopfzeile: some View {
        HStack(spacing: 18) {
            Text("LEVEL \(steuerung.index + 1)").font(Stil.schrift(18)).foregroundColor(Stil.akzent)
            Text(steuerung.level.name).font(Stil.schrift(16))
            Spacer()
            if steuerung.hatFarbtoepfe {
                Text(steuerung.farbAnzeige).font(Stil.schrift(14))
            }
            if steuerung.spiel.zustand.schluessel > 0 {
                HStack(spacing: 2) {
                    PixelBild(name: "schluessel", groesse: 28)
                    Text("× \(steuerung.spiel.zustand.schluessel)").font(Stil.schrift(15))
                }
            }
            Text("Züge: \(steuerung.spiel.zuege)").font(Stil.schrift(16))
            if let best = steuerung.fortschritt.bestwert(steuerung.level) {
                Text("Bestwert: \(best)").font(Stil.schrift(13)).foregroundColor(Stil.gedimmt)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Stil.flaeche)
    }

    private var fusszeile: some View {
        HStack(spacing: 10) {
            Button("☰ Levels", action: zumMenue).buttonStyle(PixelKnopf())
            Button("↶ Zurück (Z)") { steuerung.rueckgaengig() }
                .buttonStyle(PixelKnopf())
                .disabled(!steuerung.spiel.kannRueckgaengig)
            Button("⟲ Neustart (R)") { steuerung.neustart() }.buttonStyle(PixelKnopf())
            Button("? Tipp (T)") { steuerung.zeigeTipp() }
                .buttonStyle(PixelKnopf(farbe: Stil.lila))
                .disabled(steuerung.suchtTipp || steuerung.spiel.gewonnen)
            TonKnopf()
            Spacer()
            if let t = steuerung.tipp {
                Text(t).font(Stil.schrift(13)).foregroundColor(Stil.akzent).lineLimit(2)
            } else {
                Text(steuerung.zuZweit ? "Pixi: Pfeiltasten · Pixa: WASD" : "Pfeiltasten / WASD")
                    .font(Stil.schrift(12)).foregroundColor(Stil.gedimmt)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Stil.flaeche)
    }

    private var gewonnenTafel: some View {
        VStack(spacing: 14) {
            Text("GESCHAFFT!").font(Stil.schrift(36)).foregroundColor(Stil.akzent)
            Text("\(steuerung.spiel.zuege) Züge").font(Stil.schrift(18))
            if steuerung.neuerBestwert {
                Text("★ Neuer Bestwert ★").font(Stil.schrift(15)).foregroundColor(Color(Grafik.ui("#a7f070")))
            }
            HStack(spacing: 12) {
                Button("Nochmal (R)") { steuerung.neustart() }.buttonStyle(PixelKnopf())
                if steuerung.hatNaechstes {
                    Button("Nächstes Level ⏎") { steuerung.naechstes() }
                        .buttonStyle(PixelKnopf(farbe: Stil.gruen))
                } else {
                    Button("Alle Level geschafft!", action: zumMenue)
                        .buttonStyle(PixelKnopf(farbe: Stil.gruen))
                }
            }
        }
        .padding(28)
        .background(Stil.hintergrund.opacity(0.92))
        .overlay(Rectangle().stroke(Stil.akzent, lineWidth: 4))
        .transition(.scale)
    }
}

// MARK: - Ton

/// Knopf „🔊 Ton“, öffnet die Einstellungen für Musik und Geräusche.
struct TonKnopf: View {
    @State private var offen = false

    var body: some View {
        Button("🔊 Ton") { offen.toggle() }
            .buttonStyle(PixelKnopf(farbe: Stil.petrol))
            .popover(isPresented: $offen, arrowEdge: .top) {
                TonEinstellungen(klang: Klang.shared)
            }
    }
}

/// Musik und Geräusche getrennt an/aus und in der Lautstärke einstellen.
struct TonEinstellungen: View {
    @ObservedObject var klang: Klang

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("TON").font(Stil.schrift(16))
            Toggle("♫ Musik (M)", isOn: $klang.musikAn)
            HStack {
                Image(systemName: "speaker.fill")
                Slider(value: $klang.musikLautstaerke, in: 0...1)
                Image(systemName: "speaker.wave.3.fill")
            }
            .disabled(!klang.musikAn)
            Divider()
            Toggle("🔊 Geräusche (G)", isOn: $klang.effekteAn)
            HStack {
                Image(systemName: "speaker.fill")
                Slider(value: $klang.effekteLautstaerke, in: 0...1, onEditingChanged: { bearbeitet in
                    // nach dem Loslassen kurz zur Probe
                    if !bearbeitet { klang.spiele(.schluessel) }
                })
                Image(systemName: "speaker.wave.3.fill")
            }
            .disabled(!klang.effekteAn)
        }
        .font(.system(size: 13, weight: .semibold))
        .padding(18)
        .frame(width: 280)
    }
}
