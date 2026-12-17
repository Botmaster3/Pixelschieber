#!/usr/bin/env python3
"""Weist für große Welten nach, dass die Musterlösung die kürzeste ist.

Eine Welt besteht aus Räumen, die durch Einbahnfelder verbunden sind (man kommt nicht zurück).
Sind die Räume unabhängig – kein Objekt kann über ein Einbahnfeld in den nächsten Raum,
man kann keinen Schlüssel oder Blitz mitnehmen, es gibt keine Käfer (die laufen überall mit) –,
dann ist die kürzeste Lösung der Welt = Summe der kürzesten Raumlösungen + je ein Schritt
in den nächsten Raum. Das rechnet dieses Werkzeug mit tools/schnellloeser.c nach.

Aufruf:  python3 tools/weltpruefung.py [leveldatei]   (Standard: EingebauteLevel.swift)
Ausgabe: je großer Welt „bewiesen“ oder der Grund, warum nicht.
"""
import ctypes
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from modell import EINBAHN, lade  # noqa: E402

_lib = ctypes.CDLL(os.path.join(os.path.dirname(__file__), "schnellloeser.so"))
_lib.loese.argtypes = [ctypes.c_char_p, ctypes.c_long, ctypes.c_char_p, ctypes.c_int, ctypes.POINTER(ctypes.c_long)]
_lib.erkunde.argtypes = [ctypes.c_char_p, ctypes.c_long, ctypes.c_int, ctypes.POINTER(ctypes.c_long)]
GRENZE = 20_000_000


def kuerzeste(zeilen):
    puffer = ctypes.create_string_buffer(8192)
    n = ctypes.c_long()
    r = _lib.loese("\n".join(zeilen).encode(), GRENZE, puffer, 8192, ctypes.byref(n))
    return r


def erkunde(zeilen, zelle):
    n = ctypes.c_long()
    return _lib.erkunde("\n".join(zeilen).encode(), GRENZE, zelle, ctypes.byref(n))


def raeume(z):
    """Räume in Spielreihenfolge: Liste von (felder, eingangspfeil, ausgangspfeil)."""
    h, b = len(z), max(len(r) for r in z)
    g = [list(r.ljust(b)) for r in z]
    start = next((x, y) for y in range(h) for x in range(b) if g[y][x] == "@")
    ergebnis = []
    offen = [(start, None)]
    gesehen = set()
    while offen:
        s, eingang = offen.pop(0)
        if s in gesehen:
            continue
        felder, stapel, ausgang = {s}, [s], None
        while stapel:
            x, y = stapel.pop()
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = (x + dx, y + dy)
                if not (0 <= n[0] < b and 0 <= n[1] < h) or n in felder:
                    continue
                c = g[n[1]][n[0]]
                if c == "#":
                    continue
                if c in EINBAHN:
                    if n != eingang:
                        ausgang = n
                        d = EINBAHN[c]
                        offen.append(((n[0] + d[0], n[1] + d[1]), n))
                    continue
                felder.add(n)
                stapel.append(n)
        gesehen |= felder
        ergebnis.append((felder, eingang, ausgang))
    return ergebnis


def pruefe(name, z, muster):
    if any(c in "&" for r in z for c in r):
        return None, "zu zweit (nicht geprüft)"
    if any(c in "QW" for r in z for c in r):
        return None, "Käfer laufen in allen Räumen mit"
    h, b = len(z), max(len(r) for r in z)
    g = [list(r.ljust(b)) for r in z]
    rs = raeume(z)
    summe = 0
    for i, (felder, eingang, ausgang) in enumerate(rs):
        raum = [["#"] * b for _ in range(h)]
        for x, y in felder:
            c = g[y][x]
            raum[y][x] = c
        if ausgang:
            raum[ausgang[1]][ausgang[0]] = "X"
        if eingang:
            d = EINBAHN[g[eingang[1]][eingang[0]]]
            sx, sy = eingang[0] + d[0], eingang[1] + d[1]
            raum[sy][sx] = "@"
        zeilen = ["".join(r) for r in raum]
        r = kuerzeste(zeilen)
        if r < 0:
            return None, f"Raum {i + 1}: keine kürzeste Lösung gefunden ({r})"
        summe += r
        if ausgang:
            d = EINBAHN[g[ausgang[1]][ausgang[0]]]
            an = (ausgang[0] - d[0], ausgang[1] - d[1])
            davor = (an[0] - d[0], an[1] - d[1])
            if "E" in (g[an[1]][an[0]], g[davor[1]][davor[0]]):
                return None, f"Raum {i + 1}: Eis vor dem Ausgang"
            e = erkunde(zeilen, an[1] * b + an[0])
        else:
            e = erkunde(zeilen, -1)
        if e < 0:
            return None, f"Raum {i + 1}: zu viele Zustände zum Erkunden ({e})"
        if e & 1:
            return None, f"Raum {i + 1}: ein Teil kann in den nächsten Raum"
        if e & 2:
            return None, f"Raum {i + 1}: Schlüssel oder Blitz kann übrig bleiben"
    gesamt = summe + len(rs) - 1
    if gesamt != len(muster):
        return None, f"Summe {gesamt} ≠ Musterlösung {len(muster)}"
    return gesamt, "bewiesen"


if __name__ == "__main__":
    import re
    pfad = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(__file__) + "/../Sources/SchiebeKern/EingebauteLevel.swift"
    text = open(pfad, encoding="utf-8").read()
    loesung = {m.group(1).strip(): m.group(2) for m in re.finditer(r"(?m)^= (.+)\n; (?:optimal|muster) \d+\n; loesung (\S+)$", text)}
    for name, zeilen in lade(pfad):
        if name in loesung:
            n, grund = pruefe(name, zeilen, loesung[name])
            print(f"{name:28s} {grund}", flush=True)
