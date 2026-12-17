#!/usr/bin/env python3
"""Levelfabrik: erzeugt viele Zufallslevel, prüft sie mit dem Referenzmodell und
behält nur die, bei denen jedes Element gebraucht wird (Entwurfshilfe).

Aufruf:  python3 tools/levelfabrik.py <rezept> <anzahl> [seed] [prozesse]
Ausgabe: JSON-Zeilen {rezept, zeilen, weg, zustaende, wertung} auf stdout.

Rezepte stehen unten in REZEPTE (Größe, Elemente, Wanddichte, Grenzen).
"""
import json
import random
import sys
from multiprocessing import Pool

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from modell import EINBAHN, Level  # noqa: E402
from modell import loese as loese_python  # noqa: E402

# Schneller Löser in C (gleiche Regeln, viel schneller); wird bei Bedarf gebaut.
# Ohne C-Compiler wird das Python-Modell benutzt.
_ORDNER = __file__.rsplit("/", 1)[0]
try:
    import ctypes
    import os
    import subprocess

    _so = _ORDNER + "/schnellloeser.so"
    if not os.path.exists(_so) or os.path.getmtime(_so) < os.path.getmtime(_ORDNER + "/schnellloeser.c"):
        subprocess.run(["cc", "-O2", "-shared", "-fPIC", "-o", _so, _ORDNER + "/schnellloeser.c"], check=True)
    _lib = ctypes.CDLL(_so)
    _lib.loese.restype = ctypes.c_int
except Exception:  # noqa: BLE001
    _lib = None


def loese(lv_oder_zeilen, grenze=2_000_000):
    """Wie modell.loese, nimmt aber auch Levelzeilen; nutzt den C-Löser, wenn vorhanden."""
    zeilen = lv_oder_zeilen if isinstance(lv_oder_zeilen, list) else None
    if _lib is None or zeilen is None:
        return loese_python(Level(zeilen) if zeilen is not None else lv_oder_zeilen, grenze)
    puffer = ctypes.create_string_buffer(8192)
    n = ctypes.c_long(0)
    r = _lib.loese("\n".join(zeilen).encode(), grenze, puffer, 8192, ctypes.byref(n))
    if r == -3:
        raise AssertionError("Level nicht lesbar")
    return (puffer.value.decode() if r > 0 else None), n.value

# name: (breite, hoehe, elemente, wanddichte, min_zuege, max_zustaende)
REZEPTE = {
    "kiste1": (8, 7, "@ X K O", 0.22, 10, 60_000),
    "kiste2": (9, 8, "@ X K K O O", 0.2, 18, 120_000),
    "kiste3": (10, 8, "@ X K K K O O", 0.2, 24, 200_000),
    "kugel1": (8, 7, "@ X r R", 0.2, 10, 60_000),
    "kugel2": (9, 8, "@ X r R K", 0.2, 18, 120_000),
    "kugel3": (10, 8, "@ X r b R B", 0.18, 22, 150_000),
    "kugel4": (10, 9, "@ X r b R B K", 0.18, 28, 250_000),
    "kugel5": (11, 9, "@ X r r R R K", 0.18, 30, 250_000),
    "tuer1": (9, 7, "@ X k T K O", 0.22, 14, 80_000),
    "tuer2": (10, 8, "@ X k k T T K O", 0.2, 22, 150_000),
    "tuer3": (10, 8, "@ X k T r R", 0.2, 24, 200_000),
    "pfeil1": (8, 7, "@ X > < K O", 0.2, 14, 80_000),
    "pfeil2": (9, 8, "@ X v ^ > K r R", 0.18, 22, 200_000),
    "pfeil3": (10, 8, "@ X > v K K O O", 0.16, 26, 200_000),
    "misch1": (10, 8, "@ X K O r R k T", 0.2, 28, 150_000),
    "misch2": (11, 9, "@ X K K O r b R B", 0.18, 32, 150_000),
    "misch3": (11, 9, "@ X K O b B k T > ^", 0.18, 32, 150_000),
    "misch4": (12, 9, "@ X K K O O r R k k T T", 0.18, 36, 200_000),
    "misch5": (12, 10, "@ X K K O r b R B k T v <", 0.17, 40, 200_000),
    "misch6": (13, 10, "@ X K K K O O r b R B k T", 0.16, 44, 250_000),
    # Zu zweit: "&" ist Pixa. Nur Level, die keine Figur allein schafft.
    "zwei1": (8, 7, "@ & X K O", 0.22, 10, 80_000),
    "zwei2": (8, 7, "@ & X r R", 0.2, 12, 80_000),
    "zwei3": (9, 7, "@ & X k T K O", 0.2, 16, 120_000),
    "zwei4": (9, 8, "@ & X r R K O", 0.2, 18, 150_000),
    "zwei5": (9, 8, "@ & X r b R B", 0.18, 20, 150_000),
    "zwei6": (10, 8, "@ & X K O r R k T", 0.18, 24, 200_000),
    "zwei7": (10, 8, "@ & X > K O r R", 0.18, 24, 200_000),
    "zwei8": (10, 8, "@ & X K K O O r b R B", 0.17, 28, 200_000),
    # Große Welten zu zweit
    "gross1": (13, 9, "@ & X K K O O", 0.22, 30, 300_000),
    "gross2": (13, 9, "@ & X r R K O", 0.22, 30, 300_000),
    "gross3": (14, 10, "@ & X r b R B K", 0.22, 34, 300_000),
    "gross4": (14, 10, "@ & X k T K O r R", 0.22, 36, 300_000),
    "gross5": (15, 10, "@ & X K K O O r b R B", 0.21, 40, 300_000),
    "gross6": (15, 11, "@ & X k k T T K O r R >", 0.21, 40, 300_000),
    "gross7": (16, 11, "@ & X K K O O r b R B k T", 0.2, 44, 300_000),
    # Tunnel und Farbtöpfe (zu zweit)
    "tunnel1": (10, 8, "@ & X 1 1 K O", 0.2, 20, 200_000),
    "tunnel2": (11, 8, "@ & X 1 1 r R K", 0.2, 24, 250_000),
    "tunnel3": (12, 9, "@ & X 1 1 2 2 r b R B", 0.2, 28, 300_000),
    "tunnel4": (13, 9, "@ & X 1 1 2 2 r R K O k T", 0.2, 32, 300_000),
    "farbe1": (10, 8, "@ & X F K O", 0.2, 20, 200_000),
    "farbe2": (11, 8, "@ & X F r R K", 0.2, 24, 250_000),
    "farbe3": (12, 9, "@ & X F F r b R B K O", 0.2, 28, 300_000),
    "farbe4": (13, 9, "@ & X F 1 1 r R K O k T", 0.2, 32, 300_000),
    # Schwer zu zweit (ersetzen die bisherigen Zu-zweit-Level)
    "hteam": (11, 9, "@ & X K K O O r R", 0.2, 40, 400_000),
    "hkugel": (12, 9, "@ & X r r b R R B K", 0.2, 45, 400_000),
    "hschluessel": (12, 9, "@ & X k k T T K O r R", 0.2, 45, 400_000),
    "htunnel1": (12, 9, "@ & X 1 1 r R K O", 0.2, 40, 400_000),
    "htunnel2": (13, 10, "@ & X 1 1 2 2 r b R B K", 0.2, 50, 400_000),
    "hfarbe1": (12, 9, "@ & X F r R K O k T", 0.2, 40, 400_000),
    "hfarbe2": (13, 10, "@ & X F F 1 1 r b R B K", 0.2, 50, 400_000),
    "hgross": (15, 11, "@ & X K K O O r b R B k T 1 1", 0.2, 60, 400_000),
    # Große Welten zu zweit (16×12 bis 18×13 inkl. Rand) mit vielen Elementen
    "gfarbe1": (16, 12, "@ & X F F K K O O r R", 0.24, 50, 500_000),
    "gfarbe2": (16, 12, "@ & X F F F r b R B K O k T", 0.24, 55, 500_000),
    "gfarbe3": (17, 12, "@ & X F F 1 1 K K O O r R", 0.24, 55, 500_000),
    "gschluessel": (16, 12, "@ & X k k T T K K O O r R", 0.24, 50, 500_000),
    "ggross": (18, 13, "@ & X K K K O O O r b R B k T 1 1 F", 0.24, 60, 500_000),
    # Farbe stoppt Kugeln: Farbeimer zusammen mit Kugeln
    "farbkugel1": (11, 9, "@ & X F r r R R K", 0.2, 30, 300_000),
    "farbkugel2": (12, 9, "@ & X F F r b R B K O", 0.2, 35, 400_000),
    "farbkugel3": (13, 10, "@ & X F F r r b R R B 1 1", 0.2, 40, 400_000),
    # Ersatz für die Tunnel (zu zweit): Trampolin und Eis
    "zspring1": (10, 8, "@ & X J K O r R", 0.2, 22, 250_000),
    "zspring2": (11, 9, "@ & X J J r b R B K", 0.2, 28, 300_000),
    "zeis1": (11, 9, "@ & X E E E E E K O r R", 0.18, 26, 300_000),
    "zeis2": (12, 9, "@ & X E E E E J r b R B K", 0.18, 30, 300_000),
    "zschluessel": (12, 9, "@ & X k k T T K O J E E E r R", 0.2, 40, 400_000),
    "zfarbe": (12, 9, "@ & X F F J E E E r R K O", 0.2, 30, 400_000),
    # Bonus allein: sehr schwer
    "bonus": (14, 10, "@ X K K K O O r b R B k k T T >", 0.18, 90, 400_000),
}


def zufall(b, h, elemente, dichte):
    g = [["#" if x in (0, b - 1) or y in (0, h - 1) else " " for x in range(b)] for y in range(h)]
    # Wände als kurze Stücke statt einzelner Steine – sieht aufgeräumter aus
    innen = [(x, y) for y in range(1, h - 1) for x in range(1, b - 1)]
    ziel = int(len(innen) * dichte)
    n = 0
    while n < ziel:
        x, y = random.choice(innen)
        dx, dy = random.choice([(1, 0), (0, 1)])
        for i in range(random.choice([1, 2, 2, 3])):
            px, py = x + dx * i, y + dy * i
            if 0 < px < b - 1 and 0 < py < h - 1 and g[py][px] == " ":
                g[py][px] = "#"
                n += 1
    frei = [(x, y) for x, y in innen if g[y][x] == " "]
    random.shuffle(frei)
    if len(frei) < len(elemente) + 4:
        return None
    for e, (x, y) in zip(elemente, frei):
        g[y][x] = e
    return ["".join(z) for z in g]


def ersetzt(z, x, y, c, *weitere):
    """Ersetzt Feld (x, y) durch c; weitere Tripel (x, y, c) optional (z. B. beide Tunnelöffnungen)."""
    neu = [list(r) for r in z]
    neu[y][x] = c
    for i in range(0, len(weitere), 3):
        neu[weitere[i + 1]][weitere[i]] = weitere[i + 2]
    return ["".join(r) for r in neu]


def tunnel_partner(z, x, y):
    c = z[y][x]
    for yy, r in enumerate(z):
        for xx, cc in enumerate(r):
            if cc == c and (xx, yy) != (x, y):
                return xx, yy
    return None


def loese_kurz(z, grenze):
    try:
        return loese(z, grenze=grenze)[0]
    except AssertionError:
        return None


def alles_noetig(z, weg, grenze):
    return unnoetig(z, weg, grenze) is None


def anzahl_unnoetig(z, weg, grenze):
    return len(unnoetig(z, weg, grenze, alle=True))


def unnoetig(z, weg, grenze, alle=False):
    """Elemente, die die Lösung nicht beeinflussen, als (x, y, Ersatzzeichen).
    Ohne alle=True nur das erste (oder None)."""
    liste = []
    for y, zeile in enumerate(z):
        for x, c in enumerate(zeile):
            u = _pruefe(z, len(weg), grenze, x, y, c)
            if u:
                if not alle:
                    return u
                liste.append(u)
    return liste if alle else None


def _pruefe(z, n, grenze, x, y, c):
    if c == "F" and (EIMER_STRAFE or EIMER_START or EIMER_OBJEKT):
        return None
    if c == "F":
        # Farbtopf: bleibt, wenn die Lösung durch einen Topf führt und dabei Farbe verteilt wird
        # (dann muss man aufpassen, dem Partner nicht den Weg zuzumalen) oder wenn er die Lösung verändert
        if malt_in_loesung(z, grenze):
            return None
        w = loese_kurz(ersetzt(z, x, y, " "), grenze)
        if w and len(w) == n:
            return (x, y, " ")
    elif c in "123456789":
        # Tunnel: muss benutzt werden – zugemauert darf es nicht genauso gehen
        p = tunnel_partner(z, x, y)
        if p is None or (p[1], p[0]) < (y, x):
            return None  # jedes Paar nur einmal prüfen (von der ersten Öffnung aus)
        w = loese_kurz(ersetzt(z, x, y, "#", p[0], p[1], "#"), grenze)
        if w and len(w) == n:
            return (x, y, " ", p[0], p[1], " ")
    elif c == "K":
        w = loese_kurz(ersetzt(z, x, y, " "), grenze)
        if w and len(w) <= n:
            return (x, y, " ")
    elif c == "O":
        w = loese_kurz(ersetzt(z, x, y, "#"), grenze)
        if w and len(w) == n:
            return (x, y, "#")
    elif c == "T":
        if loese_kurz(ersetzt(z, x, y, "#"), grenze):
            return (x, y, " ")
    elif c == "k":
        if loese_kurz(ersetzt(z, x, y, " "), grenze):
            return (x, y, " ")
    elif c in EINBAHN:
        w = loese_kurz(ersetzt(z, x, y, " "), grenze)
        if w and len(w) == n:
            return (x, y, " ")
    elif c in "rbg":
        # Eine Kugel muss gebraucht werden (See füllen, Grube füllen, als Stopper …)
        w = loese_kurz(ersetzt(z, x, y, " "), grenze)
        if w and len(w) <= n:
            return (x, y, " ")
    elif c in "PNZEJCuwyAQW":
        # Platte, Knopf, Blitz, Eis, Trampolin, Bröckelboden, Pfütze, Apfel: ohne genauso kurz -> unnötig
        w = loese_kurz(ersetzt(z, x, y, " "), grenze)
        if w and len(w) == n:
            return (x, y, " ")
    elif c in "DMH":
        # Tor: offen genauso kurz -> unnötig; zugemauert genauso kurz -> nie benutzt
        w = loese_kurz(ersetzt(z, x, y, " "), grenze)
        if w and len(w) == n:
            return (x, y, " ")
        w = loese_kurz(ersetzt(z, x, y, "#"), grenze)
        if w and len(w) == n:
            return (x, y, "#")
    elif c == "S":
        # Felsbrocken: muss gesprengt werden und den Weg versperren
        w = loese_kurz(ersetzt(z, x, y, " "), grenze)
        if w and len(w) == n:
            return (x, y, " ")
        w = loese_kurz(ersetzt(z, x, y, "#"), grenze)
        if w and len(w) == n:
            return (x, y, "#")
    return None


def schuebe(z, weg):
    """Anzahl der Züge, bei denen sich ein Objekt bewegt (echte Rätselarbeit statt Laufen)."""
    from modell import RICHTUNGEN, schritt
    namen = {"H": "hoch", "U": "runter", "L": "links", "R": "rechts"}
    lv = Level(z)
    s = lv.startzustand()
    n = 0
    for b in weg:
        neu, _ = schritt(lv, s, RICHTUNGEN[namen[b.upper()]], 0 if b.isupper() else 1)
        if neu[1] != s[1] or neu[4] != s[4]:
            n += 1
        s = neu
    return n


def malt_weg(z, weg):
    """Verteilt dieser Lösungsweg Farbe?"""
    from modell import RICHTUNGEN, schritt
    namen = {"H": "hoch", "U": "runter", "L": "links", "R": "rechts"}
    lv = Level(z)
    s = lv.startzustand()
    for b in weg:
        s, _ = schritt(lv, s, RICHTUNGEN[namen[b.upper()]], 0 if b.isupper() else 1)
        if s[5]:
            return True
    return False


def malt_in_loesung(z, grenze):
    """Verteilt eine Figur in der kürzesten Lösung Farbe?"""
    from modell import RICHTUNGEN, schritt
    weg = loese_kurz(z, grenze)
    if not weg:
        return False
    namen = {"H": "hoch", "U": "runter", "L": "links", "R": "rechts"}
    lv = Level(z)
    s = lv.startzustand()
    for b in weg:
        s, _ = schritt(lv, s, RICHTUNGEN[namen[b.upper()]], 0 if b.isupper() else 1)
        if s[5]:  # bemalte Felder
            return True
    return False


def wechsel(weg):
    """Wie oft im Lösungsweg die Figur wechselt (Zusammenspiel zu zweit)."""
    return sum(1 for a, b in zip(weg, weg[1:]) if a.isupper() != b.isupper())


def eimer_unnoetig(z, weg, grenze):
    """Hat ein Level Farbeimer, die man nicht braucht (ohne Eimer genauso lösbar)?"""
    if not EIMER_STRAFE or not any("F" in r for r in z):
        return False
    ohne = loese_kurz([r.replace("F", " ") for r in z], grenze)
    return bool(ohne) and len(ohne) == len(weg)


def allein_loesbar(z, grenze):
    """Schafft es eine der beiden Figuren allein (die andere entfernt)?
    Mit ALLEIN_OK=1 wird das nicht verlangt (z. B. für Farbeimer-Level)."""
    if ALLEIN_OK or not any("&" in r for r in z):
        return False
    if loese_kurz([r.replace("&", " ") for r in z], grenze):
        return True
    return bool(loese_kurz([r.replace("@", " ").replace("&", "@") for r in z], grenze))


def wertung(z, weg, zustaende):
    import math
    return 0.5 * len(weg) + 4 * schuebe(z, weg) + 8 * math.log10(max(10, zustaende)) + 2 * wechsel(weg)


def bewerte(z, max_zust):
    try:
        weg, n = loese(z, grenze=max_zust)
    except AssertionError:
        return None
    if not weg:
        return None
    w = wertung(z, weg, n)
    if FARB_BONUS and any("F" in r for r in z) and malt_weg(z, weg):
        # Farbe wird in der Lösung verteilt: Bonus, noch mehr, wenn es ohne Eimer nicht so geht
        w += FARB_BONUS
        ohne = loese_kurz([r.replace("F", " ") for r in z], max_zust)
        if not ohne or len(ohne) != len(weg):
            w += FARB_BONUS
    return weg, n, w


def eimer_am_start(z):
    """Setzt vor jede Figur einen Farbeimer als einzigen Ausgang ihres Startplatzes
    (Umgebungsvariable EIMER_START=1): so verteilt jede Lösung Farbe."""
    g = [list(r) for r in z]
    h, b = len(g), len(g[0])
    # nur eine Figur bekommt den Eimer: die, die schon einen hat, sonst zufällig
    def hat_eimer(fig):
        for y in range(h):
            for x in range(b):
                if g[y][x] == fig:
                    return any(0 <= y + dy < h and 0 <= x + dx < b and g[y + dy][x + dx] == "F"
                               for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        return False
    wahl = [fig for fig in "@&" if hat_eimer(fig)][:1] or [random.choice("@&")]
    for figur in wahl:
        pos = [(x, y) for y in range(h) for x in range(b) if g[y][x] == figur]
        if not pos:
            continue
        x, y = pos[0]
        nachbarn = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                    if 0 < x + dx < b - 1 and 0 < y + dy < h - 1]
        vorhanden = [p for p in nachbarn if g[p[1]][p[0]] == "F"]
        ausgang = vorhanden[0] if vorhanden else random.choice(nachbarn)
        # neben dem Start darf sonst nichts liegen (kein Ausgang, keine Kiste …), sonst ginge es am Eimer vorbei
        if any(g[p[1]][p[0]] not in " #F" for p in nachbarn if p != ausgang):
            return None
        for p in nachbarn:
            if p == ausgang:
                g[p[1]][p[0]] = "F"
            elif g[p[1]][p[0]] in " F":
                g[p[1]][p[0]] = "#"
    # übrige Eimer (nicht am Start) entfernen
    starts = [(x, y) for y in range(h) for x in range(b) if g[y][x] in "@&"]
    for y in range(h):
        for x in range(b):
            if g[y][x] == "F" and not any(abs(x - sx) + abs(y - sy) == 1 for sx, sy in starts):
                g[y][x] = " "
    return ["".join(r) for r in g]


def eimer_am_objekt(z):
    """Legt jeden Farbeimer direkt neben eine Kiste oder Kugel (Umgebungsvariable EIMER_OBJEKT=1),
    oft genau dort, wo man zum Schieben stehen muss."""
    g = [list(r) for r in z]
    h, b = len(g), len(g[0])
    objekte = [(x, y) for y in range(h) for x in range(b) if g[y][x] in "Krbg"]
    if not objekte:
        return None

    def neben_objekt(x, y):
        return any(0 <= y + dy < h and 0 <= x + dx < b and g[y + dy][x + dx] in "Krb"
                   for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))

    for y in range(h):
        for x in range(b):
            if g[y][x] == "F" and not neben_objekt(x, y):
                frei = [(ox + dx, oy + dy) for ox, oy in objekte for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                        if 0 < ox + dx < b - 1 and 0 < oy + dy < h - 1 and g[oy + dy][ox + dx] == " "]
                if not frei:
                    return None
                nx, ny = random.choice(frei)
                g[y][x], g[ny][nx] = " ", "F"
    return ["".join(r) for r in g]


EIMER_OBJEKT = __import__("os").environ.get("EIMER_OBJEKT") == "1"
EIMER_START = __import__("os").environ.get("EIMER_START") == "1"
ALLEIN_OK = __import__("os").environ.get("ALLEIN_OK") == "1"


def mutiere(z):
    """Kleine Änderung: Wand setzen/entfernen oder ein Element verschieben."""
    g = [list(r) for r in z]
    h, b = len(g), len(g[0])
    innen = [(x, y) for y in range(1, h - 1) for x in range(1, b - 1)]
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
                ex, ey = random.choice(elemente)
                g[y][x], g[ey][ex] = g[ey][ex], " "
        else:
            frei = [(fx, fy) for fx, fy in innen if g[fy][fx] == " "]
            fx, fy = random.choice(frei)
            g[fy][fx], g[y][x] = c, " "
    return ["".join(r) for r in g]


def vergroessere(z, b, h, extra):
    """Bettet ein Level mittig in eine größere Karte (Rest Wand) und setzt zusätzliche Elemente
    auf freie Felder des alten Levels."""
    alt_h, alt_b = len(z), max(len(r) for r in z)
    ox, oy = (b - alt_b) // 2, (h - alt_h) // 2
    g = [["#"] * b for _ in range(h)]
    for y, r in enumerate(z):
        for x, c in enumerate(r.ljust(alt_b, "#")):
            g[y + oy][x + ox] = c
    frei = [(x, y) for y in range(h) for x in range(b) if g[y][x] == " "]
    random.shuffle(frei)
    for e, (x, y) in zip(extra, frei):
        g[y][x] = e
    # Durchbrüche in die neue Fläche, damit es sofort mehr Platz gibt
    for _ in range((b * h) // 6):
        x, y = random.randrange(1, b - 1), random.randrange(1, h - 1)
        if g[y][x] == "#" and not (oy < y < oy + alt_h - 1 and ox < x < ox + alt_b - 1):
            g[y][x] = " "
    neu = ["".join(r) for r in g]
    if EIMER_START:
        mit = eimer_am_start(neu)
        return mit if mit else z
    if EIMER_OBJEKT:
        mit = eimer_am_objekt(neu)
        return mit if mit else z
    return neu


def versuch(arg):
    """Bergsteigen: von einem Zufallslevel (oder einem vergrößerten guten Level) aus so lange
    verändern, wie es schwerer wird."""
    rezept, seed = arg
    random.seed(seed)
    b, h, elem, dichte, min_zuege, max_zust = REZEPTE[rezept]
    min_zuege = int(__import__("os").environ.get("MIN_ZUEGE", min_zuege))
    z = None
    startpool = __import__("os").environ.get("STARTPOOL")
    if startpool:
        # Startpunkt: ein bewährtes Level, vergrößert und mit zusätzlichen Elementen
        basis = [json.loads(l)["zeilen"] for l in open(startpool)]
        extra = __import__("os").environ.get("EXTRA", "").split()
        for _ in range(60):
            z = vergroessere(random.choice(basis), b, h, extra)
            if bewerte(z, max_zust) and not allein_loesbar(z, max_zust):
                break
        else:
            return None
    else:
        for _ in range(200):
            z = zufall(b, h, elem.split(), dichte)
            if z and EIMER_START:
                z = eimer_am_start(z)
            if z and EIMER_OBJEKT:
                z = eimer_am_objekt(z)
            if z and bewerte(z, max_zust):
                break
        else:
            return None
    weg, n, w = bewerte(z, max_zust)
    w -= 40 * anzahl_unnoetig(z, weg, max_zust) + ALLEIN_STRAFE * allein_loesbar(z, max_zust) \
        + EIMER_STRAFE * eimer_unnoetig(z, weg, max_zust)
    for _ in range(SCHRITTE):
        neu = mutiere(z)
        r = bewerte(neu, max_zust)
        if not r or r[2] < w:
            continue
        r2 = r[2] - 40 * anzahl_unnoetig(neu, r[0], max_zust) - ALLEIN_STRAFE * allein_loesbar(neu, max_zust) \
            - EIMER_STRAFE * eimer_unnoetig(neu, r[0], max_zust)
        if r2 >= w:
            z, weg, n, w = neu, r[0], r[1], r2
    # Am Ende: Unnötiges entfernen, bis jedes Element gebraucht wird
    for _ in range(12):
        u = unnoetig(z, weg, max_zust)
        if u is None:
            break
        z = ersetzt(z, *u)
        r = bewerte(z, max_zust)
        if not r:
            return None
        weg, n, w = r
    else:
        return None
    if len(weg) < min_zuege or not alles_noetig(z, weg, max_zust) or allein_loesbar(z, max_zust):
        return None
    if EIMER_STRAFE and (eimer_unnoetig(z, weg, max_zust) or not any("F" in r for r in z)):
        return None
    if (EIMER_START or EIMER_OBJEKT) and not malt_weg(z, weg):
        return None
    return {"rezept": rezept, "zeilen": z, "weg": weg, "zustaende": n, "wertung": round(w, 1)}


# Abzug, solange eine Figur das Level allein schafft (hoch, damit der Generator Zusammenarbeit erzwingt)
ALLEIN_STRAFE = 200
# Abzug, solange die Farbeimer nichts bewirken (Umgebungsvariable EIMER_STRAFE; 0 = aus)
EIMER_STRAFE = int(__import__("os").environ.get("EIMER_STRAFE", "0"))
# Bonus beim Bergsteigen, wenn die Lösung Farbe verteilt (Umgebungsvariable FARB_BONUS)
FARB_BONUS = int(__import__("os").environ.get("FARB_BONUS", "0"))
SCHRITTE = int(__import__("os").environ.get("SCHRITTE", "400"))


def main():
    rezept = sys.argv[1]
    anzahl = int(sys.argv[2])
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    prozesse = int(sys.argv[4]) if len(sys.argv) > 4 else 4
    with Pool(prozesse) as pool:
        for r in pool.imap_unordered(versuch, [(rezept, seed * 1_000_000 + i) for i in range(anzahl)], chunksize=4):
            if r:
                print(json.dumps(r, ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
