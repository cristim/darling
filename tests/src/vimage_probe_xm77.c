// CFLAGS: -w -framework Accelerate
// XM2-77: the perspective warps of vImage. matrix: vImageGetPerspectiveWarp for 23 pairs of quadrilaterals. interp: values of
// the interpolation argument. slot: the identity with one float changed. geom: ramps, all regular pairs. frac: 256 outputs per
// source pixel. big: long rows. types: random pixels, all six types. errs, mxerr: argument checks. The functions are looked up by their
// exported names; declarations follow developer.apple.com/documentation/accelerate. An absent function prints rc=absent.
//
// Line format: "XM77 <group> #<case> key=value ... rc=N rows=R", then R lines "XM77 <group> #<case> row=Y v=hex", then
// "XM77 <group> end cases=N crashes=M".
#include <Accelerate/Accelerate.h>
#include <dlfcn.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#pragma STDC FP_CONTRACT OFF


#define ARENA (1 << 22)
#define MARGIN 4096
static uint8_t SMEM[ARENA] __attribute__((aligned(64))), DMEM[ARENA] __attribute__((aligned(64)));
// a w x h buffer of pixels of bpp bytes; rows are packed
static vImage_Buffer mk(uint8_t *mem, size_t bpp, size_t w, size_t h) {
    if (w > 4096 || h > 4096 || w * h * bpp + 2 * MARGIN > ARENA) {
        printf("\nALLOC %zux%zu\n", w, h);
        fflush(stdout);
        _exit(3);
    }
    return (vImage_Buffer){ mem + MARGIN, h, w, w * bpp };
}
// element types; EL[t] bytes each
enum { T_U8, T_U16, T_S16, T_F32, T_F16, T_X10 };
static const int EL[] = { 1, 2, 2, 4, 2, 4 };
static void put(const vImage_Buffer *b, int t, size_t x, size_t y, double v) {   // element x of row y
    uint8_t *p = (uint8_t *)b->data + y * b->rowBytes + x * EL[t];
    if (t == T_F32) { float f = (float)v; memcpy(p, &f, 4); }
    else if (t == T_U8) *p = (uint8_t)v;
    else if (t == T_S16) { int16_t i = (int16_t)v; memcpy(p, &i, 2); }
    else if (t == T_X10) { uint32_t u = (uint32_t)v; memcpy(p, &u, 4); }
    else { uint16_t u = (uint16_t)v; memcpy(p, &u, 2); }   // T_U16, and T_F16 given as raw bits
}
static uint32_t lcg_state;
static uint32_t lcg(void) { return lcg_state = lcg_state * 1664525u + 1013904223u; }
// random element; T_F16 is a finite half in [1/1024, 2), T_F32 is in [0, 1)
static double rnd_el(int t) {
    uint32_t r = lcg();
    if (t == T_U8) return r >> 24;
    if (t == T_U16) return r >> 16;
    if (t == T_S16) return (int)(r >> 16) - 32768;
    if (t == T_F32) return (r >> 8) / 16777216.0;
    if (t == T_F16) return 0x1400 + (r >> 16) % 0x2c00;
    return r;
}
static void fill_random(const vImage_Buffer *b, int t, size_t per_row) {
    for (size_t y = 0; y < b->height; y++)
        for (size_t x = 0; x < per_row; x++) put(b, t, x, y, rnd_el(t));
}
static void rows(const char *g, int i, const vImage_Buffer *d, int t, size_t n) {
    printf(" rows=%zu\n", d->height);
    for (size_t y = 0; y < d->height; y++) {
        printf("XM77 %s #%d row=%zu v=", g, i, y);
        for (size_t x = 0; x < n; x++) {
            uint32_t v = 0;
            memcpy(&v, (const uint8_t *)d->data + y * d->rowBytes + x * EL[t], EL[t]);
            printf("%0*x", EL[t] * 2, v);
        }
        printf("\n");
    }
}

typedef const vImage_Buffer *Buf;
typedef struct { const char *name; int t, ch; } Kind;
static const Kind K[6] = { { "Planar8", T_U8, 1 }, { "Planar16U", T_U16, 1 }, { "Planar16F", T_F16, 1 },
    { "ARGB8888", T_U8, 4 }, { "ARGB16U", T_U16, 4 }, { "ARGB16F", T_F16, 4 } };
static const uint8_t B8[4] = { 11, 22, 33, 44 };
static const uint16_t BU[4] = { 1111, 2222, 3333, 4444 }, BH[4] = { 0x3000, 0x3400, 0x3600, 0x3800 };
static const void *bg_of(int t) { return t == T_U8 ? (const void *)B8 : t == T_F16 ? BH : BU; }
// nine floats by the documentation; their order in memory is not documented, so matrices come from Apple's own function
typedef struct { float m[9], guard[7]; } Matrix;
static vImage_Error (*getwarp)(const float (*)[2], const float (*)[2], void *, vImage_Flags);
static void *FN[6];
static vImage_Error warp(int k, Buf s, Buf d, const Matrix *m, int interp, const void *bg, vImage_Flags fl) {
    if (K[k].ch > 1) return ((vImage_Error (*)(Buf, Buf, void *, const void *, int, const void *, vImage_Flags))FN[k])(s, d, NULL, m, interp, bg, fl);
    if (K[k].t == T_U8) return ((vImage_Error (*)(Buf, Buf, void *, const void *, int, uint8_t, vImage_Flags))FN[k])(s, d, NULL, m, interp, B8[0], fl);
    return ((vImage_Error (*)(Buf, Buf, void *, const void *, int, uint16_t, vImage_Flags))FN[k])(s, d, NULL, m, interp, K[k].t == T_F16 ? BH[0] : BU[0], fl);
}
// what the interp group saw for each value on Planar16U: 0 refused, else a hash of the result; shared with later children
static const int VALUE[6] = { 0, 1, 2, 3, -1, 100 };
static volatile uint32_t *seen;
static int fallback(void) {
    for (int a = 0; a < 6; a++)
        for (int b = a + 1; b < 6; b++) if (seen[a] && seen[b] && seen[a] != seen[b]) return 0;
    return 1;
}
static int method(int n) {   // the first two values that were taken and gave different images; 0 and 1 if there are none
    if (fallback()) return n;
    int a = 0, b;
    while (!seen[a]) a++;
    for (b = a + 1; !seen[b] || seen[b] == seen[a]; b++);
    return VALUE[n ? b : a];
}
static uint32_t hash(const vImage_Buffer *b, size_t bytes) {
    uint32_t h = 2166136261u;
    for (size_t y = 0; y < b->height; y++)
        for (size_t i = 0; i < bytes; i++) h = (h ^ ((const uint8_t *)b->data)[y * b->rowBytes + i]) * 16777619u;
    return h ? h : 1;
}
static void lookup(void) {
    seen = mmap(NULL, 6 * sizeof(*seen), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANON, -1, 0);
    if (seen == MAP_FAILED) { printf("mmap failed\n"); _exit(1); }
    getwarp = dlsym(RTLD_DEFAULT, "vImageGetPerspectiveWarp");
    for (int k = 0; k < 6; k++) {
        char name[64];
        snprintf(name, sizeof(name), "vImagePerspectiveWarp_%s", K[k].name);
        FN[k] = dlsym(RTLD_DEFAULT, name);
    }
}
static vImage_Buffer image(uint8_t *mem, int k, int w, int h, int random) {
    vImage_Buffer b = mk(mem, EL[K[k].t] * K[k].ch, w, h);
    if (random) lcg_state = 23, fill_random(&b, K[k].t, (size_t)w * K[k].ch);
    else memset(b.data, 0xA5, b.height * b.rowBytes);
    return b;
}
static void ramp(const vImage_Buffer *b, int k) {   // Planar16U or Planar8, told apart in both directions
    for (size_t y = 0; y < b->height; y++)
        for (size_t x = 0; x < b->width; x++) put(b, K[k].t, x, y, K[k].t == T_U8 ? 10 * x + 6 * y + 5 : 2000 * x + 1700 * y + 500);
}
#define BGF kvImageBackgroundColorFill
#define EXT kvImageEdgeExtend
#define DNT kvImageDoNotTile
#define NQ 23
// source corners, then destination corners
static const float Q[NQ][2][4][2] = {
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } } },          // 0 identity
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 3, 0 }, { 19, 0 }, { 19, 12 }, { 3, 12 } } },          // 1 x + 3
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 0, 2 }, { 16, 2 }, { 16, 14 }, { 0, 14 } } },          // 2 y + 2
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { .3f, .6f }, { 16.3f, .6f }, { 16.3f, 12.6f }, { .3f, 12.6f } } }, // 3
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 0, 0 }, { 32, 0 }, { 32, 12 }, { 0, 12 } } },          // 4 x * 2
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 0, 0 }, { 16, 0 }, { 16, 4 }, { 0, 4 } } },            // 5 y / 3
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 0, 0 }, { 16, 4 }, { 13, 16 }, { -3, 12 } } },         // 6 rotation, scale
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 2, 1 }, { 15, 3 }, { 12, 11 }, { 4, 10 } } },          // 7 projective
    { { { 1, 2 }, { 14, 1 }, { 15, 11 }, { 3, 10 } }, { { 0, 0 }, { 18, 0 }, { 18, 14 }, { 0, 14 } } },          // 8 projective
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 16, 0 }, { 0, 0 }, { 0, 12 }, { 16, 12 } } },          // 9 mirrored
    { { { 0, 0 }, { 16, 0 }, { 0, 12 }, { 16, 12 } }, { { 2, 1 }, { 15, 3 }, { 4, 10 }, { 12, 11 } } },          // 10 case 7, other order
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 6, 5 }, { 7, 5 }, { 16, 12 }, { 0, 12 } } },           // 11 strong projective
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 8, 4 }, { 9, 4 }, { 20, 5 }, { -4, 5 } } },            // 12 horizon in the image
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 0, 0 }, { 8, 6 }, { 16, 12 }, { 0, 12 } } },           // 13 three on a line, dest
    { { { 0, 0 }, { 8, 6 }, { 16, 12 }, { 0, 12 } }, { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } } },           // 14 three on a line, source
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 5, 5 }, { 5, 5 }, { 5, 5 }, { 5, 5 } } },              // 15 one point, dest
    { { { 5, 5 }, { 5, 5 }, { 5, 5 }, { 5, 5 } }, { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } } },              // 16 one point, source
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { 0, 0 }, { 16, 12 }, { 16, 0 }, { 0, 12 } } },          // 17 crossed
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { NAN, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } } },        // 18
    { { { 0, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } }, { { INFINITY, 0 }, { 16, 0 }, { 16, 12 }, { 0, 12 } } },   // 19
    { { { 0, 0 }, { 8, 0 }, { 8, 2 }, { 0, 2 } }, { { 0, 0 }, { 2048, 0 }, { 2048, 2 }, { 0, 2 } } },            // 20 x * 256
    { { { 0, 0 }, { 2, 0 }, { 2, 8 }, { 0, 8 } }, { { 0, 0 }, { 2, 0 }, { 2, 2048 }, { 0, 2048 } } },            // 21 y * 256
    { { { 0, 0 }, { 1000, 0 }, { 1000, 2 }, { 0, 2 } }, { { 3, 0 }, { 998.5f, 0 }, { 1000, 2 }, { 0, 2 } } },     // 22 long rows
};
static vImage_Error matrix(int q, Matrix *m, vImage_Flags fl) {
    memset(m, 0xA5, sizeof(*m));
    return getwarp(Q[q][0], Q[q][1], m, fl);
}
static void show(const Matrix *m) {
    printf(" m=");
    for (int i = 0; i < 16; i++) { uint32_t u; memcpy(&u, (const float *)m + i, 4); printf("%08x", u); }
}
static void result(const char *g, int i, vImage_Error rc, const vImage_Buffer *d, int k) {
    printf(" rc=%zd", rc);
    if (rc) printf(" rows=0\n");
    else rows(g, i, d, K[k].t, d->width * K[k].ch);
}
static int absent(void *fn) {
    if (fn && getwarp) return 0;
    printf(" rc=absent rows=0\n");
    return 1;
}
static int g_matrix(int i) {   // the matrix of each pair of quadrilaterals; the guard shows the size of the structure
    if (i >= NQ) return 0;
    Matrix m;
    printf("XM77 matrix #%d q=%d", i, i);
    if (absent(getwarp)) return 1;
    fflush(stdout);
    vImage_Error rc = matrix(i, &m, 0);
    show(&m);
    printf(" rc=%zd rows=0\n", rc);
    return 1;
}
static int one(const char *g, int i, int k, int q, const Matrix *given, int interp, vImage_Flags fl, int isramp, int sw, int sh_, int dw, int dh) {
    printf("XM77 %s #%d fn=%s q=%d interp=%d flags=%x fallback=%d src=%dx%d dst=%dx%d", g, i, K[k].name, q, interp, (unsigned)fl, fallback(), sw, sh_, dw, dh);
    if (absent(FN[k])) return 1;
    vImage_Buffer s = image(SMEM, k, sw, sh_, !isramp), d = image(DMEM, k, dw, dh, 0);
    if (isramp) ramp(&s, k);
    Matrix m;
    vImage_Error rc = given ? 0 : matrix(q, &m, 0);
    if (given) m = *given;
    show(&m);
    if (rc) { printf(" rc=nomatrix rows=0\n"); return 1; }
    fflush(stdout);
    rc = warp(k, &s, &d, &m, interp, bg_of(K[k].t), fl);
    if (g[0] == 'i' && k == 1 && !rc) seen[i % 6] = hash(&d, d.width * EL[K[k].t]);
    result(g, i, rc, &d, k);
    return 1;
}
static int g_interp(int i) {   // which value is which method; what happens with other values
    if (i >= 12) return 0;
    return one("interp", i, i / 6, 3, NULL, VALUE[i % 6], BGF | DNT, 1, 17, 13, 17, 13);
}
static int g_slot(int i) {   // the identity with one of the nine floats changed: the order in memory, and what each does
    static const float D[2][3] = { { .25f, 1.5f, .01f }, { -.4f, -2.25f, -.02f } };
    if (i >= 36 + 16) return 0;
    int zero = i >= 36, slot = zero ? 6 + (i & 1) : i % 9;   // zero: see below
    Matrix m;
    if (!getwarp || matrix(0, &m, 0)) { printf("XM77 slot #%d rc=nomatrix rows=0\n", i); return 1; }
    // a denominator of exactly 0: 1 - 2 * 0.5 at a pixel centre (slot 6), 1 - 1 at a whole coordinate (slot 7)
    m.m[slot] += zero ? (i & 2 ? 1 : -1) * (slot == 6 ? 2 : 1) : D[i / 9 % 2][slot < 4 || slot == 8 ? 0 : slot < 6 ? 1 : 2];
    return one("slot", i, 1, 100 + slot, &m, method(zero ? (i - 36) / 8 : i / 18), (zero && i & 4 ? EXT : BGF) | DNT, 1, 17, 13, 17, 13);
}
static int g_geom(int i) {   // every regular pair with a ramp, both methods, background and edge extension
    if (i >= 13 * 4) return 0;
    return one("geom", i, 1, i / 4, NULL, method(i & 1), (i & 2 ? EXT : BGF) | DNT, 1, 17, 13, 20, 16);
}
static int g_frac(int i) {   // 256 outputs per source pixel (the first 1000): how finely positions and weights are rounded, and both borders
    static const int T[3] = { 0, 1, 2 };
    if (i >= 12) return 0;
    int down = i / 6;
    return one("frac", i, T[i % 3], 20 + down, NULL, method(i / 3 % 2), BGF | DNT, 0, down ? 2 : 3, down ? 3 : 2, down ? 2 : 1000, down ? 1000 : 2);
}
static int g_big(int i) {   // positions far from 0: float or double arithmetic
    return i < 2 && one("big", i, 1, 22, NULL, method(i), BGF | DNT, 0, 1000, 2, 1000, 2);
}
static int g_types(int i) {   // random pixels in every type
    static const int R[4] = { 3, 7, 8, 11 };
    static const vImage_Flags F[3] = { BGF, EXT, 0 };
    if (i >= 6 * 4 * 2 * 3) return 0;
    return one("types", i, i / 24, R[i / 6 % 4], NULL, method(i / 3 % 2), F[i % 3] | DNT, 0, 17, 13, 19, 15);
}
// errs: 21 kinds of bad or unusual arguments for every type, then 14 pairs of them for Planar8 and Planar16F, which show the
// order of the checks. changed counts the bytes of the destination that are not what they were.
enum { E_DW, E_DH, E_SW, E_SH, E_DROW, E_SROW, E_FLAG, E_ALPHA, E_TEMP, E_BOTH, E_HQ, E_ZERO, E_NAN, E_INF, E_SAME, E_MNULL, E_BNULL, E_SDATA,
    E_DDATA, E_SNULL, E_DNULL, E_EXT, NONE };
static const int PAIR[14][2] = { { E_DW, E_FLAG }, { E_SW, E_FLAG }, { E_SDATA, E_FLAG }, { E_DDATA, E_FLAG }, { E_SDATA, E_SW }, { E_SDATA, E_DW },
    { E_NAN, E_SW }, { E_ZERO, E_SW }, { E_TEMP, E_FLAG }, { E_TEMP, E_DW }, { E_TEMP, E_SW }, { E_ZERO, E_EXT }, { E_SW, E_EXT }, { E_DROW, E_FLAG } };
static uint8_t OLD[4096];
static int g_errs(int i) {
    if (i >= 6 * 21 + 28) return 0;
    int two = i >= 126, k = two ? (i & 1) * 2 : i % 6, e[2] = { two ? PAIR[(i - 126) / 2][0] : i / 6, two ? PAIR[(i - 126) / 2][1] : NONE };
    vImage_Buffer s = image(SMEM, k, 17, 13, 1), d = image(DMEM, k, 15, 11, 0);
    size_t px = EL[K[k].t] * K[k].ch, bytes = d.height * d.rowBytes;
    printf("XM77 errs #%d fn=%s e=%d,%d src=17x13 dst=15x11", i, K[k].name, e[0], e[1]);
    if (absent(FN[k])) return 1;
    Matrix m;
    vImage_Error rc = matrix(7, &m, 0);
    if (rc) { printf(" rc=nomatrix rows=0\n"); return 1; }
    Buf sp = &s, dp = &d;
    const Matrix *mp = &m;
    vImage_Flags fl = BGF | DNT;
    const void *bg = bg_of(K[k].t);
    const uint8_t *out = d.data;
    for (int n = 0; n < 2; n++) switch (e[n]) {
    case E_DW: d.width = 0; break;
    case E_DH: d.height = 0; break;
    case E_SW: s.width = 0; break;
    case E_SH: s.height = 0; break;
    case E_DROW: d.rowBytes = 14 * px; break;             // rows overlap by one pixel
    case E_SROW: s.rowBytes = 16 * px; break;
    case E_FLAG: fl |= 0x40000000; break;
    case E_ALPHA: fl |= kvImageLeaveAlphaUnchanged; break;
    case E_TEMP: fl |= kvImageGetTempBufferSize; break;
    case E_BOTH: fl |= EXT; break;
    case E_HQ: fl |= kvImageHighQualityResampling; break;
    case E_ZERO: memset(&m, 0, 36); break;                // singular
    case E_NAN: m.m[0] = NAN; break;
    case E_INF: m.m[4] = INFINITY; break;
    case E_SAME: d = s; out = d.data; bytes = d.height * d.rowBytes; break;   // in place
    case E_MNULL: mp = NULL; break;
    case E_BNULL: bg = NULL; break;
    case E_SDATA: s.data = NULL; break;
    case E_DDATA: d.data = NULL; break;
    case E_SNULL: sp = NULL; break;
    case E_DNULL: dp = NULL; break;
    case E_EXT: fl = (fl & ~(vImage_Flags)BGF) | EXT; break;
    }
    if (bytes > sizeof(OLD)) { printf(" ALLOC \n"); return 1; }
    memcpy(OLD, out, bytes);
    fflush(stdout);
    rc = warp(k, sp, dp, mp, method(1), bg, fl);
    size_t changed = 0;
    for (size_t b = 0; b < bytes; b++) changed += out[b] != OLD[b];
    printf(" rc=%zd rows=0 changed=%zu\n", rc, changed);
    return 1;
}
static int g_mxerr(int i) {   // the arguments of vImageGetPerspectiveWarp
    if (i >= 6) return 0;
    Matrix m;
    printf("XM77 mxerr #%d", i);
    if (absent(getwarp)) return 1;
    memset(&m, 0xA5, sizeof(m));
    fflush(stdout);
    vImage_Error rc = getwarp(i == 3 ? NULL : Q[7][0], i == 4 ? NULL : Q[7][1], i == 5 ? NULL : &m,
                              i == 0 ? kvImageDoNotTile : i == 1 ? 0x40000000 : i == 2 ? kvImageGetTempBufferSize : 0);
    show(&m);
    printf(" rc=%zd rows=0\n", rc);
    return 1;
}

// ---- runner: the cases run in a child; after a crash or timeout a new child goes on with the next case ----
typedef struct { const char *name; int (*fn)(int); int maxcrash; } Group;
static const Group GROUPS[] = {
    { "matrix", g_matrix, 23 }, { "interp", g_interp, 12 }, { "slot", g_slot, 52 }, { "geom", g_geom, 60 }, { "frac", g_frac, 12 },
    { "big", g_big, 2 }, { "types", g_types, 60 }, { "mxerr", g_mxerr, 6 },
    { "errs", g_errs, 100 },   // last: may leave state behind; its crashes are answers
};
#define NGR ((int)(sizeof(GROUPS) / sizeof(GROUPS[0])))
static volatile struct { int next, cases, cut; } *sh;
static int crashes, cuts, parts, failed;
static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}
#define BUDGET 50.0
static double start;
static void cut(const char *group) {
    printf("cut: %s XM77\n", group);
    cuts++;
}
static void run_part(const Group *g) {
    if (now() - start > BUDGET) { cut(g->name); return; }
    sh->next = sh->cases = sh->cut = 0;
    int mine = 0;
    for (;;) {
        fflush(stdout);
        pid_t p = fork();
        if (p < 0) { printf("FORK failed\n"); failed = 1; return; }
        if (p == 0) {
            for (;; sh->next++) {
                if (now() - start > BUDGET) { sh->cut = 1; break; }
                alarm(2);
                if (!g->fn(sh->next)) break;
                sh->cases++;
                fflush(stdout);
            }
            fflush(stdout);
            _exit(0);
        }
        int st;
        if (waitpid(p, &st, 0) != p) { printf("WAIT failed\n"); failed = 1; return; }
        if (WIFEXITED(st) && !WEXITSTATUS(st)) break;
        printf("\nXM77 %s #%d CRASH %s=%d\n", g->name, sh->next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
        crashes++;
        sh->cases++;
        sh->next++;
        if (++mine > g->maxcrash) { cut(g->name); return; }   // too many crashes: the other groups still count
        if (now() - start > BUDGET) { sh->cut = 1; break; }
    }
    if (sh->cut) { printf("\n"); cut(g->name); return; }
    printf("XM77 %s end cases=%d crashes=%d\n", g->name, sh->cases, mine);
    parts++;
}

int main(void) {
    struct rlimit nocore = { 0, 0 };
    setrlimit(RLIMIT_CORE, &nocore);
    sh = mmap(NULL, sizeof(*sh), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANON, -1, 0);
    if (sh == MAP_FAILED) { printf("mmap failed\n"); return 1; }
    lookup();
    start = now();
    for (int q = 0; q < NGR; q++) run_part(&GROUPS[q]);
    printf("XM2-77 done parts=%d cut=%d crashes=%d seconds=%.0f\n", parts, cuts, crashes, now() - start);
    int ok = !failed && !cuts && parts == NGR;
    printf("%s\n", ok ? "VALID" : "INVALID");
    return !ok;
}
