/*
 * Schneller Löser (Breitensuche) – dieselben Regeln wie Sources/SchiebeKern/Spiel.swift
 * und tools/modell.py (Referenz). Für die Levelfabrik und zum Prüfen großer Level.
 *
 * Bauen:   cc -O2 -shared -fPIC -o tools/schnellloeser.so tools/schnellloeser.c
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
#define MAXP 16       /* Druckplatten */
#define MAXQ 8        /* Käfer */
#define FARBMENGE 4

typedef struct {
    int b, h;
    char *feld;          /* Gelände je Zelle */
    int *aenderbar;      /* Index in geaendert-Bitmaske oder -1 (Seen, Gruben, Türen, Felsen, Bröckel) */
    int *schluesselNr;   /* Index in Schlüssel-Bitmaske oder -1 */
    int *apfelNr;
    int *blitzNr;
    int nobj;
    int nfig;
    uint64_t loecher;    /* Bits aller Seen */
    int *partner;        /* Tunnel: Partnerzelle oder -1 */
    int nplatten;
    int platten[MAXP];
    int nkaefer;
    int nw;
    int keylen;
} Lv;

typedef struct {
    uint16_t fig[2];
    uint16_t obj[MAXO];
    uint8_t art[MAXO];     /* 'K', 'r', 'b', 'g' */
    uint64_t ger;          /* geändertes Gelände -> Boden */
    uint64_t bruch;        /* zerbrochene Bröckelfelder (Bit wie aenderbar) -> Grube */
    uint32_t schl;
    uint32_t aepfel;
    uint32_t blitze;
    uint8_t nschl;
    uint8_t nblitz;
    uint8_t schalter;
    uint64_t mal[2][MAXW];
    uint8_t farbe[2];
    uint16_t kpos[MAXQ];   /* Käfer: Position */
    uint8_t kdir[MAXQ];    /* Käfer: Richtung 0..3 wie DX/DY */
} Zst;

static const int DX[4] = {0, 0, -1, 1}; /* hoch, runter, links, rechts */
static const int DY[4] = {-1, 1, 0, 0};
static const char BUCHST[4] = {'H', 'U', 'L', 'R'};

static int objBei(const Lv *lv, const Zst *z, int p) {
    if (p < 0) return -1;
    for (int i = 0; i < lv->nobj; i++)
        if (z->obj[i] == p) return i;
    return -1;
}

static int figBei(const Lv *lv, const Zst *z, int p) {
    if (p < 0) return -1;
    for (int i = 0; i < lv->nfig; i++)
        if (z->fig[i] == p) return i;
    return -1;
}

static int kaeferBei(const Lv *lv, const Zst *z, int p) {
    if (p < 0) return -1;
    for (int i = 0; i < lv->nkaefer; i++)
        if (z->kpos[i] == p) return i;
    return -1;
}

static int belegt(const Lv *lv, const Zst *z, int p) {
    return objBei(lv, z, p) >= 0 || figBei(lv, z, p) >= 0 || kaeferBei(lv, z, p) >= 0;
}

static int bit(const int *nr, uint32_t maske, int p) {
    if (p < 0) return 0;
    int k = nr[p];
    return k >= 0 && ((maske >> k) & 1);
}

static int zelle(const Lv *lv, int x, int y) {
    if (x < 0 || y < 0 || x >= lv->b || y >= lv->h) return -1;
    return y * lv->b + x;
}

/* wirksames Gelände */
static char gel(const Lv *lv, const Zst *z, int c) {
    if (c < 0) return '#';
    int a = lv->aenderbar[c];
    if (a >= 0 && (z->ger >> a) & 1) return '.';
    if (a >= 0 && (z->bruch >> a) & 1) return 'O';
    char g = lv->feld[c];
    if (g == 'D') {
        if (belegt(lv, z, c)) return '.';
        for (int i = 0; i < lv->nplatten; i++)
            if (!belegt(lv, z, lv->platten[i])) return '#';
        return '.';
    }
    if (g == 'M') return (belegt(lv, z, c) || z->schalter == 1) ? '.' : '#';
    if (g == 'H') return (belegt(lv, z, c) || z->schalter == 0) ? '.' : '#';
    return g;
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

static int istTunnel(char g) { return g >= '1' && g <= '9'; }
static int flach(char g) { return g && strchr(".EPNCuwy", g) != NULL; }
static int istSee(char g) { return g == 'R' || g == 'B' || g == 'G'; }

static int bemaltVon(const Zst *z, int figur, int c) { return (z->mal[figur][c >> 6] >> (c & 63)) & 1; }

static int aufnahme(const Lv *lv, const Zst *z, int p) {
    return bit(lv->schluesselNr, z->schl, p) || bit(lv->apfelNr, z->aepfel, p) || bit(lv->blitzNr, z->blitze, p);
}

static int freiObj(const Lv *lv, const Zst *z, int p, int d, int kugel) {
    if (p < 0) return 0;
    if (belegt(lv, z, p) || aufnahme(lv, z, p)) return 0;
    if (kugel && (bemaltVon(z, 0, p) || bemaltVon(z, 1, p))) return 0;
    char t = gel(lv, z, p);
    if (flach(t)) return 1;
    int e = einbahnRichtung(t);
    return e >= 0 && e == d;
}

static int fremdeFarbe(const Lv *lv, const Zst *z, int p, int figur) {
    for (int f = 0; f < lv->nfig; f++)
        if (f != figur && bemaltVon(z, f, p)) return 1;
    return 0;
}

static void setzeGer(const Lv *lv, Zst *z, int c) { z->ger |= 1ULL << lv->aenderbar[c]; }

static int offen(const Lv *lv, const Zst *z) { return z->aepfel == 0 && (z->ger & lv->loecher) == lv->loecher; }

static void kanonisch(const Lv *lv, Zst *z) {
    for (int i = 1; i < lv->nobj; i++) {
        for (int j = i; j > 0; j--) {
            uint32_t a = (uint32_t)z->art[j - 1] << 16 | z->obj[j - 1];
            uint32_t b = (uint32_t)z->art[j] << 16 | z->obj[j];
            if (b >= a) break;
            uint16_t t = z->obj[j]; z->obj[j] = z->obj[j - 1]; z->obj[j - 1] = t;
            uint8_t u = z->art[j]; z->art[j] = z->art[j - 1]; z->art[j - 1] = u;
        }
    }
}

static int plus(const Lv *lv, int c, int d, int n) {
    if (c < 0) return -1;
    return zelle(lv, c % lv->b + DX[d] * n, c / lv->b + DY[d] * n);
}

static char pfuetzenFarbe(char g, char kf) {
    if (g == 'u') return 'r';
    if (g == 'w') return 'b';
    if (g == 'y') return 'g';
    return kf;
}

/* Nach jedem Zug läuft jeder Käfer (der Reihe nach) ein Feld weiter; ist es nicht frei,
   dreht er um und bleibt stehen. Käfer laufen nur über flaches Gelände. */
static void kaeferLaufen(const Lv *lv, Zst *z) {
    static const int GEGEN[4] = {1, 0, 3, 2};
    for (int i = 0; i < lv->nkaefer; i++) {
        int d = z->kdir[i];
        int n = plus(lv, z->kpos[i], d, 1);
        int frei = 0;
        if (n >= 0 && !belegt(lv, z, n) && !aufnahme(lv, z, n)) {
            char t = gel(lv, z, n);
            int e = einbahnRichtung(t);
            frei = flach(t) || (e >= 0 && e == d);
        }
        if (frei) z->kpos[i] = (uint16_t)n;
        else z->kdir[i] = (uint8_t)GEGEN[d];
    }
}

/* 0 = nicht möglich, 1 = möglich, 2 = möglich und gewonnen */
static int schritt(const Lv *lv, const Zst *alt, int d, int figur, Zst *z) {
    *z = *alt;
    int sp = z->fig[figur];
    if (sp == KEINE) return 0;
    int warOffen = offen(lv, alt);
    int ziel = plus(lv, sp, d, 1);
    if (ziel < 0) return 0;
    if (figBei(lv, z, ziel) >= 0 || kaeferBei(lv, z, ziel) >= 0) return 0;
    char t = gel(lv, z, ziel);
    if (t == 'S') {
        if (z->nblitz == 0) return 0;
        setzeGer(lv, z, ziel);
        z->nblitz--;
        kaeferLaufen(lv, z);
        return 1;
    }
    if (t == '#' || istSee(t) || t == 'O') return 0;
    int e = einbahnRichtung(t);
    if (e >= 0 && e != d) return 0;
    if (fremdeFarbe(lv, z, ziel, figur)) return 0;
    if (t == 'T') {
        if (z->nschl == 0 || objBei(lv, z, ziel) >= 0) return 0;
        z->nschl--;
        setzeGer(lv, z, ziel);
    }
    if (t == 'X' && !warOffen) return 0;

    int landung = ziel;
    int pfad[64], np = 0;
    pfad[np++] = ziel;
    int o = istTunnel(t) ? -1 : objBei(lv, z, ziel);
    if (istTunnel(t)) {
        landung = lv->partner[ziel];
        if (figBei(lv, z, landung) >= 0 || objBei(lv, z, landung) >= 0 || kaeferBei(lv, z, landung) >= 0) return 0;
        pfad[0] = landung;
    } else if (o >= 0) {
        if (z->art[o] == 'K') {
            z->obj[o] = KEINE;
            int pos = plus(lv, ziel, d, 1);
            if (gel(lv, z, pos) == 'O' && objBei(lv, z, pos) < 0 && kaeferBei(lv, z, pos) < 0) {
                setzeGer(lv, z, pos);
            } else if (freiObj(lv, z, pos, d, 0)) {
                for (;;) {
                    if (gel(lv, z, pos) != 'E') break;
                    int n = plus(lv, pos, d, 1);
                    if (gel(lv, z, n) == 'O' && objBei(lv, z, n) < 0 && figBei(lv, z, n) < 0 && kaeferBei(lv, z, n) < 0) {
                        setzeGer(lv, z, n);
                        pos = -1;
                        break;
                    }
                    if (!freiObj(lv, z, n, d, 0)) break;
                    pos = n;
                }
                if (pos >= 0) z->obj[o] = (uint16_t)pos;
            } else {
                return 0;
            }
        } else {
            char kf = (char)z->art[o];
            int pos = ziel, bewegt = 0, versenkt = 0;
            int benutzt[20], nbenutzt = 0;
            z->obj[o] = KEINE;
#define FAELLT(p) ((p) >= 0 && objBei(lv, z, (p)) < 0 && !aufnahme(lv, z, (p)) && figBei(lv, z, (p)) < 0 && \
                   kaeferBei(lv, z, (p)) < 0 && \
                   (gel(lv, z, (p)) == kf - 32 || gel(lv, z, (p)) == 'O'))
            for (;;) {
                int n = plus(lv, pos, d, 1);
                if (n < 0) break;
                char gn = gel(lv, z, n);
                if (FAELLT(n)) { setzeGer(lv, z, n); versenkt = bewegt = 1; break; }
                if (gn == 'J' && figBei(lv, z, n) < 0 && objBei(lv, z, n) < 0 && kaeferBei(lv, z, n) < 0) {
                    int l = plus(lv, n, d, 2); /* Feld hinter dem Trampolin */
                    if (FAELLT(l)) { setzeGer(lv, z, l); versenkt = bewegt = 1; break; }
                    if (freiObj(lv, z, l, d, 1)) { pos = l; bewegt = 1; kf = pfuetzenFarbe(gel(lv, z, l), kf); continue; }
                    break;
                }
                if (istTunnel(gn)) {
                    int schon = 0;
                    for (int i = 0; i < nbenutzt; i++) if (benutzt[i] == n) schon = 1;
                    if (schon || figBei(lv, z, n) >= 0 || nbenutzt >= 18) break;
                    int aus = lv->partner[n];
                    int danach = plus(lv, aus, d, 1);
                    if (figBei(lv, z, aus) < 0 && objBei(lv, z, aus) < 0 && kaeferBei(lv, z, aus) < 0 &&
                        (FAELLT(danach) || freiObj(lv, z, danach, d, 1))) {
                        benutzt[nbenutzt++] = n;
                        benutzt[nbenutzt++] = aus;
                        pos = aus;
                        bewegt = 1;
                        continue;
                    }
                    break;
                }
                if (freiObj(lv, z, n, d, 1)) { pos = n; bewegt = 1; kf = pfuetzenFarbe(gn, kf); continue; }
                break;
            }
#undef FAELLT
            if (!bewegt) return 0;
            if (!versenkt) { z->obj[o] = (uint16_t)pos; z->art[o] = (uint8_t)kf; }
        }
    } else if (t == 'J') {
        int l = plus(lv, ziel, d, 2);
        if (l >= 0 && !belegt(lv, z, l) && !fremdeFarbe(lv, z, l, figur)) {
            char gl = gel(lv, z, l);
            int ee = einbahnRichtung(gl);
            if (flach(gl) || (ee >= 0 && ee == d) || (gl == 'X' && warOffen)) { landung = l; pfad[np++] = l; }
        }
    }
    /* Eis */
    if (!istTunnel(lv->feld[landung])) {
        while (gel(lv, z, landung) == 'E' && np < 63) {
            int n = plus(lv, landung, d, 1);
            if (n < 0 || belegt(lv, z, n) || fremdeFarbe(lv, z, n, figur)) break;
            char gn = gel(lv, z, n);
            int ee = einbahnRichtung(gn);
            if (!(flach(gn) || (ee >= 0 && ee == d) || (gn == 'X' && warOffen))) break;
            landung = n;
            pfad[np++] = n;
        }
    }
    for (int i = 0; i < np; i++) {
        int p = pfad[i];
        if (bit(lv->schluesselNr, z->schl, p)) { z->schl &= ~(1U << lv->schluesselNr[p]); z->nschl++; }
        if (bit(lv->apfelNr, z->aepfel, p)) z->aepfel &= ~(1U << lv->apfelNr[p]);
        if (bit(lv->blitzNr, z->blitze, p)) { z->blitze &= ~(1U << lv->blitzNr[p]); z->nblitz++; }
        if (lv->feld[p] == 'N') z->schalter ^= 1;
    }
    /* Bröckelboden bricht hinter der Figur ein */
    for (int i = -1; i < np - 1; i++) {
        int p = i < 0 ? sp : pfad[i];
        if (lv->feld[p] == 'C' && !((z->ger >> lv->aenderbar[p]) & 1)) z->bruch |= 1ULL << lv->aenderbar[p];
    }
    /* Farbspur */
    {
        int a = lv->aenderbar[sp];
        char g0 = (a >= 0 && (z->ger >> a) & 1) ? '.' : lv->feld[sp];
        if (z->farbe[figur] > 0 && g0 == '.' && !bemaltVon(z, figur, sp)) {
            z->mal[figur][sp >> 6] |= 1ULL << (sp & 63);
            z->farbe[figur]--;
        }
    }
    if (lv->feld[landung] == 'F') z->farbe[figur] = FARBMENGE;
    z->fig[figur] = (uint16_t)landung;
    int gewonnen = 0;
    if (gel(lv, z, landung) == 'X') {
        z->fig[figur] = KEINE;
        gewonnen = 1;
        for (int i = 0; i < lv->nfig; i++)
            if (z->fig[i] != KEINE) gewonnen = 0;
    }
    kaeferLaufen(lv, z);
    kanonisch(lv, z);
    return gewonnen ? 2 : 1;
}

/* ---- Zustände als Bytes, Hashtabelle ---- */

static void packe(const Lv *lv, const Zst *z, uint8_t *k) {
    memset(k, 0, lv->keylen);
    int i = 0;
    for (int f = 0; f < lv->nfig; f++) { memcpy(k + i, &z->fig[f], 2); i += 2; }
    for (int o = 0; o < lv->nobj; o++) { memcpy(k + i, &z->obj[o], 2); i += 2; k[i++] = z->art[o]; }
    memcpy(k + i, &z->ger, 8); i += 8;
    memcpy(k + i, &z->bruch, 8); i += 8;
    memcpy(k + i, &z->schl, 4); i += 4;
    memcpy(k + i, &z->aepfel, 4); i += 4;
    memcpy(k + i, &z->blitze, 4); i += 4;
    k[i++] = z->nschl;
    k[i++] = z->nblitz;
    k[i++] = z->schalter;
    for (int q = 0; q < lv->nkaefer; q++) { memcpy(k + i, &z->kpos[q], 2); i += 2; k[i++] = z->kdir[q]; }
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
    for (int o = 0; o < lv->nobj; o++) { memcpy(&z->obj[o], k + i, 2); i += 2; z->art[o] = k[i++]; }
    memcpy(&z->ger, k + i, 8); i += 8;
    memcpy(&z->bruch, k + i, 8); i += 8;
    memcpy(&z->schl, k + i, 4); i += 4;
    memcpy(&z->aepfel, k + i, 4); i += 4;
    memcpy(&z->blitze, k + i, 4); i += 4;
    z->nschl = k[i++];
    z->nblitz = k[i++];
    z->schalter = k[i++];
    for (int q = 0; q < lv->nkaefer; q++) { memcpy(&z->kpos[q], k + i, 2); i += 2; z->kdir[q] = k[i++]; }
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
    /* Zeilen zählen, leere Zeilen am Ende weglassen */
    int b = 0, h = 0, len = 0, zeilen = 0, letzteVolle = 0;
    for (const char *p = text;; p++) {
        if (*p == '\n' || *p == 0) {
            zeilen++;
            if (len > b) b = len;
            int leer = 1;
            for (const char *q = p - len; q < p; q++) if (*q != ' ') leer = 0;
            if (!leer) letzteVolle = zeilen;
            len = 0;
            if (*p == 0) break;
        } else {
            len++;
        }
    }
    h = letzteVolle;
    if (b == 0 || h == 0 || b * h > 65000) return -1;
    lv->b = b; lv->h = h;
    int n = b * h;
    lv->feld = malloc(n);
    lv->aenderbar = malloc(sizeof(int) * n);
    lv->schluesselNr = malloc(sizeof(int) * n);
    lv->apfelNr = malloc(sizeof(int) * n);
    lv->blitzNr = malloc(sizeof(int) * n);
    lv->partner = malloc(sizeof(int) * n);
    memset(lv->feld, '.', n);
    for (int c = 0; c < n; c++) lv->aenderbar[c] = lv->schluesselNr[c] = lv->apfelNr[c] = lv->blitzNr[c] = lv->partner[c] = -1;
    int nk = 0, na = 0, nz = 0, nchg = 0;
    start->fig[0] = start->fig[1] = KEINE;
    int x = 0, y = 0;
    for (const char *p = text; *p && y < h; p++) {
        if (*p == '\n') { x = 0; y++; continue; }
        int c = y * b + x;
        char ch = *p;
        if (strchr("#XRBGOT><^vFPDNMHJECSuwy123456789", ch)) {
            lv->feld[c] = ch;
        } else if (ch == '@') {
            start->fig[0] = (uint16_t)c;
        } else if (ch == '&') {
            start->fig[1] = (uint16_t)c;
        } else if (ch == 'K' || ch == 'r' || ch == 'b' || ch == 'g') {
            if (lv->nobj >= MAXO) return -1;
            start->obj[lv->nobj] = (uint16_t)c;
            start->art[lv->nobj++] = (uint8_t)ch;
        } else if (ch == 'k') {
            if (nk >= MAXK) return -1;
            start->schl |= 1U << nk; lv->schluesselNr[c] = nk++;
        } else if (ch == 'A') {
            if (na >= 32) return -1;
            start->aepfel |= 1U << na; lv->apfelNr[c] = na++;
        } else if (ch == 'Q' || ch == 'W') {
            if (lv->nkaefer >= MAXQ) return -1;
            start->kpos[lv->nkaefer] = (uint16_t)c;
            start->kdir[lv->nkaefer++] = ch == 'Q' ? 3 : 1;
        } else if (ch == 'Z') {
            if (nz >= 32) return -1;
            start->blitze |= 1U << nz; lv->blitzNr[c] = nz++;
        } else if (ch != ' ' && ch != '.') {
            return -1;
        }
        x++;
    }
    for (int c = 0; c < n; c++) {
        char g = lv->feld[c];
        if (strchr("RBGOTSC", g)) {
            if (nchg >= MAXC) return -1;
            if (istSee(g)) lv->loecher |= 1ULL << nchg;
            lv->aenderbar[c] = nchg++;
        }
        if (g == 'P') {
            if (lv->nplatten >= MAXP) return -1;
            lv->platten[lv->nplatten++] = c;
        }
    }
    for (char t = '1'; t <= '9'; t++) {
        int erste = -1, anzahl = 0;
        for (int c = 0; c < n; c++) {
            if (lv->feld[c] != t) continue;
            anzahl++;
            if (erste < 0) erste = c;
            else { lv->partner[erste] = c; lv->partner[c] = erste; }
        }
        if (anzahl != 0 && anzahl != 2) return -1;
    }
    lv->nw = (n + 63) / 64;
    if (lv->nw > MAXW) return -1;
    if (start->fig[0] == KEINE) return -1;
    lv->nfig = start->fig[1] == KEINE ? 1 : 2;
    kanonisch(lv, start);
    lv->keylen = 2 * lv->nfig + 3 * lv->nobj + 8 + 8 + 12 + 3 + 3 * lv->nkaefer + lv->nfig * (8 * lv->nw + 1);
    return 0;
}

static void freigeben(Lv *lv) {
    free(lv->feld); free(lv->aenderbar); free(lv->schluesselNr); free(lv->apfelNr); free(lv->blitzNr); free(lv->partner);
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
    freigeben(&lv);
    return ergebnis;
}

/*
 * Erkundet alle erreichbaren Zustände (für den Nachweis, dass die Räume einer großen Welt
 * unabhängig sind). Rückgabe: Bit 1 = ein Objekt kann auf `zelle` kommen,
 * Bit 2 = man kann gewinnen und dabei noch Schlüssel oder Blitze übrig haben,
 * -2 = Grenze erreicht, -3 = Fehler.
 */
int erkunde(const char *level, long grenze, int zelle, long *zustaende) {
    Lv lv;
    Zst s0;
    *zustaende = 0;
    if (lies(level, &lv, &s0) != 0) return -3;
    int kl = lv.keylen;
    long kap = grenze + 64;
    uint8_t *daten = malloc((size_t)kap * kl);
    long tabgr = 1;
    while (tabgr < kap * 2) tabgr <<= 1;
    int32_t *tab = malloc(sizeof(int32_t) * tabgr);
    if (!daten || !tab) return -3;
    memset(tab, 0xFF, sizeof(int32_t) * tabgr);
    packe(&lv, &s0, daten);
    tab[streue(daten, kl) & (tabgr - 1)] = 0;
    long n = 1, kopf = 0;
    int ergebnis = 0;
    uint8_t *k = malloc(kl);
    for (int o = 0; o < lv.nobj; o++) if (s0.obj[o] == zelle) ergebnis |= 1;
    while (kopf < n) {
        Zst s, t;
        entpacke(&lv, daten + kopf * kl, &s);
        for (int f = 0; f < lv.nfig; f++) {
            if (s.fig[f] == KEINE) continue;
            for (int d = 0; d < 4; d++) {
                int r = schritt(&lv, &s, d, f, &t);
                if (!r) continue;
                if (r == 2) {
                    if (t.nschl > 0 || t.nblitz > 0) ergebnis |= 2;
                    continue;
                }
                for (int o = 0; o < lv.nobj; o++) if (t.obj[o] == zelle) ergebnis |= 1;
                packe(&lv, &t, k);
                uint64_t hsh = streue(k, kl) & (tabgr - 1);
                int neu = 1;
                while (tab[hsh] >= 0) {
                    if (memcmp(daten + (long)tab[hsh] * kl, k, kl) == 0) { neu = 0; break; }
                    hsh = (hsh + 1) & (tabgr - 1);
                }
                if (!neu) continue;
                if (n >= grenze) { ergebnis = -2; goto fertig; }
                memcpy(daten + n * kl, k, kl);
                tab[hsh] = (int32_t)n;
                n++;
            }
        }
        kopf++;
    }
fertig:
    *zustaende = n;
    free(k); free(daten); free(tab);
    freigeben(&lv);
    return ergebnis;
}
