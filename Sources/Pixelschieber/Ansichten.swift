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
    case titel, levelwahl, anleitung, spiel, shop, erfolge, statistik, editor, spielstaende
}

/// Allein (80 Level), zu zweit (Pixi + Pixa) oder Bonus (mit Sternen freischaltbar).
enum Modus: Equatable {
    case allein, zuZweit, bonus

    var level: [Level] {
        switch self {
        case .allein: return EingebauteLevel.alle
        case .zuZweit: return EingebauteLevel.zuZweit
        case .bonus: return EingebauteLevel.bonus
        }
    }

    var kapitel: [EingebauteLevel.Kapitel] {
        switch self {
        case .allein: return EingebauteLevel.kapitel
        case .zuZweit: return EingebauteLevel.kapitelZuZweit
        case .bonus: return EingebauteLevel.kapitelBonus
        }
    }
}

@MainActor
struct Hauptansicht: View {
    @StateObject private var fortschritt = Fortschritt()
    @State private var bildschirm = Bildschirm.titel
    @State private var steuerung: SpielSteuerung?
    @State private var modus = Modus.allein
    /// Wohin „☰ Levels“ im Spiel zurückführt (Levelauswahl oder Editor)
    @State private var spielZurueck = Bildschirm.levelwahl
    @StateObject private var eigene = EigeneLevel.shared

    private var alleLevel: [Level] { modus.level }

    var body: some View {
        ZStack {
            Stil.hintergrund.ignoresSafeArea()
            switch bildschirm {
            case .titel:
                TitelAnsicht(
                    fortschritt: fortschritt,
                    allein: { modus = .allein; bildschirm = .levelwahl },
                    zuZweit: { modus = .zuZweit; bildschirm = .levelwahl },
                    bonus: { modus = .bonus; bildschirm = .levelwahl },
                    weiter: {
                        modus = .allein
                        starte(fortschritt.weiterspielen(in: Modus.allein.level), level: Modus.allein.level,
                               kapitel: Modus.allein.kapitel)
                    },
                    shop: { bildschirm = .shop },
                    erfolge: { bildschirm = .erfolge },
                    statistik: { bildschirm = .statistik },
                    anleitung: { bildschirm = .anleitung },
                    editor: { bildschirm = .editor },
                    spielstaende: { bildschirm = .spielstaende })
            case .levelwahl:
                LevelwahlAnsicht(alleLevel: alleLevel, kapitelListe: modus.kapitel, modus: modus,
                                 fortschritt: fortschritt,
                                 waehle: { starte($0, level: alleLevel, kapitel: modus.kapitel) }, zurueck: { bildschirm = .titel })
            case .anleitung:
                AnleitungAnsicht(zurueck: { bildschirm = .titel })
            case .shop:
                ShopAnsicht(fortschritt: fortschritt, zurueck: { bildschirm = .titel })
            case .erfolge:
                ErfolgeAnsicht(fortschritt: fortschritt, zurueck: { bildschirm = .titel })
            case .statistik:
                StatistikAnsicht(fortschritt: fortschritt, zurueck: { bildschirm = .titel })
            case .spielstaende:
                SpielstaendeAnsicht(fortschritt: fortschritt, zurueck: { bildschirm = .titel })
            case .editor:
                EditorAnsicht(eigene: eigene, zurueck: { bildschirm = .titel }, spiele: { l in
                    steuerung = SpielSteuerung(alleLevel: [l], kapitel: [EingebauteLevel.Kapitel(titel: "Eigene Level", level: 0..<1)],
                                               index: 0, fortschritt: fortschritt)
                    spielZurueck = .editor
                    bildschirm = .spiel
                })
            case .spiel:
                if let s = steuerung {
                    SpielAnsicht(steuerung: s, fortschritt: fortschritt, zumMenue: { bildschirm = spielZurueck })
                        .id(ObjectIdentifier(s))
                }
            }
        }
        .foregroundColor(Stil.text)
        .onAppear { Klang.shared.starteMusik() }
    }

    private func starte(_ index: Int, level: [Level], kapitel: [EingebauteLevel.Kapitel]) {
        steuerung = SpielSteuerung(alleLevel: level, kapitel: kapitel, index: index, fortschritt: fortschritt)
        spielZurueck = .levelwahl
        bildschirm = .spiel
    }
}

/// Münzen und Sterne als kleine Anzeige
struct KontoAnzeige: View {
    @ObservedObject var fortschritt: Fortschritt

    var body: some View {
        HStack(spacing: 14) {
            Text("⭐ " + String(fortschritt.sterneGesamt))
            Text("🪙 " + String(fortschritt.muenzen))
        }
        .font(Stil.schrift(16))
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Stil.flaeche)
        .overlay(Rectangle().stroke(Color.black, lineWidth: 2))
    }
}

// MARK: - Titel

struct TitelAnsicht: View {
    @ObservedObject var fortschritt: Fortschritt
    let allein: () -> Void
    let zuZweit: () -> Void
    let bonus: () -> Void
    let weiter: () -> Void
    let shop: () -> Void
    let erfolge: () -> Void
    let statistik: () -> Void
    let anleitung: () -> Void
    let editor: () -> Void
    let spielstaende: () -> Void

    private var standName: String {
        Spielstaende.liste().first { $0.id == fortschritt.stand }?.name ?? ""
    }

    var body: some View {
        VStack(spacing: 22) {
            HStack {
                Button("💾 " + standName, action: spielstaende)
                    .buttonStyle(PixelKnopf())
                    .help("Spielstände wechseln, anlegen oder löschen")
                Spacer()
                KontoAnzeige(fortschritt: fortschritt)
            }
            HStack(spacing: 6) {
                PixelBild(name: "kiste", groesse: 64)
                Image(nsImage: Grafik.nsFigur(fortschritt.aussehen[0], groesse: 96)).interpolation(.high)
                Image(nsImage: Grafik.nsFigur(fortschritt.aussehen[1], groesse: 96)).interpolation(.high)
                PixelBild(name: "kugelRot", groesse: 64)
            }
            Text("PIXELSCHIEBER")
                .font(Stil.schrift(48))
                .foregroundColor(Stil.akzent)
                .shadow(color: Stil.rot, radius: 0, x: 4, y: 4)
            Text("Schieben · Rollen · Rätseln")
                .font(Stil.schrift(16))
                .foregroundColor(Stil.gedimmt)
            Button("▶  Weiterspielen", action: weiter)
                .buttonStyle(PixelKnopf(farbe: Stil.gruen))
                .keyboardShortcut(.defaultAction)
            HStack(alignment: .top, spacing: 14) {
                VStack(spacing: 12) {
                    Button("Allein spielen", action: allein).buttonStyle(PixelKnopf())
                    Button("Zu zweit spielen", action: zuZweit).buttonStyle(PixelKnopf(farbe: Stil.lila))
                    Button("💎 Bonuslevel", action: bonus).buttonStyle(PixelKnopf(farbe: Stil.petrol))
                }
                VStack(spacing: 12) {
                    Button("🛍 Shop", action: shop).buttonStyle(PixelKnopf(farbe: Color(Grafik.ui("#c07a20"))))
                    Button("🏅 Erfolge", action: erfolge).buttonStyle(PixelKnopf())
                    Button("📊 Statistik", action: statistik).buttonStyle(PixelKnopf())
                }
            }
            HStack(spacing: 12) {
                Button("Anleitung", action: anleitung).buttonStyle(PixelKnopf())
                Button("🛠 Level-Editor", action: editor).buttonStyle(PixelKnopf(farbe: Stil.petrol))
                TonKnopf()
            }
        }
        .padding(32)
    }
}

// MARK: - Levelauswahl

struct LevelwahlAnsicht: View {
    let alleLevel: [Level]
    let kapitelListe: [EingebauteLevel.Kapitel]
    let modus: Modus
    @ObservedObject var fortschritt: Fortschritt
    let waehle: (Int) -> Void
    let zurueck: () -> Void

    private let spalten = [GridItem(.adaptive(minimum: 190), spacing: 14)]

    private var titel: String {
        switch modus {
        case .allein: return "LEVELAUSWAHL"
        case .zuZweit: return "ZU ZWEIT"
        case .bonus: return "BONUSLEVEL"
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Button("← Zurück", action: zurueck)
                    .buttonStyle(PixelKnopf())
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Text(titel).font(Stil.schrift(26)).foregroundColor(Stil.akzent)
                Spacer()
                Text("⭐ " + String(fortschritt.sterne(in: alleLevel)) + "/" + String(alleLevel.count * 3))
                    .font(Stil.schrift(14)).foregroundColor(Stil.gedimmt)
            }
            if modus == .zuZweit {
                Text("Pixi läuft mit den Pfeiltasten, Pixa mit W A S D. Ihr schafft jedes Level nur gemeinsam!")
                    .font(Stil.schrift(13)).foregroundColor(Stil.gedimmt)
            }
            if modus == .bonus {
                Text("Besonders schwere Level. Jedes wird mit Sternen freigeschaltet – du hast "
                     + String(fortschritt.sterneGesamt) + " ⭐.")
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

    private func offen(_ i: Int) -> Bool {
        if modus == .bonus { return fortschritt.sterneGesamt >= EingebauteLevel.bonusSchwelle(i) }
        return fortschritt.freigeschaltet(i, in: alleLevel)
    }

    private func zeichen(_ i: Int, offen: Bool) -> String {
        let level = alleLevel[i]
        let s = fortschritt.sterne(level)
        if s > 0 { return String(repeating: "★", count: s) + String(repeating: "☆", count: 3 - s) }
        if fortschritt.uebersprungen.contains(level.name) { return "⏭" }
        if offen { return "" }
        return modus == .bonus ? "🔒 " + String(EingebauteLevel.bonusSchwelle(i)) + "⭐" : "🔒"
    }

    private func kachel(_ i: Int) -> some View {
        let istOffen = offen(i)
        return Button { waehle(i) } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(String(format: "%02d", i + 1)).font(Stil.schrift(22))
                    Spacer()
                    Text(zeichen(i, offen: istOffen))
                        .font(Stil.schrift(16)).foregroundColor(Stil.akzent)
                }
                Text(alleLevel[i].name).font(Stil.schrift(13)).lineLimit(1)
                Text(fortschritt.bestwert(alleLevel[i]).map { "Bestwert: \($0) Züge" } ?? " ")
                    .font(Stil.schrift(11)).foregroundColor(Stil.gedimmt)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(istOffen ? Stil.flaeche : Stil.flaeche.opacity(0.4))
            .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
        }
        .buttonStyle(.plain)
        .disabled(!istOffen)
        .opacity(istOffen ? 1 : 0.5)
    }
}

// MARK: - Anleitung

struct AnleitungAnsicht: View {
    let zurueck: () -> Void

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
                    LegendenListe(eintraege: Legende.alle)
                    Text("Sterne und Münzen: Für jedes Level gibt es 1 bis 3 Sterne – drei, wenn du nah an der kürzesten Lösung bleibst. Neue Sterne bringen Münzen. Im Shop gibt es dafür Farben, Hüte, Spuren und Joker – Farbe, Hut und Spur stellst du für Pixi und Pixa getrennt ein. Der erste Tipp je Level ist gratis, jeder weitere kostet \(Artikel.tippPreis) Münzen. Ein Tipp zeigt auf dem Spielfeld, welches Teil du als Nächstes wohin schieben musst: Punkte für deinen Weg, ein Ring um das Teil und ein Pfeil zu seinem Ziel.")
                        .font(Stil.schrift(13)).fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                    Text("Tasten: Z oder ⌫ = Rückgängig · R = Neustart · T = Tipp · L = Legende · M = Musik an/aus · G = Geräusche an/aus · Esc = Levelauswahl · ⏎ = nächstes Level")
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
    @ObservedObject var fortschritt: Fortschritt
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
                    if !steuerung.neueErfolge.isEmpty {
                        VStack {
                            erfolgEinblendung
                            Spacer()
                        }
                        .padding(.top, 12)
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
            if let raum = steuerung.raumAnzeige {
                Text("🗺 " + raum).font(Stil.schrift(15))
            }
            if let seen = steuerung.seeAnzeige {
                HStack(spacing: 2) {
                    PixelBild(name: "seeBlauVoll", groesse: 28)
                    Text(seen).font(Stil.schrift(15))
                }
            }
            if !steuerung.level.startAepfel.isEmpty {
                HStack(spacing: 2) {
                    PixelBild(name: "apfel", groesse: 28)
                    Text(steuerung.apfelAnzeige).font(Stil.schrift(15))
                }
            }
            if steuerung.spiel.zustand.blitze > 0 {
                HStack(spacing: 2) {
                    PixelBild(name: "blitz", groesse: 28)
                    Text("× \(steuerung.spiel.zustand.blitze)").font(Stil.schrift(15))
                }
            }
            Text("Züge: \(steuerung.spiel.zuege)").font(Stil.schrift(16))
            Text("🪙 " + String(fortschritt.muenzen)).font(Stil.schrift(15))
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
            Button(steuerung.tippBeschriftung) { steuerung.zeigeTipp() }
                .buttonStyle(PixelKnopf(farbe: Stil.lila))
                .disabled(steuerung.suchtTipp || steuerung.spiel.gewonnen)
            Button("📖 Legende (L)") { steuerung.schalteLegende() }
                .buttonStyle(PixelKnopf(farbe: Stil.petrol))
                .popover(isPresented: $steuerung.legendeOffen, arrowEdge: .top) {
                    LegendenFenster(level: steuerung.level, nurNeu: steuerung.neueSymbole)
                }
            if fortschritt.joker > 0 && !steuerung.spiel.gewonnen && !fortschritt.geloest(steuerung.level) {
                Button("⏭ Joker (" + String(fortschritt.joker) + ")") { steuerung.ueberspringen() }
                    .buttonStyle(PixelKnopf(farbe: Color(Grafik.ui("#c07a20"))))
            }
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

    /// "34 Züge (beste Lösung: 30)"
    private var zugText: String {
        var t = String(steuerung.spiel.zuege) + " Züge"
        if let o = steuerung.level.optimal {
            // große Welten: die Zahl kommt aus der Musterlösung (sie ist so kurz wie möglich gesucht)
            let art = steuerung.level.optimalGeschaetzt ? "Musterlösung" : "kürzeste Lösung"
            t += " (" + art + ": " + String(o) + ")"
        }
        return t
    }

    private var erfolgEinblendung: some View {
        VStack(spacing: 6) {
            ForEach(steuerung.neueErfolge) { e in
                HStack(spacing: 10) {
                    Text(e.symbol).font(.system(size: 28))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Erfolg: " + e.titel).font(Stil.schrift(15)).foregroundColor(Stil.akzent)
                        Text(e.beschreibung + " · +" + String(e.belohnung) + " 🪙").font(Stil.schrift(12))
                    }
                }
            }
        }
        .padding(14)
        .background(Stil.hintergrund.opacity(0.95))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Stil.akzent, lineWidth: 3))
        .transition(.move(edge: .top))
    }

    private var gewonnenTafel: some View {
        VStack(spacing: 14) {
            Text("GESCHAFFT!").font(Stil.schrift(36)).foregroundColor(Stil.akzent)
            if let e = steuerung.ergebnis {
                Text(String(repeating: "★", count: e.sterne) + String(repeating: "☆", count: 3 - e.sterne))
                    .font(Stil.schrift(40)).foregroundColor(Stil.akzent)
            }
            Text(zugText).font(Stil.schrift(18))
            if let e = steuerung.ergebnis, e.muenzen > 0 {
                Text("+" + String(e.muenzen) + " 🪙").font(Stil.schrift(20)).foregroundColor(Stil.akzent)
            }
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
