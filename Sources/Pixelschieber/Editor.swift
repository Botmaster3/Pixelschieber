import AppKit
import SchiebeKern
import SwiftUI

/// Selbst gebaute Level, gespeichert als Leveltext (wie in EingebauteLevel.swift).
@MainActor
final class EigeneLevel: ObservableObject {
    static let shared = EigeneLevel()
    /// Namen eigener Level beginnen mit diesem Zeichen (nie gleich wie ein eingebautes Level).
    static let vorsilbe = "★ "

    /// Je Level ein Text "= Name\n; optimal N\n<Zeilen>\n---"
    @Published private(set) var texte: [String]
    private let speicher: UserDefaults

    init(speicher: UserDefaults = .standard) {
        self.speicher = speicher
        texte = speicher.stringArray(forKey: "eigeneLevel") ?? []
    }

    var level: [Level] {
        texte.compactMap { try? Level.ladeAlle(aus: $0).first }
    }

    static func istEigenes(_ level: Level) -> Bool { level.name.hasPrefix(vorsilbe) }

    /// Speichert (oder ersetzt) ein Level. `optimal` nur, wenn der Löser es geprüft hat.
    func speichere(name: String, zeilen: [String], optimal: Int?) {
        let voll = EigeneLevel.vorsilbe + name
        var text = "= " + voll + "\n"
        if let o = optimal { text += "; optimal " + String(o) + "\n" }
        text += zeilen.joined(separator: "\n") + "\n---"
        texte.removeAll { $0.hasPrefix("= " + voll + "\n") }
        texte.append(text)
        speicher.set(texte, forKey: "eigeneLevel")
    }

    func loesche(_ level: Level) {
        texte.removeAll { $0.hasPrefix("= " + level.name + "\n") }
        speicher.set(texte, forKey: "eigeneLevel")
    }
}

/// Ein Werkzeug der Palette: Levelzeichen, Bild und Name.
struct EditorWerkzeug: Identifiable {
    let zeichen: Character
    let bild: String
    let name: String
    var drehung: Double = 0
    var id: Character { zeichen }

    static let alle: [EditorWerkzeug] = [
        EditorWerkzeug(zeichen: "#", bild: "mauer", name: "Mauer"),
        EditorWerkzeug(zeichen: " ", bild: "garten1", name: "Boden"),
        EditorWerkzeug(zeichen: "@", bild: "pixiVorne1", name: "Pixi"),
        EditorWerkzeug(zeichen: "&", bild: "pixaVorne1", name: "Pixa (zu zweit)"),
        EditorWerkzeug(zeichen: "X", bild: "ausgangZu", name: "Ausgang"),
        EditorWerkzeug(zeichen: "K", bild: "kiste", name: "Kiste"),
        EditorWerkzeug(zeichen: "r", bild: "kugelRot", name: "Kugel rot"),
        EditorWerkzeug(zeichen: "b", bild: "kugelBlau", name: "Kugel blau"),
        EditorWerkzeug(zeichen: "g", bild: "kugelGruen", name: "Kugel grün"),
        EditorWerkzeug(zeichen: "R", bild: "seeRot", name: "See rot"),
        EditorWerkzeug(zeichen: "B", bild: "seeBlau", name: "See blau"),
        EditorWerkzeug(zeichen: "G", bild: "seeGruen", name: "See grün"),
        EditorWerkzeug(zeichen: "u", bild: "pfuetzeRot", name: "Pfütze rot"),
        EditorWerkzeug(zeichen: "w", bild: "pfuetzeBlau", name: "Pfütze blau"),
        EditorWerkzeug(zeichen: "y", bild: "pfuetzeGruen", name: "Pfütze grün"),
        EditorWerkzeug(zeichen: "O", bild: "grube", name: "Grube"),
        EditorWerkzeug(zeichen: "A", bild: "apfel", name: "Apfel"),
        EditorWerkzeug(zeichen: "k", bild: "schluessel", name: "Schlüssel"),
        EditorWerkzeug(zeichen: "T", bild: "tuer", name: "Gartentor"),
        EditorWerkzeug(zeichen: "P", bild: "druckplatte", name: "Druckplatte"),
        EditorWerkzeug(zeichen: "D", bild: "torZu", name: "Gittertor"),
        EditorWerkzeug(zeichen: "N", bild: "knopf", name: "Knopf"),
        EditorWerkzeug(zeichen: "M", bild: "knopfTorZu", name: "Knopftor zu"),
        EditorWerkzeug(zeichen: "H", bild: "knopfTorOffen", name: "Knopftor offen"),
        EditorWerkzeug(zeichen: "E", bild: "eis", name: "Eis"),
        EditorWerkzeug(zeichen: "J", bild: "trampolin", name: "Trampolin"),
        EditorWerkzeug(zeichen: "C", bild: "broeckel", name: "Bröckelboden"),
        EditorWerkzeug(zeichen: "Z", bild: "blitz", name: "Blitz"),
        EditorWerkzeug(zeichen: "S", bild: "fels", name: "Felsbrocken"),
        EditorWerkzeug(zeichen: "Q", bild: "kaefer", name: "Käfer ↔"),
        EditorWerkzeug(zeichen: "W", bild: "kaefer", name: "Käfer ↕", drehung: 90),
        EditorWerkzeug(zeichen: ">", bild: "pfeil", name: "Einbahn →"),
        EditorWerkzeug(zeichen: "<", bild: "pfeil", name: "Einbahn ←", drehung: 180),
        EditorWerkzeug(zeichen: "^", bild: "pfeil", name: "Einbahn ↑", drehung: -90),
        EditorWerkzeug(zeichen: "v", bild: "pfeil", name: "Einbahn ↓", drehung: 90),
        EditorWerkzeug(zeichen: "F", bild: "farbtopf", name: "Farbtopf"),
    ]

    static func zu(_ c: Character) -> EditorWerkzeug? { alle.first { $0.zeichen == c } }
}

/// Bilder für den Editor einmal rendern und behalten (das Raster hat viele Felder).
enum EditorBilder {
    private static var cache: [String: NSImage] = [:]

    static func bild(_ name: String) -> NSImage {
        if let b = cache[name] { return b }
        let b = Grafik.nsBild(name, groesse: 48)
        cache[name] = b
        return b
    }
}

/// Der Level-Editor: Feld malen, prüfen, speichern, spielen.
struct EditorAnsicht: View {
    @ObservedObject var eigene: EigeneLevel
    let zurueck: () -> Void
    /// Level zum Ausprobieren starten (Index in `eigene.level`)
    let spiele: (Level) -> Void

    @State private var breite = 12
    @State private var hoehe = 9
    @State private var felder: [[Character]] = EditorAnsicht.leer(12, 9)
    @State private var werkzeug: Character = "#"
    @State private var name = "Mein Level"
    @State private var meldung = "Wähle links ein Teil und male es ins Feld (Klicken oder Ziehen)."
    @State private var prueft = false
    @State private var geprueft: Int?

    private let kante: CGFloat = 40

    static func leer(_ b: Int, _ h: Int) -> [[Character]] {
        (0..<h).map { y in (0..<b).map { x in (x == 0 || y == 0 || x == b - 1 || y == h - 1) ? "#" : " " } }
    }

    private var zeilen: [String] { felder.map { String($0) } }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button("← Zurück", action: zurueck)
                    .buttonStyle(PixelKnopf())
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Text("LEVEL-EDITOR").font(Stil.schrift(26)).foregroundColor(Stil.akzent)
                Spacer()
                TextField("Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
            }
            HStack(alignment: .top, spacing: 14) {
                palette
                VStack(alignment: .leading, spacing: 10) {
                    groesse
                    ScrollView([.horizontal, .vertical]) { raster }
                    Text(meldung).font(Stil.schrift(13)).foregroundColor(Stil.akzent)
                        .fixedSize(horizontal: false, vertical: true)
                    knoepfe
                }
                eigeneListe
            }
        }
        .padding(20)
    }

    private var palette: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.fixed(52)), GridItem(.fixed(52))], spacing: 6) {
                ForEach(EditorWerkzeug.alle) { w in
                    Button {
                        werkzeug = w.zeichen
                    } label: {
                        ZStack {
                            Image(nsImage: EditorBilder.bild("garten1")).resizable()
                            Image(nsImage: EditorBilder.bild(w.bild)).resizable().rotationEffect(.degrees(w.drehung))
                        }
                        .frame(width: 44, height: 44)
                        .overlay(RoundedRectangle(cornerRadius: 4)
                            .stroke(werkzeug == w.zeichen ? Stil.akzent : Color.black, lineWidth: werkzeug == w.zeichen ? 4 : 1))
                    }
                    .buttonStyle(.plain)
                    .help(w.name)
                }
            }
            .padding(4)
        }
        .frame(width: 124)
    }

    private var groesse: some View {
        HStack(spacing: 16) {
            Stepper("Breite: " + String(breite), value: $breite, in: 5...20)
                .onChange(of: breite) { _ in passeGroesseAn() }
            Stepper("Höhe: " + String(hoehe), value: $hoehe, in: 5...14)
                .onChange(of: hoehe) { _ in passeGroesseAn() }
            if let w = EditorWerkzeug.zu(werkzeug) {
                Text("Werkzeug: " + w.name).font(Stil.schrift(13))
            }
        }
        .font(Stil.schrift(13))
    }

    private var raster: some View {
        VStack(spacing: 0) {
            ForEach(0..<felder.count, id: \.self) { y in
                HStack(spacing: 0) {
                    ForEach(0..<felder[y].count, id: \.self) { x in
                        feld(x, y)
                    }
                }
            }
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0).onChanged { wert in
            let x = Int(wert.location.x / kante)
            let y = Int(wert.location.y / kante)
            setze(x, y)
        })
        .overlay(Rectangle().stroke(Color.black, lineWidth: 2))
    }

    private func feld(_ x: Int, _ y: Int) -> some View {
        let c = felder[y][x]
        let boden = (x + y) % 2 == 0 ? "garten1" : "garten2"
        return ZStack {
            if c == "#" {
                Image(nsImage: EditorBilder.bild("mauer")).resizable()
            } else {
                Image(nsImage: EditorBilder.bild(boden)).resizable()
                if c != " ", let w = EditorWerkzeug.zu(c) {
                    Image(nsImage: EditorBilder.bild(w.bild)).resizable().rotationEffect(.degrees(w.drehung))
                }
            }
        }
        .frame(width: kante, height: kante)
    }

    private var knoepfe: some View {
        HStack(spacing: 10) {
            Button("Neu") {
                felder = EditorAnsicht.leer(breite, hoehe)
                geprueft = nil
                meldung = "Leeres Feld."
            }
            .buttonStyle(PixelKnopf())
            Button(prueft ? "Prüfe …" : "✓ Prüfen") { pruefe() }
                .buttonStyle(PixelKnopf(farbe: Stil.lila))
                .disabled(prueft)
            Button("💾 Speichern") { speichere() }
                .buttonStyle(PixelKnopf(farbe: Stil.petrol))
            Button("▶ Spielen") { spieleJetzt() }
                .buttonStyle(PixelKnopf(farbe: Stil.gruen))
        }
    }

    private var eigeneListe: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("EIGENE LEVEL").font(Stil.schrift(15)).foregroundColor(Stil.akzent)
            if eigene.level.isEmpty {
                Text("Noch keine gespeichert.").font(Stil.schrift(12)).foregroundColor(Stil.gedimmt)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(eigene.level, id: \.name) { l in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(String(l.name.dropFirst(EigeneLevel.vorsilbe.count))).font(Stil.schrift(13))
                            HStack(spacing: 6) {
                                Button("Laden") { lade(l) }.buttonStyle(PixelKnopf())
                                Button("▶") { spiele(l) }.buttonStyle(PixelKnopf(farbe: Stil.gruen))
                                Button("🗑") { eigene.loesche(l) }.buttonStyle(PixelKnopf(farbe: Stil.rot))
                            }
                        }
                    }
                }
            }
        }
        .frame(width: 220)
    }

    // MARK: - Aktionen

    private func setze(_ x: Int, _ y: Int) {
        guard felder.indices.contains(y), felder[y].indices.contains(x), felder[y][x] != werkzeug else { return }
        // Pixi, Pixa und der Ausgang gibt es nur einmal
        if "@&X".contains(werkzeug) {
            for yy in felder.indices {
                for xx in felder[yy].indices where felder[yy][xx] == werkzeug { felder[yy][xx] = " " }
            }
        }
        felder[y][x] = werkzeug
        geprueft = nil
    }

    private func passeGroesseAn() {
        var neu = EditorAnsicht.leer(breite, hoehe)
        for y in 1..<(hoehe - 1) where y < felder.count - 1 {
            for x in 1..<(breite - 1) where x < felder[y].count - 1 {
                neu[y][x] = felder[y][x]
            }
        }
        felder = neu
        geprueft = nil
    }

    private func level() -> Level? {
        do {
            return try Level(name: EigeneLevel.vorsilbe + name, zeilen: zeilen, optimal: geprueft)
        } catch Level.Fehler.keineSpielfigur {
            meldung = "Es fehlt noch Pixi."
        } catch Level.Fehler.keinAusgang {
            meldung = "Es fehlt noch ein Ausgang."
        } catch {
            meldung = "Das Level ist so nicht lesbar."
        }
        return nil
    }

    private func pruefe() {
        guard let l = level() else { return }
        prueft = true
        meldung = "Ich suche eine Lösung …"
        Task {
            let weg = await Task.detached(priority: .userInitiated) { Loeser.loese(l, grenze: 1_500_000) }.value
            prueft = false
            if let w = weg {
                geprueft = w.count
                meldung = "Lösbar! Kürzeste Lösung: " + String(w.count) + " Züge. (Wird beim Speichern für die Sterne gemerkt.)"
            } else {
                geprueft = nil
                meldung = "Keine Lösung gefunden – das Level ist nicht lösbar oder zu groß zum Durchrechnen."
            }
        }
    }

    private func speichere() {
        guard level() != nil else { return }
        let n = name.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty else { meldung = "Gib dem Level einen Namen."; return }
        eigene.speichere(name: n, zeilen: zeilen, optimal: geprueft)
        meldung = "Gespeichert: " + n + (geprueft == nil ? " (noch nicht geprüft)" : "")
    }

    private func spieleJetzt() {
        guard let l = level() else { return }
        speichere()
        spiele(l)
    }

    private func lade(_ l: Level) {
        hoehe = l.hoehe
        breite = l.breite
        guard let text = eigene.texte.first(where: { $0.hasPrefix("= " + l.name + "\n") }) else { return }
        let roh = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        let zeilen = roh.filter { !$0.hasPrefix("=") && !$0.hasPrefix(";") && $0 != "---" }
        felder = (0..<l.hoehe).map { y in
            let z = y < zeilen.count ? Array(zeilen[y]) : []
            return (0..<l.breite).map { x in x < z.count ? z[x] : " " }
        }
        name = String(l.name.dropFirst(EigeneLevel.vorsilbe.count))
        geprueft = l.optimal
        meldung = "Geladen: " + name
    }
}
