import Foundation

/// Die eingebauten Level.
///
/// Zeichen:  #  Wand            (Leerzeichen) Boden     @  Spielfigur     X  Ausgang
///           K  Kiste           r / b  rote / blaue Kugel                 R / B  rotes / blaues Loch
///           O  Grube           k  Schlüssel             T  Tür           > < ^ v  Einbahnfeld
///           &  zweite Spielfigur (Pixa) – nur in den Leveln für zwei
/// Ein Level beginnt mit "= Name" und endet mit "---". Zeilen mit ";" sind Kommentare.
/// "; Kapitel: Titel" beginnt ein neues Kapitel (nur für die Levelauswahl).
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
; LEVEL_BONUS
"""#

    /// Jedes Level hier ist nur gemeinsam lösbar: keine Figur schafft es allein.
    public static let textZuZweit = #"""
; Kapitel: Gemeinsam starten
= Hand in Hand
; optimal 22
#########
#@  #X# #
#    O  #
#    #  #
#   TK k#
# #  # &#
#########
---
= Zu zweit
; optimal 24
########
#X##  @#
# #    #
#O& K# #
#      #
## #   #
########
---
= Rücken an Rücken
; optimal 24
########
#    #@#
#   #& #
#     X#
# #r   #
# #  R #
########
---
= Teamgeist
; optimal 28
########
#@ &   #
#    # #
#      #
#X#r   #
#    #R#
########
---
= Doppelpack
; optimal 31
########
#      #
# r  #X#
# #   &#
#   #  #
#   R@##
########
---
= Partnerlook
; optimal 22
########
#X O   #
####  ##
# @   &#
# # #K #
#      #
########
---
= Wir schaffen das
; optimal 22
########
#      #
#     O#
# K  #X#
# # # ##
## & @ #
########
---
= Gemeinsam stark
; optimal 39
#########
# @O T  #
#  #X#  #
# ###   #
#  # K ##
# k# &  #
#########
---
= Zwei Köpfe
; optimal 29
########
##XO& ##
# ##   #
#      #
# #K#  #
#@#    #
########
---
= Arbeitsteilung
; optimal 37
#########
# T  #k #
#@  &   #
# O #   #
##X#  K #
###  # ##
#########
---
; Kapitel: Teamarbeit
= Huckepack
; optimal 41
#########
#   # @ #
#R  #X& #
##  #  ##
#     # #
#  r    #
# O K   #
#########
---
= Tandem
; optimal 40
##########
#   R>  X#
### #    #
# #   #  #
#  r  ## #
#     # &#
##  # #@ #
##########
---
= Staffellauf
; optimal 47
##########
# X#  K  #
# O##r   #
#     B  #
# b  @ # #
#    & R #
#  ##OK  #
##########
---
= Pingpong
; optimal 66
#########
#& #   @#
#B  ##  #
# ##    #
#  R   X#
#    rb #
#       #
#########
---
= Abklatschen
; optimal 28
#########
#    # @#
##    # #
# R   K&#
#  #  # #
#   r X #
#    O  #
#########
---
= Seilschaft
; optimal 55
##########
#X#R @   #
#    # # #
# b  O #&#
# #   #  #
##   B r #
#       ##
##########
---
= Doppelpass
; optimal 48
##########
# #  # & #
#k   r   #
# #R     #
#T  #  #K#
### # # O#
# @  #X ##
##########
---
= Zusammenhalt
; optimal 45
#########
#& ######
#   #@###
# # r   #
##   b R#
# B  #  #
#    X  #
#########
---
= Spiegelbild
; optimal 45
##########
# #      #
#@&    # #
#     r  #
#  # # ###
# # ##K  #
##XRO    #
##########
---
= Gleichschritt
; optimal 72
##########
##k  O   #
#   r#   #
#  R # # #
# TK #   #
#     ## #
# #&#@#X #
##########
---
; Kapitel: Große Welt
= Zwillinge
; optimal 34
##############
#R        r  #
#     #     ##
#     #    # #
# @  #     # #
# ### #    # #
#     #    B #
#     #&bX # #
#      #   # #
##############
---
= Absprache
; optimal 41
##############
# #      #   #
#    ###  b  #
# ##     X# ##
#   RB       #
#  #r        #
#    #       #
#  @      #  #
#  &         #
##############
---
= Freundschaft
; optimal 46
##############
# @    ##   ##
# #     ## & #
# X##  #     #
#   # T      #
### ##      ##
# #R  #   k###
# r         ##
#            #
##############
---
= Ziellinie
; optimal 57
##############
#   R        #
#    # #X#   #
#   r ##  #k #
#  &#T  #  # #
#        #   #
#   @    #   #
#   ##    #  #
#       #    #
##############
---
= Weite Wiese
; optimal 42
#############
#     #   ###
# #     #&  #
#RX#   r#   #
#        #  #
# #  #   #  #
#     ###   #
##    # @   #
#############
---
= Heckenlabyrinth
; optimal 53
##############
##    #      #
#   r#      ##
#     # # #  #
#      k##&  #
## #    ##  ##
#   # X   #  #
# T          #
# R#    ## @ #
##############
---
= Gartenfest
; optimal 52
#############
# #        ##
#&#  @ #    #
#    #      #
#       X r##
#          ##
#     #     #
#       R O #
#############
---
= Sommerwiese
; optimal 46
#############
#X##   &R   #
# ## #   #  #
#   #    r  #
#  ## # #   #
#      ##   #
#   ##    @ #
#           #
#############
---
= Großer Garten
; optimal 62
##############
#        &#  #
#   #        #
# #  #       #
# @###b#  # R#
### K# ##  X #
####      #  #
##### #   r  #
#####   #B  ##
##############
---
= Rundgang
; optimal 54
#############
##    O  #  #
# K &# #    #
#  # @####  #
#   ##  ## ##
###  #   #  #
#     #   # #
#    #X     #
#############
---
; Kapitel: Riesenabenteuer
= Wandertag
; optimal 50
###############
#             #
# #b##   #  # #
#  R#    #    #
#Xr &##   #   #
#B  #  ##   # #
#         #   #
#          #  #
#   @    ##   #
###############
---
= Schnitzeljagd
; optimal 40
###############
#       @T    #
#  #     r    #
#  #  #  #    #
#   #X    #   #
####  k   # # #
#   TR   ###  #
# #k  #   #   #
#&# # #  #    #
#K    # ##    #
###############
---
= Kreuz und quer
; optimal 45
###############
# &     #  K# #
#  #      X # #
#  @          #
#  ##   #   ###
##b  B        #
# R r ##     ##
#             #
#   O         #
###############
---
= Querfeldein
; optimal 48
##############
#   #      ###
#   ##    ####
# r    O   ###
###     X ####
#   #   R ####
#    &    ####
#   #     ####
#    @    ####
##############
---
= Landpartie
; optimal 42
##############
#    #### @  #
##  R#   #  ##
# #  ##   &  #
#X         ###
#   #      ###
# ## r      ##
# #          #
# #        # #
##############
---
= Ausflug
; optimal 109
###############
#T #   k#     #
# r#      #  ##
#T #     # k  #
#& R   K## ## #
#      ##     #
##  ## # ###  #
##### >  #    #
#X       #  # #
##    #  @   ##
###############
---
= Riesengarten
; optimal 47
##############
#   ##    ####
#k    & ## ###
#   OrTK   R##
###  # X     #
#  # ##   #  #
#      #     #
#     ###    #
#  @ #       #
##############
---
= Heckenschloss
; optimal 130
###############
#           ###
#     #      ##
#k   #     & ##
#   #   ##  # #
#  ##   # #R  #
# ##    #     #
#TX## # #>    #
#  #   # # rk #
#@  #     T####
###############
---
= Expedition
; optimal 78
##############
#   #    #   #
#r#  Bb#     #
# #    #     #
#   #    #   #
# #    ##X  ##
#R ####  #   #
#   &        #
# #@ #     # #
##############
---
= Weltreise
; optimal 110
##############
#   #  #     #
#@#     #  # #
###  ## #    #
####       # #
#X #  R#   # #
# #   ###   b#
# # #  #&# r #
#        #K B#
##############
---
"""#
}
