import Foundation

/// Die eingebauten Level.
///
/// Zeichen:  #  Wand            (Leerzeichen) Boden     @  Spielfigur     X  Ausgang
///           K  Kiste           r / b  rote / blaue Kugel                 R / B  rotes / blaues Loch
///           O  Grube           k  Schlüssel             T  Tür           > < ^ v  Einbahnfeld
/// Ein Level beginnt mit "= Name" und endet mit "---". Zeilen mit ";" sind Kommentare.
/// "; Kapitel: Titel" beginnt ein neues Kapitel (nur für die Levelauswahl).
/// Jede Änderung mit `python3 tools/modell.py` prüfen (alle Level müssen lösbar sein).
public enum EingebauteLevel {
    public static let text = #"""
= Erste Schritte
##########
#@   #   #
# ## # # #
#    # # #
#### # #X#
#      # #
##########
---
= Die Grube
#########
#@  K OX#
#   ### #
#########
---
= Rote Kugel
#########
#@ r   R#
#       #
#X      #
#########
---
= Der Stopper
###########
#@        #
#    r    #
#  K      #
#      R  #
#X        #
###########
---
= Einbahnstraße
###########
#@  #   R #
# r >   # #
#   #     #
#   <    X#
###########
---
= Schlüsseldienst
###########
#   #  k  #
# k #     #
#   T     #
#@  ###T###
#####    X#
###########
---
= Zwei Farben
##########
# #@ R   #
##X   #  #
#  b    B#
#     r  #
#  #  #  #
##########
---
= Brückenbau
##########
# O      #
#     K  #
## @#    #
#O  # K  #
#X#      #
##########
---
= Grubenarbeit
##########
#@      ##
# ##K  #X#
#   O##  #
##K O    #
#   ###  #
##########
---
= Pfeilschnell
#########
#   #  ##
#       #
# rK # R#
# #     #
# X#@>  #
#########
---
= Farbenspiel
##########
#    ###R#
#   r B@ #
# b      #
# X    ###
#   #    #
##########
---
= Kugel im Keller
##########
##   R  ##
##@X #O ##
#       ##
# r #    #
## K#K # #
#        #
##########
---
= Doppelt hält besser
##########
# #  #  ##
#    B bR#
#  r#    #
##    #X #
#  ##   @#
##########
---
= Umwege
##########
#  #    @#
#     B X#
# #rb    #
#    #  R#
#  #   # #
##########
---
= Kistenlager
##########
# ## #   #
#  r     #
#K   #@  #
#O X     #
#RK      #
#     # ##
##########
---
= Schlüsselmeister
###########
### #   R #
# K    # <#
#       # #
#       k #
# # #rB@b #
# > X  T# #
###########
---
= Labyrinth
###########
#R#     # #
# >      T#
#       X #
#@B #     #
#r# b  K# #
#   <  k  #
###########
---
= Meisterstück
###########
# ##     ##
#kr b #   #
#     < #R#
# X@K   #T#
### # B   #
##  >#    #
###########
---
"""#

    /// Ein Abschnitt der Levelliste mit Überschrift.
    public struct Kapitel: Sendable, Equatable {
        public let titel: String
        /// Indizes in `alle`
        public let level: Range<Int>

        public init(titel: String, level: Range<Int>) {
            self.titel = titel
            self.level = level
        }
    }

    public static let kapitel: [Kapitel] = leseKapitel(aus: text)

    /// Liest die "; Kapitel: …"-Zeilen. Level vor dem ersten Kapitel landen in einem Kapitel ohne Titel.
    public static func leseKapitel(aus text: String) -> [Kapitel] {
        var anfaenge: [(titel: String, index: Int)] = []
        var anzahl = 0
        for zeile in text.split(separator: "\n", omittingEmptySubsequences: false) {
            if zeile.hasPrefix("; Kapitel:") {
                let titel = zeile.dropFirst("; Kapitel:".count).trimmingCharacters(in: .whitespaces)
                anfaenge.append((titel, anzahl))
            } else if zeile.hasPrefix("= ") {
                anzahl += 1
            }
        }
        if anfaenge.first?.index != 0 { anfaenge.insert(("", 0), at: 0) }
        var ergebnis: [Kapitel] = []
        for (i, a) in anfaenge.enumerated() {
            let ende = i + 1 < anfaenge.count ? anfaenge[i + 1].index : anzahl
            if ende > a.index { ergebnis.append(Kapitel(titel: a.titel, level: a.index..<ende)) }
        }
        return ergebnis
    }

    public static let alle: [Level] = {
        do {
            return try Level.ladeAlle(aus: text)
        } catch {
            fatalError("Eingebaute Level fehlerhaft: \(error)")
        }
    }()
}
