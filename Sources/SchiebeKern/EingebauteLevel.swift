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
= Volltreffer
########
#R   # #
# #    #
#    r #
# ##X  #
# @ #  #
########
---
= Rollbahn
########
# #   @#
#    #X#
#     ##
##r#   #
#    R #
########
---
= Kleiner Schubs
########
# O @  #
#  #  ##
# #  K #
# X# # #
# ##   #
########
---
= Murmelgasse
########
#X #  @#
#     ##
# #   R#
# #r## #
#      #
########
---
= Lückenfüller
########
# @#   #
#      #
#    K##
##O#  ##
# X#   #
########
---
= Ums Eck
########
#      #
#  # # #
#    K #
#@  ####
## O X #
########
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
; Kapitel: Schlüssel und Pfeile
= Schlüsseldienst
###########
#   #  k  #
# k #     #
#   T     #
#@  ###T###
#####    X#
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
= Kreisverkehr
########
#X O  @#
##  #K #
# #>  <#
# #    #
#      #
########
---
= Pfeilspitze
########
#    # #
#@ # K #
#  < # #
#>     #
#XO#   #
########
---
= Stolperstein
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
#########
#k   #X##
#     O@#
#   #   #
## K T# #
#  #    #
#########
---
= Gegenverkehr
########
#  O X<#
#  ### #
##     #
# > K @#
#   #  #
########
---
= Hintertür
#########
#       #
#  K #k #
#  ## ###
#   TO  #
#@ ##  X#
#########
---
= Schlüsselkind
#########
#k@#X  T#
#   # # #
#   ##  #
##K #   #
##   O ##
#########
---
= Doppelgrube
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
##########
#@      ##
# ##K  #X#
#   O##  #
##K O    #
#   ###  #
##########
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
= Rot und Blau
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
##########
# O      #
#     K  #
## @#    #
#O  # K  #
#X#      #
##########
---
= Kugelstoß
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
##########
#    ###R#
#   r B@ #
# b      #
# X    ###
#   #    #
##########
---
= Pfeilregen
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
##########
# #  #  ##
#    B bR#
#  r#    #
##    #X #
#  ##   @#
##########
---
= Windrose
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
##########
#  #    @#
#     B X#
# #rb    #
#    #  R#
#  #   # #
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
= Sackgasse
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

    /// Jedes Level hier ist nur gemeinsam lösbar: keine Figur schafft es allein.
    public static let textZuZweit = #"""
; Kapitel: Gemeinsam starten
= Hand in Hand
#########
#@  #X# #
#    O  #
#    #  #
#   TK k#
# #  # &#
#########
---
= Zu zweit
########
#X##  @#
# #    #
#O& K# #
#      #
## #   #
########
---
= Rücken an Rücken
########
#    #@#
#   #& #
#     X#
# #r   #
# #  R #
########
---
= Teamgeist
########
#@ &   #
#    # #
#      #
#X#r   #
#    #R#
########
---
= Doppelpack
########
#      #
# r  #X#
# #   &#
#   #  #
#   R@##
########
---
= Partnerlook
########
#X O   #
####  ##
# @   &#
# # #K #
#      #
########
---
= Wir schaffen das
########
#      #
#     O#
# K  #X#
# # # ##
## & @ #
########
---
= Gemeinsam stark
#########
# @O T  #
#  #X#  #
# ###   #
#  # K ##
# k# &  #
#########
---
= Zwei Köpfe
########
##XO& ##
# ##   #
#      #
# #K#  #
#@#    #
########
---
= Arbeitsteilung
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
