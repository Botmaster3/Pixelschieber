import SchiebeKern
import SwiftUI

/// Kopfzeile der Menüseiten: Zurück, Titel, Münzen und Sterne
struct MenueKopf: View {
    let titel: String
    @ObservedObject var fortschritt: Fortschritt
    let zurueck: () -> Void

    var body: some View {
        HStack {
            Button("← Zurück", action: zurueck)
                .buttonStyle(PixelKnopf())
                .keyboardShortcut(.cancelAction)
            Spacer()
            Text(titel).font(Stil.schrift(26)).foregroundColor(Stil.akzent)
            Spacer()
            KontoAnzeige(fortschritt: fortschritt)
        }
    }
}

// MARK: - Shop

struct ShopAnsicht: View {
    @ObservedObject var fortschritt: Fortschritt
    let zurueck: () -> Void
    /// Für wen Skins und Hüte gelten: 0 = Pixi, 1 = Pixa
    @State private var figur = 0
    @State private var meldung: String?

    private let spalten = [GridItem(.adaptive(minimum: 170), spacing: 12)]

    var body: some View {
        VStack(spacing: 16) {
            MenueKopf(titel: "SHOP", fortschritt: fortschritt, zurueck: zurueck)
            HStack(spacing: 20) {
                Image(nsImage: Grafik.nsFigur(fortschritt.aussehen[figur], groesse: 110)).interpolation(.high)
                VStack(alignment: .leading, spacing: 10) {
                    Picker("Für", selection: $figur) {
                        Text("Pixi").tag(0)
                        Text("Pixa").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 200)
                    Text("Münzen gibt es für jedes geschaffte Level und für neue Sterne.")
                        .font(Stil.schrift(12)).foregroundColor(Stil.gedimmt)
                    if let m = meldung {
                        Text(m).font(Stil.schrift(13)).foregroundColor(Stil.akzent)
                    }
                }
                Spacer()
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    abschnitt("FARBEN", art: .skin)
                    abschnitt("HÜTE & ZUBEHÖR", art: .hut)
                    abschnitt("SPUREN (FÜR BEIDE)", art: .spur)
                    abschnitt("JOKER", art: .joker)
                }
                .padding(4)
            }
        }
        .padding(28)
    }

    private func abschnitt(_ titel: String, art: Artikel.Art) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titel).font(Stil.schrift(16)).foregroundColor(Stil.akzent)
            LazyVGrid(columns: spalten, spacing: 12) {
                ForEach(Artikel.alle.filter { $0.art == art }) { a in
                    kachel(a)
                }
            }
        }
    }

    private func angelegt(_ a: Artikel) -> Bool {
        switch a.art {
        case .skin: return fortschritt.aussehen[figur].skin == a.id
        case .hut: return fortschritt.aussehen[figur].hut == a.id
        case .spur: return fortschritt.spur == a.id
        case .joker: return false
        }
    }

    @ViewBuilder
    private func vorschau(_ a: Artikel) -> some View {
        switch a.art {
        case .skin:
            let probe = FigurAussehen(skin: a.id, hut: fortschritt.aussehen[figur].hut)
            Image(nsImage: Grafik.nsFigur(probe, groesse: 64)).interpolation(.high)
        case .hut:
            let probe = FigurAussehen(skin: fortschritt.aussehen[figur].skin, hut: a.id)
            Image(nsImage: Grafik.nsFigur(probe, groesse: 64)).interpolation(.high)
        case .spur, .joker:
            Text(a.bild).font(.system(size: 40)).frame(width: 64, height: 64)
        }
    }

    private func kachel(_ a: Artikel) -> some View {
        let gekauft = a.art != .joker && fortschritt.besitzt(a)
        let istAngelegt = angelegt(a)
        return VStack(spacing: 6) {
            vorschau(a)
            Text(a.name).font(Stil.schrift(13)).lineLimit(1)
            if istAngelegt {
                Text("✓ Angelegt").font(Stil.schrift(12)).foregroundColor(Stil.akzent)
            } else if gekauft {
                Button("Anlegen") { fortschritt.waehle(a, figur: figur) }
                    .buttonStyle(PixelKnopf(farbe: Stil.gruen))
            } else {
                Button("Kaufen · " + String(a.preis) + " 🪙") { kaufe(a) }
                    .buttonStyle(PixelKnopf(farbe: fortschritt.muenzen >= a.preis ? Color(Grafik.ui("#c07a20")) : Stil.hintergrund))
                    .disabled(fortschritt.muenzen < a.preis)
            }
            if a.art == .joker {
                Text("Du hast " + String(fortschritt.joker)).font(Stil.schrift(11)).foregroundColor(Stil.gedimmt)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(istAngelegt ? Stil.petrol : Stil.flaeche)
        .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
    }

    private func kaufe(_ a: Artikel) {
        guard fortschritt.kaufe(a) else {
            meldung = "Dafür reichen die Münzen noch nicht."
            return
        }
        if a.art != .joker { fortschritt.waehle(a, figur: figur) }
        Klang.shared.spiele(.schluessel)
        let neu = fortschritt.pruefeErfolge()
        if let e = neu.first {
            meldung = a.name + " gekauft – Erfolg: " + e.titel + " (+" + String(e.belohnung) + " 🪙)"
        } else {
            meldung = a.name + " gekauft!"
        }
    }
}

// MARK: - Erfolge

struct ErfolgeAnsicht: View {
    @ObservedObject var fortschritt: Fortschritt
    let zurueck: () -> Void

    private let spalten = [GridItem(.adaptive(minimum: 260), spacing: 12)]

    var body: some View {
        VStack(spacing: 16) {
            MenueKopf(titel: "ERFOLGE", fortschritt: fortschritt, zurueck: zurueck)
            Text(String(fortschritt.erfolge.count) + " von " + String(Erfolg.alle.count) + " freigeschaltet")
                .font(Stil.schrift(14)).foregroundColor(Stil.gedimmt)
            ScrollView {
                LazyVGrid(columns: spalten, spacing: 12) {
                    ForEach(Erfolg.alle) { e in
                        kachel(e)
                    }
                }
                .padding(4)
            }
        }
        .padding(28)
        .onAppear { _ = fortschritt.pruefeErfolge() }
    }

    private func kachel(_ e: Erfolg) -> some View {
        let erreicht = fortschritt.erfolge.contains(e.id)
        return HStack(spacing: 12) {
            Text(erreicht ? e.symbol : "🔒").font(.system(size: 34)).frame(width: 48)
            VStack(alignment: .leading, spacing: 4) {
                Text(e.titel).font(Stil.schrift(15)).foregroundColor(erreicht ? Stil.akzent : Stil.text)
                Text(e.beschreibung).font(Stil.schrift(12))
                Text("Belohnung: " + String(e.belohnung) + " 🪙").font(Stil.schrift(11)).foregroundColor(Stil.gedimmt)
            }
            Spacer()
        }
        .padding(12)
        .background(erreicht ? Stil.petrol : Stil.flaeche.opacity(0.6))
        .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
        .opacity(erreicht ? 1 : 0.75)
    }
}

// MARK: - Statistik

struct StatistikAnsicht: View {
    @ObservedObject var fortschritt: Fortschritt
    let zurueck: () -> Void

    private let spalten = [GridItem(.adaptive(minimum: 220), spacing: 12)]

    private func geloest(_ level: [Level]) -> String {
        String(level.filter { fortschritt.geloest($0) }.count) + " / " + String(level.count)
    }

    private var spielzeit: String {
        let s = fortschritt.wert(.sekunden)
        let stunden = s / 3600
        let minuten = (s % 3600) / 60
        return String(stunden) + " h " + String(minuten) + " min"
    }

    private var zeilen: [(String, String, String)] {
        [
            ("🧩", "Level allein", geloest(EingebauteLevel.alle)),
            ("🤝", "Level zu zweit", geloest(EingebauteLevel.zuZweit)),
            ("💎", "Bonuslevel", geloest(EingebauteLevel.bonus)),
            ("⭐", "Sterne", String(fortschritt.sterneGesamt)),
            ("🪙", "Münzen", String(fortschritt.muenzen)),
            ("🏅", "Erfolge", String(fortschritt.erfolge.count) + " / " + String(Erfolg.alle.count)),
            ("👣", "Züge", String(fortschritt.wert(.zuege))),
            ("📦", "Kisten geschoben", String(fortschritt.wert(.kisten))),
            ("🔴", "Kugeln versenkt", String(fortschritt.wert(.kugeln))),
            ("🔑", "Schlüssel gefunden", String(fortschritt.wert(.schluessel))),
            ("🚪", "Tore geöffnet", String(fortschritt.wert(.tueren))),
            ("🕳", "Tunnel-Durchgänge", String(fortschritt.wert(.tunnel))),
            ("🎨", "Felder bemalt", String(fortschritt.wert(.bemalt))),
            ("🍎", "Äpfel gegessen", String(fortschritt.wert(.aepfel))),
            ("⚡", "Felsen gesprengt", String(fortschritt.wert(.felsen))),
            ("🤸", "Trampolinsprünge", String(fortschritt.wert(.spruenge))),
            ("💡", "Tipps genutzt", String(fortschritt.wert(.tipps))),
            ("🧠", "Level ohne Tipp", String(fortschritt.wert(.ohneTipp))),
            ("⏭", "Joker eingesetzt", String(fortschritt.wert(.joker))),
            ("⏱", "Spielzeit", spielzeit),
        ]
    }

    var body: some View {
        VStack(spacing: 16) {
            MenueKopf(titel: "STATISTIK", fortschritt: fortschritt, zurueck: zurueck)
            ScrollView {
                LazyVGrid(columns: spalten, spacing: 12) {
                    ForEach(zeilen.indices, id: \.self) { i in
                        let z = zeilen[i]
                        HStack(spacing: 10) {
                            Text(z.0).font(.system(size: 26))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(z.1).font(Stil.schrift(12)).foregroundColor(Stil.gedimmt)
                                Text(z.2).font(Stil.schrift(18))
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(Stil.flaeche)
                        .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
                    }
                }
                .padding(4)
            }
        }
        .padding(28)
    }
}
