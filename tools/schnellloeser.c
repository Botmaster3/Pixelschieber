/*
 * Schneller Löser (Breitensuche) für die Levelfabrik – dieselben Regeln wie
 * Sources/SchiebeKern/Spiel.swift und tools/modell.py.
 *
 * Bauen:   cc -O2 -shared -fPIC -o tools/schnellloeser.so tools/schnellloeser.c
 * Benutzt: tools/levelfabrik.py (über ctypes), sonst nichts. Geprüft wird jedes Level
 *          am Ende trotzdem mit tools/modell.py und den Swift-Tests.
 *
 * Funktion: int loese(const char *level, long grenze, char *weg, int wegmax, long *zustaende)
 *   level: Zeilen mit '\n' getrennt (Zeichen wie in EingebauteLevel.swift)
 *   Rückgabe: Länge des kürzesten Wegs, -1 = nicht lösbar, -2 = Grenze erreicht, -3 = Fehler
 *   weg: Buchstaben H U L R (Pixi) bzw. h u l r (Pixa)
 */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#define KEINE 0xFFFF
#define MAXO 24
#define MAXK 32
#define MAXC 64
#define MAXW 8        /* Bitwörter für bemalte Felder (bis 512 Felder) */
#define FARBMENGE 4

typedef struct {
    int b, h;
    char *feld;          /* Gelände je Zelle: # . X R B O T > < ^ v */
    int *aenderbar;      /* Index in geaendert-Bitmaske oder -1 */
    int *schluesselNr;   /* Index in Schlüssel-Bitmaske oder -1 */
    int nobj;
    char art[MAXO];      /* K r b, gruppiert nach Art */
    int nfig;
    uint64_t loecher;    /* Bits aller Löcher */
    int *partner;        /* Tunnel: Partnerzelle oder -1 */
    int nw;              /* benutzte Bitwörter für bemalte Felder */
    int keylen;
} Lv;

typedef struct {
    uint16_t fig[2];
    uint16_t obj[MAXO];
    uint64_t ger;
    uint32_t schl;
    uint8_t nschl;
    uint64_t mal[2][MAXW]; /* bemalte Felder je Figur */
    uint8_t farbe[2];      /* übrige Farbe je Figur */
} Zst;

static const int DX[4] = {0, 0, -1, 1}; /* hoch, runter, links, rechts */
static const int DY[4] = {-1, 1, 0, 0};
static const char BUCHST[4] = {'H', 'U', 'L', 'R'};

static char gel(const Lv *lv, const Zst *z, int x, int y) {
    if (x < 0 || y < 0 || x >= lv->b || y >= lv->h) return '#';
    int c = y * lv->b + x;
    int a = lv->aenderbar[c];
    if (a >= 0 && (z->ger >> a) & 1) return '.';
    return lv->feld[c];
}

static int einbahnRichtung(char g) {
    switch (g) {
    case '^': return 0;
    case 'v': return 1;
    case '<': return 2;
    case '>': return 3;
    }
    return -1;
}

static int objBei(const Lv *lv, const Zst *z, uint16_t p) {
    for (int i = 0; i < lv->nobj; i++)
        if (z->obj[i] == p) return i;
    return -1;
}

static int figBei(const Lv *lv, const Zst *z, uint16_t p) {
    for (int i = 0; i < lv->nfig; i++)
        if (z->fig[i] == p) return i;
    return -1;
}

static int schlBei(const Lv *lv, const Zst *z, uint16_t p) {
    int k = lv->schluesselNr[p];
    return k >= 0 && ((z->schl >> k) & 1);
}

static int istTunnel(char g) { return g >= '1' && g <= '9'; }

static int bemaltVon(const Zst *z, int figur, int c) { return (z->mal[figur][c >> 6] >> (c & 63)) & 1; }

/* Kugeln werden zusätzlich von bemalten Feldern (egal welcher Figur) gestoppt */
static int freiFuerKugel(const Lv *lv, const Zst *z, char g, int d, uint16_t p);

static int freiFuerObjekt(const Lv *lv, const Zst *z, char g, int d, uint16_t p) {
    if (objBei(lv, z, p) >= 0 || schlBei(lv, z, p) || figBei(lv, z, p) >= 0) return 0;
    if (g == '#') return 0;
    if (g == '.') return 1;
    int e = einbahnRichtung(g);
    return e >= 0 && e == d;
}

static int freiFuerKugel(const Lv *lv, const Zst *z, char g, int d, uint16_t p) {
    if (g == '#') return 0;
    if (bemaltVon(z, 0, p) || bemaltVon(z, 1, p)) return 0;
    return freiFuerObjekt(lv, z, g, d, p);
}

/* Objekte gleicher Art nach Position sortieren (wie die Menge im Python-Modell) */
static void kanonisch(const Lv *lv, Zst *z) {
    for (int i = 1; i < lv->nobj; i++) {
        for (int j = i; j > 0 && lv->art[j] == lv->art[j - 1] && z->obj[j] < z->obj[j - 1]; j--) {
            uint16_t t = z->obj[j];
            z->obj[j] = z->obj[j - 1];
            z->obj[j - 1] = t;
        }
    }
}

/* 0 = nicht möglich, 1 = möglich, 2 = möglich und gewonnen */
static int schritt(const Lv *lv, const Zst *alt, int d, int figur, Zst *z) {
    *z = *alt;
    uint16_t sp = z->fig[figur];
    if (sp == KEINE) return 0;
    int x = sp % lv->b + DX[d], y = sp / lv->b + DY[d];
    if (x < 0 || y < 0 || x >= lv->b || y >= lv->h) return 0;
    uint16_t ziel = (uint16_t)(y * lv->b + x);
    if (figBei(lv, z, ziel) >= 0) return 0;
    char g = gel(lv, z, x, y);
    if (g == '#' || g == 'R' || g == 'B' || g == 'O') return 0;
    int e = einbahnRichtung(g);
    if (e >= 0 && e != d) return 0;
    for (int f = 0; f < lv->nfig; f++)
        if (f != figur && bemaltVon(z, f, ziel)) return 0;
    if (g == 'T') {
        if (z->nschl == 0 || objBei(lv, z, ziel) >= 0) return 0;
        z->nschl--;
        z->ger |= 1ULL << lv->aenderbar[ziel];
    }
    if (g == 'X' && (alt->ger & lv->loecher) != lv->loecher) return 0;

    uint16_t landung = ziel;
    int o = istTunnel(g) ? -1 : objBei(lv, z, ziel);
    if (istTunnel(g)) {
        landung = (uint16_t)lv->partner[ziel];
        if (figBei(lv, z, landung) >= 0 || objBei(lv, z, landung) >= 0) return 0;
    } else if (o >= 0) {
        int wx = x + DX[d], wy = y + DY[d];
        if (lv->art[o] == 'K') {
            char gw = gel(lv, z, wx, wy);
            uint16_t w = (uint16_t)(wy * lv->b + wx);
            if (gw == 'O' && objBei(lv, z, w) < 0) {
                z->obj[o] = KEINE;
                z->ger |= 1ULL << lv->aenderbar[w];
            } else if (gw != '#' && freiFuerObjekt(lv, z, gw, d, w)) {
                z->obj[o] = w;
            } else {
                return 0;
            }
        } else {
            char loch = lv->art[o] == 'r' ? 'R' : 'B';
            int px = x, py = y, bewegt = 0, weg = 0;
            int benutzt[20], nbenutzt = 0;
            z->obj[o] = KEINE;
            for (;;) {
                int nx = px + DX[d], ny = py + DY[d];
                char gw = gel(lv, z, nx, ny);
                if (gw == '#') break;
                uint16_t w = (uint16_t)(ny * lv->b + nx);
                if (objBei(lv, z, w) < 0 && !schlBei(lv, z, w) && figBei(lv, z, w) < 0 && (gw == loch || gw == 'O')) {
                    z->ger |= 1ULL << lv->aenderbar[w];
                    weg = 1;
                    bewegt = 1;
                    break;
                }
                if (istTunnel(gw)) {
                    int schon = 0;
                    for (int i = 0; i < nbenutzt; i++) if (benutzt[i] == w) schon = 1;
                    if (schon || figBei(lv, z, w) >= 0 || nbenutzt >= 18) break;
                    int aus = lv->partner[w];
                    int ax = aus % lv->b, ay = aus / lv->b;
                    int dx2 = ax + DX[d], dy2 = ay + DY[d];
                    char gd = gel(lv, z, dx2, dy2);
                    int danach = dy2 * lv->b + dx2;
                    int ok = 0;
                    if (figBei(lv, z, aus) < 0 && objBei(lv, z, aus) < 0 && gd != '#') {
                        if (objBei(lv, z, danach) < 0 && !schlBei(lv, z, danach) && figBei(lv, z, danach) < 0 &&
                            (gd == loch || gd == 'O')) ok = 1;
                        else if (freiFuerKugel(lv, z, gd, d, danach)) ok = 1;
                    }
                    if (!ok) break;
                    benutzt[nbenutzt++] = w;
                    benutzt[nbenutzt++] = aus;
                    px = ax;
                    py = ay;
                    bewegt = 1;
                    continue;
                }
                if (freiFuerKugel(lv, z, gw, d, w)) {
                    px = nx;
                    py = ny;
                    bewegt = 1;
                    continue;
                }
                break;
            }
            if (!bewegt) return 0;
            if (!weg) z->obj[o] = (uint16_t)(py * lv->b + px);
        }
    }
    if (schlBei(lv, z, landung)) {
        z->schl &= ~(1U << lv->schluesselNr[landung]);
        z->nschl++;
    }
    /* Farbspur: das verlassene Feld wird bemalt, solange Farbe da ist */
    if (z->farbe[figur] > 0 && gel(lv, z, sp % lv->b, sp / lv->b) == '.' && !bemaltVon(z, figur, sp)) {
        z->mal[figur][sp >> 6] |= 1ULL << (sp & 63);
        z->farbe[figur]--;
    }
    if (g == 'F') z->farbe[figur] = FARBMENGE;
    z->fig[figur] = landung;
    int gewonnen = 0;
    if (g == 'X') {
        z->fig[figur] = KEINE;
        gewonnen = 1;
        for (int i = 0; i < lv->nfig; i++)
            if (z->fig[i] != KEINE) gewonnen = 0;
    }
    kanonisch(lv, z);
    return gewonnen ? 2 : 1;
}

/* ---- Zustände als Bytes, Hashtabelle ---- */

static void packe(const Lv *lv, const Zst *z, uint8_t *k) {
    memset(k, 0, lv->keylen);
    int i = 0;
    for (int f = 0; f < lv->nfig; f++) { memcpy(k + i, &z->fig[f], 2); i += 2; }
    for (int o = 0; o < lv->nobj; o++) { memcpy(k + i, &z->obj[o], 2); i += 2; }
    memcpy(k + i, &z->ger, 8); i += 8;
    memcpy(k + i, &z->schl, 4); i += 4;
    k[i++] = z->nschl;
    for (int f = 0; f < lv->nfig; f++) {
        memcpy(k + i, z->mal[f], 8 * lv->nw); i += 8 * lv->nw;
        k[i++] = z->farbe[f];
    }
}

static void entpacke(const Lv *lv, const uint8_t *k, Zst *z) {
    memset(z, 0, sizeof *z);
    int i = 0;
    for (int f = 0; f < lv->nfig; f++) { memcpy(&z->fig[f], k + i, 2); i += 2; }
    for (int f = lv->nfig; f < 2; f++) z->fig[f] = KEINE;
    for (int o = 0; o < lv->nobj; o++) { memcpy(&z->obj[o], k + i, 2); i += 2; }
    memcpy(&z->ger, k + i, 8); i += 8;
    memcpy(&z->schl, k + i, 4); i += 4;
    z->nschl = k[i++];
    for (int f = 0; f < lv->nfig; f++) {
        memcpy(z->mal[f], k + i, 8 * lv->nw); i += 8 * lv->nw;
        z->farbe[f] = k[i++];
    }
}

static uint64_t streue(const uint8_t *k, int n) {
    uint64_t h = 1469598103934665603ULL;
    for (int i = 0; i < n; i++) { h ^= k[i]; h *= 1099511628211ULL; }
    return h;
}

static int lies(const char *text, Lv *lv, Zst *start) {
    memset(lv, 0, sizeof *lv);
    memset(start, 0, sizeof *start);
    int b = 0, h = 0, len = 0;
    for (const char *p = text;; p++) {
        if (*p == '\n' || *p == 0) {
            if (len > b) b = len;
            if (len > 0 || *p != 0) h++;
            len = 0;
            if (*p == 0) break;
        } else {
            len++;
        }
    }
    /* letzte leere Zeilen nicht mitzählen */
    while (h > 0) {
        const char *p = text; int zeile = 0, leer = 1;
        for (; *p; p++) { if (*p == '\n') { zeile++; continue; } if (zeile == h - 1 && *p != ' ') leer = 0; }
        if (leer) h--; else break;
    }
    if (b == 0 || h == 0 || b * h > 65000) return -1;
    lv->b = b; lv->h = h;
    lv->feld = malloc(b * h);
    lv->aenderbar = malloc(sizeof(int) * b * h);
    lv->schluesselNr = malloc(sizeof(int) * b * h);
    memset(lv->feld, '.', b * h);
    int nchg = 0, nk = 0;
    uint16_t objpos[3][MAXO]; int objn[3] = {0, 0, 0};
    const char *arten = "Krb";
    start->fig[0] = start->fig[1] = KEINE;
    int x = 0, y = 0;
    for (const char *p = text; *p && y < h; p++) {
        if (*p == '\n') { x = 0; y++; continue; }
        int c = y * b + x;
        char ch = *p;
        lv->aenderbar[c] = -1;
        switch (ch) {
        case '#': case 'X': case 'R': case 'B': case 'O': case 'T': case '>': case '<': case '^': case 'v': case 'F':
        case '1': case '2': case '3': case '4': case '5': case '6': case '7': case '8': case '9':
            lv->feld[c] = ch; break;
        case '@': start->fig[0] = c; break;
        case '&': start->fig[1] = c; break;
        case 'K': case 'r': case 'b': {
            int a = (int)(strchr(arten, ch) - arten);
            if (objn[a] >= MAXO) return -1;
            objpos[a][objn[a]++] = c; break;
        }
        case 'k':
            if (nk >= MAXK) return -1;
            start->schl |= 1U << nk;
            lv->schluesselNr[c] = nk++;
            break;
        default: break;
        }
        x++;
    }
    for (int c = 0; c < b * h; c++) {
        /* Zellen, die die Schleife oben nicht gesehen hat (kurze Zeilen) */
        if (lv->feld[c] != '#' && lv->feld[c] != '.' && strchr("XRBOT><^vF123456789", lv->feld[c]) == NULL) lv->feld[c] = '.';
    }
    /* aenderbar / schluesselNr für alle Zellen setzen */
    {
        int xx = 0, yy = 0;
        for (int c = 0; c < b * h; c++) { lv->aenderbar[c] = -1; }
        for (const char *p = text; *p && yy < h; p++) {
            if (*p == '\n') { xx = 0; yy++; continue; }
            xx++;
        }
        for (int c = 0; c < b * h; c++) lv->schluesselNr[c] = -1;
        nk = 0; xx = 0; yy = 0;
        for (const char *p = text; *p && yy < h; p++) {
            if (*p == '\n') { xx = 0; yy++; continue; }
            if (*p == 'k') lv->schluesselNr[yy * b + xx] = nk++;
            xx++;
        }
    }
    for (int c = 0; c < b * h; c++) {
        char g = lv->feld[c];
        if (g == 'R' || g == 'B' || g == 'O' || g == 'T') {
            if (nchg >= MAXC) return -1;
            if (g == 'R' || g == 'B') lv->loecher |= 1ULL << nchg;
            lv->aenderbar[c] = nchg++;
        }
    }
    /* Tunnel: je Ziffer genau zwei Öffnungen */
    lv->partner = malloc(sizeof(int) * b * h);
    for (int c = 0; c < b * h; c++) lv->partner[c] = -1;
    for (char t = '1'; t <= '9'; t++) {
        int erste = -1, anzahl = 0;
        for (int c = 0; c < b * h; c++) {
            if (lv->feld[c] != t) continue;
            anzahl++;
            if (erste < 0) erste = c;
            else { lv->partner[erste] = c; lv->partner[c] = erste; }
        }
        if (anzahl != 0 && anzahl != 2) return -1;
    }
    lv->nw = (b * h + 63) / 64;
    if (lv->nw > MAXW) return -1;
    if (start->fig[0] == KEINE) return -1;
    lv->nfig = start->fig[1] == KEINE ? 1 : 2;
    lv->nobj = 0;
    for (int a = 0; a < 3; a++)
        for (int i = 0; i < objn[a]; i++) {
            if (lv->nobj >= MAXO) return -1;
            lv->art[lv->nobj] = arten[a];
            start->obj[lv->nobj++] = objpos[a][i];
        }
    kanonisch(lv, start);
    lv->keylen = 2 * lv->nfig + 2 * lv->nobj + 13 + lv->nfig * (8 * lv->nw + 1);
    return 0;
}

int loese(const char *level, long grenze, char *weg, int wegmax, long *zustaende) {
    Lv lv;
    Zst s0;
    *zustaende = 0;
    if (lies(level, &lv, &s0) != 0) return -3;
    int kl = lv.keylen;
    long kap = grenze + 64;
    uint8_t *daten = malloc((size_t)kap * kl);
    int32_t *vorher = malloc(sizeof(int32_t) * kap);
    uint8_t *zug = malloc(kap);
    long tabgr = 1;
    while (tabgr < kap * 2) tabgr <<= 1;
    int32_t *tab = malloc(sizeof(int32_t) * tabgr);
    if (!daten || !vorher || !zug || !tab) return -3;
    memset(tab, 0xFF, sizeof(int32_t) * tabgr);
    long n = 0;
    packe(&lv, &s0, daten);
    vorher[0] = -1;
    zug[0] = 0;
    tab[streue(daten, kl) & (tabgr - 1)] = 0;
    n = 1;
    long kopf = 0;
    int ergebnis = -1;
    uint8_t *k = malloc(kl);
    while (kopf < n) {
        Zst s, t;
        entpacke(&lv, daten + kopf * kl, &s);
        for (int f = 0; f < lv.nfig && ergebnis == -1; f++) {
            if (s.fig[f] == KEINE) continue;
            for (int d = 0; d < 4; d++) {
                int r = schritt(&lv, &s, d, f, &t);
                if (!r) continue;
                if (r == 2) {
                    /* Weg rückwärts einsammeln */
                    int len = 1;
                    for (long i = kopf; vorher[i] >= 0; i = vorher[i]) len++;
                    if (len < wegmax) {
                        weg[len] = 0;
                        weg[len - 1] = f == 0 ? BUCHST[d] : (char)(BUCHST[d] + 32);
                        int j = len - 2;
                        for (long i = kopf; vorher[i] >= 0; i = vorher[i]) {
                            int zf = zug[i] >> 2, zd = zug[i] & 3;
                            weg[j--] = zf == 0 ? BUCHST[zd] : (char)(BUCHST[zd] + 32);
                        }
                    }
                    ergebnis = len;
                    break;
                }
                packe(&lv, &t, k);
                uint64_t hsh = streue(k, kl) & (tabgr - 1);
                int neu = 1;
                while (tab[hsh] >= 0) {
                    if (memcmp(daten + (long)tab[hsh] * kl, k, kl) == 0) { neu = 0; break; }
                    hsh = (hsh + 1) & (tabgr - 1);
                }
                if (!neu) continue;
                if (n >= grenze) { ergebnis = -2; break; }
                memcpy(daten + n * kl, k, kl);
                vorher[n] = (int32_t)kopf;
                zug[n] = (uint8_t)(f << 2 | d);
                tab[hsh] = (int32_t)n;
                n++;
            }
        }
        if (ergebnis != -1) break;
        kopf++;
    }
    *zustaende = n;
    free(k); free(daten); free(vorher); free(zug); free(tab);
    free(lv.feld); free(lv.aenderbar); free(lv.schluesselNr); free(lv.partner);
    return ergebnis;
}
