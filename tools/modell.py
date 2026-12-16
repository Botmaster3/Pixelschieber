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


class Level:
    def __init__(self, zeilen):
        while zeilen and not zeilen[-1].strip():
            zeilen = zeilen[:-1]
        self.b = max(len(z) for z in zeilen)
        self.h = len(zeilen)
        self.feld = {}
        obj, schluessel = {}, set()
        self.start = None
        self.start2 = None
        for y, z in enumerate(zeilen):
            for x in range(self.b):
                c = z[x] if x < len(z) else " "
                p = (x, y)
                gelaende = "."
                if c == "#":
                    gelaende = "#"
                elif c in "XRBOT<>^v":
                    gelaende = c
                elif c == "@":
                    self.start = p
                elif c == "&":
                    self.start2 = p
                elif c in "Krb":
                    obj[p] = c
                elif c == "k":
                    schluessel.add(p)
                self.feld[p] = gelaende
        assert self.start, "kein Spieler"
        self.obj0 = frozenset(obj.items())
        self.schl0 = frozenset(schluessel)
        self.loecher = frozenset(p for p, g in self.feld.items() if g in "RB")

    @property
    def figuren(self):
        return (self.start,) if self.start2 is None else (self.start, self.start2)

    def startzustand(self):
        # (figuren, objekte, schluessel_am_boden, anzahl_schluessel, geaendertes_gelaende)
        # figuren: Position je Figur, None = durch den Ausgang gegangen
        return (self.figuren, self.obj0, self.schl0, 0, frozenset())


def gelaende(lv, geaendert, p):
    if p in geaendert:
        return "."
    return lv.feld.get(p, "#")


def offen(lv, geaendert):
    return all(p in geaendert for p in lv.loecher)


def frei_fuer_objekt(g, d, obj, schl, p, figuren=()):
    """Kann ein Objekt das Feld p (mit Richtung d) betreten, ohne hineinzufallen?"""
    if p in obj or p in schl or p in figuren:
        return False
    if g == ".":
        return True
    if g in EINBAHN:
        return EINBAHN[g] == d
    return False


def schritt(lv, zustand, d, figur=0):
    figuren, obj_fs, schl, nschl, ger = zustand
    spieler = figuren[figur]
    if spieler is None:
        return None
    obj = dict(obj_fs)
    schl = set(schl)
    ger = set(ger)
    dx, dy = d
    ziel = (spieler[0] + dx, spieler[1] + dy)
    if ziel in figuren:  # die Figuren können nicht durcheinander hindurch
        return None
    g = gelaende(lv, ger, ziel)

    # Spieler darf das Zielfeld vom Gelände her betreten?
    if g == "#" or g in "RBO":
        return None
    if g in EINBAHN and EINBAHN[g] != d:
        return None
    if g == "T":
        if nschl == 0:
            return None
        if ziel in obj:
            return None
        nschl -= 1
        ger.add(ziel)
    if g == "X" and not offen(lv, ger):
        return None

    gewonnen = False
    if ziel in obj:
        art = obj[ziel]
        if art == "K":
            weiter = (ziel[0] + dx, ziel[1] + dy)
            gw = gelaende(lv, ger, weiter)
            if gw == "O" and weiter not in obj:
                del obj[ziel]
                ger.add(weiter)
            elif frei_fuer_objekt(gw, d, obj, schl, weiter, figuren):
                del obj[ziel]
                obj[weiter] = "K"
            else:
                return None
        else:  # Kugel rollt
            farbe_loch = art.upper()
            pos = ziel
            bewegt = False
            del obj[ziel]
            verschwunden = False
            while True:
                weiter = (pos[0] + dx, pos[1] + dy)
                gw = gelaende(lv, ger, weiter)
                if weiter not in obj and weiter not in schl and weiter not in figuren and (gw == farbe_loch or gw == "O"):
                    ger.add(weiter)
                    verschwunden = True
                    bewegt = True
                    break
                if frei_fuer_objekt(gw, d, obj, schl, weiter, figuren):
                    pos = weiter
                    bewegt = True
                    continue
                break
            if not bewegt:
                return None
            if not verschwunden:
                obj[pos] = art
    if ziel in schl:
        schl.discard(ziel)
        nschl += 1
    neu = list(figuren)
    neu[figur] = ziel
    if g == "X":  # durch den Ausgang: Figur verlässt das Feld
        neu[figur] = None
        gewonnen = all(f is None for f in neu)
    return (tuple(neu), frozenset(obj.items()), frozenset(schl), nschl, frozenset(ger)), gewonnen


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
    for i, (name, zeilen) in enumerate(lade(pfad), 1):
        lv = Level(zeilen)
        weg, n = loese(lv)
        if weg:
            print(f"{i:2d} {name:28s} lösbar in {len(weg):3d} Zügen ({n} Zustände)  {weg}")
        else:
            alle_ok = False
            print(f"{i:2d} {name:28s} NICHT lösbar ({n} Zustände)")
    sys.exit(0 if alle_ok else 1)
