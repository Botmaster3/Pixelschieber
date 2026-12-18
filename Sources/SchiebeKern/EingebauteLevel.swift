import Foundation

/// Die eingebauten Level.
///
/// Zeichen:  #  Wand            (Leerzeichen) Boden     @  Spielfigur     X  Ausgang
///           K  Kiste           r / b / g  rote / blaue / grüne Kugel     R / B / G  roter / blauer / grüner See
///           O  Grube           k  Schlüssel             T  Tür           > < ^ v  Einbahnfeld
///           &  zweite Spielfigur (Pixa) – nur in den Leveln für zwei
///           1–9 Tunnelpaar     F  Farbtopf
///           P  Druckplatte     D  Gittertor (offen, solange alle Druckplatten belegt sind)
///           N  Knopf           M / H  Knopftor, am Anfang zu / offen (jeder Knopfdruck schaltet um)
///           A  Apfel           J  Trampolin             E  Eis           C  Bröckelboden
///           Z  Blitz           S  Felsbrocken (mit einem Blitz sprengen)
///           u / w / y  rote / blaue / grüne Farbpfütze (färbt Kugeln um)
/// Ein Level beginnt mit "= Name" und endet mit "---". Zeilen mit ";" sind Kommentare.
/// "; Kapitel: Titel" beginnt ein neues Kapitel (nur für die Levelauswahl).
/// "; optimal N" ist die kürzeste Zugzahl, "; loesung …" eine Musterlösung (große Welten).
/// Jede Änderung mit `python3 tools/modell.py` prüfen (alle Level müssen lösbar sein).
public enum EingebauteLevel {
    public static let text = #"""
; Kapitel: Grundlagen
= Erste Schritte
; optimal 18
##########
#@   #   #
# ## # # #
#    # # #
#### # #X#
#      # #
##########
---
= Die Grube
; optimal 6
#########
#@  K OX#
#   ### #
#########
---
= Rote Kugel
; optimal 6
#########
#@ r   R#
#       #
#X      #
#########
---
= Volltreffer
; optimal 27
########
#R   # #
# #    #
#    r #
# ##X  #
# @ #  #
########
---
= Rollbahn
; optimal 31
########
# #   @#
#    #X#
#     ##
##r#   #
#    R #
########
---
= Kleiner Schubs
; optimal 27
########
# O @  #
#  #  ##
# #  K #
# X# # #
# ##   #
########
---
= Murmelgasse
; optimal 33
########
#X #  @#
#     ##
# #   R#
# #r## #
#      #
########
---
= Lückenfüller
; optimal 26
########
# @#   #
#      #
#    K##
##O#  ##
# X#   #
########
---
= Ums Eck
; optimal 29
########
#      #
#  # # #
#    K #
#@  ####
## O X #
########
---
= Der Stopper
; optimal 24
###########
#@        #
#    r    #
#  K      #
#      R  #
#X        #
###########
---
; Kapitel: Schlüssel und Pfeile
= Schlüsseldienst
; optimal 17
###########
#   #  k  #
# k #     #
#   T     #
#@  ###T###
#####    X#
###########
---
= Einbahnstraße
; optimal 17
###########
#@  #   R #
# r >   # #
#   #     #
#   <    X#
###########
---
= Kreisverkehr
; optimal 17
########
#X O  @#
##  #K #
# #>  <#
# #    #
#      #
########
---
= Pfeilspitze
; optimal 39
########
#    # #
#@ # K #
#  < # #
#>     #
#XO#   #
########
---
= Stolperstein
; optimal 26
#########
#   #  X#
#  #@#  #
#  K #  #
##  ##  #
#  #    #
#   O   #
#########
---
= Abgeschlossen
; optimal 38
#########
#k   #X##
#     O@#
#   #   #
## K T# #
#  #    #
#########
---
= Gegenverkehr
; optimal 32
########
#  O X<#
#  ### #
##     #
# > K @#
#   #  #
########
---
= Hintertür
; optimal 40
#########
#       #
#  K #k #
#  ## ###
#   TO  #
#@ ##  X#
#########
---
= Schlüsselkind
; optimal 34
#########
#k@#X  T#
#   # # #
#   ##  #
##K #   #
##   O ##
#########
---
= Doppelgrube
; optimal 18
#########
#       #
# ##  K@#
#OX#   ##
# #     #
#       #
#       #
#########
---
; Kapitel: Farben
= Grubenarbeit
; optimal 38
##########
#@      ##
# ##K  #X#
#   O##  #
##K O    #
#   ###  #
##########
---
= Zwei Farben
; optimal 36
##########
# #@ R   #
##X   #  #
#  b    B#
#     r  #
#  #  #  #
##########
---
= Rot und Blau
; optimal 79
##########
## B#    #
# R   # @#
# b  ##  #
# #r   # #
#      # #
#  X     #
##########
---
= Zwei Schlösser
; optimal 56
##########
#    #   #
#  #  T @#
# #  #   #
#  # K  ##
##  ##T  #
#k #XO k##
##########
---
= Schlüsselbund
; optimal 50
##########
### # k  #
#X#  ### #
#O # k#  #
#T#  # K #
#  T  @  #
#        #
##########
---
= Farbwechsel
; optimal 84
##########
#      X #
#  ## r ##
# #   #  #
# #   b  #
#@#    # #
# R  B   #
##########
---
= Brückenbau
; optimal 34
##########
# O      #
#     K  #
## @#    #
#O  # K  #
#X#      #
##########
---
= Kugelstoß
; optimal 56
#########
#     @ #
#  X   ##
#  #    #
#    r  #
#   R K##
# #    ##
#########
---
= Bande
; optimal 65
#########
#       #
# K     #
# r# #  #
#R  #   #
#@  X   #
#       #
#########
---
= Rollkommando
; optimal 65
#########
#   #R  #
#     K #
# #   # #
#    #  #
# #r #@ #
#   ##X##
#########
---
; Kapitel: Wege
= Kellertür
; optimal 50
##########
#R   #   #
###   #r #
# # T    #
#      X #
#     #  #
#@ ### k##
##########
---
= Lagerhalle
; optimal 26
##########
## #   #X#
# OK    O#
# #K#   @#
#        #
#      # #
# #  #   #
##########
---
= Kistenberg
; optimal 31
##########
#   OX#  #
#    ##  #
#     ## #
#    K#  #
##       #
#@   #   #
##########
---
= Geheimgang
; optimal 75
##########
#   #R@  #
#k#  #   #
#  X ##  #
# ##  r  #
# T     ##
# # #    #
##########
---
= Tresor
; optimal 76
##########
#X##     #
#   #r#  #
#k      ##
#   ###  #
#@ RT    #
#  ##  # #
##########
---
= Farbenspiel
; optimal 53
##########
#    ###R#
#   r B@ #
# b      #
# X    ###
#   #    #
##########
---
= Pfeilregen
; optimal 56
#########
#@      #
#     R #
#XK    ^#
#     r #
# v  ># #
# #     #
#########
---
= Strömung
; optimal 67
#########
#X      #
#  ^ K  #
#   # R #
# v     #
#   #r  #
#@    # #
#########
---
= Wegweiser
; optimal 60
#########
#      @#
# R    ##
# #X# ^##
#     v #
# K#r   #
#   >   #
#########
---
= Pfeilschnell
; optimal 66
#########
#   #  ##
#       #
# rK # R#
# #     #
# X#@>  #
#########
---
; Kapitel: Kombinationen
= Irrgarten
; optimal 33
##########
#X #    @#
# #      #
#O    v  #
## K     #
#  ##    #
# >    # #
##########
---
= Doppelt hält besser
; optimal 58
##########
# #  #  ##
#    B bR#
#  r#    #
##    #X #
#  ##   @#
##########
---
= Windrose
; optimal 43
##########
#        #
#      O #
# K # #  #
#  ### O #
#  K  # >#
#  @   #X#
##########
---
= Billard
; optimal 69
##########
# #  #  ##
# K      #
#Br # #  #
#   R##  #
#b  #X #@#
#   # #  #
# # #   ##
##########
---
= Kugel im Keller
; optimal 75
##########
##   R  ##
##@X #O ##
#       ##
# r #    #
## K#K # #
#        #
##########
---
= Hausmeister
; optimal 79
##########
#kX   R  #
#  O# ## #
#     #@ #
#   # K  #
# r T    #
#    ##  #
##########
---
= Werkstatt
; optimal 68
##########
#    T   #
#@  # #  #
#R  K   ##
#  ##k## #
#    r   #
## X     #
##########
---
= Kettenreaktion
; optimal 96
##########
#@       #
#  rB    #
# #    # #
## b   ###
#    # # #
# X###K  #
#      R #
##########
---
= Murmelbahn
; optimal 106
##########
# @ #    #
#    XB K#
#  #     #
#   #b   #
# ##  r  #
# #   #  #
#       R#
##########
---
= Baustelle
; optimal 89
##########
#    X  k#
# K #   T#
#  r  #R #
#        #
#    ## @#
#     #  #
##########
---
; Kapitel: Fortgeschritten
= Umwege
; optimal 73
##########
#  #    @#
#     B X#
# #rb    #
#    #  R#
#  #   # #
##########
---
= Schlüsselmeister
; optimal 62
###########
### #   R #
# K    # <#
#       # #
#       k #
# # #rB@b #
# > X  T# #
###########
---
= Kistenlager
; optimal 86
##########
# ## #   #
#  r     #
#K   #@  #
#O X     #
#RK      #
#     # ##
##########
---
= Sackgasse
; optimal 63
############
##<#k   #  #
## #       #
#         ##
# K  #  ##B#
#   #  b # #
#Xv        #
##  ## @ O #
#   #R rT# #
############
---
= Querdenker
; optimal 74
###########
#       O #
# #  #@ b##
#k  #  >  #
#  #      #
#  ^    K #
# X#  #BT #
#  #    ###
###########
---
= Fallgrube
; optimal 93
############
#     ##   #
# #  @ T   #
##     #   #
## ##r##   #
#     kTKk #
#      R # #
#X    #    #
############
---
= Labyrinth
; optimal 76
###########
#R#     # #
# >      T#
#       X #
#@B #     #
#r# b  K# #
#   <  k  #
###########
---
= Drahtseilakt
; optimal 111
#########
#  #    #
#     # #
#  #    #
#   K # #
#Xr#R # #
#  @    #
#########
---
= Rätselnuss
; optimal 119
##########
#  # @R B#
#     #  #
##    r  #
# b ##  ##
# # X    #
#        #
##########
---
= Gipfelsturm
; optimal 133
##########
# #    @ #
#R    ## #
##   r   #
#  # # # #
# b    #X#
# ##B    #
##########
---
; Kapitel: Profi
= Einbahn mit Schloss
; optimal 90
###########
#    #    #
# # #B#   #
# #     # #
# k     #@#
# b # # # #
#     K  T#
#  #X#^   #
###########
---
= Gruben und Kugeln
; optimal 98
###########
# B  #   ##
#K  K##   #
##       X#
##      @ #
#       # #
##O#r  b# #
#    #R   #
###########
---
= Farbpalette
; optimal 101
###########
#   #    ##
#@  X #  ##
##   # # K#
#B # K Ob #
#         #
#    r    #
#   # R # #
###########
---
= Schiebetür
; optimal 101
###########
#    @^  ##
#   T##  ##
#  k  b # #
#  X   K  #
# #       #
# #    #  #
#     #B O#
###########
---
= Schachzug
; optimal 83
###########
# RX    # #
#    #   @#
#        ##
#  #      #
#     r####
#  K   r R#
#  #    # #
###########
---
= Zickzack
; optimal 102
############
# < #     X#
# #  #     #
# b        #
#  B##  # r#
#    ####  #
# #     #@R#
# ###  K   #
# k #    T #
############
---
= Dominoeffekt
; optimal 91
##########
#R#      #
#O  # K@ #
#  # Tr# #
# ##     #
#      X##
#   #k   #
##########
---
= Schattenspiel
; optimal 118
##########
#     #  #
# # #    #
# #r   # #
# K R #@ #
#B       #
#   b ## #
## #  X  #
##########
---
= Kraftakt
; optimal 100
#########
#  #v   #
#       #
# R>  X##
#       #
# K r ^ #
#  #   @#
#########
---
= Wendeltreppe
; optimal 116
##########
##   @   #
##     r #
#  #   # #
# X #K # #
#     bR #
#B   # # #
#    #   #
##########
---
; Kapitel: Meister
= Morgengrauen
; optimal 107
##########
##  #X   #
#     r  #
# K   ## #
## #B# @ #
#  #     #
#      b #
#R##     #
##########
---
= Spätschicht
; optimal 121
###########
#   #    ##
# #  X   R#
#  #  rK ##
#    # r ##
#@#  #   R#
#   ###   #
#         #
###########
---
= Meisterstück
; optimal 113
###########
# ##     ##
#kr b #   #
#     < #R#
# X@K   #T#
### # B   #
##  >#    #
###########
---
= Endspurt
; optimal 90
#########
## @    #
# X   R##
# r   # #
#    #  #
#   K   #
#   #   #
#########
---
= Rotlicht
; optimal 115
###########
#      #  #
#   #  # @#
# #r#R    #
# #   #   #
#        ##
# X rK  # #
## #     R#
###########
---
= Knobelkiste
; optimal 128
##########
# #   @  #
#  # B#  #
#  #     #
#  ##  K #
#     b# #
#  #rX  R#
#        #
##########
---
= Kugellager
; optimal 150
###########
#   R  ####
#    #r # #
# R#      #
#   r  X###
##  # K   #
#@   # # ##
##   #    #
###########
---
= Feuerprobe
; optimal 113
##########
#        #
##  ## #X#
##       #
## b##   #
# K R#r# #
#  @ #   #
#    B#  #
##########
---
= Doppelrot
; optimal 177
###########
#    #   @#
# ##   rr##
#   ##X#  #
# #  K    #
##    R   #
#    ##R ##
#         #
###########
---
= Pixis Finale
; optimal 131
############
#  v#      #
#   #   O  #
# b #R     #
#    T     #
# B#<## K  #
# r#k      #
#  ##    X #
###K     @ #
############
---
; Kapitel: Druck und Äpfel
= Apfelgarten
; optimal 121
; loesung HHRHHHHHLLLULUUURLULUUUHHHHHHHHHHRURURRUUURUUULUURRRRRRHHLLLHHRRLLUURRRHHHRHLLULHHHHLHHRUURRRHRRRUUUUUUULUURRRURHHHHHHHHR
####################
#  #  ##A #  # #   #
# A    #   # >  ## #
#O     #    D##  # #
# #    # P#  #   # X
#   #  #  #  #    O#
#  #   #     #  #  #
#   #  #     #   # #
#K A## # K   #     #
#  #   # ## ##  #  #
# ##   #     # ##  #
#  # @#####  # K   #
#A #   >     # #   #
####################
---
= Schwerer Tritt
; optimal 129
; loesung UULLLULLLHHRRLHHRRUULURRRURHLHRRRRRHRUUHHHRRRRRUULUUUUUUUUURRHHLLLULHHLLLLLULLULHHHRHLLLLULLHRRRRRUUURHRHLRHLLUUURULHHHHLLLULULUL
####################
#               D  #
#  #   @ #     ##  #
# K  #        #    #
# #      #   #   # #
# A  #     #P#     #
################v###
#         #        #
#   ##   ##        #
#  ##  r  <        #
X #  #K   #    A   #
## R    # #   A    #
#     #   ##      A#
####################
---
= Obstwiese
; optimal 147
; loesung HHHHHHHHHHHRRRRUUUUUULLULLULURRRRHULLULURRRRHRRHHHHHHURRLULUUUUURRRRHRRHHHRRHHRHHRHHHLLLLUURUULURRLHHHLHHRRRURUUULULUUURRHHLHLUUHRRUULLHLUULURRRURR
####################
#     A#     #     #
#      #    ## ##  #
#      #     #   # #
##     #P    ##K#  #
#      #  #  #  #  #
##     # DA  #    ##
#      #  ## ###   #
#    # # #   #   # #
#A ##A##     #     #
#     ##K   ##  # ##
##  ## >  ## >   O #
# @K O #     #  #  X
####################
---
= Torwächter
; optimal 202
; loesung HHHLLULUURHHHLHRRRRUULULRHHLLULUURHHHLHRRRRRRURRRURRRHHLLULURRRHRRUUURRHHHLLULLLLHHRRURULHHLLUUULURHHRRHRRRRUUULUULLUUUULULHLHRHURURHHHUURRRUUHHLHHHLLLLLULLLLLLLLURRRHRUURUULLLLHLURRRRHHHRHLLLLLLHLUUUUL
####################
#     OO ##      # #
#     #  > K#   r  #
#  #   # #    P #  #
# KK ## ##   ## #  #
#  #@ #  #    RD   #
################v###
#  ##    #   O     #
#        <  # A#   #
#O# K    # #A#   ###
#T ## #  ##       ##
X #k #   #  K   #  #
###      #    ## A #
####################
---
= Schleusenwärter
; optimal 237
; loesung LLRRHHLHHRRRRLLLLURRRURHURRRRURURHHULLHHRRHRRURLHLLURRRURRHHLURULHLUUURRRHULLLUULURRLULUUURRHRRHHLUHRHHLUUURUULLLLHRURRHHHRHLLLHLUUULUURRHLLURRRRHLULLLHULLHRRURHHHHUUULLHRURHHRHLLLHLLULLUULLHHLHLLLURRRUHLLUULLUURHLHRURHHULLHHRRRHRUUUUULU
####################
#  K  PP## #  A#   #
#      # #     A   #
#   #  D > #  #   ##
## K  #  # K # O##A#
#A @ #   #    #    #
###############v####
# k   #  #   #  #  #
#      # < # R K   #
# # #T # # # #  #  #
#   #    ###   # b #
# K #    ##    r   #
#  # O   ##  B     #
####X###############
---
; Kapitel: Glatteis
= Glatte Sache
; optimal 69
; loesung LLHHHULUUUURRURURRRRHHHHHHHHHRHHUUUUUUUUURRRRRRRLUURRRHHHHHHHHHHHLLLH
###############X####
# A    ##A   #     #
#      ##    #     #
#E     #     ###   #
#EE    #     #   # #
#EE    #     # ## M#
#E  @  #     #    O#
# #    #     #     #
#   ## #     ###   #
#  #   #     #     #
#      #     >  N# #
# #   ##   # #  # K#
#  #   >   ###   A #
####################
---
= Schlittschuh
; optimal 100
; loesung HRHLHLHHRHHHLLLLLRRRRURRRHHRLUUUUUUUUUUUHHHHHRRRRHLHHLHHRHRRRRRURRUUUULUURUUUULLLLRHHHHHHHHRRRHHHLLH
################X###
#      # A#  >     #
#A     # #   ###   #
#   #  > # ###  ## #
#  ##  #K    #     #
# # EE #    ##     #
##  #  #     ##    #
# #  # #    A#   K##
#     ##O    #   O #
# ###E # #   #  ## #
#   E  #     #     #
#  @   #    ###M   #
#      #A  # #A  N #
####################
---
= Eiszeit
; muster 139
; loesung LLULURRRRHHRRUURRHRRRRURRUULLHHRHLLLLLHLUUUURRHULLUURURRUURHLHRHHLLURUURULHHRHLLLLLUUULLHLLLHHLHLUUHRRUULLLLLULLHHRULURRHRRRRULULHHLLLHHHLL
####################
#   #    > M       #
#       E#         #
#   E@   #  N# #K  #
# K     E##O#A#  # #
#A  OEEE #    #    #
###########v########
X    #   #  EE   # #
##  #  K ##  E  E  #
#  # R # # ## #    #
#        <  # ##KE #
#     r  # E#E # E #
#  #     #      #  #
####################
---
= Rutschpartie
; optimal 146
; loesung LLHHUURHRHRRRUUURRRRRHHLHHRRRURUUHHLURUUHLLULUUUURULLLRUURRHURHLLLLHLULLLLLLLLLLHHRHRHRLHLLURRRRHRULUUURRHHLHLUUULURRHLHHHHRRUUURUULLHRURHULLLLLLU
####################
#        #  #      #
#A#      > #   # K #
#E   EE  #  #   #  #
#   E   ##   ## OMN#
# EE @   #       #A#
###############v####
#   #    #         #
#   r   ##   #E    #
# K #   R#OEE  K   #
#   # #  # EE   K  #
# ##     ##E #   E #
#        < O #     #
##X#################
---
= Knopfdruck
; optimal 231
; loesung HRHHHRRRURUULLULLHHHHLLURRUUURRHLULHHHUUURRHRRHHHLLLLUUULHRHHLLURHRUUULURHRRRRHRRHRUURURHRHLURULLLLLLHLULURRRHRUURUULLLLUURUUULLHHRRHLHHRRURULHHLLUURRRULLULHHHLHRRRRRRLLUUULLUURRRRHRHHRHHLLURHRUHLLLLLLLULLLHLLLRUULLLLLUUURRRRRRLLLU
####################
# N      # EEEE    #
#  M ##  #E  ## # E#
###  # # >       KE#
# #r H K #     # K #
#  @   R #   #O ## #
###############v####
##  #A   #         #
#    #K  < K#r #   #
#A    O  ##    ##  #
#        #      #g #
#        # R ###  G#
#      A #         #
####X###############
---
; Kapitel: Sprungbrett
= Hoch hinaus
; optimal 81
; loesung HHHLLLUHRRRRRRUURRRRUULUURUURRRRHHLHHRRULHLURULLLLLLUULLUHHHHHUULLLUULRRULLLLHLLL
####################
#  J               #
#A     ##J         #
#                  #
#     @   #        #
#      #           #
#############v######
#        A#   ##   #
#         #  #   K #
#    #    #  CC   ##
#    #K   # #   C  #
X   #A    < #    A #
#   O    A# #      #
####################
---
= Bröckelbrücke
; optimal 100
; loesung URRRRHRRRHHHLLLLLLLULUUULLLHHHRRRRRRHRURRRRUUULLLUURRUUUURULLLHULLLHHHHHLLLULLLLLLLUURRRRRRUUHHRRUUU
####################
#        # J       #
##       J #       #
#        ## # ###  #
#       # @  #     #
##  A   #  KO      #
##############v#####
#         <    C   #
#A       ## #  #K  #
#         #   ##   #
#        A#  #     #
#     #   # # A    #
#    # A  #O       #
#########X##########
---
= Luftsprung
; optimal 116
; loesung HHHLHLHHHHRHRUUUUULLULUUUUURRRRRRHHHRRUURRHHLLULHRHLULHHHHHRRHHHLLUUUUUUUURRRRURRUURRHRLULLHHHRRRHHHHHRHLLUULUHHHHHH
###############X####
# #  A #A    #  #  #
# J    #     # O   #
#      # #   #    A#
#      #C    #     #
#J #   # ### #     #
#O    ##   # # A#  #
#K  ## # #  ####   #
#  #   #    ##  #K #
#      #   K #     #
#      #CC # >  ####
#      # #   # # A #
#  @   > #   #   # #
####################
---
= Wackelboden
; optimal 143
; loesung ULHHRHHLLURRHRULURRRHHRRUULHLUUURRRRRRRRRHRLHHHLULUUULLLLHLHHUUURRRUULUURRHRHRRRUUUULHLLLUURRHRHLLLHLURULLULLHHLLHHLLULUUURHHHRHLLHLUUUURULLLLU
####################
#    #   #R    #   #
#A   # C #      J  #
##C      # #  # # ##
# K@ #O###  ## rJ  #
#    #   >         #
#############v######
#        #    #    #
# #      ### #   # #
# #  C C # #     #K#
## #  C  < ##      #
#  #  K# # #O  # KO#
# O    # #   #   # #
#X##################
---
= Überflieger
; muster 219
; loesung HRUURUULLLHURRRHHHHLLUURRRHRRUULHRHLLHLURHRRUUURULHHRRRRURHHRURUULLHLHLHHRRRRRRRRUUUULUULLLLRRRUULULLLLLLULLLHHHHLLLUUHHRRRUUUUULLLLHHRRRLLHHHRRRUUUUHLLLLUURRHULLHHRRLHHHRRRUUULLUURRRHRRULLHLHHHHRRULHLUUULUURRHLHLLLHHLL
####################
#  JJ    #        O#
# @rO   ## #     # #
#        > KC   ## #
# #K##   #   # #   #
# R      #      #  #
#################v##
#        #  AE     #
X K # g ### # ##   #
## ## # ## ## #    #
#     ## <   E  #  #
# GrR    #         #
#        #     #   #
####################
---
; Kapitel: Donnerwetter
= Donnerschlag
; optimal 145
; loesung UUUULLHLHHHHHHRHHHHUUURRRULULULLUUUUURRRHHHRRRHHRRRUUHHHHHHLHHRURRLLUUUUUUUURUULLHRURHHHLHRRRURRHHHHRRRHHRHHLUUUUUUUUULURHLLLURURRHHHHHHHHHHRHLRH
##################X#
# A    #A    #R    #
#      #   A # ##  #
#   #  #     ##  K #
##   Z # K   # ## ##
#     ##     #     #
#    # #     #    ##
#   #  >  ####     #
# ##@# ##   O#    ##
#  #  S##A # >     #
# # K  ##   ##    ##
#  #   #     # r   #
#   O  #     #     #
####################
---
= Steinschlag
; optimal 140
; loesung LLLHHHRRRHRURUURRRLHHLLLLLHHRURRRUURURRRRHRRRURHLLLLLLHLUUUURRUURUURUUULRRRRLLHLHLLULLHRRRHRRRURUULLHLHLHRRRURHHRHLLLLLLLLLLLULLUURULHLLLLHL
####################
# Sr Z  R#      #  #
#        #  K    A #
#    #  ##O### J   #
# ###  SZ# J  #    #
#   @##  >     ##  #
############v#######
#        < O       #
#       ##### ##   #
##   K#  #  #      #
X #   E  #   K #   #
#OE    E## M #  #  #
#        #  #A   N #
####################
---
= Gewitter
; optimal 147
; loesung UUURHHLHHHHHHHHLLLUUURRRRRHHHHRRUURRRRRURUULLRRHHRHRRUUHHLLLLLLLLRHHLLUUUUURRLUURRUUURRRRURRHLLLLULHLHHHLLULURHHRRURURUULHHHURRHHLLUUULHRHLUURRRRUU
####################
# Z   # >          #
#     # # #  #     #
#     #S# K        #
#       #O## #   # #
#       #   # #  #A#
#       #  A#A    ##
#       ##v#########
# #  @# #         ##
#       #  R  #  # #
#       # r     #  #
#     A #  #   K   #
# # #   # #    #   #
################X###
---
= Felsenfest
; optimal 137
; loesung UUULLHLHLLHLLUUURHLHRUUURRHLHRUUURRRHHLHURURRHHRRHRRUUULRRHHRRRUUULLUULLUURUUULLHULLLHHRRRURHHHRHLLLLULLLUUUULLHHHLRHLUURULLLHLHLURUUUURU
####################
#   #R# @#  J      #
#   K #  > #       #
#Sr #  # # #     # #
#  S #ZZ ## AJ  #  #
#        #    ##   #
################v###
#  #     #  O A    #
#EE ## E <  #   #  #
# EEEKE  ### # N   #
#        #         #
# #O##K# # ##K     #
##   #   #    M    #
####X###############
---
= Blitzableiter
; optimal 207
; loesung LUUUULLLUUUURRRLHHLLHHHHHLLHHUUUUUUUUUURRRRRRRRRRRHULLHLLHHHHHHHRRURUULHHHHULLHHRRHRRLUUURLUUUURURRHRRUUURHHHHHRHLULHHHLHHRRULHLURRRULHLLUULURHRUUUHHHLHHRUUUURUUUUULULLHHHHRRURHHRHHLLURHRULUULLHRHRUUUULURHRR
####################
# #  # #    A##    #
#A#    #     #   r #
# ##  @# #   ##    #
#S    ##    A#   ###
#      # #   #     #
#      # #K  # #   #
#      # #  ###    #
#  ##  #  #O #     #
#    # # ### > #  ##
#    # # #  ## # K X
#    Z##   #A# #  R#
#      >     #   # #
####################
---
; Kapitel: Seenland
= Seerosenteich
; muster 166
; loesung RRRRUURUULLLHHHUUURRHHRHHLLLRRRUULHRHLLLUUULHRHLRHRRURRRRUURHLHHRUURURRHHLHRUUUURRRRUULULLLLULLRUURRHUURHHHUURRRHHLHLLLLHLURULHLLHURUULLLLLHHUULLLULHHLHRRRRRRLUUURRUU
####################
#G@      # K  u  R #
# R g#K  > w    #  #
#  r #   # rb  #   #
#    #   #        ##
#        # B #     #
##################v#
#        #A#       #
#     A P#        ##
#    # ####A  # #  #
#      K < O #A  # #
#   #   D# # K     #
#      # ##  #     #
########X###########
---
= Grüne Welle
; muster 230
; loesung HRRRUUUULLLHHLHHRRULLHLUHRRRRRUULLHLLLLUURHLHRRRUUURHURRHHLLRRHHLLUUUHRRUULLHHHLULRRULHRRRRRURURRHLHHRRRUULULLHHHHLLUUURRURHHLHRRRLHLLLLURRUURRRHHRRUUUUULUURRHULUUUHHLLLLULLLHHUURRHRRHHLLUURULLULHHHHHLLLUUURUUHLULHHHRHLLLLLHLUUUUL
####################
#        #  B wR   #
#    @ # # r u     #
#R   Kr  > #  # #  #
#   G g# # K  b #  #
#   #    ##    #   #
#################v##
#P  #    < #       #
#      K##O#    K#A#
#D       #A# #     #
# #      # #      ##
X #      #     #   #
# #     A#     # A #
####################
---
= Pfützenhüpfer
; optimal 215
; loesung URUULHHHHHHRHLHLUUURURRRHRHHHHHLLLLUUUULURUUURHLHHHHHHHRRURUURUULULLHLHHRUUUUUULURURRHLLHHHHHLUUURULHHHRRRHRHHRRRHHHRUUUUUUUUUUUHHLLHHHRRRRRRHHHRHRRRULLHLLUURHLHRRURHLLLHRURRRHHLUHLURRULLLHLURRRULHLLUURHULUUUUUURURU
####################
#      #  A  # G   #
## #   #     #     #
# K##  ##  # # r   #
#   #  >     #  yK #
#   ## #     #  ## #
#G  #  #     # #   #
##    ##     >    ##
# @r#  #     #     #
##  # ##     #     #
#Rg ## #A    #     #
#      #     #     #
# #   ##  A ##     #
################X###
---
= Farbenzauber
; muster 238
; loesung LLHHHHRRRRURRURUURHLHRRRRURRRHHLULLHLLURRRRRRHRULLLLURRURRHHRHLUUULHRHHLLHLURULLLLLLLRRRRURRRRRHLLLLLLLULLHRRRRURRRURUUUUURHRHLLLLLLUULLLHLUHHHLLLLLURHRRRRUURULLLUURRHRHLLRUULLHHHHRHLLLURURUUULLHLHUURRRHHHHHLLLLURHRRRRRUUULLUURRLLLLHHLLLL
####################
#        #  #      #
#  ##   G    #     #
#    ##       ry   #
# ###### K #       #
#  @  #       #   ##
################v###
#         #  #     #
#   r    ## O      #
### #  #  #  ##  K #
X  g #R K <   #    #
# #  # #  ## ##    #
##       G# #      #
####################
---
= Seenplatte
; optimal 272
; loesung LLLHHHHLLURULLULHLHHRULURRRRRRRRHRRUULHRHLLURUULLHULLHHRRHULLHHRRRRUUURHLHRRRRRRURRUULUUUUULUURRHLLLLHLHHRUULURRRURRHLLLLHHLLLUURURHHHRHLULHHLLLLLLUURURULLLULLHRRRRHRRUULHLLLULLLLHRRRRRRRURHHLRHHHLLLUURURULLLULLHRRRRHRRHHLURUULLLLLLLRRRRRRRHLHLURULLLULLLHRRRRRHHLHHLLLLLUL
####################
#  #             # #
#  #K  #   y    G  #
#           #  #   #
##  #  #r#    # ## #
#  #     @     #   #
#################v##
#         < O#  #  #
X ##   #  ##   #   #
##  ##  rG#   K #K #
# R # #K  # #  #  ##
# g       #   O    #
#     ##  ##  ##   #
####################
---
; Kapitel: Große Expedition
= Weltreise
; muster 208
; loesung HHHLHLUUHHHRRURRRRURRRRRRRRHHUULLLLLHHRUURRRRRHHLLLLLLRUULLHHUURRRRRRRHHLLHLLULUULLHHLHHRUULUURHLHRHHRUUUURUULLUURRRRRRHHLLLLLLULLLHLURULLLRUUULLLLHHLHRURHRRRRURULHHLLHHLLUUULUURRRRHULLLLHHHRRRRURHHRHLUUUURUU
####################
#        #   #     #
#JEE     #C   r  # #
#  # E   #  C SC KZ#
# #   E  >  R # ## #
#A# @    #         #
#############v######
# R   G  #    D A  #
# #   #K <  ## ##  #
#        #   K    P#
# r ##   #         #
## # # g #         #
#      # # #       #
########X###########
---
= Abenteuerland
; muster 228
; loesung LLLUUUURLHHRHRURRRHRRURHLLHLHHRRRRURUURHRRHULLHHRHRLULLHLLLURRRUURRRHHHLULLHLLLLLUUUURRUUUURRURRRUULLLHHRHHHLLLUURRLLHHLRRRRUULURRLLUURRRHHHULLHHRRURHULUUULLLLLLHLLLULLHHLLLLLHHRURURRHLLULHRRRHLULLLHHRUULURRRHLLHHRUULURHRUUULLLL
####################
#    @   #   Z  # C#
# K  J   # # C     #
#  E   E #  # # SCK#
# O##  E #  r #    #
#  A #   >    #  R #
############v#######
#   # #  # A     #P#
#   g    ##  ##    #
# rK  ## # #    #  #
#       ##  ##K   ##
#R##G  # <  #  ##  #
X        #  D      #
####################
---
= Bergtour
; muster 243
; loesung HRRHRRUULULLHHRHLRUUULLLHHLLHHRRRUUURRRRHHRRRLLUURRRHHRRRUULHHRHLHLLULURRRURRHLLLLLLRRRRRHHLLUHRLUULLLUULLLHHLHRRUUUUUUUUULUHHHRHHRRRRUURRUHHLLLLUUULLHLLUURHLHRRRURHHHUULLHHHRRUUURHLHRRHRUUUURULHHHLLULULLLLLLHLLLHHULULURURRLHHHLHRRHULUUULLLLUL
####################
# MENE G #    C J  #
# ###    #  O C C ##
#    EE# #   K y   #
# #@#  g #  G# #r  #
#   HK   >     #   #
############v#######
#    #A# #         #
# ## AO  ### # S  ##
#     # ###  # r S #
#      K #      #Z #
#     #  <   K #   #
X #   A  # Z## #R  #
####################
---
= Irrgarten der Elemente
; muster 256
; loesung HLLUHLLULURRHRUUHLURRRURRRRRRHHHHLLLURHRRUULHRHLUURUULLHHRHLUUURRRRRRHHHRHLLLURRUULHRRULLULLHRURHHHHRUUUULLUUUULUURHHRLULULLHHHRRRHRUUUUULLLLLLHHHLLHHRUULLLHRRHRUURULLHLURRRULHLLLUURHHLHRUUURHRHHLLHLURRRULULHHLHRURRHLHRUULLLULLLHHLLULUURRUUULLRRHRHHHLLLUUL
####################
#      #     #  C  #
# KEEE@#R K  # r Z##
#  EAJ##  r  ###   #
# #  O ### # # S K #
#    # >     >   R #
###############v####
#      # #  G#     #
#EZ#  ## K r##     #
# # E  #     # KJ  #
X PD E <  y  # CC O#
###    #     # ry# #
#A S   #   # < G   #
####################
---
= Das große Finale
; muster 299
; loesung HRHRRUUULLLLRHRULLLLHHRLUURRHRRRRUHRHRUUHLLURRHRRHLURULULLLHRRURULHHLLUUHHRRRRRUUUURHHHLHRRULURLUURHLHHLHRUULLUUUUUURRUUURLHHHLLHHRULUUURRRHHLHLUULURRLHHRRURUULHLLHHRRRHHLURUULLLULHURRRHRHLHLLUHLULLUULRHHHLHRRUULULLHHLHHHLUHLLUURRHRUURUULLLHHUURRRHHLULULHRRHHHHLLLUURRHRUURUULLRRHLHHLLUHRRUULLLULHUU
####################
#DA#  Z# E H >   OR#
# #    > KMgE#    ##
# SE   #E#   #  r J#
# #E  E#N   E# K#  #
#P @ K #G #  #  J# #
###############v####
#      #   # #  C  #
#  #K  # EEE #  Kr #
##    ## EE  <     #
#R#b#  ### #E#  C  #
# B r  # EE# #  S C#
#      < # K # R# Z#
#X##################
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

    /// Level für zwei Spieler (Pixi mit den Pfeiltasten, Pixa mit WASD).
    public static let zuZweit: [Level] = {
        do {
            return try Level.ladeAlle(aus: textZuZweit)
        } catch {
            fatalError("Eingebaute Level (zu zweit) fehlerhaft: \(error)")
        }
    }()

    public static let kapitelZuZweit: [Kapitel] = leseKapitel(aus: textZuZweit)

    /// Besonders schwere Level allein; jedes wird mit Sternen freigeschaltet.
    public static let bonus: [Level] = {
        do {
            return try Level.ladeAlle(aus: textBonus)
        } catch {
            fatalError("Eingebaute Level (Bonus) fehlerhaft: \(error)")
        }
    }()

    public static let kapitelBonus: [Kapitel] = leseKapitel(aus: textBonus)

    /// So viele Sterne (aus allen Spielarten) braucht Bonuslevel `index`.
    public static func bonusSchwelle(_ index: Int) -> Int {
        25 * (index + 1)
    }

    public static let textBonus = #"""
; Kapitel: Schatzkammer
= Diamant
; optimal 69
###########
#@        #
####  b  ##
#   #  #R #
#  X   r  #
#  #   B  #
#   K   # #
#       # #
###########
---
= Smaragd
; optimal 72
#########
#@ XR  ##
##      #
#   # r #
#    #  #
##  K   #
#    ## #
#########
---
= Rubin
; optimal 73
###########
# r  R    #
# R      ##
#  #    r #
####      #
#  ## X#  #
#     # K #
#@        #
###########
---
= Saphir
; optimal 57
###########
# #O     X#
#   ###   #
#  b  >  k#
## @  #   #
#  #K ^  ##
#      ####
#  #T B####
###########
---
= Topas
; optimal 92
###########
#@^       #
#   X# #> #
#  T#  #k #
###b    # #
#         #
#  K # B# #
####      #
###########
---
= Opal
; optimal 77
############
# X        #
#  kv     R#
## ####b   #
#    rB  ###
##### ## @##
# K        #
#  T#      #
#  ## ##   #
############
---
= Bernstein
; optimal 55
############
#          #
#    R     #
# <r  #    #
# #    k# ##
# #      # #
# ## b  #  #
#T  #  K @ #
#X# ###B   #
############
---
= Juwel
; optimal 65
###########
#    K  @ #
#    #  O #
#X ###B   #
#     Kb ##
# # ### R #
#     # r #
#        ##
###########
---
; Kapitel: Käfergewölbe
= Marienkäfer
; muster 165
; loesung UULLULHHHLHRUULLLHURURRRRHRRRRHRRRUULLHRRHLLLHULUULUURRRURRRLULLULUURRRRRHHHRHHLUURULLLLLHLURULLLULLLLHHHHLLLULLHRRRRRURRRHHLURULHLUUUHHRRUUULLLHHLLLHHRUURULHLLLUURU
####################
# Q  P#  # #A#     #
#A#   #@ #  E E   ##
# D  #   > E#K  #  #
##    K  #  # J    #
#        #   E     #
##########v#########
## #  #  #    # #  #
#   K   Z# ## K    #
#   r# S ###    #  #
#  S   # #    C  O #
# #R   # #O  C ##K #
#  #  Z  < #       #
##X#################
---
= Goldkäfer
; muster 173
; loesung HHULLUULLLLHRHRRRRRHRRRRRURHRRULHRURRHHHLLLHLULLLURLUURRHRHHRHLURULHHLHRURHRURRUULLLLUURULLHHLHRUULURRRRURRLLHLHLHLLLLLHLLLLURULHLURRRULHLLLLUURRHHLHRULLUURRRHRHLHLLLUUUURLU
####################
#        #      #  #
#     #  >     KM G#
#   Q K  # g NE # ##
#     #@ # #  E#   #
#A    # ##   E HE  #
#################v##
#        #   P  K ##
#   KCO# <    #    #
#    r  ##   K #  ##
# #C y   #     D## #
#    #   # P  #  A #
#GJ  #  ##     #   #
###X################
---
= Mistkäfer
; muster 193
; loesung HHLULLLLURRRRRRRRRRHHRRRRUULRHHRRRLLLLLUULLHHHRRRRRURURUUURUULLLULHLHLHRRRRRHRULLLLUULURHRULURHHLLLLUULHHRHHLLLLLULURRULULHHHUULLHLHHRRRHRULLLLURUURRHRHUHLLLHHHRRHRRULLLLHLLURHRURRRULHLUUULLULL
####################
# #      #        N#
#A Q     #G   #    #
#  KO @  >  HEg E# #
#        #M E # E# #
#        #    #    #
#################v##
#   #    #  #      #
#        < D       #
## rCy # ##  K # #P#
#   G J ##       K #
#     K  #  #   ## #
X  #   # #A  #  P# #
####################
---
= Hirschkäfer
; muster 197
; loesung HHHHUHULLURRRLUURRRRRHHLHHRLUURURRHRURHRHUUURRRHRUUULLLLULHHLUURRHRRURUULLLLLHRHLLLLLUULLUHHHRRRHHLUULLHHLRUUULLLLLHRRRRRURRHHLURULLLHLURRRRULLULLHHLHRUUURHLHHRRURRHHLUURULLLLULHRHLLHRRRRULULLLHHLL
####################
#    #  A#  #A # # #
#    #  ##EE   #   #
# K  P# D#E    # E #
#   #### > #      J#
#Q @     #         #
##################v#
#  #Z #  ##  O#    #
##R # #r # #KC K   #
X K    S < O   #   #
# S      # # C# #  #
#        ##        #
# #   Z# #         #
####################
---
= Laufkäfer
; muster 228
; loesung HLHHRUUUHULURRRHRHHRRURRRLLHHHLHRRUURRHHRUULHRHLLHLUUUURUURUULRHRRULLUURRUHLLHLLHHLLLUUURHLLLURRURHHULLLLHHRLUURRRHHHRHHLUUUULLLLLLLLLHRURRHLLLLHHHRRURUHHRRULHLUUHRRULULLLRRRHHHLLLLUUURRRRULLULHRHRRHHLUHHLLLUUURRRHRUULLULHHHLHHL
####################
#    # # EOE # EEE #
#    # >   # #EE   #
# WK## #J # E# # KE#
#  @#  # K # > ##  #
# Q O  #   A##O  # #
###############v####
X      # R  S#O    #
# #  K # #   < #  N#
# B#r  # r  C#HK   #
#  b  ## CC  #   ###
#      <  K Z#   M #
#   #R##  #  # # #A#
####################
---
= Kronjuwel
; optimal 236
; loesung UUHHLLHHRUURULULLLLHHUURRRHHURRRRRRURRRRHHLHRRLHLLRRRUULURUUUUUULRUULLHHHRHLLLULLHHRUUUHHHRRRUUUULLLLULHHLLLUHHHLLULURUULLHRURHHHLHRLLHHLLLURRRURRRHHLURULLUUULLLLHHHHRRRUURUULLHRURHLHHRRHHLURULULUURHHHRHLLLLHLUUUULURRRHRHRHHLUURULLULLLL
####################
# #      # AE EJ#  #
# # PK#  #        ##
# #   @ ##         #
#A##   D >    #K EO#
#   Q   ##    E  # #
##################v#
# S S#   #    C    #
#  r  Z  # #   C   #
#  ##    ##    #   #
#  ##K # < O# #  K #
#  R   #Z##      # #
X       ###    #   #
####################
---
"""#

    /// Jedes Level hier ist nur gemeinsam lösbar: keine Figur schafft es allein.
    public static let textZuZweit = #"""
; Kapitel: Teamwork
= Gleichtakt
; optimal 41
###########
# #&      #
# #@#    ##
#  KO  r  #
# # ##   ##
#     K#  #
###R  # # #
# X     # #
###########
---
= Zweierbob
; optimal 52
###########
#    K  O@#
#     X ###
#   # #  &#
##  R  r# #
#   #     #
# #   # # #
#       # #
###########
---
= Doppelschicht
; optimal 70
###########
#X   K    #
#    # ####
##r     # #
#  #      #
#     #R# #
##O#& #   #
#@   #    #
###########
---
= Hand und Fuß
; optimal 46
###########
#     #O  #
# X## rK  #
## #      #
#   ###R  #
##    ### #
#   K@  O #
# &     # #
###########
---
= Ping und Pong
; optimal 50
###########
#   ##    #
#   #     #
#  KX#    #
### r #   #
#   & K   #
##O  R#   #
#   # @O# #
###########
---
= Gemeinsache
; optimal 63
###########
#       R #
# ## #    #
# # #    ##
#   #r  # #
## #      #
#  #   #  #
##&@X ### #
###########
---
= Zweisam
; optimal 76
###########
#  @   #  #
#     K#  #
# #R#    ##
# &#  #   #
# #  r   ##
#  #K #####
# X########
###########
---
= Duett
; optimal 72
###########
#  O#@    #
#R        #
#   #   # #
##   #& K #
#      #  #
# X #r   ##
#    O#   #
###########
---
; Kapitel: Kugelbahn
= Murmelduell
; optimal 63
############
#    #  @  #
# #   # #  #
# X  #   r #
#   R  r  ##
#&## #  # ##
#R  # ##   #
#  B  b    #
############
---
= Kugelfang
; optimal 75
############
#  r     R #
# Xrb## #  #
#       R  #
#   #   @ ##
#  #   # # #
#     # #& #
#      B   #
############
---
= Bandenspiel
; optimal 50
############
#R   B#    #
#       #  #
#r  #  #K  #
#  #R#  #X #
# # r# &   #
# #   b#   #
##   @     #
############
---
= Rollfeld
; optimal 52
############
#     ##   #
#    # # # #
# ##  rR # #
##  b  r#  #
#    R @#  #
#   ##  ## #
##   BX #& #
############
---
= Kugelregen
; optimal 60
############
#R r  # #  #
# @ #R#  K #
#   #   # ##
#   #      #
#   # # rb##
#   B   &  #
#   X#  #  #
############
---
= Kreisel
; optimal 59
############
#    #     #
# # @#  #r #
#   ## ##B #
#&r #   #b #
#   R      #
#   RX #   #
# # #      #
############
---
; Kapitel: Sprung und Rutsch
= Schlitterbahn
; optimal 50
###########
#   X R&@ #
##K E EE  #
#     E#  #
#  ## E ###
#   #  r  #
## ## ##  #
#      O  #
###########
---
= Hüpfburg
; optimal 55
##########
#  @##J  #
# #&r   ##
#    #   #
#    #   #
#  K#   ##
# R  O  X#
##########
---
= Sprungschanze
; optimal 57
###########
# &#  K # #
#   #     #
###   J## #
# #J      #
#  @ # br #
#B  X  #R #
#      #  #
###########
---
= Bocksprung
; optimal 66
##########
#   O & ##
##       #
#    #   #
#    rJ ##
#  #@R   #
#X  #  K #
##########
---
= Glatteisgefahr
; optimal 66
###########
#     #   #
#  @&#  #R#
#EK#E#    #
#  #Or #E #
#  # #    #
#X##E E  ##
##        #
###########
---
= Eisbahn
; optimal 70
###########
#@#   X#R #
#&E ###   #
#   # #   #
#    E #  #
## E#r#   #
##    E   #
#  E K#   #
###########
---
= Rutschpartie zu zweit
; optimal 79
###########
#         #
# &  EE#  #
# @ # E#  #
#  # E  E #
#  R#   X #
#    r K ##
# # # #   #
###########
---
= Hochsprung
; optimal 81
###########
#      ## #
##  @  X  #
#         #
#&#b #    #
#  R  ##r##
###  J#J B#
#   #   K #
###########
---
; Kapitel: Gartenrätsel
= Farbklecks
; optimal 49
############
#  #       #
# ##r  #  @#
#      #T  #
# #   ## # #
#R& # # X ##
##    K F ##
#k     #   #
############
---
= Malkasten
; optimal 44
############
##k#       #
##      #  #
# # ##   &##
#  ## #   ##
#  #     r #
# RT  @    #
#  X       #
############
---
= Pinselstrich
; optimal 58
############
#  #       #
#k#  #   T #
#   #   #r #
#          #
###  @  # X#
####    R  #
#####&   O #
############
---
= Regenbogen
; optimal 51
############
#R   #  #  #
# #  k#   @#
#X#    ## &#
#   # rT # #
### #   #  #
#      #  ##
# #  #   ###
############
---
; Kapitel: Schlüsselgewalt
= Torwache
; optimal 52
################
###  #   ##  ###
##  #X  # &  ###
# # ## T  #@####
#     # # KO ###
# #    # #  ####
###   r     ####
#    ## R   ####
##      #kKK####
##      ########
###  #  ########
################
---
= Schlüsselspiel
; optimal 70
################
######  #  ### #
###    #     # #
##      # # @  #
##  X  #   r ###
###   R  r  ####
###&## #  # #  #
##kR  #  #T   ##
### #B  b K  ###
###    ##  #####
####  ##########
################
---
= Doppelschloss
; optimal 60
################
###### #########
####    ##     #
##   r   # # ###
##  ##  rR # ###
####  b k #  ###
###    RT@#K ###
###   ##  ## ###
#### X B  #& ###
#####  # ## ####
##### ####   ###
################
---
= Pförtner
; optimal 47
############
#  &##     #
# XEk ##   #
#@     #  ##
#   E  # r #
#      TJ  #
#       #  #
#   #  E #R#
############
---
= Riegel
; optimal 62
############
#  #       #
#   # T RE##
# k    # T@#
#    J ###K#
#    ##  ###
#  E r   & #
#k#     EX #
############
---
= Schatztruhe
; optimal 80
################
## ##  T #  ####
#     r#&# #   #
# #     #      #
### # X   #Rk ##
# ##   O    K# #
# ###    ## K# #
#        #     #
#        # # # #
#   # ## # @ ###
#     #    # ###
################
---
= Burgtor
; optimal 146
################
#         # k  #
# #       #    #
# ##    ## #   #
##  #&#        #
#       #  # # #
#T   R  ## # # #
# # #  O#   #  #
#@ #    #     ##
#######  r  # ##
######### X    #
################
---
; Kapitel: Großer Garten
= Farbenmeer
; optimal 51
################
#### # # #     #
####k#       #&#
## #      #    #
#   # ##    #  #
##   ##    # ###
#### #     r ###
##  RT        ##
#### X      K###
####### #  #####
######## @######
################
---
= Kunstwerk
; optimal 54
################
####  # # #  ###
### k        ###
## #      #   ##
#   #  #   &####
# #  ####   ####
#    # @   r ###
# # RT      # ##
#    X        ##
#    # # ##   ##
# #####    ## ##
################
---
= Tupfer
; optimal 79
#################
##### ##### #####
####      #  ####
### @    K#  ####
###  #R#    #####
#### &#  #   ####
#### #  r   #####
#### K#K ########
#### X###########
#### ############
#################
#################
---
= Pinselei
; optimal 22
############
#  J rRK E##
#   EFX # F#
# ### #### #
#     # @  #
#         &#
##  #  ### #
#         ##
############
---
; Kapitel: Expedition
= Fernweh
; optimal 71
##################
#  k  ##  ########
#  ## #   ###  ###
###   #     K#   #
####k#  #   TT ###
####   #   #r ####
####  #       ####
######   # # X####
#######    R  ####
########& # O ####
#######    #@  ###
############# ####
##################
---
= Wildnis
; optimal 74
##################
# ######## #######
#    ####   ######
#  #  #       ####
## #k# K# # T   ##
#  #  ## T #r #  #
# ##          #  #
# #  #  @  # X# ##
#  #  #  k R  #  #
## ##  #&   O # ##
## ## ######  ####
##################
##################
---
= Entdecker
; optimal 85
##################
#        #  # k ##
#      #   ## # ##
# #         R ####
##   #  #O     ###
#### # #T   #  ###
###    #r  # #   #
##### #   K  ##  #
###   #   #   ## #
#####&@X ### ##  #
########  ###   ##
##################
##################
---
= Kompass
; optimal 76
##################
####    #### #####
#### ######  #####
#### ##  #    ####
####k   # k  T####
#      #T  #r ####
####           ###
######K@ #O# X####
#######    R  ####
######## &  O ####
#########  # #####
##########  ######
##################
---
; Kapitel: Farbspuren
= Farbspur
; optimal 24
############
# ##  #    #
#  #       #
#       @  #
#      # &##
#  X    ## #
# F   #    #
# r  R     #
############
---
= Klecksweg
; optimal 29
############
#  R       #
## #    #  #
#  #    ####
## #&     ##
# r   # X ##
#      #  F#
#     ####@#
############
---
= Pinselpfad
; optimal 25
###########
#    @  X #
# R       #
# &    # R#
#  ##### r#
#   #     #
# ##   #r #
#    #  F #
###########
---
= Farbteppich
; optimal 25
###########
#    #    #
#  #  #  ##
# ##     ##
#  O    # #
#  F##r#@ #
#   X#  # #
##K& #    #
###########
---
= Spurensuche
; optimal 27
###########
#       ###
#       #R#
#    # r  #
#  #  XR  #
#      #& #
#      #r #
#    @ #F #
###########
---
= Malerweg
; optimal 47
############
#@FR R     #
####      ##
##&  X  #  #
##   b  r  #
#      #   #
#  r   # # #
#      #   #
############
---
= Farbband
; optimal 46
###########
#      O F#
#  K# ###&#
##   # ####
#  ### @  #
#      R  #
#  r     ##
# X OK    #
###########
---
; Kapitel: Zu zweit unterwegs
= Doppelpass
; optimal 127
; loesung LUURUururuuuuuuUUULRHHRRURRRUURRRHhhrrrrrhrrHLHHHRlulhhlhhLULhHhHlHRrrhruRRRRRHHHHRURUUUUULUURHHHHHHRHurrrrhhhLlLHLURRURRrrrurr
####################
#      #     ## K  #
#  #   #  #  #     #
#      ##    #  #  X
#  &  ##    ### #  #
#  @   ##  O >  #  #
#  #  ##  # ## R# ##
#   #  #     ##   ##
# #    #   ####  r #
#  D   # #   # #   #
# # #  >    ##   # #
##A #  #  #K##  #  #
#  # P #    ##  #  #
####################
---
= Seilschaft
; optimal 128
; loesung HHHHHLHhrruruullllUrRrRrRrRhRhHlHhLhHrHrRrRrRuRRUURRUUULULLUULURURRHLULHHrurruuululllHrrHhRruuRrUrRrRhRhHhHhHRRRHhhhrrrHLHRRHRrr
####################
#      >   # #     X
#     ###    # #  R#
## &#  # #   #   r #
#A## # #  ## #  # ##
#DP    #  #  #    ##
#      # #   # ## ##
#      #    ## ##  #
#      ## #O >  #  #
##     # K## #     #
# @    #    ##     #
#     ###    # ##  #
#      # #   #  # ##
####################
---
= Gleichschritt
; optimal 146
; loesung HRRRRRluRRUURRRHHHHRRUUUURRRRRHHHLURUUULLUUULLHLLHLHHRRuruurrrhhhhrruuuurrrrruuulluuullullrLLULLUUULULLhhlhlhllullluLHLLLrulURHLLHHHRHRUUUUURRUulu
####################
#     # &#     #   #
#     #K #  #   #AJ#
#       O # #  #   #
#@     #  # # # ##J#
#      #    #      #
##################v#
##   G #  #  P#    #
#         < ## #   #
#R   #    #  # # ###
#r   #g # #    #   #
#         # #      #
##       K##AD #   #
#####X##############
---
= Wechselspiel
; optimal 148
; loesung urrhhHHHUUULUULuLuUrUuRRRUUURRHRRRurrurrurrhLLllhhLhHrHhRhHlHhLhHrHrRhRUruuuRuUrUrRrRrRuRuUuURRHuurrhhRUuullhhhLlLurhhLhHhHLHHrhrRURhlhHlHrlHhLhHhHH
###############X####
#    #A#     #    ##
# #  # #     #  #  #
## #  D# #   #   R #
# # # @# K   # #   #
#     ## #   #     #
## P   #  # ##     #
#&# ##### #O >   ###
#      #O ##### #  #
## # # # #   #     #
#      #    ##  #r #
#    # >  K###  # ##
#      #     #     #
####################
---
= Zwillingspfad
; optimal 164
; loesung URRHLLLuuulrrrhlulhhhlhhrulurrrrrhrrulhluHhHRHHRRRRURUULURHHLrhrrrrruRuURHrrHrRrhRRhuruuRuUuUlUuLuUuULllUlLhLULLLLLLLLLLlllllllllllHRRRRRRRRRRRRRRrRurrrrrrrrrrrrrrr
####################
#  #  #   >     A  #
#    #    #  #   E #
# &   M   ##EE E   #
## ## O#### K #  # #
#  K # @  #E    ## #
#A   #   N#     # O#
#################v##
#              R   #
#  #            r  X
#  #           ##  #
#  #  #        # # #
# #  ##   # #   ## #
####################
---
; Kapitel: Große Reise
= Rucksacktour
; optimal 163
; loesung UULLHLLHHRHRHRRhlHLLHHlUHLLUUUHRRRURrhHhHhHrHRrHrRuRuUrUuRuUuULUUUUUURRurururuuuRhhRhHhHhHhHhHhHhHhHhHrHrRrRrRrRuRuURUUUULULULruuululllhhruRHLULHRRRHRHHHRurrhrhhhr
####################
#   #  >  #  >    ##
#   #  # #   # ##  #
#   # ##  #  #R #  X
# # KD ##K #O#   # #
#     &#   # #   # #
#A#  P #  #  # r#  #
##     # O # #    ##
#  # # # #   #   # #
# # #@##  #  #     #
#   #  #   # #     #
#      # K   #     #
# #    ##  # #     #
####################
---
= Käferjagd
; muster 167
; loesung URRHHuulLlLuLRUURRRRhRRRrruurrrrrrHHrrrrhhRRRrRrRURHhhlUUUuuuuULUUURRHLLLLULHuullllhHLRhHrHllHlLuLlUlllLLLlLlLhLUUULLLlllHUUuLHhrrruuuuRRrRHRHHulhUuULULULLrhlHRRRuRuUU
####################
##  &#   #     R   #
# R  #   #  #  #   #
# DKPr   #  r      #
#  #@#   #   # # J #
# #      >  KOJ#   #
#################v##
#     ## ##O   #   #
#   #    <  # ##   #
#   #y#  # #      ##
#Gr#  ## # #A    # #
#       ##Q #    K #
#   #    ##        #
#####X##############
---
= Krabbelkiste
; muster 173
; loesung LULlhhLlHRruRRHhRRLLUhRrHrRrRhRrrrHRRrRuRRUURRUULRuulLRHRRURlurUUUrhhrrrurruruulHlLuLLUULULuuuurrhhlllURhhhlHHRHLLLULHULLLLullluulllUULLHuRURHLLLhhhhllllluluuuhLULhHRHLLHLll
####################
#   #### >         #
#  #   OQ# #    #  #
# K @ ## ##        #
#   # #  #HM ##    #
#  ##W&  # rR#N #  #
##################v#
#  R     # #       #
#   #    # SR    # #
X  # ##  #  C#    ##
#B  ##   <  #  r   #
##K b r  #  #  #   #
#   #    #   # #  Z#
####################
---
= Bergwanderung
; muster 191
; loesung UUUrrruuRHRRhLHRRRUUUhlllllulhhlllhrruulUUUrhhhlrrurrrrrrhrrruuuuurHrLlluuuluurhrrhrhuulllhhhRRLLLUULULLLLhlluululllLHHLLLHLhhllllluulURULLLUrRrRHHHRulhLuurrrrrhhhhllllluulURULLUUULllhUuruulu
####################
#   #  # &@        #
#  J  O    #J   ## #
##  ##        #    #
# # #   ## K #     #
# A #     ## ## #  #
###############v####
#    #   K#   D  P #
#G#  r    #   # # ##
#R   #  # #   #K #A#
# g   #   <  #  #  #
## #  ### #  #     #
#  #      #  #   # #
#X##################
---
= Käferpost
; muster 275
; loesung uullLUrrurULULrhlLulhhhrhRRlluuLRHHHRRRRUURRRRhhrrrrruurrrURRRHHurrrrhrrllhullUrhhrllRUURRululLHHLLHhrrulhllURUlLlLlLurhlhrhhrHULluRRRRURrUUUuurrruruuLHLLULUrUUruuuuulhllhllHHrurrrrhhhhlllllullHhLlHlllLLLUULLLUULLlllluuULLHHRRURRUrruhHrHLHrrRLLHHRRRRulhRULLULUULLULUlluullulu
####################
# R D@   #   ## #  #
##K& ##  # J R # # #
#   r#   >   #  Jr #
#P    #  #      K# #
# #    # #  ##    ##
################v###
#        <  #      #
# # ##G  ##O  #  # #
# #  r   # # # # # #
#     #  #  QK  ## #
# #  y ###   #     #
#   #    #  #  # A #
##X#################
---
"""#
}
