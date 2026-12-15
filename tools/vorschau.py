#!/usr/bin/env python3
"""Prüft die Pixelgrafiken in Sources/Pixelschieber/PixelKunst.swift und rendert Level-Vorschauen.

Aufruf:
  python3 tools/vorschau.py                 nur prüfen (jedes Bild 16×16, nur Palettenfarben)
  python3 tools/vorschau.py 80 bild.png     zusätzlich Level 80 als PNG rendern (braucht Pillow)
  python3 tools/vorschau.py --blatt b.png   alle Sprites als Übersicht rendern (braucht Pillow)

Das Rendern bildet die Szene in SpielSzene.swift nach (Bodenvarianten, Wandkanten, Schatten).
"""
import re
import sys

WURZEL = __file__.rsplit("/", 2)[0]
QUELLE = WURZEL + "/Sources/Pixelschieber/PixelKunst.swift"
TAUSCH = {"rot": {"X": "r", "Y": "o", "Z": "p"}, "blau": {"X": "b", "Y": "c", "Z": "n"}}
PLATZHALTER = set("XYZ")  # werden je Kugel-/Lochfarbe ersetzt


def lies():
    text = open(QUELLE, encoding="utf-8").read()
    palette = {c: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4))
               for c, v in re.findall(r'"(.)": 0x([0-9A-Fa-f]{6})', text)}
    bilder = {}
    for name, inhalt in re.findall(r"static let (\w+) = \[\n((?:\s*\"[^\"]*\",\n)+)\s*\]", text):
        bilder[name] = re.findall(r'"([^"]*)"', inhalt)
    return palette, bilder


def pruefe(palette, bilder):
    fehler = []
    for name, zeilen in bilder.items():
        if len(zeilen) != 16:
            fehler.append(f"{name}: {len(zeilen)} Zeilen statt 16")
        for i, z in enumerate(zeilen):
            if len(z) != 16:
                fehler.append(f"{name}, Zeile {i + 1}: {len(z)} Zeichen statt 16")
            for c in z:
                if c != "." and c not in palette and c not in PLATZHALTER:
                    fehler.append(f"{name}, Zeile {i + 1}: unbekannte Farbe {c!r}")
    return fehler


def ersetze(bild, tausch):
    return ["".join(tausch.get(c, c) for c in z) for z in bild]


def drehe(bild, viertel):
    for _ in range(viertel % 4):
        bild = ["".join(bild[15 - y][x] for y in range(16)) for x in range(16)]
    return bild


def male(im, palette, bild, ox, oy, skala, spiegeln=False):
    for y, z in enumerate(bild):
        for x, c in enumerate(z):
            if c == ".":
                continue
            px = (15 - x) if spiegeln else x
            for dy in range(skala):
                for dx in range(skala):
                    im.putpixel((ox + px * skala + dx, oy + y * skala + dy), palette[c])


def rendere_level(nummer, pfad, skala=4):
    from PIL import Image

    sys.path.insert(0, WURZEL + "/tools")
    from modell import lade

    palette, b = lies()
    name, zeilen = lade(WURZEL + "/Sources/SchiebeKern/EingebauteLevel.swift")[nummer - 1]
    breite = max(len(z) for z in zeilen)
    zeilen = [z.ljust(breite) for z in zeilen]
    hoehe = len(zeilen)
    im = Image.new("RGB", (breite * 16 * skala, hoehe * 16 * skala), palette["k"])

    def an(x, y):
        return zeilen[y][x] if 0 <= x < breite and 0 <= y < hoehe else "#"

    loecher = sum(c in "RB" for z in zeilen for c in z)
    for y in range(hoehe):
        for x in range(breite):
            c = an(x, y)
            o = (x * 16 * skala, y * 16 * skala)
            if c == "#":
                male(im, palette, b["wandFront"] if an(x, y + 1) != "#" else b["wand"], *o, skala)
                continue
            male(im, palette, b["boden" + str((x * 7 + y * 13) % 3 + 1)], *o, skala)
            if an(x, y - 1) == "#":
                male(im, palette, b["schatten"], *o, skala)
            if c == "X":
                male(im, palette, b["portal1"] if loecher == 0 else b["ausgangZu"], *o, skala)
            elif c in "RB":
                male(im, palette, ersetze(b["loch"], TAUSCH["rot" if c == "R" else "blau"]), *o, skala)
            elif c == "O":
                male(im, palette, b["grube"], *o, skala)
            elif c == "T":
                male(im, palette, b["tuer"], *o, skala)
            elif c == "k":
                male(im, palette, b["schluessel"], *o, skala)
            elif c in "><v^":
                male(im, palette, drehe(b["pfeil"], {">": 0, "v": 1, "<": 2, "^": 3}[c]), *o, skala)
            elif c in "Krb":
                male(im, palette, b["objektSchatten"], *o, skala)
                bild = b["kiste"] if c == "K" else ersetze(b["kugel"], TAUSCH["rot" if c == "r" else "blau"])
                male(im, palette, bild, *o, skala)
            elif c == "@":
                male(im, palette, b["pixiVorne1"], *o, skala)
    im.save(pfad)
    print(f"Level {nummer} „{name}“ → {pfad}")


def rendere_blatt(pfad, skala=6):
    from PIL import Image

    palette, bilder = lies()
    namen = sorted(bilder)
    spalten = 8
    w = 16 * skala + 8
    im = Image.new("RGB", (spalten * w, ((len(namen) + spalten - 1) // spalten) * w), (40, 44, 60))
    for i, n in enumerate(namen):
        bild = ersetze(bilder[n], TAUSCH["rot"])
        male(im, palette, bild, (i % spalten) * w + 4, (i // spalten) * w + 4, skala)
    im.save(pfad)
    print(f"{len(namen)} Bilder → {pfad}")


if __name__ == "__main__":
    palette, bilder = lies()
    fehler = pruefe(palette, bilder)
    for f in fehler:
        print("FEHLER:", f)
    print(f"{len(bilder)} Pixelbilder, {len(palette)} Farben geprüft – {'OK' if not fehler else 'FEHLERHAFT'}")
    if fehler:
        sys.exit(1)
    if len(sys.argv) == 3 and sys.argv[1] == "--blatt":
        rendere_blatt(sys.argv[2])
    elif len(sys.argv) == 3:
        rendere_level(int(sys.argv[1]), sys.argv[2])
