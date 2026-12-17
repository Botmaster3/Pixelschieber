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
; ---------- Design „Sommergarten“: gemähter Rasen, Sandsteinmauern ----------
= garten1
rechteck 0 0 64 64 #92d46c
ellipse 18 20 8 4 #9cdb76
ellipse 46 46 9 5 #9cdb76
vieleck 12,32 14,25 16,32 #7cc057
vieleck 44,20 46,13 48,20 #7cc057
= garten2
rechteck 0 0 64 64 #86c962
ellipse 44 18 8 4 #8fd06b
vieleck 22,48 24,41 26,48 #72b54f
kreis 50 50 2 #ffffff
kreis 53 50 2 #ffffff
kreis 51.5 48 2 #ffffff
kreis 51.5 52 2 #ffffff
kreis 51.5 50 1.5 #f6c445
= gartenSchatten
rechteck 0 0 64 10 #3a5a2060>#3a5a2000
= mauer
rechteck 0 0 64 64 #efe0bc
rechteck 1 1 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 33 1 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck -15 17 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 17 17 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 49 17 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 1 33 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 33 33 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck -15 49 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 17 49 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 49 49 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
kreis 12 40 2.5 #8cc060a0
kreis 46 9 2 #8cc060a0
= mauerFront
rechteck 0 0 64 64 #efe0bc
rechteck 1 1 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 33 1 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck -15 17 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 17 17 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 49 17 30 14 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 1 33 30 12 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 33 33 30 12 r=2 #f6ead0>#e8d6ac rand #c8b07c 1
rechteck 0 46 64 18 #d4bc8c>#b89c68
linie 0 46 64 46 #a8885a 1.5
linie 21 47 21 64 #a8885a 1.2
linie 43 47 43 64 #a8885a 1.2

; ---------- Design „Bauklötze“: helle Platten, Holzklötze ----------
= platte1
rechteck 0 0 64 64 #f7f0e2
rechteck 0.5 0.5 63 63 r=3 #f7f0e2 rand #e4d8c0 1
= platte2
rechteck 0 0 64 64 #f1e7d4
rechteck 0.5 0.5 63 63 r=3 #f1e7d4 rand #e0d2b6 1
= plattenSchatten
rechteck 0 0 64 12 #6a5a3050>#6a5a3000
= klotz
rechteck 0 0 64 64 #2f8f8a
rechteck 3 3 58 58 r=8 #4fc0b8>#2f9a93 rand #1d6a66 1.5
rechteck 9 7 30 6 r=3 #ffffff50
= klotzFront
rechteck 0 0 64 64 #2f8f8a
rechteck 3 3 58 46 r=8 #4fc0b8>#2f9a93 rand #1d6a66 1.5
rechteck 9 7 30 6 r=3 #ffffff50
rechteck 3 44 58 18 r=6 #24807a>#1a5e5a rand #134a46 1.5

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

= kugelGruen
kreis 32 31 21 #a8f0a0*#1f8a2a rand #0c4a12 2.5
ellipse 25 22 7 5 #ffffffb0
kreis 22 20 2 #ffffff

; ---------- Seen (passende Kugel versinkt, danach schwimmt dort eine Seerose) ----------
= seeUfer
ellipse 32 34 29 25 #b89868 rand #6a5030 1.5
ellipse 32 34 26 22 #8a6a40
linie 8 22 6 12 #3a8a2a 2
linie 10 22 12 11 #3a8a2a 2
ellipse 6 11 1.5 4 #7a5020
= seeGlanz
ellipse 24 28 8 3 #ffffff70
ellipse 40 41 6 2 #ffffff50
= seeRot
kopie seeUfer 0 0
ellipse 32 34 24 20 #ff9a88*#b02a20
kopie seeGlanz 0 0
= seeBlau
kopie seeUfer 0 0
ellipse 32 34 24 20 #9ad0ff*#1d54b8
kopie seeGlanz 0 0
= seeGruen
kopie seeUfer 0 0
ellipse 32 34 24 20 #a8f0a0*#1f8a3a
kopie seeGlanz 0 0
= seerose
ellipse 33 38 16 11 #7ae070*#2a8a2a rand #1a5a1a 1.2
vieleck 33,38 49,34 49,40 #00000000
kreis 26 32 5 #ffd0e0 rand #d06080 1
kreis 34 31 5 #ffd0e0 rand #d06080 1
kreis 30 25 5 #ffd0e0 rand #d06080 1
kreis 30 30 3 #f0c040 rand #a07010 0.8
= seeRotVoll
kopie seeRot 0 0
kopie seerose 0 0
vieleck 34,38 50,34 50,40 #b02a20
= seeBlauVoll
kopie seeBlau 0 0
kopie seerose 0 0
vieleck 34,38 50,34 50,40 #1d54b8
= seeGruenVoll
kopie seeGruen 0 0
kopie seerose 0 0
vieleck 34,38 50,34 50,40 #1f8a3a

; ---------- Farbpfützen: färben rollende Kugeln um ----------
= pfuetzeRot
ellipse 32 36 22 14 #ff9a88*#c0302ab0 rand #b02a20 1.5
ellipse 26 32 5 2 #ffffffa0
kreis 47 25 3 #ff9a88 rand #b02a20 1
= pfuetzeBlau
ellipse 32 36 22 14 #9ad0ff*#2a64d0b0 rand #1d54b8 1.5
ellipse 26 32 5 2 #ffffffa0
kreis 47 25 3 #9ad0ff rand #1d54b8 1
= pfuetzeGruen
ellipse 32 36 22 14 #a8f0a0*#2a9a3ab0 rand #1f8a3a 1.5
ellipse 26 32 5 2 #ffffffa0
kreis 47 25 3 #a8f0a0 rand #1f8a3a 1

; ---------- Druckplatte und Gittertor (gelber Punkt = gehören zusammen) ----------
= druckplatte
rechteck 12 12 40 40 r=6 #c8c4b8>#8e8a7e rand #5a564c 2
rechteck 17 17 30 30 r=4 #e0dcd0>#a8a498
kreis 32 32 5 #f0c040 rand #8a6a10 1.2
= druckplatteUnten
rechteck 12 12 40 40 r=6 #a8a498>#7e7a6e rand #5a564c 2
rechteck 17 19 30 30 r=4 #c8c4b8>#98948a
kreis 32 34 5 #ffe070 rand #8a6a10 1.2
= gitter
rechteck 4 6 56 52 r=3 #6a6a78>#44444e rand #22222a 2
linie 14 10 14 54 #b8b8c8 4
linie 25 10 25 54 #b8b8c8 4
linie 39 10 39 54 #b8b8c8 4
linie 50 10 50 54 #b8b8c8 4
rechteck 4 28 56 6 #8a8a98
= torZu
kopie gitter 0 0
kreis 32 31 4.5 #f0c040 rand #8a6a10 1.2
= torOffen
rechteck 4 50 56 8 r=2 #6a6a78>#44444e rand #22222a 1.5
kreis 32 54 2.5 #f0c040
= knopfTorZu
kopie gitter 0 0
kreis 32 31 4.5 #ff6a5a rand #6a0a10 1.2
= knopfTorOffen
rechteck 4 50 56 8 r=2 #6a6a78>#44444e rand #22222a 1.5
kreis 32 54 2.5 #ff6a5a

; ---------- Knopf (schaltet die Tore mit rotem Punkt um) ----------
= knopf
rechteck 12 18 40 36 r=6 #c8c4b8>#8e8a7e rand #5a564c 2
ellipse 32 38 13 5 #8a1a14
rechteck 19 30 26 8 #c0202a
ellipse 32 29 13 8 #ff8a7a*#d0302a rand #6a0a10 1.5
ellipse 28 27 4 2 #ffffffa0
= knopfGedrueckt
rechteck 12 18 40 36 r=6 #c8c4b8>#8e8a7e rand #5a564c 2
ellipse 32 37 13 6 #8a1a14
ellipse 32 35 13 7 #ff8a7a*#d0302a rand #6a0a10 1.5
ellipse 28 33 4 2 #ffffffa0

; ---------- Apfel ----------
= apfel
ellipse 32 56 12 3 #10300a50
kreis 32 37 15 #ff7a6a*#c0202a rand #6a0a10 1.6
ellipse 26 30 4 3 #ffffffa0
linie 32 23 34 15 #6a4a20 2.5
vieleck 34,19 44,13 46,19 38,23 #5cc04a rand #2a6a1e 1

; ---------- Trampolin ----------
= trampolin
ellipse 32 50 24 6 #10300a50
linie 14 36 12 52 #505050 3
linie 50 36 52 52 #505050 3
ellipse 32 34 22 10 #3a3a48 rand #202028 2
ellipse 32 33 18 7 #ff6a5a>#c0302a
ellipse 26 31 6 2 #ffffff80

; ---------- Eis ----------
= eis
rechteck 1 1 62 62 r=6 #e8f8ff>#a8d8f0 rand #78b0d0 1.5
linie 12 16 26 10 #ffffffd0 3
linie 34 46 50 38 #ffffffd0 3
linie 40 18 46 15 #ffffffa0 2

; ---------- Bröckelboden ----------
= broeckel
rechteck 3 3 58 58 r=4 #c8a878>#9a7a50 rand #6a5030 1.5
linie 12 20 26 30 #5a4028 2
linie 26 30 22 44 #5a4028 2
linie 26 30 42 26 #5a4028 2
linie 42 26 52 36 #5a4028 2
linie 42 26 44 12 #5a4028 2
kreis 18 50 2 #8a6a40
kreis 48 50 2.5 #8a6a40

; ---------- Käfer (schaut nach rechts, wird gedreht) ----------
= kaefer
ellipse 32 56 20 4 #10300a40
linie 22 18 16 10 #2a2a38 2.5
linie 32 16 32 8 #2a2a38 2.5
linie 42 18 48 10 #2a2a38 2.5
linie 22 46 16 54 #2a2a38 2.5
linie 32 48 32 56 #2a2a38 2.5
linie 42 46 48 54 #2a2a38 2.5
ellipse 30 32 18 15 #8ab8ff*#2a52c0 rand #142a6a 2
linie 12 32 46 32 #142a6a 1.5
kreis 24 25 3 #142a6a
kreis 24 39 3 #142a6a
kreis 36 24 2.5 #142a6a
kreis 36 40 2.5 #142a6a
ellipse 24 27 5 3 #ffffff70
kreis 50 32 8 #3a3a4a rand #1a1a24 1.5
kreis 53 28 2.6 #ffffff
kreis 53 36 2.6 #ffffff
kreis 54 28 1.2 #1a1a24
kreis 54 36 1.2 #1a1a24
linie 56 26 62 20 #1a1a24 1.5
linie 56 38 62 44 #1a1a24 1.5

; ---------- Blitz und Felsbrocken ----------
= blitz
kreis 32 32 20 #ffe070*#f0a020 rand #8a5a10 2
vieleck 35,15 23,35 31,35 27,49 42,28 33,28 #ffffff rand #8a5a10 1.2
= fels
ellipse 32 52 22 6 #10300a50
vieleck 12,48 10,32 20,18 38,14 52,24 54,44 44,52 #b8b4ac>#77736c rand #3e3c38 2
linie 22 26 30 22 #ffffff80 2.5
linie 34 40 44 36 #5a585490 2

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

; ---------- Tunnel: Röhre im Boden, Ringfarbe zeigt das Paar ----------
= tunnelRoehre
ellipse 32 58 24 4 #10300a50
ellipse 32 52 26 9 #6a9a48 rand #3c6a2a 1.5
kreis 32 33 22 #d0d0d8>#7a7a86 rand #3a3a44 2
linie 32 11 32 15 #5a5a66 1.2
linie 11 33 15 33 #5a5a66 1.2
linie 49 33 53 33 #5a5a66 1.2
linie 17 18 20 21 #5a5a66 1.2
linie 47 18 44 21 #5a5a66 1.2
kreis 32 34 13 #000000*#2a2a3a
kreis 28 30 3 #ffffff30
= tunnel1
kopie tunnelRoehre
kreis 32 34 16.5 - rand #b46ae0 3.5
kreis 32 6 2.8 #e8c8ff rand #6a2a90 1
= tunnel2
kopie tunnelRoehre
kreis 32 34 16.5 - rand #ff9a30 3.5
kreis 28 6 2.6 #ffe0b0 rand #8a4a08 1
kreis 36 6 2.6 #ffe0b0 rand #8a4a08 1
= tunnel3
kopie tunnelRoehre
kreis 32 34 16.5 - rand #30c8d8 3.5
kreis 25 6.5 2.4 #c8f8ff rand #0a5a68 1
kreis 32 5.5 2.4 #c8f8ff rand #0a5a68 1
kreis 39 6.5 2.4 #c8f8ff rand #0a5a68 1

; ---------- Farbtopf ----------
= farbtopf
ellipse 32 58 20 4 #10300a50
rechteck 14 24 36 32 r=6 #d8dce4>#9aa0ac rand #4a4e58 2
ellipse 32 24 18 6 #c8ccd6 rand #4a4e58 2
ellipse 32 24 15 4.5 #ffd93b
ellipse 26 23.5 5 2.4 #ff7ab0
ellipse 37 24.5 5 2.2 #6ad0ff
vieleck 20,24 23,24 23,36 21.5,39 20,36 #ffd93b
vieleck 40,24 43,24 43,32 41.5,35 40,32 #ff7ab0
linie 14 34 50 34 #7a808c 1.2
linie 14 46 50 46 #7a808c 1.2
ellipse 22 30 3 6 #ffffff60

; ---------- Farbspuren (halb durchsichtig über dem Boden) ----------
= farbePixi
kreis 32 32 17 #ffd23cb0
kreis 18 22 6 #ffd23cb0
kreis 47 42 7 #ffd23cb0
kreis 44 17 4 #ffd23cb0
kreis 17 46 4.5 #ffd23cb0
kreis 26 26 5 #fff2a0a0
= farbePixa
kreis 32 32 17 #ff78b4b0
kreis 46 21 6 #ff78b4b0
kreis 18 41 7 #ff78b4b0
kreis 21 16 4 #ff78b4b0
kreis 48 46 4.5 #ff78b4b0
kreis 26 26 5 #ffd0e4a0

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

; ---------- Körper (Skins) für Pixi und Pixa ----------
= koerper_gelb
kreis 32 37 20 #fff6b0*#f0a418 rand #9a5a08 2.2
ellipse 25 28 6 4 #ffffffb0
= koerperGedrueckt_gelb
ellipse 32 39 22 18 #fff6b0*#f0a418 rand #9a5a08 2.2
ellipse 25 31 6 3.5 #ffffffb0
= koerper_rosa
kreis 32 37 20 #ffe0ec*#e8508a rand #8a1a4a 2.2
ellipse 25 28 6 4 #ffffffb0
= koerperGedrueckt_rosa
ellipse 32 39 22 18 #ffe0ec*#e8508a rand #8a1a4a 2.2
ellipse 25 31 6 3.5 #ffffffb0
= koerper_minze
kreis 32 37 20 #e0fff0*#3cc48a rand #146a44 2.2
ellipse 25 28 6 4 #ffffffb0
= koerperGedrueckt_minze
ellipse 32 39 22 18 #e0fff0*#3cc48a rand #146a44 2.2
ellipse 25 31 6 3.5 #ffffffb0
= koerper_ozean
kreis 32 37 20 #d0f4ff*#1e8ed0 rand #0a4a7a 2.2
ellipse 25 28 6 4 #ffffffb0
= koerperGedrueckt_ozean
ellipse 32 39 22 18 #d0f4ff*#1e8ed0 rand #0a4a7a 2.2
ellipse 25 31 6 3.5 #ffffffb0
= koerper_erdbeere
kreis 32 37 20 #ffc8c0*#d8283a rand #7a0e18 2.2
ellipse 25 28 6 4 #ffffffb0
ellipse 22 46 0.9 1.4 #ffe8a0
ellipse 30 52 0.9 1.4 #ffe8a0
ellipse 42 47 0.9 1.4 #ffe8a0
ellipse 47 38 0.9 1.4 #ffe8a0
= koerperGedrueckt_erdbeere
ellipse 32 39 22 18 #ffc8c0*#d8283a rand #7a0e18 2.2
ellipse 25 31 6 3.5 #ffffffb0
= koerper_lila
kreis 32 37 20 #f4e0ff*#9a4ad8 rand #4a1a7a 2.2
ellipse 25 28 6 4 #ffffffb0
= koerperGedrueckt_lila
ellipse 32 39 22 18 #f4e0ff*#9a4ad8 rand #4a1a7a 2.2
ellipse 25 31 6 3.5 #ffffffb0
= koerper_nacht
kreis 32 37 20 #9aa8d8*#232a58 rand #0a0e2a 2.2
ellipse 25 28 6 4 #ffffffb0
kreis 40 30 1 #ffffffd0
kreis 44 42 0.8 #ffffffd0
kreis 22 44 0.9 #ffffffd0
kreis 35 50 0.7 #ffffffd0
= koerperGedrueckt_nacht
ellipse 32 39 22 18 #9aa8d8*#232a58 rand #0a0e2a 2.2
ellipse 25 31 6 3.5 #ffffffb0
= koerper_gold
kreis 32 37 20 #fffbd0*#d4a017 rand #6a4a00 2.2
ellipse 25 28 6 4 #ffffffb0
vieleck 44,26 45,29 48,30 45,31 44,34 43,31 40,30 43,29 #ffffff
= koerperGedrueckt_gold
ellipse 32 39 22 18 #fffbd0*#d4a017 rand #6a4a00 2.2
ellipse 25 31 6 3.5 #ffffffb0

; ---------- Hüte und Zubehör (Position wie Pflänzchen) ----------
= hutKrone
vieleck 19,19 18,7 24,12 32,3 40,12 46,7 45,19 #fff2a0>#d4a017 rand #6a4a00 1.4
kreis 32 12 2.2 #e83a5a rand #6a0a1a 0.8
kreis 24 15 1.6 #3a9aff rand #0a3a6a 0.8
kreis 40 15 1.6 #3ac06a rand #0a5a2a 0.8
= hutZylinder
ellipse 32 18 15 3.5 #2a2a36 rand #101018 1
rechteck 23 1 18 17 r=2 #4a4a5a>#22222c rand #101018 1.2
rechteck 23 12 18 3.5 #d0304a
= hutMuetze
ellipse 32 20 17 9 #4a8ae8>#2a5ab8 rand #12306a 1.2
rechteck 15 17 34 5 r=2.5 #f4f4f4 rand #a0a0a8 1
kreis 32 9 4.5 #ffffff rand #a0a0a8 1
= hutSchleife
vieleck 38,17 30,10 30,24 #ff5a8a rand #8a1a3a 1.2
vieleck 38,17 46,10 46,24 #ff5a8a rand #8a1a3a 1.2
kreis 38 17 3 #ff8ab0 rand #8a1a3a 1
= brilleSonne
linie 22 33 42 33 #1a1a22 1.6
rechteck 18 30 13 8 r=3 #1a1a22*#3a3a4a rand #000000 1
rechteck 33 30 13 8 r=3 #1a1a22*#3a3a4a rand #000000 1
linie 21 32 25 32 #ffffff90 1
linie 36 32 40 32 #ffffff90 1
= brilleSonneSeite
rechteck 34 30 13 8 r=3 #1a1a22*#3a3a4a rand #000000 1
linie 37 32 41 32 #ffffff90 1
linie 26 33 34 33 #1a1a22 1.4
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
        "garten1", "garten2", "gartenSchatten", "mauer", "mauerFront",
        "platte1", "platte2", "plattenSchatten", "klotz", "klotzFront",
        "kiste", "objektSchatten", "kugelRot", "kugelBlau", "kugelGruen", "grube", "schluessel",
        "seeRot", "seeBlau", "seeGruen", "seeRotVoll", "seeBlauVoll", "seeGruenVoll",
        "pfuetzeRot", "pfuetzeBlau", "pfuetzeGruen", "druckplatte", "druckplatteUnten", "torZu", "torOffen",
        "knopfTorZu", "knopfTorOffen", "knopf", "knopfGedrueckt", "apfel", "trampolin", "eis", "broeckel",
        "blitz", "fels", "kaefer",
        "tuer", "ausgangZu", "portal1", "portal2", "portal3", "pfeil",
        "tunnel1", "tunnel2", "tunnel3", "farbtopf", "farbePixi", "farbePixa",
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

    /// Namensteil einer Farbe in Bildnamen (kugelRot, seeGruen …)
    static func farbTeil(_ f: Farbe) -> String {
        switch f {
        case .rot: return "Rot"
        case .blau: return "Blau"
        case .gruen: return "Gruen"
        }
    }

    /// Bild für ein Geländefeld (nil = nur Boden). `an`: Tor offen, Platte belegt bzw. Knopf gedrückt.
    static func bildName(fuer g: Gelaende, ausgangOffen offen: Bool, an: Bool = false) -> String? {
        switch g {
        case .boden: return nil
        case .wand: return "mauer"
        case .ausgang: return offen ? "portal1" : "ausgangZu"
        case .see(let f): return "see" + farbTeil(f)
        case .grube: return "grube"
        case .tuer: return "tuer"
        case .einbahn: return "pfeil"
        case .tunnel(let n): return tunnelName(n)
        case .farbtopf: return "farbtopf"
        case .druckplatte: return an ? "druckplatteUnten" : "druckplatte"
        case .plattenTor: return an ? "torOffen" : "torZu"
        case .knopf: return an ? "knopfGedrueckt" : "knopf"
        case .knopfTor: return an ? "knopfTorOffen" : "knopfTorZu"
        case .trampolin: return "trampolin"
        case .eis: return "eis"
        case .broeckel: return "broeckel"
        case .pfuetze(let f): return "pfuetze" + farbTeil(f)
        case .fels: return "fels"
        }
    }

    static func textur(fuer g: Gelaende, ausgangOffen offen: Bool, an: Bool = false) -> SKTexture? {
        if g == .ausgang && offen { return portalTexturen[0] }
        return bildName(fuer: g, ausgangOffen: offen, an: an).map { textur($0) }
    }

    /// tunnel1 … tunnel3 (die Farben wiederholen sich ab Paar 4)
    static func tunnelName(_ nummer: Int) -> String {
        let nr: Int = (max(1, nummer) - 1) % 3 + 1
        return "tunnel" + String(nr)
    }

    /// Farbklecks der Figur (0 = Pixi gelb, 1 = Pixa rosa)
    static func farbName(_ figur: Int) -> String {
        figur == 0 ? "farbePixi" : "farbePixa"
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

    static func bildName(fuer art: ObjektArt) -> String {
        switch art {
        case .kiste: return "kiste"
        case .kugel(let f): return "kugel" + farbTeil(f)
        }
    }

    static func textur(fuer art: ObjektArt) -> SKTexture {
        textur(bildName(fuer: art))
    }


    static var portalTexturen: [SKTexture] {
        [textur("portal1"), textur("portal2"), textur("portal3")]
    }

    // MARK: - Figuren mit Skin und Hut

    /// Teil eines zusammengesetzten Bildes: Bildname und Verschiebung
    typealias Teil = (name: String, dx: CGFloat, dy: CGFloat)

    enum FigurBild { case stehen, laufen, blinzeln }

    /// Bild für Hut/Zubehör auf dem Kopf (die Sonnenbrille sitzt im Gesicht, nicht auf dem Kopf)
    static func hutBild(_ hut: String) -> String? {
        switch hut {
        case "hut.spross": return "pixiSpross"
        case "hut.blume": return "pixaBlume"
        case "hut.muetze": return "hutMuetze"
        case "hut.schleife": return "hutSchleife"
        case "hut.zylinder": return "hutZylinder"
        case "hut.krone": return "hutKrone"
        default: return nil
        }
    }

    /// Die Teile einer Figur: Schatten, Körper in Skinfarbe, Hut, Gesicht.
    static func figurTeile(_ a: FigurAussehen, richtung r: Richtung, bild: FigurBild) -> [Teil] {
        let skin = a.skin.replacingOccurrences(of: "skin.", with: "")
        let gedrueckt = bild == .laufen
        let dy: CGFloat = gedrueckt ? 2.5 : 0
        let hutDy: CGFloat = gedrueckt ? 4 : 0
        let koerper = (gedrueckt ? "koerperGedrueckt_" : "koerper_") + skin
        var t: [Teil] = [("pixiSchatten", 0, 0), (koerper, 0, 0)]
        let hut = hutBild(a.hut)
        let brille = a.hut == "hut.brille"
        switch r {
        case .runter:
            if let h = hut { t.append((h, 0, hutDy)) }
            t.append((bild == .blinzeln ? "pixiAugenZu" : "pixiAugen", 0, dy))
            t.append(("pixiMund", 0, dy))
            if brille { t.append(("brilleSonne", 0, dy)) }
        case .hoch:
            if let h = hut { t.append((h, 0, hutDy)) }
        case .links, .rechts:
            if let h = hut { t.append((h, -2, hutDy)) }
            t.append(("pixiAugenSeite", 0, dy))
            t.append(("pixiMundSeite", 0, dy))
            if brille { t.append(("brilleSonneSeite", 0, dy)) }
        }
        return t
    }

    /// Mehrere Bilder übereinander gezeichnet
    static func bild(teile: [Teil], pixel: Int = aufloesung) -> CGImage? {
        guard let ctx = kontext(pixel: pixel) else { return nil }
        for teil in teile {
            zeichne(teil.name, in: ctx, dx: teil.dx, dy: teil.dy)
        }
        return ctx.makeImage()
    }

    static func textur(teile: [Teil]) -> SKTexture {
        let schluessel = teile.map { "\($0.name)@\($0.dx),\($0.dy)" }.joined(separator: "+")
        if let t = cache[schluessel] { return t }
        let t = bild(teile: teile).map { SKTexture(cgImage: $0) } ?? SKTexture()
        t.filteringMode = .linear
        cache[schluessel] = t
        return t
    }

    /// Zwei Laufbilder je Blickrichtung (links = rechts gespiegelt).
    static func spielerTexturen(_ r: Richtung, aussehen a: FigurAussehen) -> [SKTexture] {
        [textur(teile: figurTeile(a, richtung: r, bild: .stehen)), textur(teile: figurTeile(a, richtung: r, bild: .laufen))]
    }

    static func blinzelTextur(aussehen a: FigurAussehen) -> SKTexture {
        textur(teile: figurTeile(a, richtung: .runter, bild: .blinzeln))
    }

    /// Figur von vorne als Bild für Menüs und Shop
    static func nsFigur(_ a: FigurAussehen, groesse: CGFloat) -> NSImage {
        let pixel = max(16, Int(groesse * 2))
        guard let cg = bild(teile: figurTeile(a, richtung: .runter, bild: .stehen), pixel: pixel) else {
            return NSImage(size: NSSize(width: groesse, height: groesse))
        }
        return NSImage(cgImage: cg, size: NSSize(width: groesse, height: groesse))
    }

    /// Farben für Funken je Objekt.
    static func funkenFarben(_ art: ObjektArt) -> [NSColor] {
        switch art {
        case .kiste: return [ui("#c08040"), ui("#7a4a20"), ui("#e0b070")]
        case .kugel(.rot): return [ui("#ff8a7a"), ui("#d0342a"), ui("#ffd0c0")]
        case .kugel(.blau): return [ui("#8ac8ff"), ui("#2a64d0"), ui("#d0ecff")]
        case .kugel(.gruen): return [ui("#a8f0a0"), ui("#1f8a2a"), ui("#e0ffd8")]
        }
    }

    static var objektSchattenTextur: SKTexture { textur("objektSchatten") }
    static var schluesselTextur: SKTexture { textur("schluessel") }

    /// Farbe für Oberfläche und Funken aus "#rrggbb".
    static func ui(_ hex: String) -> NSColor {
        guard let c = farbe(hex: hex), let n = NSColor(cgColor: c) else { return .magenta }
        return n
    }
}

/// Das Aussehen eines Levels. Die Kapitel wechseln sich ab.
enum Thema: Int, CaseIterable {
    /// Gemähter Rasen im Schachbrettmuster, Sandsteinmauern
    case sommergarten
    /// Helle Spielfeldplatten, erhabene Holzklötze
    case baukloetze

    /// Kapitel 1, 3, 5 … Sommergarten, Kapitel 2, 4, 6 … Bauklötze
    static func fuer(kapitel: Int) -> Thema {
        kapitel % 2 == 0 ? .sommergarten : .baukloetze
    }

    /// Thema für ein Level: nach dem Kapitel, in dem es liegt.
    static func fuer(index: Int, in kapitel: [EingebauteLevel.Kapitel]) -> Thema {
        fuer(kapitel: kapitel.firstIndex { $0.level.contains(index) } ?? 0)
    }

    /// Boden im Schachbrettmuster
    func boden(_ p: Punkt) -> String {
        let gerade = (p.x + p.y) % 2 == 0
        switch self {
        case .sommergarten: return gerade ? "garten1" : "garten2"
        case .baukloetze: return gerade ? "platte1" : "platte2"
        }
    }

    /// Schatten unter einer Wand
    var schatten: String { self == .sommergarten ? "gartenSchatten" : "plattenSchatten" }

    /// Wand; `front`, wenn darunter Boden liegt (dann sieht man die Vorderseite)
    func wand(front: Bool) -> String {
        switch self {
        case .sommergarten: return front ? "mauerFront" : "mauer"
        case .baukloetze: return front ? "klotzFront" : "klotz"
        }
    }

    /// Holzrahmen ums Spielbrett: außen, Kante, innen
    var rahmen: (aussen: String, kante: String, innen: String) {
        self == .sommergarten ? ("#d6b884", "#967446", "#be9e68") : ("#b07846", "#6e4624", "#966236")
    }

    /// Rasen rund ums Brett
    var hintergrund: String { self == .sommergarten ? "#4a963c" : "#5ca84c" }
}
