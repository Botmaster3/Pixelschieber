#!/usr/bin/env python3
"""Prüft die Grafik-Beschreibung in Sources/Pixelschieber/Grafik.swift und rendert Vorschauen.

Aufruf:
  python3 tools/vorschau.py                 nur prüfen (Befehle lesbar, Farben gültig, alle Bilder da)
  python3 tools/vorschau.py 61 bild.png [skala] [sommergarten|baukloetze]
                                            zusätzlich Level 61 als PNG rendern (braucht numpy + Pillow)
  python3 tools/vorschau.py --blatt b.png   alle Bilder als Übersicht rendern (braucht numpy + Pillow)

Das Rendern bildet Grafik.swift und SpielSzene.swift nach (Wiesenvarianten, Heckenkanten, Schatten).
Die echte Ausgabe der App erzeugt `Pixelschieber --selbsttest <ordner>` (läuft in GitHub Actions).
"""
import re
import sys

WURZEL = __file__.rsplit("/", 2)[0]
QUELLE = WURZEL + "/Sources/Pixelschieber/Grafik.swift"
KANTE = 64
BENOETIGT = re.findall(r'"(\w+)"', open(QUELLE, encoding="utf-8").read().split("static let benoetigt = [", 1)[1].split("]", 1)[0])


def beschreibung():
    text = open(QUELLE, encoding="utf-8").read()
    return text.split('#"""', 1)[1].split('"""#', 1)[0]


FARBE = re.compile(r"^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$")


def farbe(t):
    t = t.lstrip("#")
    r, g, b = int(t[0:2], 16), int(t[2:4], 16), int(t[4:6], 16)
    a = int(t[6:8], 16) if len(t) == 8 else 255
    return (r, g, b, a)


def fuellung(t):
    if ">" in t:
        a, b = t.split(">")
        return ("linear", farbe(a), farbe(b))
    if "*" in t:
        a, b = t.split("*")
        return ("radial", farbe(a), farbe(b))
    return ("farbe", farbe(t))


def lies(text):
    bilder, name = {}, None
    for roh in text.split("\n"):
        z = roh.split(";")[0].strip()
        if not z:
            continue
        if z.startswith("= "):
            name = z[2:].strip()
            bilder[name] = []
            continue
        bilder[name].append(z.split())
    return bilder


def befehl(teile):
    art = teile[0]
    rest = teile[1:]
    rand = None
    if "rand" in rest:
        i = rest.index("rand")
        rand = (farbe(rest[i + 1]), float(rest[i + 2]))
        rest = rest[:i]
    radius = 0.0
    rest2 = []
    for t in rest:
        if t.startswith("r="):
            radius = float(t[2:])
        else:
            rest2.append(t)
    return art, rest2, radius, rand


def pruefe(text):
    """Gleiche Regeln wie Grafik.befehl(_:) in Swift."""
    fehler = []
    bilder, name = {}, None

    def ist_fuellung(t):
        if t == "-":
            return True
        for trenner in (">", "*"):
            if trenner in t:
                p = t.split(trenner)
                return len(p) == 2 and all(FARBE.match(x) for x in p)
        return bool(FARBE.match(t))

    def zahl(t):
        try:
            float(t)
            return True
        except ValueError:
            return False

    for nr, roh in enumerate(text.split("\n"), 1):
        z = roh.split(";")[0].strip()
        if not z:
            continue
        if z.startswith("= "):
            name = z[2:].strip()
            if name in bilder:
                fehler.append(f"Zeile {nr}: Bild „{name}“ doppelt")
            bilder[name] = []
            continue
        if name is None:
            fehler.append(f"Zeile {nr}: Befehl vor dem ersten Bildnamen")
            continue
        w = z.split()
        art, teile = w[0], w[1:]
        ok = True
        if "rand" in teile:
            i = teile.index("rand")
            ok = len(teile) > i + 2 and bool(FARBE.match(teile[i + 1])) and zahl(teile[i + 2])
            teile = teile[:i]
        teile = [t for t in teile if not (t.startswith("r=") and zahl(t[2:]))]
        if art == "kopie":
            ok = ok and 1 <= len(teile) <= 3
            if ok:
                bilder[name].append(teile[0])
        elif art == "linie":
            ok = ok and len(teile) == 6 and all(zahl(t) for t in teile[:4]) and bool(FARBE.match(teile[4])) and zahl(teile[5])
        elif art in ("rechteck", "ellipse"):
            ok = ok and len(teile) == 5 and all(zahl(t) for t in teile[:4]) and ist_fuellung(teile[4])
        elif art == "kreis":
            ok = ok and len(teile) == 4 and all(zahl(t) for t in teile[:3]) and ist_fuellung(teile[3])
        elif art == "vieleck":
            ok = ok and len(teile) >= 4 and ist_fuellung(teile[-1]) and all(
                len(p.split(",")) == 2 and all(zahl(v) for v in p.split(",")) for p in teile[:-1])
        else:
            ok = False
        if not ok:
            fehler.append(f"Zeile {nr} ({name}): nicht verstanden: {z}")
    for n, kopien in bilder.items():
        for k in kopien:
            if k not in bilder:
                fehler.append(f"{n}: kopie von unbekanntem Bild „{k}“")
    for n in BENOETIGT:
        if n not in bilder:
            fehler.append(f"Bild „{n}“ fehlt")
    return fehler, len(bilder)


def rendere(bilder, name, skala=4, hg=None):
    import numpy as np
    from PIL import Image, ImageDraw

    S = skala * 4  # Überabtastung
    gross = KANTE * S
    leinwand = np.zeros((gross, gross, 4), dtype=np.float64)
    if hg:
        leinwand[:, :] = [c / 255 for c in hg]

    def male(maske, f):
        m = np.asarray(maske, dtype=np.float64) / 255
        if f[0] == "farbe":
            col = np.array(f[1], dtype=np.float64) / 255
            schicht = np.broadcast_to(col, (gross, gross, 4)).copy()
        else:
            ys, xs = np.nonzero(m > 0)
            if len(xs) == 0:
                return
            x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
            a = np.array(f[1], dtype=np.float64) / 255
            b = np.array(f[2], dtype=np.float64) / 255
            yy, xx = np.mgrid[0:gross, 0:gross]
            if f[0] == "linear":
                t = np.clip((yy - y0) / max(1, y1 - y0), 0, 1)
            else:
                cx, cy = x0 + 0.35 * (x1 - x0), y0 + 0.3 * (y1 - y0)
                r = 0.85 * max(x1 - x0, y1 - y0)
                t = np.clip(np.hypot(xx - cx, yy - cy) / r, 0, 1)
            schicht = a + (b - a) * t[..., None]
        alpha = schicht[..., 3] * m
        aus = leinwand
        neu_a = alpha + aus[..., 3] * (1 - alpha)
        for k in range(3):
            aus[..., k] = np.where(neu_a > 0, (schicht[..., k] * alpha + aus[..., k] * aus[..., 3] * (1 - alpha)) / np.maximum(neu_a, 1e-9), 0)
        aus[..., 3] = neu_a

    def form_maske(art, zahlen, radius, breite=None):
        mk = Image.new("L", (gross, gross), 0)
        d = ImageDraw.Draw(mk)
        Z = [float(v) * S for v in zahlen] if art != "vieleck" else None
        w = None if breite is None else max(1, int(round(breite * S)))
        if art == "rechteck":
            x, y, b, h = Z
            if w is None:
                d.rounded_rectangle([x, y, x + b - 1, y + h - 1], radius=radius * S, fill=255)
            else:
                d.rounded_rectangle([x - w / 2, y - w / 2, x + b + w / 2, y + h + w / 2], radius=radius * S + w / 2, fill=255)
                d.rounded_rectangle([x + w / 2, y + w / 2, x + b - w / 2, y + h - w / 2], radius=max(0, radius * S - w / 2), fill=0)
        elif art == "kreis" or art == "ellipse":
            if art == "kreis":
                cx, cy, rx = Z
                ry = rx
            else:
                cx, cy, rx, ry = Z
            if w is None:
                d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)
            else:
                d.ellipse([cx - rx - w / 2, cy - ry - w / 2, cx + rx + w / 2, cy + ry + w / 2], fill=255)
                d.ellipse([cx - rx + w / 2, cy - ry + w / 2, cx + rx - w / 2, cy + ry - w / 2], fill=0)
        elif art == "vieleck":
            pts = [tuple(float(v) * S for v in p.split(",")) for p in zahlen]
            if w is None:
                d.polygon(pts, fill=255)
            else:
                d.line(pts + [pts[0]], fill=255, width=w, joint="curve")
        elif art == "linie":
            x1, y1, x2, y2 = Z
            d.line([x1, y1, x2, y2], fill=255, width=w or S)
            r = (w or S) / 2
            for (px, py) in ((x1, y1), (x2, y2)):
                d.ellipse([px - r, py - r, px + r, py + r], fill=255)
        return mk

    def zeichne(name, dx=0.0, dy=0.0):
        for teile in bilder[name]:
            art, rest, radius, rand = befehl(teile)
            if art == "kopie":
                zeichne(rest[0], dx + (float(rest[1]) if len(rest) > 1 else 0), dy + (float(rest[2]) if len(rest) > 2 else 0))
                continue
            if art == "linie":
                zahlen = [float(v) for v in rest[:4]]
                zahlen = [zahlen[0] + dx, zahlen[1] + dy, zahlen[2] + dx, zahlen[3] + dy]
                male(form_maske("linie", zahlen, 0, float(rest[5])), fuellung(rest[4]))
                continue
            if art == "vieleck":
                pts = [p for p in rest if "," in p]
                f = [p for p in rest if "," not in p][0]
                pts = [f"{float(p.split(',')[0]) + dx},{float(p.split(',')[1]) + dy}" for p in pts]
                zahlen = pts
            else:
                f = rest[-1]
                zahlen = [float(v) for v in rest[:-1]]
                zahlen[0] += dx
                zahlen[1] += dy
            if f != "-":
                male(form_maske(art, zahlen, radius), fuellung(f))
            if rand:
                male(form_maske(art, zahlen, radius, rand[1]), ("farbe", rand[0]))

    zeichne(name)
    img = Image.fromarray((np.clip(leinwand, 0, 1) * 255).astype(np.uint8), "RGBA")
    return img.resize((KANTE * skala, KANTE * skala), Image.LANCZOS)




# Bilder je Levelzeichen (wie SpielSzene.swift)
ZEICHEN_BILDER = {
    "R": ["seeRot"], "B": ["seeBlau"], "G": ["seeGruen"], "O": ["grube"], "T": ["tuer"], "k": ["schluessel"],
    "K": ["objektSchatten", "kiste"], "r": ["objektSchatten", "kugelRot"], "b": ["objektSchatten", "kugelBlau"],
    "g": ["objektSchatten", "kugelGruen"], "@": ["pixiVorne1"], "&": ["pixaVorne1"], "F": ["farbtopf"],
    "P": ["druckplatte"], "D": ["torZu"], "M": ["knopfTorZu"], "H": ["knopfTorOffen"], "N": ["knopf"],
    "A": ["apfel"], "J": ["trampolin"], "E": ["eis"], "C": ["broeckel"], "Z": ["blitz"], "S": ["fels"],
    "u": ["pfuetzeRot"], "w": ["pfuetzeBlau"], "y": ["pfuetzeGruen"], "Q": ["kaefer"], "W": ["kaefer"],
}


def rendere_level(nummer, pfad, skala=1.0, thema="sommergarten", datei=None):
    """thema: "sommergarten" oder "baukloetze" (wie Thema in Grafik.swift)."""
    boden, schatten, wand = ("garten", "gartenSchatten", "mauer") if thema == "sommergarten" else \
        ("platte", "plattenSchatten", "klotz")
    from PIL import Image
    sys.path.insert(0, WURZEL + "/tools")
    from modell import lade

    b = lies(beschreibung())
    name, z = lade(datei or WURZEL + "/Sources/SchiebeKern/EingebauteLevel.swift")[nummer - 1]
    br = max(len(r) for r in z)
    z = [r.ljust(br) for r in z]
    h = len(z)
    cache = {}

    def bild(n, rot=0):
        if (n, rot) not in cache:
            im = rendere(b, n, 1)
            cache[(n, rot)] = im.rotate(-90 * rot) if rot else im
        return cache[(n, rot)]

    def an(x, y):
        return z[y][x] if 0 <= x < br and 0 <= y < h else "#"

    im = Image.new("RGBA", (br * KANTE, h * KANTE), (0, 0, 0, 255))
    loecher = sum(c in "RBGA" for r in z for c in r)
    for y in range(h):
        for x in range(br):
            c = an(x, y)
            if c == "#":
                lagen = [wand + "Front" if an(x, y + 1) != "#" else wand]
            else:
                lagen = [boden + ("1" if (x + y) % 2 == 0 else "2")]
                if an(x, y - 1) == "#":
                    lagen.append(schatten)
                lagen += ZEICHEN_BILDER.get(c, [])
                if c == "X":
                    lagen.append("portal1" if loecher == 0 else "ausgangZu")
                if c in "123456789":
                    lagen.append("tunnel%d" % ((int(c) - 1) % 3 + 1))
            for n in lagen:
                im.alpha_composite(bild(n), (x * KANTE, y * KANTE))
            if c in "><v^":
                im.alpha_composite(bild("pfeil", {">": 0, "v": 1, "<": 2, "^": 3}[c]), (x * KANTE, y * KANTE))
    if skala != 1:
        im = im.resize((int(br * KANTE * skala), int(h * KANTE * skala)), Image.LANCZOS)
    im.save(pfad)
    print(f"Level {nummer} „{name}“ → {pfad}")


def rendere_blatt(pfad, skala=2, spalten=8):
    from PIL import Image

    b = lies(beschreibung())
    namen = sorted(b)
    w = KANTE * skala + 8
    im = Image.new("RGBA", (spalten * w, ((len(namen) + spalten - 1) // spalten) * w), (30, 30, 40, 255))
    for i, n in enumerate(namen):
        im.alpha_composite(rendere(b, n, skala, (108, 184, 74, 255)), ((i % spalten) * w + 4, (i // spalten) * w + 4))
    im.save(pfad)
    print(f"{len(namen)} Bilder → {pfad}")


if __name__ == "__main__":
    fehler, anzahl = pruefe(beschreibung())
    for f in fehler:
        print("FEHLER:", f)
    print(f"{anzahl} Bilder geprüft – {'OK' if not fehler else 'FEHLERHAFT'}")
    if fehler:
        sys.exit(1)
    if len(sys.argv) == 3 and sys.argv[1] == "--blatt":
        rendere_blatt(sys.argv[2])
    elif len(sys.argv) >= 3:
        rendere_level(int(sys.argv[1]), sys.argv[2], float(sys.argv[3]) if len(sys.argv) > 3 else 1.0,
                      sys.argv[4] if len(sys.argv) > 4 else "sommergarten")
