#!/usr/bin/env python3
"""Schreibt die kürzeste Zugzahl jedes Levels als "; optimal N" unter den Namen
(Grundlage für die Sterne). Nach jeder Leveländerung ausführen:

    python3 tools/optimal.py

Rechnet mit dem schnellen C-Löser (sonst Python); geprüft wird die Zahl vom Swift-Test
und von tools/modell.py.
"""
import re
import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from levelfabrik import loese  # noqa: E402

PFAD = __file__.rsplit("/", 2)[0] + "/Sources/SchiebeKern/EingebauteLevel.swift"


def main():
    text = open(PFAD, encoding="utf-8").read()
    # große Welten (mit "; loesung …") behalten ihre Zahl: die kommt aus tools/weltfabrik.py
    # bzw. tools/weltpruefung.py, eine Breitensuche über die ganze Welt wäre zu groß
    text = re.sub(r"(?m)^; optimal \d+\n(?!; loesung )", "", text)
    zeilen = text.split("\n")
    aus, i = [], 0
    while i < len(zeilen):
        z = zeilen[i]
        aus.append(z)
        if z.startswith("= ") and i + 2 < len(zeilen) and zeilen[i + 2].startswith("; loesung "):
            pass
        elif z.startswith("= "):
            # Level bis "---" einsammeln und lösen
            j, karte = i + 1, []
            while zeilen[j].strip() != "---":
                if not zeilen[j].startswith(";"):
                    karte.append(zeilen[j])
                j += 1
            weg, _ = loese(karte, grenze=5_000_000)
            if not weg:
                sys.exit(f"Level „{z[2:]}“ ist nicht lösbar")
            aus.append(f"; optimal {len(weg)}")
        i += 1
    open(PFAD, "w", encoding="utf-8").write("\n".join(aus))
    print("optimale Zugzahlen eingetragen")


if __name__ == "__main__":
    main()
