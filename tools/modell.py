#!/usr/bin/env python3
"""Referenzmodell der Spielregeln + Löser (Breitensuche).

Dient nur zum Entwerfen und Prüfen der Level. Die Regeln müssen exakt denen in
Sources/SchiebeKern/Spiel.swift entsprechen.

Aufruf:  python3 tools/modell.py   (prüft Sources/SchiebeKern/EingebauteLevel.swift)
"""
import sys
from collections import deque

RICHTUNGEN = {"hoch": (0, -1), "runter": (0, 1), "links": (-1, 0), "rechts": (1, 0)}
EINBAHN = {">": (1, 0), "<": (-1, 0), "^": (0, -1), "v": (0, 1)}
BUCHSTABE = {"hoch": "H", "runter": "U", "links": "L", "rechts": "R"}
# Lösungswege: Großbuchstaben = Pixi (Figur 0), Kleinbuchstaben = Pixa (Figur 1)


def lade(pfad):
    text = open(pfad, encoding="utf-8").read()
    if pfad.endswith(".swift"):  # alle Leveltexte zwischen #""" und """# herausschneiden
        text = "\n".join(t.split('"""#', 1)[0] for t in text.split('#"""')[1:])
    level, name, zeilen = [], None, []
    for roh in text.split("\n"):
        if roh.startswith("= "):
            name, zeilen = roh[2:].strip(), []
        elif roh.strip() == "---":
            if name:
                level.append((name, zeilen))
            name = None
        elif roh.startswith(";"):
            continue
        elif name is not None:
            zeilen.append(roh)
    if name:
        level.append((name, zeilen))
    return level


FARBMENGE = 4  # so viele Felder bemalt eine Figur nach einem Farbtopf
TUNNEL = "123456789"
SEEN = "RBG"            # Seen rot/blau/grün (früher Löcher): passende Kugel füllt sie
KUGELN = "rbg"
PFUETZEN = {"u": "r", "w": "b", "y": "g"}  # Farbpfütze -> neue Kugelfarbe
# Gelände, das Figuren und Objekte ohne Weiteres betreten (geöffnete Tore werden zu ".")
FLACH = set(".EPNCuwy")


class Level:
    def __init__(self, zeilen):
        while zeilen and not zeilen[-1].strip():
            zeilen = zeilen[:-1]
        self.b = max(len(z) for z in zeilen)
        self.h = len(zeilen)
        self.feld = {}
        obj, schluessel, aepfel, blitze = {}, set(), set(), set()
        kaefer = []
        self.start = None
        self.start2 = None
        tunnel = {}
        for y, z in enumerate(zeilen):
            for x in range(self.b):
                c = z[x] if x < len(z) else " "
                p = (x, y)
                gelaende = "."
                if c == "#":
                    gelaende = "#"
                elif c in "XRBGOT<>^vFPDNMHJECSuwy" or c in TUNNEL:
                    gelaende = c
                    if c in TUNNEL:
                        tunnel.setdefault(c, []).append(p)
                elif c == "@":
                    self.start = p
                elif c == "&":
                    self.start2 = p
                elif c in "Krbg":
                    obj[p] = c
                elif c == "k":
                    schluessel.add(p)
                elif c == "A":
                    aepfel.add(p)
                elif c == "Z":
                    blitze.add(p)
                elif c == "Q":  # Käfer, läuft waagerecht (zuerst nach rechts)
                    kaefer.append((p, (1, 0)))
                elif c == "W":  # Käfer, läuft senkrecht (zuerst nach unten)
                    kaefer.append((p, (0, 1)))
                elif c not in " .":
                    raise ValueError(f"unbekanntes Zeichen {c!r}")
                self.feld[p] = gelaende
        assert self.start, "kein Spieler"
        # Tunnel: je Ziffer genau zwei Öffnungen, jede kennt ihren Partner
        self.partner = {}
        for ziffer, ps in tunnel.items():
            assert len(ps) == 2, f"Tunnel {ziffer} braucht genau zwei Öffnungen"
            self.partner[ps[0]], self.partner[ps[1]] = ps[1], ps[0]
        self.obj0 = frozenset(obj.items())
        self.schl0 = frozenset(schluessel)
        self.aepfel0 = frozenset(aepfel)
        self.blitze0 = frozenset(blitze)
        self.loecher = frozenset(p for p, g in self.feld.items() if g in SEEN)
        self.platten = tuple(p for p, g in self.feld.items() if g == "P")
        self.kaefer0 = tuple(kaefer)

    @property
    def figuren(self):
        return (self.start,) if self.start2 is None else (self.start, self.start2)

    def startzustand(self):
        # 0 figuren, 1 objekte, 2 schluessel_am_boden, 3 anzahl_schluessel, 4 geaendertes_gelaende,
        # 5 bemalt, 6 farbe, 7 aepfel, 8 blitze_am_boden, 9 anzahl_blitze, 10 schalter, 11 zerbrochen
        # figuren: Position je Figur, None = durch den Ausgang gegangen
        # bemalt: Menge von (feld, figur); farbe: übrige Farbe je Figur
        # schalter: wie oft ein Knopf gedrückt wurde (nur gerade/ungerade zählt) -> 0/1
        # zerbrochen: Bröckelfelder, die zur Grube geworden sind
        # 12 kaefer: ((x, y), (dx, dy)) je Käfer, in fester Reihenfolge
        return (self.figuren, self.obj0, self.schl0, 0, frozenset(), frozenset(), (0,) * len(self.figuren),
                self.aepfel0, self.blitze0, 0, 0, frozenset(), self.kaefer0)


def gelaende(lv, geaendert, p):
    """Grundgelände ohne Tore/Bröckel (für Werkzeuge)."""
    if p in geaendert:
        return "."
    return lv.feld.get(p, "#")


def offen(lv, geaendert, aepfel=frozenset()):
    """Ausgang offen: alle Seen gefüllt und alle Äpfel gegessen."""
    return not aepfel and all(p in geaendert for p in lv.loecher)


def schritt(lv, zustand, d, figur=0):
    figuren, obj_fs, schl, nschl, ger, bemalt, farbe, aepfel, blitze, nblitz, schalter, bruch, kaefer = zustand
    spieler = figuren[figur]
    if spieler is None:
        return None
    obj = dict(obj_fs)
    schl = set(schl)
    ger = set(ger)
    aepfel = set(aepfel)
    blitze = set(blitze)
    bruch = set(bruch)
    dx, dy = d
    warOffen = offen(lv, ger, aepfel)

    def plus(p, n=1):
        return (p[0] + dx * n, p[1] + dy * n)

    kpos = {k[0] for k in kaefer}

    def belegt(p):
        return p in obj or p in figuren or p in kpos

    def g(p):
        """Wirksames Gelände: gefüllt/gesprengt -> '.', zerbrochen -> 'O', Tor offen -> '.' sonst '#'."""
        if p in ger:
            return "."
        if p in bruch:
            return "O"
        c = lv.feld.get(p, "#")
        if c == "D":
            return "." if belegt(p) or all(belegt(q) for q in lv.platten) else "#"
        if c == "M":
            return "." if belegt(p) or schalter == 1 else "#"
        if c == "H":
            return "." if belegt(p) or schalter == 0 else "#"
        return c

    farbig = {q for q, _ in bemalt}

    def fremde_farbe(p):
        return any(q == p and f != figur for q, f in bemalt)

    def frei_obj(p, kugel=False):
        """Kann ein Objekt das Feld p betreten, ohne hineinzufallen?"""
        if p in obj or p in schl or p in figuren or p in aepfel or p in blitze or p in kpos:
            return False
        if kugel and p in farbig:  # bemalte Felder stoppen Kugeln (Kisten nicht)
            return False
        t = g(p)
        if t in FLACH:
            return True
        if t in EINBAHN:
            return EINBAHN[t] == d
        return False

    def einfach_begehbar(p):
        """Darf eine Figur hier landen/hinrutschen (ohne zu schieben)?"""
        if p in obj or p in figuren or p in kpos or fremde_farbe(p):
            return False
        t = g(p)
        if t in FLACH:
            return True
        if t in EINBAHN:
            return EINBAHN[t] == d
        return t == "X" and warOffen

    ziel = plus(spieler)
    if ziel in figuren or ziel in kpos:  # Figuren und Käfer können nicht durcheinander hindurch
        return None
    t = g(ziel)
    if t == "S":  # Felsbrocken: mit einem Blitz sprengen, die Figur bleibt stehen
        if nblitz == 0:
            return None
        ger.add(ziel)
        kaefer = kaefer_laufen(lv, kaefer, obj, figuren, schl | aepfel | blitze, ger, bruch, schalter)
        return (figuren, obj_fs, frozenset(schl), nschl, frozenset(ger), bemalt, farbe,
                frozenset(aepfel), frozenset(blitze), nblitz - 1, schalter, frozenset(bruch), kaefer), False
    if t == "#" or t in SEEN or t == "O":
        return None
    if t in EINBAHN and EINBAHN[t] != d:
        return None
    if fremde_farbe(ziel):  # Farbe der anderen Figur sperrt das Feld
        return None
    if t == "T":
        if nschl == 0 or ziel in obj:
            return None
        nschl -= 1
        ger.add(ziel)
    if t == "X" and not warOffen:
        return None

    landung = ziel
    pfad = [ziel]  # besuchte Felder (für Sammeln, Knöpfe, Bröckelboden)
    if t in TUNNEL:
        landung = lv.partner[ziel]
        if landung in figuren or landung in obj or landung in kpos:
            return None
        pfad = [landung]
    elif ziel in obj:
        art = obj[ziel]
        if art == "K":
            del obj[ziel]
            pos = plus(ziel)
            if g(pos) == "O" and pos not in obj and pos not in kpos:
                ger.add(pos)
            elif frei_obj(pos):
                # auf Eis rutscht die Kiste weiter
                while g(pos) == "E":
                    n = plus(pos)
                    if g(n) == "O" and n not in obj and n not in figuren and n not in kpos:
                        ger.add(n)
                        pos = None
                        break
                    if not frei_obj(n):
                        break
                    pos = n
                if pos is not None:
                    obj[pos] = "K"
            else:
                return None
        else:  # Kugel rollt
            del obj[ziel]
            kf = art
            pos = ziel
            bewegt = False
            verschwunden = False
            benutzt = set()

            def faellt(p):
                gp = g(p)
                return (p not in obj and p not in schl and p not in figuren and p not in aepfel
                        and p not in blitze and p not in kpos and (gp == kf.upper() or gp == "O"))

            while True:
                n = plus(pos)
                gn = g(n)
                if faellt(n):
                    ger.add(n)
                    verschwunden = bewegt = True
                    break
                if gn == "J" and n not in figuren and n not in obj and n not in kpos:
                    # Trampolin: die Kugel springt über das nächste Feld, wenn es dahinter weitergeht
                    l = plus(n, 2)
                    if faellt(l):
                        ger.add(l)
                        verschwunden = bewegt = True
                        break
                    if frei_obj(l, True):
                        pos = l
                        bewegt = True
                        kf = PFUETZEN.get(g(l), kf)
                        continue
                    break
                if gn in TUNNEL and n not in benutzt and n not in figuren:
                    aus = lv.partner[n]
                    danach = plus(aus)
                    if aus not in figuren and aus not in obj and aus not in kpos and (faellt(danach) or frei_obj(danach, True)):
                        benutzt.add(n)
                        benutzt.add(aus)
                        pos = aus
                        bewegt = True
                        continue
                    break
                if frei_obj(n, True):
                    pos = n
                    bewegt = True
                    kf = PFUETZEN.get(gn, kf)
                    continue
                break
            if not bewegt:
                return None
            if not verschwunden:
                obj[pos] = kf
    elif t == "J":
        # Trampolin: die Figur springt über das nächste Feld, wenn sie dahinter landen kann
        l = plus(ziel, 2)
        if einfach_begehbar(l):
            landung = l
            pfad.append(l)

    # Eis: die Figur rutscht weiter, bis etwas im Weg ist oder das Eis endet
    if landung not in lv.partner:
        while g(landung) == "E":
            n = plus(landung)
            if not einfach_begehbar(n):
                break
            landung = n
            pfad.append(n)

    for p in pfad:
        if p in schl:
            schl.discard(p)
            nschl += 1
        if p in aepfel:
            aepfel.discard(p)
        if p in blitze:
            blitze.discard(p)
            nblitz += 1
        if lv.feld.get(p) == "N" and p not in ger:
            schalter ^= 1
    # Bröckelboden bricht hinter der Figur ein
    for p in [spieler] + pfad[:-1]:
        if lv.feld.get(p) == "C" and p not in ger:
            bruch.add(p)

    # Farbspur: das verlassene Feld wird bemalt, solange Farbe da ist
    farbe = list(farbe)
    if farbe[figur] > 0 and gelaende(lv, ger, spieler) == "." and (spieler, figur) not in bemalt:
        bemalt = bemalt | {(spieler, figur)}
        farbe[figur] -= 1
    if lv.feld.get(landung) == "F" and landung not in ger:  # Farbtopf füllt auf
        farbe[figur] = FARBMENGE

    neu = list(figuren)
    neu[figur] = landung
    gewonnen = False
    if g(landung) == "X":  # durch den Ausgang: Figur verlässt das Feld
        neu[figur] = None
        gewonnen = all(f is None for f in neu)
    kaefer = kaefer_laufen(lv, kaefer, obj, tuple(neu), schl | aepfel | blitze, ger, bruch, schalter)
    return (tuple(neu), frozenset(obj.items()), frozenset(schl), nschl, frozenset(ger), bemalt, tuple(farbe),
            frozenset(aepfel), frozenset(blitze), nblitz, schalter, frozenset(bruch), kaefer), gewonnen


def kaefer_laufen(lv, kaefer, obj, figuren, aufnahmen, ger, bruch, schalter):
    """Nach jedem Zug läuft jeder Käfer (der Reihe nach) ein Feld weiter. Ist das Feld nicht frei,
    dreht er um und bleibt diesen Zug stehen. Käfer laufen nur über flaches Gelände."""
    if not kaefer:
        return kaefer
    kaefer = list(kaefer)
    for i, (p, d) in enumerate(kaefer):
        kpos = {k[0] for k in kaefer}

        def belegt(q):
            return q in obj or q in figuren or q in kpos

        n = (p[0] + d[0], p[1] + d[1])
        if n in ger:
            t = "."
        elif n in bruch:
            t = "O"
        else:
            t = lv.feld.get(n, "#")
            if t == "D":
                t = "." if belegt(n) or all(belegt(q) for q in lv.platten) else "#"
            elif t == "M":
                t = "." if belegt(n) or schalter == 1 else "#"
            elif t == "H":
                t = "." if belegt(n) or schalter == 0 else "#"
        frei = not belegt(n) and n not in aufnahmen and (t in FLACH or (t in EINBAHN and EINBAHN[t] == d))
        kaefer[i] = (n, d) if frei else (p, (-d[0], -d[1]))
    return tuple(kaefer)


def loese(lv, grenze=2_000_000):
    s0 = lv.startzustand()
    vorher = {s0: None}
    q = deque([s0])
    while q:
        s = q.popleft()
        for figur in range(len(s[0])):
            if s[0][figur] is None:
                continue
            for name, d in RICHTUNGEN.items():
                r = schritt(lv, s, d, figur)
                if r is None:
                    continue
                n, gewonnen = r
                b = BUCHSTABE[name] if figur == 0 else BUCHSTABE[name].lower()
                if gewonnen:
                    weg = [b]
                    while vorher[s]:
                        s, vb = vorher[s]
                        weg.append(vb)
                    return "".join(reversed(weg)), len(vorher)
                if n not in vorher:
                    vorher[n] = (s, b)
                    if len(vorher) > grenze:
                        return None, len(vorher)
                    q.append(n)
    return None, len(vorher)


if __name__ == "__main__":
    pfad = sys.argv[1] if len(sys.argv) > 1 else __file__.rsplit("/", 2)[0] + "/Sources/SchiebeKern/EingebauteLevel.swift"
    alle_ok = True
    # gespeicherte optimale Zugzahlen ("; optimal N" nach dem Namen) mitprüfen
    import re
    text = open(pfad, encoding="utf-8").read()
    optimal = {m.group(1).strip(): int(m.group(2)) for m in re.finditer(r"(?m)^= (.+)\n; (?:optimal|muster) (\d+)$", text)}
    # große Welten: gespeicherte Musterlösung ("; loesung …") nachspielen statt alles zu durchsuchen
    # (die kürzeste Zugzahl dazu wurde beim Erzeugen mit tools/schnellloeser.c bestimmt)
    loesung = {m.group(1).strip(): m.group(2) for m in
               re.finditer(r"(?m)^= (.+)\n; (?:optimal|muster) \d+\n; loesung (\S+)$", text)}
    for i, (name, zeilen) in enumerate(lade(pfad), 1):
        lv = Level(zeilen)
        if name in loesung:
            weg = loesung[name]
            s, gewonnen = lv.startzustand(), False
            for b in weg:
                r = schritt(lv, s, RICHTUNGEN[{"H": "hoch", "U": "runter", "L": "links", "R": "rechts"}[b.upper()]],
                            0 if b.isupper() else 1)
                if r is None:
                    break
                s, gewonnen = r
            if gewonnen and len(weg) == optimal.get(name):
                print(f"{i:2d} {name:28s} Musterlösung mit {len(weg):3d} Zügen geht auf")
            else:
                alle_ok = False
                print(f"{i:2d} {name:28s} Musterlösung FALSCH")
            continue
        weg, n = loese(lv)
        if weg and name in optimal and optimal[name] != len(weg):
            alle_ok = False
            print(f"{i:2d} {name:28s} FALSCHE optimale Zugzahl: gespeichert {optimal[name]}, richtig {len(weg)}")
        elif weg:
            print(f"{i:2d} {name:28s} lösbar in {len(weg):3d} Zügen ({n} Zustände)  {weg}")
        else:
            alle_ok = False
            print(f"{i:2d} {name:28s} NICHT lösbar ({n} Zustände)")
    sys.exit(0 if alle_ok else 1)
