#!/usr/bin/env python3
"""Sucht zufällige Level mit langer kürzester Lösung (Entwurfshilfe).

Beispiel:  python3 tools/generator.py 9 7 "@ X r R b B K" 400 0.18
           (Breite, Höhe inkl. Rand, Elemente, Versuche, Wanddichte)
Jedes Element muss in der Lösung tatsächlich benutzt werden.
"""
import random
import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from modell import Level, loese  # noqa: E402


def zufall(b, h, elemente, dichte):
    g = [["#" if x in (0, b - 1) or y in (0, h - 1) else " " for x in range(b)] for y in range(h)]
    innen = [(x, y) for y in range(1, h - 1) for x in range(1, b - 1)]
    for x, y in innen:
        if random.random() < dichte:
            g[y][x] = "#"
    frei = [(x, y) for x, y in innen if g[y][x] == " "]
    random.shuffle(frei)
    if len(frei) < len(elemente):
        return None
    for e, (x, y) in zip(elemente, frei):
        g[y][x] = e
    return ["".join(z) for z in g]


def alles_benutzt(z, weg):
    """Jede Kiste muss nötig sein, jede Grube muss die Lösung beeinflussen."""
    for y, zeile in enumerate(z):
        for x, c in enumerate(zeile):
            if c in "KO":
                # Kiste weg -> darf nicht leichter werden; Grube zu Wand -> muss etwas ändern
                neu = [list(r) for r in z]
                neu[y][x] = " " if c == "K" else "#"
                w2, _ = loese(Level(["".join(r) for r in neu]), grenze=300_000)
                if w2 and (len(w2) < len(weg) if c == "K" else len(w2) == len(weg)):
                    return False
    return True


def main():
    b, h = int(sys.argv[1]), int(sys.argv[2])
    elemente = sys.argv[3].split()
    versuche = int(sys.argv[4])
    dichte = float(sys.argv[5])
    seed = int(sys.argv[6]) if len(sys.argv) > 6 else None
    random.seed(seed)
    bestes = None
    for _ in range(versuche):
        z = zufall(b, h, elemente, dichte)
        if not z:
            continue
        lv = Level(z)
        weg, _ = loese(lv, grenze=300_000)
        if not weg or not alles_benutzt(z, weg):
            continue
        if bestes is None or len(weg) > len(bestes[1]):
            bestes = (z, weg)
            print("\n".join(z))
            print(len(weg), weg, flush=True)


if __name__ == "__main__":
    main()
