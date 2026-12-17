import SchiebeKern
import SwiftUI

/// Ein Symbol mit Erklärung – für die Anleitung und die Legende im Spiel.
struct LegendenEintrag: Identifiable {
    let id: String
    let bild: String
    let name: String
    let text: String
    /// Kommt das Symbol in diesem Level vor?
    let kommtVor: (Level) -> Bool
}

enum Legende {
    private static func hat(_ l: Level, _ test: (Gelaende) -> Bool) -> Bool {
        l.alleFelder.contains { test(l.gelaende($0)) }
    }

    private static func objekt(_ l: Level, _ test: (ObjektArt) -> Bool) -> Bool {
        l.startObjekte.contains { test($0.art) }
    }

    static let alle: [LegendenEintrag] = [
        LegendenEintrag(id: "pixi", bild: "pixiVorne1", name: "Pixi",
                        text: "Das bist du – ein fröhlicher Ball. Pfeiltasten oder W A S D bewegen Pixi ein Feld weit.") { _ in true },
        LegendenEintrag(id: "pixa", bild: "pixaVorne1", name: "Pixa",
                        text: "Spielt zu zweit mit (W A S D). Pixi und Pixa können nicht durcheinander hindurch – eine rollende Kugel bleibt vor ihnen stehen. Beide müssen zum Ausgang.") {
            $0.starts.count > 1
        },
        LegendenEintrag(id: "ausgang", bild: "ausgangZu", name: "Ausgangstür",
                        text: "Geh hindurch, um das Level zu schaffen. Sie öffnet sich erst, wenn alle Seen gefüllt und alle Äpfel gegessen sind.") { _ in true },
        LegendenEintrag(id: "kiste", bild: "kiste", name: "Kiste",
                        text: "Lässt sich ein Feld weit schieben – aber nie zwei Dinge auf einmal.") {
            objekt($0) { $0 == .kiste }
        },
        LegendenEintrag(id: "kugel", bild: "kugelRot", name: "Kugel",
                        text: "Rollt, bis sie gegen etwas stößt. Versinkt im See ihrer Farbe und füllt ihn.") {
            objekt($0) { if case .kugel = $0 { return true } else { return false } }
        },
        LegendenEintrag(id: "see", bild: "seeBlau", name: "See",
                        text: "Nur die Kugel in derselben Farbe versinkt darin – danach blüht dort eine Seerose, über die du laufen kannst. Für alles andere ist der See ein Hindernis.") {
            hat($0) { if case .see = $0 { return true } else { return false } }
        },
        LegendenEintrag(id: "grube", bild: "grube", name: "Grube",
                        text: "Schiebe eine Kiste oder Kugel hinein, dann wird sie zu Boden.") {
            hat($0) { $0 == .grube }
        },
        LegendenEintrag(id: "schluessel", bild: "schluessel", name: "Schlüssel",
                        text: "Aufheben, indem du darüber läufst. Jeder Schlüssel öffnet genau ein Gartentor.") {
            !$0.startSchluessel.isEmpty
        },
        LegendenEintrag(id: "tuer", bild: "tuer", name: "Gartentor",
                        text: "Geht nur mit einem Schlüssel auf.") {
            hat($0) { $0 == .tuer }
        },
        LegendenEintrag(id: "einbahn", bild: "pfeil", name: "Einbahnfeld",
                        text: "Darf nur in Pfeilrichtung betreten werden – auch von Kisten und Kugeln. Zwischen den Räumen einer großen Welt geht es so nur vorwärts.") {
            hat($0) { if case .einbahn = $0 { return true } else { return false } }
        },
        LegendenEintrag(id: "apfel", bild: "apfel", name: "Apfel",
                        text: "Lauf darüber, um ihn zu essen. Erst wenn alle Äpfel gegessen sind, geht die Ausgangstür auf. Kisten und Kugeln halten vor Äpfeln an.") {
            !$0.startAepfel.isEmpty
        },
        LegendenEintrag(id: "druckplatte", bild: "druckplatte", name: "Druckplatte",
                        text: "Solange auf jeder Druckplatte etwas steht – eine Kiste, eine Kugel oder eine Figur –, sind die Gittertore offen. Geht es herunter, schließen sie sich wieder.") {
            hat($0) { $0 == .druckplatte }
        },
        LegendenEintrag(id: "gittertor", bild: "torZu", name: "Gittertor (gelb)",
                        text: "Gehört zu den Druckplatten (gelber Punkt). Steht gerade etwas im offenen Tor, bleibt es offen, bis es weg ist.") {
            hat($0) { $0 == .plattenTor }
        },
        LegendenEintrag(id: "knopf", bild: "knopf", name: "Knopf",
                        text: "Jedes Mal, wenn du auf den Knopf trittst, schalten die roten Tore um: zu wird auf, auf wird zu. Kisten und Kugeln drücken ihn nicht.") {
            hat($0) { $0 == .knopf }
        },
        LegendenEintrag(id: "knopftor", bild: "knopfTorZu", name: "Knopftor (rot)",
                        text: "Gehört zum Knopf (roter Punkt). Manche sind am Anfang offen, manche zu.") {
            hat($0) { if case .knopfTor = $0 { return true } else { return false } }
        },
        LegendenEintrag(id: "eis", bild: "eis", name: "Eis",
                        text: "Glatt! Du rutschst weiter, bis etwas im Weg ist oder das Eis aufhört. Kisten rutschen auch.") {
            hat($0) { $0 == .eis }
        },
        LegendenEintrag(id: "trampolin", bild: "trampolin", name: "Trampolin",
                        text: "Springst du darauf, fliegst du über das nächste Feld – auch über Mauern, Kisten und Seen –, wenn dahinter Platz zum Landen ist. Kugeln springen mit, Kisten passen nicht drauf.") {
            hat($0) { $0 == .trampolin }
        },
        LegendenEintrag(id: "broeckel", bild: "broeckel", name: "Bröckelboden",
                        text: "Hält genau einmal: Sobald du ihn verlässt, bricht er zu einer Grube ein. Kisten und Kugeln dürfen drüber.") {
            hat($0) { $0 == .broeckel }
        },
        LegendenEintrag(id: "pfuetze", bild: "pfuetzeGruen", name: "Farbpfütze",
                        text: "Eine Kugel, die hindurchrollt, nimmt die Farbe der Pfütze an – so passt sie in einen anderen See.") {
            hat($0) { if case .pfuetze = $0 { return true } else { return false } }
        },
        LegendenEintrag(id: "blitz", bild: "blitz", name: "Blitz",
                        text: "Aufheben, indem du darüber läufst. Mit einem Blitz sprengst du einen Felsbrocken weg: einfach dagegen laufen.") {
            !$0.startBlitze.isEmpty
        },
        LegendenEintrag(id: "fels", bild: "fels", name: "Felsbrocken",
                        text: "Viel zu schwer zum Schieben. Nur ein Blitz bekommt ihn weg.") {
            hat($0) { $0 == .fels }
        },
        LegendenEintrag(id: "kaefer", bild: "kaefer", name: "Käfer",
                        text: "Krabbelt nach jedem deiner Züge ein Feld weiter und dreht um, wenn etwas im Weg ist. Er versperrt den Weg, drückt aber auch Druckplatten. Sperr ihn mit einer Kiste ein!") {
            !$0.startKaefer.isEmpty
        },
        LegendenEintrag(id: "tunnel", bild: "tunnel1", name: "Tunnel",
                        text: "Wer in eine Röhre geht, kommt an der Röhre mit derselben Farbe wieder heraus. Kugeln rollen hindurch, Kisten nicht.") {
            hat($0) { if case .tunnel = $0 { return true } else { return false } }
        },
        LegendenEintrag(id: "farbtopf", bild: "farbtopf", name: "Farbtopf",
                        text: "Danach malt deine Figur die nächsten 4 Felder an, die sie verlässt. Über diese Farbe kann die andere Figur nicht mehr laufen, und rollende Kugeln bleiben davor liegen.") {
            hat($0) { $0 == .farbtopf }
        },
    ]

    /// Die Symbole, die in einem Level vorkommen.
    static func fuer(_ level: Level) -> [LegendenEintrag] {
        alle.filter { $0.kommtVor(level) }
    }

    private static let gesehenSchluessel = "legendeGesehen"

    /// Symbole dieses Levels, die noch nie erklärt wurden (und merkt sie sich als bekannt).
    static func neueSymbole(_ level: Level, speicher: UserDefaults = .standard) -> [LegendenEintrag] {
        var gesehen = Set(speicher.stringArray(forKey: gesehenSchluessel) ?? [])
        let eintraege = fuer(level)
        // Grundelemente kennt man aus der Anleitung
        let neu = eintraege.filter { !gesehen.contains($0.id) && !["pixi", "ausgang", "kiste"].contains($0.id) }
        gesehen.formUnion(eintraege.map(\.id))
        speicher.set(Array(gesehen), forKey: gesehenSchluessel)
        return neu
    }
}

/// Liste der Symbole mit Bild und Erklärung.
struct LegendenListe: View {
    let eintraege: [LegendenEintrag]
    var bildGroesse: CGFloat = 56

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(eintraege) { e in
                HStack(spacing: 14) {
                    PixelBild(name: e.bild, groesse: bildGroesse, mitWiese: true)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(e.name).font(Stil.schrift(15)).foregroundColor(Stil.akzent)
                        Text(e.text).font(Stil.schrift(13)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

/// Legende im Spiel: alle Symbole des Levels – oder nur die neuen, wenn sie sich von selbst öffnet.
struct LegendenFenster: View {
    let level: Level
    /// nicht leer: nur diese (neuen) Symbole erklären
    var nurNeu: [LegendenEintrag] = []

    var body: some View {
        let eintraege = nurNeu.isEmpty ? Legende.fuer(level) : nurNeu
        VStack(alignment: .leading, spacing: 12) {
            Text(nurNeu.isEmpty ? "LEGENDE – " + level.name : "NEU IN DIESEM LEVEL")
                .font(Stil.schrift(16)).foregroundColor(Stil.akzent)
            ScrollView {
                LegendenListe(eintraege: eintraege, bildGroesse: 44)
                    .padding(.trailing, 8)
            }
            if !nurNeu.isEmpty {
                Text("Alle Symbole: Taste L").font(Stil.schrift(12)).foregroundColor(Stil.gedimmt)
            }
        }
        .padding(18)
        .frame(width: 460, height: nurNeu.isEmpty ? 520 : CGFloat(110 + 80 * min(eintraege.count, 5)))
    }
}
