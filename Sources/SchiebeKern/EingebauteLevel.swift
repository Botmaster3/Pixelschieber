/// Die eingebauten Level.
///
/// Zeichen:  #  Wand            (Leerzeichen) Boden     @  Spielfigur     X  Ausgang
///           K  Kiste           r / b  rote / blaue Kugel                 R / B  rotes / blaues Loch
///           O  Grube           k  Schlüssel             T  Tür           > < ^ v  Einbahnfeld
/// Ein Level beginnt mit "= Name" und endet mit "---". Zeilen mit ";" sind Kommentare.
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

    public static let alle: [Level] = {
        do {
            return try Level.ladeAlle(aus: text)
        } catch {
            fatalError("Eingebaute Level fehlerhaft: \(error)")
        }
    }()
}
