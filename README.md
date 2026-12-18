# Pixelschieber

Ein Rätselspiel im Garten für macOS, geschrieben in Swift (SwiftUI + SpriteKit).
Du steuerst **Pixi**, einen fröhlichen gelben Ball, Feld für Feld durch Gärten und Bauklotz-Welten, schiebst Kisten, lässt Kugeln rollen,
füllst Seen und Gruben, sammelst Äpfel und Schlüssel und findest den Weg zum Ausgang – mit eigener Musik und Retro-Geräuschen.

![Vorschau „Sommergarten“](docs/vorschau/spielfeld.png) ![Vorschau „Bauklötze“](docs/vorschau/spielfeld2.png)

Die Kapitel wechseln zwischen zwei Designs: **Sommergarten** (Rasen, Sandsteinmauern) und **Bauklötze**
(helle Platten, Holzklötze).

## Spielregeln

| Element | Zeichen in der Leveldatei | Verhalten |
|---|---|---|
| Pixi (Spielfigur) | `@` | bewegt sich ein Feld pro Tastendruck |
| Pixa (zweite Figur) | `&` | nur in den Leveln „Zu zweit“; Figuren blockieren sich gegenseitig, beide müssen zum Ausgang |
| Ausgangstür | `X` | Ziel. Geht erst auf, wenn **alle Seen gefüllt** und **alle Äpfel gegessen** sind |
| Kiste | `K` | wird ein Feld weit geschoben, nie zwei Dinge gleichzeitig |
| Kugel rot / blau / grün | `r` / `b` / `g` | **rollt**, bis sie anstößt. Versinkt im See ihrer Farbe und füllt ihn |
| See rot / blau / grün | `R` / `B` / `G` | nimmt nur die passende Kugel auf (danach blüht dort eine Seerose), sonst ein Hindernis |
| Farbpfütze rot / blau / grün | `u` / `w` / `y` | eine Kugel, die hindurchrollt, bekommt die Farbe der Pfütze |
| Apfel | `A` | drüberlaufen = essen; alle Äpfel müssen weg, bevor der Ausgang aufgeht |
| Druckplatte / Gittertor | `P` / `D` | die Gittertore sind offen, solange auf **jeder** Platte etwas steht (Kiste, Kugel oder Figur); steht etwas im Tor, bleibt es offen |
| Knopf / Knopftor | `N` / `M` (anfangs zu), `H` (anfangs offen) | jedes Betreten des Knopfs schaltet alle Knopftore um |
| Trampolin | `J` | Figur (und Kugel) springt über das nächste Feld, wenn dahinter Platz ist; Kisten passen nicht drauf |
| Eis | `E` | Figuren und Kisten rutschen weiter, bis etwas im Weg ist oder das Eis endet |
| Bröckelboden | `C` | bricht hinter der Figur zur Grube ein |
| Blitz / Felsbrocken | `Z` / `S` | Blitz aufsammeln, dann gegen den Felsen laufen: er wird gesprengt |
| Käfer | `Q` (waagerecht) / `W` (senkrecht) | läuft nach jedem Zug ein Feld, dreht an Hindernissen um; versperrt den Weg und drückt Druckplatten |
| Grube | `O` | Kiste oder Kugel hineinschieben, dann wird sie zu Boden |
| Schlüssel / Gartentor | `k` / `T` | Schlüssel aufsammeln. Jeder öffnet genau ein Tor |
| Einbahnfeld | `>` `<` `^` `v` | darf nur in Pfeilrichtung betreten werden, auch von Kisten und Kugeln |
| Tunnel | `1` … `9` (je zwei) | Figuren kommen an der Partneröffnung heraus; Kugeln rollen hindurch und weiter, Kisten nicht (nur noch im Editor) |
| Farbtopf | `F` | danach bemalt die Figur die nächsten 4 Felder, die sie verlässt – die andere Figur kommt dort nicht mehr drüber, Kugeln bleiben davor liegen |
| Wand (Mauer oder Klotz) | `#` | – |

**Tasten:** Pfeiltasten oder W A S D = bewegen · Z oder ⌫ = Rückgängig · R = Neustart · T = Tipp · L = Legende ·
M = Musik an/aus · G = Geräusche an/aus · Esc = Levelauswahl · ⏎ = nächstes Level (nach dem Gewinnen)

Die **Tipp-Funktion** rechnet vom aktuellen Stand aus den weiteren Lösungsweg aus und zeigt ihn **auf dem Spielfeld**:
Punkte für deinen Weg, ein Ring um das Teil, das du als Nächstes schieben musst, und ein Pfeil dorthin, wo es hin soll.
In den großen Welten hilft dabei eine gespeicherte Musterlösung. Der Tipp sagt auch, wenn man sich festgefahren hat.

Angefangene Level werden automatisch gespeichert und beim nächsten Mal fortgesetzt (R fängt neu an).
Hält man Z gedrückt, spult Rückgängig schnell zurück. In großen Welten zeigt die Kopfzeile, in welchem Raum
man ist und wie viele Seen schon gefüllt sind.

Mit dem **Level-Editor** (im Titelbild) baust du eigene Level: Teile aus der Palette ins Feld malen, mit
„Prüfen“ die kürzeste Lösung suchen lassen, speichern und spielen. Eigene Level bringen keine Sterne und Münzen.

Die **Legende** (Knopf „📖 Legende“ oder Taste L) erklärt alle Symbole des aktuellen Levels. Kommt ein Symbol
zum ersten Mal vor, öffnet sie sich von selbst – und zeigt dann nur die neuen Symbole.

Es gibt **110 Level in 14 Kapiteln**, langsam ansteigend: Zuerst lernt man jedes Element einzeln kennen
(Grundlagen, Schlüssel und Pfeile, Farben …), danach werden sie kombiniert, bis zu großen Meister-Rätseln.
Ab Level 81 folgen **30 große Welten** (18 × 12 Felder) in sechs Kapiteln: Druck und Äpfel, Glatteis,
Sprungbrett, Donnerwetter, Seenland und Große Expedition. Jede Welt besteht aus mehreren Räumen mit eigenen
Rätseln; über Einbahnfelder geht es von Raum zu Raum.
Jedes Level ist geprüft und lösbar (siehe „Level ändern“).
Gelöste Level und Bestwerte werden automatisch gespeichert.

Es gibt bis zu **6 Spielstände** (Knopf „💾“ oben links im Titelbild): neu anlegen, umbenennen, zwischen ihnen
wechseln, einzeln löschen oder alle auf einmal löschen. Jeder Spielstand hat eigene Sterne, Münzen, Käufe,
Erfolge, Statistik und angefangene Level. Eigene Level aus dem Editor und die Ton-Einstellungen gelten für alle.

## Installation auf dem Mac

Du brauchst **macOS 13 (Ventura) oder neuer**.

### Variante A: fertige App von GitHub herunterladen (ohne Xcode)

1. Auf GitHub im Repository auf **Actions → „Bauen und testen“** gehen und den neuesten grünen Lauf öffnen.
2. Unten bei **Artifacts** die Datei **Pixelschieber-App** herunterladen und entpacken. Darin liegt
   `Pixelschieber.zip`, auch diese entpacken.
3. `Pixelschieber.app` in den Ordner **Programme** ziehen.
4. Beim ersten Start meldet macOS, dass die App aus dem Internet kommt und nicht von einem
   registrierten Entwickler stammt. So startest du sie trotzdem:
   - **macOS 15 und neuer:** App doppelklicken, Meldung schließen. Dann **Systemeinstellungen →
     Datenschutz & Sicherheit**, ganz unten bei „Pixelschieber wurde blockiert“ auf **Dennoch öffnen** klicken.
   - **macOS 13/14:** Rechtsklick auf die App → **Öffnen** → **Öffnen**.
   - Alternativ im Terminal: `xattr -dr com.apple.quarantine /Applications/Pixelschieber.app`

### Variante B: selbst bauen

1. **Xcode** aus dem App Store installieren und einmal starten. Alternativ reichen die Command Line Tools:
   `xcode-select --install`.
2. Terminal öffnen:
   ```bash
   git clone https://github.com/<dein-benutzer>/pixelschieber.git
   cd pixelschieber
   ./scripts/baue-app.sh
   open build/Pixelschieber.app
   ```
3. Optional `build/Pixelschieber.app` in den Ordner **Programme** ziehen.

Zum Entwickeln: `Package.swift` in Xcode öffnen, Schema **Pixelschieber** wählen und mit ⌘R starten.
Alternativ im Terminal `swift run`. Tests laufen mit ⌘U bzw. `swift test`.

## Aufbau

```
Package.swift                       Swift-Paket (macOS 13+)
Sources/SchiebeKern/                Spiellogik ohne Oberfläche
  Typen.swift                       Punkt, Richtung, Gelände, Objekte
  Level.swift                       Level einlesen
  Spiel.swift                       Regeln, Züge, Rückgängig
  Loeser.swift                      Breitensuche (Tests) und Tipp (auch über die Musterlösung)
  EingebauteLevel.swift             alle Level als Text
Sources/Pixelschieber/              Die Mac-App
  PixelschieberApp.swift            Start, Fenster
  Ansichten.swift                   Titel, Levelauswahl, Anleitung, Spielbildschirm
  SpielSteuerung.swift              Tastatur, Rückgängig, Tipp, Fortschritt
  SpielSzene.swift                  SpriteKit-Spielfeld mit Animationen
  Grafik.swift                      alle Grafiken als Formbeschreibung im Code, scharf gerendert
  Klang.swift                       Musik und Geräusche, zur Laufzeit erzeugt (keine Sounddateien)
  Selbsttest.swift                  `--selbsttest <ordner>`: alle Bilder (PNG) und Klänge (WAV) erzeugen
  Fortschritt.swift                 gelöste Level und Bestwerte, mehrere Spielstände
  SpielstaendeAnsicht.swift         Spielstände wechseln, anlegen, umbenennen, löschen
  Legende.swift                     Symbole mit Erklärung (Anleitung und Legende im Spiel)
  Editor.swift                      Level-Editor und eigene Level
Tests/SchiebeKernTests/             Regel-Tests + „alle Level lösbar“
tools/modell.py                     Python-Referenz der Regeln + Löser (Level prüfen)
tools/generator.py                  sucht zufällige Level mit langen Lösungen
tools/levelfabrik.py                erzeugt schwierige Level (Bergsteigen), prüft jedes Element
tools/vorschau.py                   prüft die Grafik-Beschreibung, rendert Level-Vorschauen (PNG)
tools/optimal.py                    trägt die kürzeste Zugzahl je Level ein ("; optimal N", für die Sterne)
tools/schnellloeser.c               schneller Löser für die Levelfabrik (gleiche Regeln wie modell.py)
tools/weltfabrik.py                 baut große Welten aus mehreren Räumen (Musterlösung + kürzeste Zugzahl)
tools/weltpruefung.py               weist nach, dass die Musterlösung einer großen Welt die kürzeste ist
scripts/baue-app.sh                 baut build/Pixelschieber.app (Universal)
.github/workflows/bauen.yml         GitHub Actions: testen + App bauen
```

## Level ändern oder hinzufügen

Die Level stehen als Text in `Sources/SchiebeKern/EingebauteLevel.swift`:

```
= Name des Levels
#########
#@ r   R#
#       #
#X      #
#########
---
```

Danach prüfen, ob alle Level lösbar sind (läuft ohne Mac, nur Python 3 nötig):

```bash
python3 tools/modell.py
```

Neue Ideen sucht der Generator, zum Beispiel 10×7 Felder mit zwei Kugeln und passenden Löchern:

```bash
python3 tools/generator.py 10 7 "@ X r R b B" 5000 0.2
```

Gründlicher ist die Levelfabrik: Sie verändert Zufallslevel Schritt für Schritt, solange sie schwerer werden,
und behält nur Level, in denen jedes Element gebraucht wird. Die Rezepte (Größe, Elemente) stehen im Skript:

```bash
python3 tools/levelfabrik.py misch2 8      # 8 Versuche mit dem Rezept „misch2“, Ausgabe als JSON-Zeilen
```

Wenn sich die Spielregeln ändern, müssen `Spiel.swift` und `tools/modell.py` gleich bleiben.
Der Test `testAlleEingebautenLevelSindLoesbar` prüft das auf der Swift-Seite.

## Noch offen / Ideen

- Eigene Levelpakete laden und teilen

## Verlauf

- **1.10.0** (2026-12-18): Mehrere Spielstände (bis zu 6), einzeln oder alle löschbar. Große Welten zu zweit
  (Kapitel „Zu zweit unterwegs“ und „Große Reise“). Das Tunnel-Kapitel zu zweit heißt jetzt „Sprung und Rutsch“
  und hat neue Level mit Trampolin und Eis; zu zweit gibt es keine Tunnel mehr. Der Käfer als neues Element,
  neue Bonus-Schatzkammer „Käfergewölbe“ mit 6 großen Käferwelten. 16 der 21 großen Welten ohne bewiesene
  Bestzugzahl durch Welten mit bewiesener ersetzt. Erfolg „Sprungprofi“ statt „Tunnelratte“.
- **1.9.0** (2026-12-17): 30 große Welten (18 × 12) in sechs neuen Kapiteln, jede aus mehreren Räumen.
  Neue Elemente: Seen statt Löcher (mit Seerose, grüne Kugeln), Farbpfützen, Äpfel, Druckplatten mit
  Gittertoren, Knopf mit Knopftoren, Eis, Trampolin, Bröckelboden, Blitz und Felsbrocken. Tipps zeigen jetzt
  auf dem Spielfeld, was wohin geschoben werden muss. Legende der Symbole im Spiel (L). Neue Geräusche,
  Erfolge und Statistikwerte. Werkzeug `tools/weltfabrik.py`, schneller Löser mit allen Regeln. Spur im Shop für
  Pixi und Pixa getrennt wählbar.
- **1.8.0** (2026-12-16): Sterne (1–3 je Level, gemessen an der kürzesten Lösung) und Münzen; Shop mit Farben,
  Hüten, Spuren und Joker; 17 Erfolge; Statistik; Bonuslevel (mit Sternen freischaltbar); schwerere Zu-zweit-Level (Teamwork, Kugelbahn, Tunnel, Farbtöpfe); erster Tipp je
  Level gratis, weitere kosten Münzen. Neues Werkzeug `tools/optimal.py` trägt die kürzeste Zugzahl ein.
- **1.7.0** (2026-12-16): Tunnel und Farbtöpfe, zwei neue Kapitel für das Spiel zu zweit.
- **1.6.0** (2026-12-16): Zwei Designs im Wechsel je Kapitel: „Sommergarten“ und „Bauklötze“, Spielbrett im
  Holzrahmen auf Rasen.
- **1.5.0** (2026-12-16): Lautstärke von Musik und Geräuschen getrennt einstellbar (Knopf „🔊 Ton“ im Spiel
  und im Titel), Kapitel „Riesenabenteuer“ auf 10 Level ergänzt.
- **1.4.0** (2026-12-16): Spiel zu zweit: Pixi (Pfeiltasten) und Pixa (WASD) lösen 40 eigene Level in 4 Kapiteln
  gemeinsam, bis zu 15×11 Felder groß – keines ist allein schaffbar. Pixa ist ein rosa Ball mit Blümchen. Der Ausgang ist jetzt eine Holztür im Rundbogen,
  die aufschwingt, sobald alle Löcher gefüllt sind.
- **1.3.0** (2026-12-16): Grüne Wiese statt Verlies (Gras, Blumen, Hecken, Gartentor), feine Grafik
  statt grober Pixel (Formen mit Verläufen, hoch aufgelöst gerendert), neuer Ton über AVAudioPlayer,
  eigene Hintergrundmusik (M), Geräusche getrennt schaltbar (G), Selbsttest für Grafik und Klang.
  Pixi ist jetzt ein sonnengelber Ball mit Pflänzchen.
- **1.2.0** (2026-12-15): Soundeffekte (M schaltet den Ton an/aus), neue Grafik mit Schatten und
  Wandkanten, animiertes Portal, Funken-Effekte und ein neuer Pixi mit Laufanimation, Blickrichtung und Blinzeln.
- **1.1.0** (2026-12-15): 80 Level in 8 Kapiteln statt 18, sanft ansteigender Schwierigkeitsgrad.
- **1.0.0** (2026-12-15): erste Version mit 18 Leveln, Rückgängig, Tipp-Funktion, Bestwerten und
  pixelgenauer Grafik.
