import SchiebeKern
import SwiftUI

/// Spielstände verwalten: wechseln, neu anlegen, umbenennen, einzeln oder alle löschen.
struct SpielstaendeAnsicht: View {
    @ObservedObject var fortschritt: Fortschritt
    let zurueck: () -> Void

    @State private var liste = Spielstaende.liste()
    @State private var neuerName = ""
    @State private var umbenennen: String?
    @State private var umbenennenText = ""
    @State private var loeschen: Spielstaende.Eintrag?
    @State private var alleLoeschenFragen = false
    @State private var meldung: String?

    /// Kurzübersicht eines Spielstands: Sterne, Münzen, gelöste Level
    private func uebersicht(_ id: String) -> String {
        let f = id == fortschritt.stand ? fortschritt : Fortschritt(stand: id)
        let alle = EingebauteLevel.alle + EingebauteLevel.zuZweit + EingebauteLevel.bonus
        let geloest = alle.filter { f.geloest($0) }.count
        return "⭐ " + String(f.sterneGesamt) + "   🪙 " + String(f.muenzen) + "   🧩 " + String(geloest) + " / "
            + String(alle.count) + " gelöst"
    }

    private func aktualisiere() {
        liste = Spielstaende.liste()
        fortschritt.neuLaden()
    }

    var body: some View {
        VStack(spacing: 16) {
            MenueKopf(titel: "SPIELSTÄNDE", fortschritt: fortschritt, zurueck: zurueck)
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(liste) { e in zeile(e) }
                }
                .padding(4)
            }
            HStack(spacing: 10) {
                TextField("Name für neuen Spielstand", text: $neuerName)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 260)
                Button("＋ Neuer Spielstand") {
                    if let id = Spielstaende.neu(name: neuerName) {
                        neuerName = ""
                        fortschritt.wechsle(zu: id)
                        liste = Spielstaende.liste()
                        meldung = "Neuer Spielstand angelegt und geladen."
                    } else {
                        meldung = "Höchstens " + String(Spielstaende.hoechstens) + " Spielstände möglich."
                    }
                }
                .buttonStyle(PixelKnopf(farbe: Stil.gruen))
                Spacer()
                Button("🗑 Alle löschen") { alleLoeschenFragen = true }
                    .buttonStyle(PixelKnopf(farbe: Stil.rot))
            }
            if let m = meldung {
                Text(m).font(Stil.schrift(13)).foregroundColor(Stil.akzent)
            }
        }
        .padding(28)
        .alert("Spielstand löschen?", isPresented: Binding(get: { loeschen != nil }, set: { if !$0 { loeschen = nil } }),
               presenting: loeschen) { e in
            Button("Löschen", role: .destructive) {
                Spielstaende.loesche(e.id)
                aktualisiere()
                meldung = "„" + e.name + "“ wurde gelöscht."
            }
            Button("Abbrechen", role: .cancel) {}
        } message: { e in
            Text("„" + e.name + "“ mit allen Sternen, Münzen, Käufen und Erfolgen wird endgültig gelöscht.")
        }
        .alert("Alle Spielstände löschen?", isPresented: $alleLoeschenFragen) {
            Button("Alles löschen", role: .destructive) {
                Spielstaende.alleLoeschen()
                aktualisiere()
                meldung = "Alle Spielstände wurden gelöscht. Du beginnst neu."
            }
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Alle Spielstände werden endgültig gelöscht. Eigene Level aus dem Editor und die Ton-Einstellungen bleiben.")
        }
    }

    private func zeile(_ e: Spielstaende.Eintrag) -> some View {
        let aktiv = e.id == fortschritt.stand
        return HStack(spacing: 12) {
            Text(aktiv ? "▶" : "💾").font(.system(size: 26)).frame(width: 40)
            VStack(alignment: .leading, spacing: 4) {
                if umbenennen == e.id {
                    HStack {
                        TextField("Name", text: $umbenennenText)
                            .textFieldStyle(.roundedBorder)
                            .frame(maxWidth: 220)
                            .onSubmit { benenneUm(e) }
                        Button("OK") { benenneUm(e) }.buttonStyle(PixelKnopf())
                    }
                } else {
                    Text(e.name + (aktiv ? "  (aktiv)" : ""))
                        .font(Stil.schrift(16)).foregroundColor(aktiv ? Stil.akzent : Stil.text)
                }
                Text(uebersicht(e.id)).font(Stil.schrift(12)).foregroundColor(Stil.gedimmt)
            }
            Spacer()
            if !aktiv {
                Button("Laden") {
                    fortschritt.wechsle(zu: e.id)
                    meldung = "„" + e.name + "“ geladen."
                }
                .buttonStyle(PixelKnopf(farbe: Stil.gruen))
            }
            Button("✏️") {
                umbenennen = e.id
                umbenennenText = e.name
            }
            .buttonStyle(PixelKnopf())
            Button("🗑") { loeschen = e }
                .buttonStyle(PixelKnopf(farbe: Stil.rot))
        }
        .padding(12)
        .background(aktiv ? Stil.petrol : Stil.flaeche.opacity(0.7))
        .overlay(Rectangle().stroke(Color.black, lineWidth: 3))
    }

    private func benenneUm(_ e: Spielstaende.Eintrag) {
        Spielstaende.umbenennen(e.id, in: umbenennenText)
        umbenennen = nil
        liste = Spielstaende.liste()
    }
}
