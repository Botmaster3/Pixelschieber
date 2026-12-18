#!/usr/bin/env python3
"""Weltfabrik: baut große Welten (20×14 mit Rand) aus mehreren Räumen hintereinander.

Jeder Raum ist ein eigenes kleines Rätsel (erzeugt wie in levelfabrik.py: Bergsteigen,
jedes Element nötig). Die Räume werden über Einbahnfelder verbunden, man kann also nicht
zurück; die ganze Welt wird am Ende mit dem Löser geprüft (kürzester Weg = optimal).

Aufruf:  python3 tools/weltfabrik.py <welt-rezept> <anzahl> [seed] [prozesse]
Ausgabe: JSON-Zeilen {rezept, zeilen, weg, zustaende, raeume} auf stdout.
"""
import json
import os
import random
import sys
from multiprocessing import Pool

sys.path.insert(0, __file__.rsplit("/", 1)[0])
import levelfabrik as lf  # noqa: E402

BREITE, HOEHE = 20, 14

# Raumrezepte: Elemente (ohne @ und X), Wanddichte, Mindestzüge im Raum
RAEUME = {
    "kiste": ("K K O O", 0.2, 14),
    "kugel": ("r R K", 0.2, 12),
    "zweikugeln": ("r b R B K", 0.18, 16),
    "schluessel": ("k T K O", 0.2, 14),
    "platte": ("K P D A", 0.2, 14),
    "platte2": ("K K P P D A", 0.2, 18),
    "plattekugel": ("K P D r R", 0.2, 16),
    "aepfel": ("A A A K O", 0.2, 14),
    "see": ("g G r R K", 0.18, 14),
    "pfuetze": ("r y G K", 0.2, 12),
    "pfuetze2": ("b r u w R B K", 0.18, 16),
    "eis": ("E E E E E E K O A", 0.18, 12),
    "eis2": ("E E E E E E E E K K O O", 0.16, 16),
    "knopf": ("N M K O A", 0.2, 14),
    "knopf2": ("N M H K O A", 0.2, 16),
    "knopfkugel": ("N M H r R K", 0.2, 16),
    "trampolin": ("J J K O A", 0.22, 12),
    "trampolin2": ("J J r R K O", 0.2, 16),
    "broeckel": ("C C C C K O A", 0.2, 12),
    "broeckel2": ("C C C C C K K O O", 0.18, 16),
    "blitz": ("Z S S K O A", 0.22, 12),
    "blitz2": ("Z Z S S r R K", 0.2, 16),
    "kaefer": ("Q K O A", 0.2, 14),
    "kaefer2": ("Q W K K O O", 0.2, 18),
    "kaeferplatte": ("Q P D K A", 0.2, 16),
    "mix1": ("E E E E J K O A", 0.18, 16),
    "mix2": ("C C C Z S r R K", 0.18, 18),
    "mix3": ("N M H E E E E g G K", 0.18, 18),
    "mix4": ("J C C C y r G K O", 0.18, 18),
    "mix5": ("K P D Z S E E E A", 0.18, 18),
}

# Raumaufteilungen der Welt: Rechtecke (x0, y0, x1, y1) inkl. Wände, in Spielreihenfolge
VORLAGEN = {
    "quadrate": [(0, 0, 9, 6), (9, 0, 19, 6), (9, 6, 19, 13), (0, 6, 9, 13)],
    "streifen": [(0, 0, 7, 13), (7, 0, 13, 13), (13, 0, 19, 13)],
    "oben_breit": [(0, 0, 19, 6), (10, 6, 19, 13), (0, 6, 10, 13)],
    "unten_breit": [(0, 0, 10, 7), (10, 0, 19, 7), (0, 7, 19, 13)],
    "links_hoch": [(0, 0, 8, 13), (8, 0, 19, 7), (8, 7, 19, 13)],
    "sechs": [(0, 0, 7, 6), (7, 0, 13, 6), (13, 0, 19, 6), (13, 6, 19, 13), (7, 6, 13, 13), (0, 6, 7, 13)],
}

# Welt-Rezepte: Vorlage(n) und Raumrezept je Raum
WELTEN = {
    # Kapitel „Druck und Äpfel“
    "w_platte1": (["streifen"], ["aepfel", "platte", "kiste"]),
    "w_platte2": (["oben_breit", "unten_breit"], ["platte", "aepfel", "kugel"]),
    "w_platte3": (["quadrate"], ["kiste", "plattekugel", "aepfel", "schluessel"]),
    "w_platte4": (["quadrate", "links_hoch"], ["platte2", "aepfel", "zweikugeln", "schluessel"]),
    # Kapitel „Seenland“
    "w_see1": (["streifen"], ["see", "aepfel", "pfuetze"]),
    "w_see2": (["oben_breit", "links_hoch"], ["pfuetze", "kiste", "see"]),
    "w_see3": (["quadrate"], ["see", "pfuetze2", "aepfel", "platte"]),
    # Kapitel „Glatteis“
    "w_eis1": (["streifen", "unten_breit"], ["eis", "aepfel", "knopf"]),
    "w_eis2": (["quadrate"], ["eis", "knopf", "eis2", "kugel"]),
    "w_eis3": (["quadrate", "links_hoch"], ["knopfkugel", "eis2", "see", "aepfel"]),
    # Kapitel „Sprungbrett“
    "w_spring1": (["streifen", "oben_breit"], ["trampolin", "broeckel", "aepfel"]),
    "w_spring2": (["quadrate"], ["broeckel", "trampolin2", "kiste", "broeckel2"]),
    "w_spring3": (["quadrate", "unten_breit"], ["trampolin2", "broeckel2", "eis", "see"]),
    # Kapitel „Donnerwetter“
    "w_blitz1": (["streifen", "links_hoch"], ["blitz", "aepfel", "kugel"]),
    "w_blitz2": (["quadrate"], ["blitz", "broeckel", "blitz2", "pfuetze"]),
    "w_blitz3": (["quadrate", "oben_breit"], ["blitz2", "trampolin", "knopf", "eis2"]),
    # Zu zweit (Präfix z_): beide Figuren gehen durch alle Räume, jeder Raum braucht beide
    "z_team1": (["streifen"], ["platte", "kiste", "kugel"]),
    "z_team2": (["oben_breit", "unten_breit", "links_hoch"], ["knopf", "eis", "kugel"]),
    "z_team3": (["streifen", "oben_breit"], ["trampolin", "platte", "see"]),
    "z_team4": (["quadrate"], ["broeckel", "knopf2", "eis2", "kiste"]),
    "z_team5": (["quadrate"], ["plattekugel", "trampolin2", "kaefer", "pfuetze"]),
    "z_team6": (["quadrate"], ["kaefer2", "knopfkugel", "mix2", "zweikugeln"]),
    # Bonus allein: schwere Welten mit Käfern. Käfer nur im ersten Raum: Käfer in späteren Räumen
    # laufen schon, während man noch vorne beschäftigt ist, dann passt die Raumlösung nicht mehr.
    "w_bonus1": (["quadrate"], ["kaefer", "mix3", "platte2", "mix4"]),
    "w_bonus2": (["sechs"], ["kaefer2", "mix1", "eis2", "knopf2", "mix2", "zweikugeln"]),
    "w_bonus3": (["quadrate"], ["kaeferplatte", "mix1", "broeckel2", "blitz2"]),
    # Kapitel „Große Expedition“
    "w_mix1": (["quadrate"], ["mix1", "mix2", "platte", "see"]),
    "w_mix2": (["quadrate"], ["mix3", "mix4", "blitz2", "aepfel"]),
    "w_mix3": (["sechs"], ["mix1", "kugel", "mix2", "mix4", "pfuetze", "mix5"]),
    "w_mix4": (["sechs"], ["mix5", "mix3", "trampolin2", "mix2", "eis2", "zweikugeln"]),
}

SCHRITTE = int(os.environ.get("SCHRITTE", "300"))
MAX_RAUM = int(os.environ.get("MAX_RAUM", "150000"))
MAX_WELT = int(os.environ.get("MAX_WELT", "15000000"))

NACHBAR = ((1, 0), (-1, 0), (0, 1), (0, -1))


def innen_nachbar(b, h, wx, wy):
    """Das Innenfeld neben einer Randzelle."""
    for dx, dy in NACHBAR:
        x, y = wx + dx, wy + dy
        if 0 < x < b - 1 and 0 < y < h - 1:
            return x, y
    return None


def zufall_raum(b, h, elemente, dichte, fest):
    g = [["#" if x in (0, b - 1) or y in (0, h - 1) else " " for x in range(b)] for y in range(h)]
    for (x, y), c in fest.items():
        g[y][x] = c
    innen = [(x, y) for y in range(1, h - 1) for x in range(1, b - 1) if (x, y) not in fest]
    ziel = int(len(innen) * dichte)
    n = 0
    versuche = 0
    while n < ziel and versuche < 1000:
        versuche += 1
        x, y = random.choice(innen)
        dx, dy = random.choice([(1, 0), (0, 1)])
        for i in range(random.choice([1, 2, 2, 3])):
            px, py = x + dx * i, y + dy * i
            if 0 < px < b - 1 and 0 < py < h - 1 and g[py][px] == " " and (px, py) not in fest:
                g[py][px] = "#"
                n += 1
    frei = [(x, y) for x, y in innen if g[y][x] == " "]
    random.shuffle(frei)
    if len(frei) < len(elemente) + 4:
        return None
    # Eis liegt lieber zusammenhängend
    eis = [e for e in elemente if e == "E"]
    rest = [e for e in elemente if e != "E"]
    if eis:
        x, y = frei[0]
        flaeche = [(x, y)]
        while len(flaeche) < len(eis):
            fx, fy = random.choice(flaeche)
            dx, dy = random.choice(NACHBAR)
            p = (fx + dx, fy + dy)
            if p in frei and p not in flaeche:
                flaeche.append(p)
            elif random.random() < 0.05:
                q = random.choice(frei)
                if q not in flaeche:
                    flaeche.append(q)
        for x, y in flaeche:
            g[y][x] = "E"
        frei = [p for p in frei if p not in flaeche]
    for e, (x, y) in zip(rest, frei):
        g[y][x] = e
    return ["".join(r) for r in g]


def mutiere(z, fest):
    g = [list(r) for r in z]
    h, b = len(g), len(g[0])
    innen = [(x, y) for y in range(1, h - 1) for x in range(1, b - 1) if (x, y) not in fest]
    for _ in range(random.choice([1, 1, 2, 3])):
        x, y = random.choice(innen)
        c = g[y][x]
        if c == "#":
            g[y][x] = " "
        elif c == " ":
            if random.random() < 0.5:
                g[y][x] = "#"
            else:
                elemente = [(ex, ey) for ex, ey in innen if g[ey][ex] not in " #"]
                if elemente:
                    ex, ey = random.choice(elemente)
                    g[y][x], g[ey][ex] = g[ey][ex], " "
        else:
            frei = [(fx, fy) for fx, fy in innen if g[fy][fx] == " "]
            if frei:
                fx, fy = random.choice(frei)
                g[fy][fx], g[y][x] = c, " "
    return ["".join(r) for r in g]


def strafe(z, weg):
    s = 40 * lf.anzahl_unnoetig(z, weg, MAX_RAUM)
    if any("&" in r for r in z):
        # zu zweit: keine Figur darf den Raum allein schaffen
        s += lf.ALLEIN_STRAFE * lf.allein_loesbar(z, MAX_RAUM)
    return s


def raum(b, h, rezept, eingang, ausgang, starts=None):
    """Erzeugt einen Raum b×h (inkl. Wände). eingang: Randzelle, hinter der die Figur startet
    (None = Start beliebig). ausgang: Randzelle mit dem Ausgang X.
    starts: feste Startfelder {(x, y): "@" oder "&"} (zu zweit), ersetzt eingang."""
    elem, dichte, min_zuege = RAEUME[rezept]
    fest = {ausgang: "X"}
    an = innen_nachbar(b, h, *ausgang)
    fest[an] = " "
    if starts:
        for p, c in starts.items():
            if p in fest or not (0 < p[0] < b - 1 and 0 < p[1] < h - 1):
                return None
            fest[p] = c
    elif eingang:
        s = innen_nachbar(b, h, *eingang)
        if s in fest:
            return None
        fest[s] = "@"
    else:
        while True:
            s = (random.randrange(1, b - 1), random.randrange(1, h - 1))
            if s not in fest:
                fest[s] = "@"
                break
    z = None
    for _ in range(100):
        z = zufall_raum(b, h, elem.split(), dichte, fest)
        if z and lf.bewerte(z, MAX_RAUM):
            break
    else:
        return None
    weg, n, w = lf.bewerte(z, MAX_RAUM)
    w -= strafe(z, weg)
    for _ in range(SCHRITTE):
        neu = mutiere(z, fest)
        r = lf.bewerte(neu, MAX_RAUM)
        if not r or r[2] < w:
            continue
        r2 = r[2] - strafe(neu, r[0])
        if r2 >= w:
            z, weg, n, w = neu, r[0], r[1], r2
    for _ in range(15):
        u = lf.unnoetig(z, weg, MAX_RAUM)
        if u is None:
            break
        z = lf.ersetzt(z, *u)
        r = lf.bewerte(z, MAX_RAUM)
        if not r:
            return None
        weg, n, w = r
    else:
        return None
    if len(weg) < min_zuege:
        return None
    if any("&" in r for r in z) and (lf.allein_loesbar(z, MAX_RAUM) or set(weg) <= set("HULR")
                                     or set(weg) <= set("hulr")):
        return None
    if UNABHAENGIG and not unabhaengig(z, an):
        return None
    # Jedes Element des Rezepts (außer Kisten/Gruben) soll noch vorkommen, sonst ist das Thema weg
    for e in set(elem.split()) - set("KO"):
        if not any(e in r for r in z):
            return None
    return z, weg


# Mit UNABHAENGIG=1: nur Räume, aus denen nichts in den nächsten Raum gelangt (kein Teil kann
# vor den Ausgang geschoben werden, kein Schlüssel/Blitz bleibt übrig, kein Eis davor, keine Käfer).
# Dann ist die Musterlösung der Welt nachweislich die kürzeste (siehe tools/weltpruefung.py).
UNABHAENGIG = os.environ.get("UNABHAENGIG") == "1"


def unabhaengig(z, an):
    import weltpruefung
    if any(c in "QW&" for r in z for c in r):
        return False
    b = len(z[0])
    x, y = an
    if z[y][x] == "E":
        return False
    for dx, dy in NACHBAR:
        nx, ny = x + dx, y + dy
        if 0 <= ny < len(z) and 0 <= nx < b and z[ny][nx] == "E":
            return False
    e = weltpruefung.erkunde(z, y * b + x)
    return e == 0


def gemeinsame_wand(a, b):
    """Zellen der gemeinsamen Wand zweier Rechtecke (ohne Ecken) und Richtung von a nach b."""
    ax0, ay0, ax1, ay1 = a
    bx0, by0, bx1, by1 = b
    if ax1 == bx0 or bx1 == ax0:
        x = ax1 if ax1 == bx0 else ax0
        y0, y1 = max(ay0, by0) + 1, min(ay1, by1) - 1
        return [(x, y) for y in range(y0, y1 + 1)], (">" if ax1 == bx0 else "<")
    if ay1 == by0 or by1 == ay0:
        y = ay1 if ay1 == by0 else ay0
        x0, x1 = max(ax0, bx0) + 1, min(ax1, bx1) - 1
        return [(x, y) for x in range(x0, x1 + 1)], ("v" if ay1 == by0 else "^")
    return None, None


def ausgangs_reihenfolge(z, weg):
    """Zu zweit: in welcher Reihenfolge die Figuren den Raum verlassen -> [(figur, zugindex), ...]"""
    from modell import RICHTUNGEN, Level, schritt
    namen = {"H": "hoch", "U": "runter", "L": "links", "R": "rechts"}
    lv = Level(z)
    s = lv.startzustand()
    raus = []
    for i, b in enumerate(weg):
        f = 0 if b.isupper() else 1
        s, _ = schritt(lv, s, RICHTUNGEN[namen[b.upper()]], f)
        if s[0][f] is None and f not in [r[0] for r in raus]:
            raus.append((f, i))
    return raus


def welt_zwei(name, rechtecke, rezepte):
    """Große Welt zu zweit: beide Figuren gehen durch alle Räume. Wer einen Raum zuerst verlässt,
    läuft im nächsten Raum zwei Felder weit hinein, der andere eins."""
    verbindungen = []
    for a, b in zip(rechtecke, rechtecke[1:]):
        zellen, pfeil = gemeinsame_wand(a, b)
        if not zellen:
            return None
        verbindungen.append((random.choice(zellen), pfeil))
    x0, y0, x1, y1 = rechtecke[-1]
    rand = [(x, y) for x in range(x0 + 1, x1) for y in (y0, y1) if y in (0, HOEHE - 1)] + \
           [(x, y) for y in range(y0 + 1, y1) for x in (x0, x1) if x in (0, BREITE - 1)]
    ausgang_global = random.choice(rand)
    richtung = {">": (1, 0), "<": (-1, 0), "v": (0, 1), "^": (0, -1)}
    schritt_in = {">": "R", "<": "L", "v": "U", "^": "H"}
    g = [["#"] * BREITE for _ in range(HOEHE)]
    raeume = []
    muster = ""
    reihenfolge = None  # Figuren in der Reihenfolge, in der sie den letzten Raum verlassen haben
    for i, (r, rezept) in enumerate(zip(rechtecke, rezepte)):
        x0, y0, x1, y1 = r
        b, h = x1 - x0 + 1, y1 - y0 + 1
        aus_g = verbindungen[i][0] if i < len(verbindungen) else ausgang_global
        aus = (aus_g[0] - x0, aus_g[1] - y0)
        if i == 0:
            innen = [(x, y) for y in range(1, h - 1) for x in range(1, b - 1)]
            p1, p2 = random.sample(innen, 2)
            starts = {p1: "@", p2: "&"}
        else:
            (wx, wy), pfeil = verbindungen[i - 1]
            dx, dy = richtung[pfeil]
            e1 = (wx + dx - x0, wy + dy - y0)
            e2 = (e1[0] + dx, e1[1] + dy)
            zeichen = {0: "@", 1: "&"}
            starts = {e2: zeichen[reihenfolge[0]], e1: zeichen[reihenfolge[1]]}
        ergebnis = None
        for _ in range(4):
            ergebnis = raum(b, h, rezept, None, aus, starts=starts)
            if ergebnis:
                break
        if not ergebnis:
            return None
        z, weg = ergebnis
        raus = ausgangs_reihenfolge(z, weg)
        if len(raus) != 2:
            return None
        reihenfolge = [raus[0][0], raus[1][0]]
        raeume.append({"rezept": rezept, "zeilen": z, "weg": weg})
        # Musterlösung: nach dem Hinausgehen in den nächsten Raum weiterlaufen
        if i < len(verbindungen):
            pfeil = verbindungen[i][1]
            teil = ""
            for k, c in enumerate(weg):
                teil += c
                if k == raus[0][1]:
                    s = schritt_in[pfeil]
                    teil += (s + s) if raus[0][0] == 0 else (s + s).lower()
                elif k == raus[1][1]:
                    s = schritt_in[pfeil]
                    teil += s if raus[1][0] == 0 else s.lower()
            muster += teil
        else:
            muster += weg
        for yy in range(1, h - 1):
            for xx in range(1, b - 1):
                c = z[yy][xx]
                if c in "@&" and i > 0:
                    c = " "
                g[y0 + yy][x0 + xx] = c
    for (x, y), pfeil in verbindungen:
        g[y][x] = pfeil
    g[ausgang_global[1]][ausgang_global[0]] = "X"
    zeilen = ["".join(r) for r in g]
    if sum(any(c in "PD" for c in "".join(rr["zeilen"])) for rr in raeume) > 1:
        return None
    if sum(any(c in "NMH" for c in "".join(rr["zeilen"])) for rr in raeume) > 1:
        return None
    if not geht_auf(zeilen, muster):
        return None
    weg, n = lf.loese(zeilen, grenze=MAX_WELT)
    vollstaendig = bool(weg)
    if not weg:
        weg = muster
    return {"rezept": name, "zeilen": zeilen, "weg": weg, "zustaende": n, "vollstaendig": vollstaendig,
            "summe_raeume": len(muster), "raeume": [r["rezept"] for r in raeume]}


def welt(arg):
    name, seed = arg
    random.seed(seed)
    vorlagen, rezepte = WELTEN[name]
    if name.startswith("z_"):
        rechtecke = VORLAGEN[random.choice(vorlagen)]
        if len(rezepte) != len(rechtecke):
            return None
        return welt_zwei(name, rechtecke, list(rezepte))
    rechtecke = VORLAGEN[random.choice(vorlagen)]
    rezepte = list(rezepte)
    if len(rezepte) != len(rechtecke):
        return None
    # Verbindungen festlegen
    verbindungen = []
    for a, b in zip(rechtecke, rechtecke[1:]):
        zellen, pfeil = gemeinsame_wand(a, b)
        if not zellen:
            return None
        verbindungen.append((random.choice(zellen), pfeil))
    # Ausgang auf dem Außenrand des letzten Raums
    x0, y0, x1, y1 = rechtecke[-1]
    rand = [(x, y) for x in range(x0 + 1, x1) for y in (y0, y1) if y in (0, HOEHE - 1)] + \
           [(x, y) for y in range(y0 + 1, y1) for x in (x0, x1) if x in (0, BREITE - 1)]
    ausgang_global = random.choice(rand)
    g = [["#"] * BREITE for _ in range(HOEHE)]
    raeume = []
    gesamt_weg = 0
    for i, (r, rezept) in enumerate(zip(rechtecke, rezepte)):
        x0, y0, x1, y1 = r
        b, h = x1 - x0 + 1, y1 - y0 + 1
        ein = None if i == 0 else (verbindungen[i - 1][0][0] - x0, verbindungen[i - 1][0][1] - y0)
        aus_g = verbindungen[i][0] if i < len(verbindungen) else ausgang_global
        aus = (aus_g[0] - x0, aus_g[1] - y0)
        ergebnis = None
        for _ in range(4):
            ergebnis = raum(b, h, rezept, ein, aus)
            if ergebnis:
                break
        if not ergebnis:
            return None
        z, weg = ergebnis
        gesamt_weg += len(weg)
        raeume.append({"rezept": rezept, "zeilen": z, "weg": weg})
        for yy in range(1, h - 1):
            for xx in range(1, b - 1):
                c = z[yy][xx]
                if c == "@" and i > 0:
                    c = " "
                g[y0 + yy][x0 + xx] = c
    for (x, y), pfeil in verbindungen:
        g[y][x] = pfeil
    g[ausgang_global[1]][ausgang_global[0]] = "X"
    zeilen = ["".join(r) for r in g]
    # Plattentore und Knopftore gelten in der ganzen Welt: höchstens ein Raum je Mechanik
    if sum(any(c in "PD" for c in "".join(rr["zeilen"])) for rr in raeume) > 1:
        return None
    if sum(any(c in "NMH" for c in "".join(rr["zeilen"])) for rr in raeume) > 1:
        return None
    # Musterlösung aus den Raumlösungen: nach jedem Raum ein Schritt vom Einbahnfeld in den nächsten Raum
    schritt_in = {">": "R", "<": "L", "v": "U", "^": "H"}
    muster = raeume[0]["weg"]
    for (_, pfeil), r in zip(verbindungen, raeume[1:]):
        muster += schritt_in[pfeil] + r["weg"]
    if not geht_auf(zeilen, muster):
        return None
    weg, n = lf.loese(zeilen, grenze=MAX_WELT)
    if weg and len(weg) > len(muster):
        return None  # kann nicht sein (Breitensuche findet den kürzesten Weg)
    vollstaendig = bool(weg)
    if not weg:
        weg = muster
    return {"rezept": name, "zeilen": zeilen, "weg": weg, "zustaende": n, "vollstaendig": vollstaendig,
            "summe_raeume": gesamt_weg, "raeume": [r["rezept"] for r in raeume]}


def geht_auf(zeilen, weg):
    """Spielt einen Weg mit dem Referenzmodell nach: gewonnen?"""
    from modell import RICHTUNGEN, Level, schritt
    namen = {"H": "hoch", "U": "runter", "L": "links", "R": "rechts"}
    lv = Level(zeilen)
    s, gewonnen = lv.startzustand(), False
    for b in weg:
        r = schritt(lv, s, RICHTUNGEN[namen[b.upper()]], 0 if b.isupper() else 1)
        if r is None:
            return False
        s, gewonnen = r
    return gewonnen


def main():
    name = sys.argv[1]
    anzahl = int(sys.argv[2])
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    prozesse = int(sys.argv[4]) if len(sys.argv) > 4 else 4
    with Pool(prozesse) as pool:
        for r in pool.imap_unordered(welt, [(name, seed * 1_000_000 + i) for i in range(anzahl)], chunksize=1):
            if r:
                print(json.dumps(r, ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
