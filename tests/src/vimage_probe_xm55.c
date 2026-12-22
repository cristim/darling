// CFLAGS: -w -framework Accelerate
// Prints the results of Darling's own vImage; proof branch only.
// XM2-55: results of the vImage convolution functions (package W13) and matrix multiply functions (package W14).
// Public API only, declared in the MacOSX26.2 SDK vImage.framework Headers/Convolution.h and Headers/Transform.h.
// vImageConvolve_ARGB8888 and vImageConvolve_PlanarF are implemented in Darling; here they are comparison cases
// (marked "case=comparison"), to compare our code with Apple's.
//
// Line format, XM50 style: <function> <group> <case> key=value ...
// hash=, got= and out= hold only what the library wrote: every output is taken twice, over 0xAA and over 0x55, and an
// element with a byte that keeps both fills is not compared (printed as ".."). diff=name:count[/maxulp] counts the
// written elements that differ from the named candidate formula. first_*=x.y.c:got/want lists the first 10 of them;
// got is the library's element, want the candidate's. Elements are printed as the hex value of the element.
// Images of the out= and got= fields: rows separated by '/', channels of one pixel written together, pixels by ','.
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>
// Not in Darling yet: placeholders, left out of the comparison.
#define vImageConvolve_ARGB16F(...) ((vImage_Error)-99999)
#define vImageConvolveWithBias_ARGB16F(...) ((vImage_Error)-99999)
#define vImageSepConvolve_ARGB8888(...) ((vImage_Error)-99999)
#define vImageSepConvolve_Planar16F(...) ((vImage_Error)-99999)
#define vImageSepConvolve_Planar16U(...) ((vImage_Error)-99999)
#define vImageSepConvolve_Planar8(...) ((vImage_Error)-99999)
#define vImageSepConvolve_Planar8to16U(...) ((vImage_Error)-99999)
#define vImageSepConvolve_PlanarF(...) ((vImage_Error)-99999)
#pragma STDC FP_CONTRACT OFF  // a candidate formula must add in the order it names

enum { T_U8, T_S16, T_U16, T_F16, T_F32 };
static const int ES[] = { 1, 2, 2, 2, 4 };

#define SLOT (1 << 17)
#define NPL 5                  // planes with their own memory
#define AL __attribute__((aligned(64)))
static uint8_t SRC[NPL][SLOT] AL, SRC0[NPL][SLOT], OA[NPL][SLOT] AL, OB[NPL][SLOT], WR[NPL][SLOT], KEEP[NPL][SLOT],
    KEEPW[NPL][SLOT];

static double getv(const uint8_t *p, int t) {
    if (t == T_U8) return *p;
    if (t == T_S16) { int16_t v; memcpy(&v, p, 2); return v; }
    if (t == T_U16) { uint16_t v; memcpy(&v, p, 2); return v; }
    if (t == T_F16) { __fp16 v; memcpy(&v, p, 2); return v; }
    float v; memcpy(&v, p, 4); return v;
}
static void putv(uint8_t *p, int t, double x) {
    if (t == T_U8) { *p = (uint8_t)x; return; }
    if (t == T_S16) { int16_t v = (int16_t)x; memcpy(p, &v, 2); return; }
    if (t == T_U16) { uint16_t v = (uint16_t)x; memcpy(p, &v, 2); return; }
    if (t == T_F16) { __fp16 v = (__fp16)x; memcpy(p, &v, 2); return; }
    float v = (float)x; memcpy(p, &v, 4);
}
static uint32_t bitsat(const uint8_t *p, int t) {
    uint32_t u = 0;
    memcpy(&u, p, ES[t]);
    return u;
}
static uint32_t bitsof(double x, int t) {
    uint8_t b[4] = { 0 };
    putv(b, t, x);
    return bitsat(b, t);
}
static uint64_t ulpdist(uint32_t a, uint32_t b, int t) {
    uint32_t sign = t == T_F16 ? 0x8000u : 0x80000000u;
    int64_t x = a & sign ? -(int64_t)(a & (sign - 1)) : (int64_t)a, y = b & sign ? -(int64_t)(b & (sign - 1)) : (int64_t)b;
    return (uint64_t)(x > y ? x - y : y - x);
}
static uint64_t fnv(uint64_t h, uint32_t v, int nb) {
    for (int b = 0; b < nb; b++) h = (h ^ (uint8_t)(v >> (8 * b))) * 1099511628211ULL;
    return h;
}
#define FNV0 1469598103934665603ULL
static uint64_t rs;
static void seed(uint64_t s) { rs = 0x9e3779b97f4a7c15ULL ^ (s * 0x2545f4914f6cdd1dULL); }
static uint32_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 16); }

// ---- images ----
enum { I_CONST, I_IMPULSE, I_RAMP, I_NOISE, I_WIDE, I_ONE };
static const char *const INAME[] = { "constant", "impulse", "ramp", "noise", "wide", "unit-impulse" };
static double pixval(int img, int t, size_t x, size_t y, int c, size_t w, size_t h) {
    int flt = t == T_F16 || t == T_F32;
    double top = t == T_U8 ? 255 : t == T_S16 ? 32767 : t == T_U16 ? 65535 : 1;
    uint32_t r = rnd();
    switch (img) {
    case I_CONST: return flt ? 0.7 - 0.11 * c : t == T_S16 ? 1001 - 700 * c : 201 - 37 * c;
    case I_IMPULSE: return x == w / 2 && y == h / 2 ? top : 0;
    case I_ONE: return x == w / 2 && y == h / 2 ? 1 : 0;
    case I_RAMP:
        if (flt) return ((double)(x + w * y) + 0.25 * c) / 512.0;
        return (double)((x * 3 + y * 7 + (size_t)c * 50) % (t == T_U8 ? 256 : 4096)) * (t == T_U16 ? 16 : 1);
    case I_WIDE:
        if (flt) return ((int)(r & 0x3ff) - 511) * (r & 0x400 ? 30.0 : 1.0 / 4096.0) + 1.0 / (double)(1 + (r >> 20));
        return r & 1 ? top : (t == T_S16 ? -32768 : 0);
    default:
        if (flt) return (double)(r & 0xffffff) / 16777216.0 * 3.0 - 1.0;
        return t == T_U8 ? r & 255 : t == T_S16 ? (int)(r & 0xffff) - 32768 : r & 0xffff;
    }
}
static void fill(uint8_t *m, size_t rb, int img, int t, int nch, size_t w, size_t h, uint64_t s) {
    memset(m, 0x3c, SLOT);
    seed(s);
    for (size_t y = 0; y < h; y++)
        for (size_t x = 0; x < w; x++)
            for (int c = 0; c < nch; c++)
                putv(m + y * rb + (x * nch + c) * ES[t], t, pixval(img, t, x, y, c, w, h));
}

// ---- convolution functions ----
enum { F_I16, F_I16B, F_I16M, F_BOX, F_TENT, F_FK, F_FKB, F_FKM, F_SEP, F_SEPS };
typedef struct {
    const vImage_Buffer *s, *d;
    void *temp;
    size_t ox, oy;
    uint32_t kh, kw;
    const int16_t *k16;
    const float *kf, *kx, *ky;
    const int16_t **kk16;
    const float **kkf;
    const int32_t *divs, *ibs;
    const float *fbs;
    int32_t div, ib;
    float fb, scale;
    const uint8_t *bg;
    vImage_Flags f;
} A;
typedef vImage_Error (*call_t)(const A *);
static uint16_t u16at(const uint8_t *p) { uint16_t v; memcpy(&v, p, 2); return v; }
static float f32at(const uint8_t *p) { float v; memcpy(&v, p, 4); return v; }
#define W(n, ...) static vImage_Error n(const A *a) { return __VA_ARGS__; }
#define HEAD a->s, a->d, a->temp, a->ox, a->oy
W(c01, vImageConvolve_Planar8(HEAD, a->k16, a->kh, a->kw, a->div, *a->bg, a->f))
W(c02, vImageConvolve_PlanarF(HEAD, a->kf, a->kh, a->kw, f32at(a->bg), a->f))
W(c03, vImageConvolve_Planar16F(HEAD, a->kf, a->kh, a->kw, u16at(a->bg), a->f))
W(c04, vImageConvolve_ARGB8888(HEAD, a->k16, a->kh, a->kw, a->div, a->bg, a->f))
W(c05, vImageConvolve_ARGBFFFF(HEAD, a->kf, a->kh, a->kw, (const float *)a->bg, a->f))
W(c06, vImageConvolve_ARGB16F(HEAD, a->kf, a->kh, a->kw, (const uint16_t *)a->bg, a->f))
W(c07, vImageConvolveWithBias_Planar8(HEAD, a->k16, a->kh, a->kw, a->div, a->ib, *a->bg, a->f))
W(c08, vImageConvolveWithBias_PlanarF(HEAD, a->kf, a->kh, a->kw, a->fb, f32at(a->bg), a->f))
W(c09, vImageConvolveWithBias_Planar16F(HEAD, a->kf, a->kh, a->kw, a->fb, u16at(a->bg), a->f))
W(c10, vImageConvolveWithBias_ARGB8888(HEAD, a->k16, a->kh, a->kw, a->div, a->ib, a->bg, a->f))
W(c11, vImageConvolveFloatKernel_ARGB8888(HEAD, a->kf, a->kh, a->kw, a->fb, a->bg, a->f))
W(c12, vImageConvolveWithBias_ARGBFFFF(HEAD, a->kf, a->kh, a->kw, a->fb, (const float *)a->bg, a->f))
W(c13, vImageConvolveWithBias_ARGB16F(HEAD, a->kf, a->kh, a->kw, a->fb, (const uint16_t *)a->bg, a->f))
W(c14, vImageConvolveMultiKernel_ARGB8888(HEAD, a->kk16, a->kh, a->kw, a->divs, a->ibs, a->bg, a->f))
W(c15, vImageConvolveMultiKernel_ARGBFFFF(HEAD, a->kkf, a->kh, a->kw, a->fbs, (const float *)a->bg, a->f))
W(c16, vImageBoxConvolve_Planar8(HEAD, a->kh, a->kw, *a->bg, a->f))
W(c17, vImageTentConvolve_Planar8(HEAD, a->kh, a->kw, *a->bg, a->f))
W(c18, vImageTentConvolve_ARGB8888(HEAD, a->kh, a->kw, a->bg, a->f))
W(c19, vImageSepConvolve_Planar8(HEAD, a->kx, a->kw, a->ky, a->kh, a->fb, u16at(a->bg), a->f))
W(c20, vImageSepConvolve_PlanarF(HEAD, a->kx, a->kw, a->ky, a->kh, a->fb, f32at(a->bg), a->f))
W(c21, vImageSepConvolve_Planar16F(HEAD, a->kx, a->kw, a->ky, a->kh, a->fb, u16at(a->bg), a->f))
W(c22, vImageSepConvolve_Planar16U(HEAD, a->kx, a->kw, a->ky, a->kh, a->fb, u16at(a->bg), a->f))
W(c23, vImageSepConvolve_Planar8to16U(HEAD, a->kx, a->kw, a->ky, a->kh, a->scale, a->fb, *a->bg, a->f))
W(c24, vImageSepConvolve_ARGB8888(HEAD, a->kx, a->kw, a->ky, a->kh, a->fb, a->bg, a->f))

typedef struct { const char *name; call_t call; int fam, nch, st, dt, comparison; } F;
static const F FN[] = {
    { "Convolve_Planar8", c01, F_I16, 1, T_U8, T_U8, 0 },
    { "Convolve_PlanarF", c02, F_FK, 1, T_F32, T_F32, 1 },
    { "Convolve_Planar16F", c03, F_FK, 1, T_F16, T_F16, 0 },
    { "Convolve_ARGB8888", c04, F_I16, 4, T_U8, T_U8, 1 },
    { "Convolve_ARGBFFFF", c05, F_FK, 4, T_F32, T_F32, 0 },
    { "Convolve_ARGB16F", c06, F_FK, 4, T_F16, T_F16, 0 },
    { "ConvolveWithBias_Planar8", c07, F_I16B, 1, T_U8, T_U8, 0 },
    { "ConvolveWithBias_PlanarF", c08, F_FKB, 1, T_F32, T_F32, 0 },
    { "ConvolveWithBias_Planar16F", c09, F_FKB, 1, T_F16, T_F16, 0 },
    { "ConvolveWithBias_ARGB8888", c10, F_I16B, 4, T_U8, T_U8, 0 },
    { "ConvolveFloatKernel_ARGB8888", c11, F_FKB, 4, T_U8, T_U8, 0 },
    { "ConvolveWithBias_ARGBFFFF", c12, F_FKB, 4, T_F32, T_F32, 0 },
    { "ConvolveWithBias_ARGB16F", c13, F_FKB, 4, T_F16, T_F16, 0 },
    { "ConvolveMultiKernel_ARGB8888", c14, F_I16M, 4, T_U8, T_U8, 0 },
    { "ConvolveMultiKernel_ARGBFFFF", c15, F_FKM, 4, T_F32, T_F32, 0 },
    { "BoxConvolve_Planar8", c16, F_BOX, 1, T_U8, T_U8, 0 },
    { "TentConvolve_Planar8", c17, F_TENT, 1, T_U8, T_U8, 0 },
    { "TentConvolve_ARGB8888", c18, F_TENT, 4, T_U8, T_U8, 0 },
    { "SepConvolve_Planar8", c19, F_SEP, 1, T_U8, T_U8, 0 },
    { "SepConvolve_PlanarF", c20, F_SEP, 1, T_F32, T_F32, 0 },
    { "SepConvolve_Planar16F", c21, F_SEP, 1, T_F16, T_F16, 0 },
    { "SepConvolve_Planar16U", c22, F_SEP, 1, T_U16, T_U16, 0 },
    { "SepConvolve_Planar8to16U", c23, F_SEPS, 1, T_U8, T_U16, 0 },
    { "SepConvolve_ARGB8888", c24, F_SEP, 4, T_U8, T_U8, 0 },
};
#define NFN ((int)(sizeof(FN) / sizeof(FN[0])))
_Static_assert(NFN == 24, "22 functions of W13 and 2 comparison functions");

static int isint(const F *f) { return f->fam <= F_TENT; }
static int issized(const F *f) { return f->fam == F_BOX || f->fam == F_TENT; }
static int issep(const F *f) { return f->fam == F_SEP || f->fam == F_SEPS; }
static int isfloatdt(const F *f) { return f->dt == T_F16 || f->dt == T_F32; }

// ---- parameters of one case ----
#define KMAX 961
typedef struct {
    uint32_t kh, kw;
    int16_t ik[4][KMAX];
    float fk[4][KMAX], sx[64], sy[64];
    int32_t div[4], ib[4];
    float fb[4], scale;
    uint8_t bg[16];
    size_t ox, oy;
    vImage_Flags fl;
    char kname[24];
} P;

typedef struct { int kh, kw; const char *name; } KS;
// general kernels: 1x1, 3x3 asymmetric, 3x5 (rows x columns) with negatives, 7x7 seeded, sharpen, large, accumulator
static const KS GK[] = { { 1, 1, "1x1" }, { 3, 3, "3x3asym" }, { 3, 5, "3x5neg" }, { 7, 7, "7x7" }, { 3, 3, "sharpen" },
    { 3, 5, "big" }, { 3, 3, "acc" } };
static const KS BK[] = { { 1, 1, "1x1" }, { 3, 3, "3x3" }, { 5, 3, "5x3" }, { 3, 7, "3x7" }, { 7, 7, "7x7" },
    { 9, 9, "9x9" }, { 31, 21, "31x21" } };
static const KS SK[] = { { 1, 1, "1x1" }, { 3, 3, "3x3" }, { 3, 5, "3x5" }, { 5, 3, "5x3" }, { 7, 7, "7x7" },
    { 3, 5, "big" }, { 9, 31, "9x31" } };
#define NK 7

static void genkernel(P *p, const F *f, int k) {
    const KS *s = &(issized(f) ? BK : issep(f) ? SK : GK)[k];
    p->kh = s->kh, p->kw = s->kw;
    snprintf(p->kname, sizeof(p->kname), "%s", s->name);
    int n = s->kh * s->kw;
    int64_t sum = 0;
    seed(700 + k);
    for (int i = 0; i < n; i++) {
        int v;
        if (k == 0) v = 3;
        else if (k == 1) v = i + 1;
        else if (k == 2) { static const int t[15] = { -3, 1, 4, -1, 5, 9, -2, 6, 5, -3, 5, 8, -9, 7, 2 }; v = t[i % 15]; }
        else if (k == 3) v = (int)(rnd() % 41) - 17;
        else if (k == 4) v = i == n / 2 ? 9 : i % 2 ? -1 : 0;
        else if (k == 5) v = 1000 + 13 * i;
        else v = 32767;
        p->ik[0][i] = (int16_t)v;
        sum += v;
    }
    for (int i = 0; i < n; i++) {
        p->ik[1][i] = p->ik[0][n - 1 - i];
        p->ik[2][i] = (int16_t)-p->ik[0][i];
        p->ik[3][i] = (int16_t)(i == 0 ? 3 : i == n - 1 ? 1 : 0);
    }
    double norm = sum ? (double)sum : 7.0;
    for (int c = 0; c < 4; c++)
        for (int i = 0; i < n; i++)
            p->fk[c][i] = k == 6 ? 1.0e7f * (i % 2 ? -1.0f : 1.0f) + 0.1f * i : (float)(p->ik[c][i] / (c == 3 ? 4.0 : norm));
    for (int j = 0; j < s->kw; j++) p->sx[j] = k == 5 ? 90.0f + j : (j + 1) / (k == 1 ? 6.0f : 7.3f) - (k == 4 ? 0.4f : 0);
    for (int i = 0; i < s->kh; i++) p->sy[i] = k == 5 ? 3.0f - i : (s->kh - i) / (k == 1 ? 6.0f : 5.7f) - (k == 2 ? 0.3f : 0);
    if (k == 0) p->sx[0] = 0.75f, p->sy[0] = 1.0f / 3.0f;
    int32_t d = sum && sum < 100000 && sum > -100000 ? (int32_t)sum : 7;
    if (k == 5) d = 4096;
    if (k == 6) d = 1 << 20;
    p->div[0] = d, p->div[1] = 2 * d, p->div[2] = 3, p->div[3] = -1;
}
static void defbg(P *p, int t) {
    static const double BG[5][4] = { { 7, 90, 180, 250 }, { -100, 100, 2000, -3000 }, { 700, 9000, 30000, 60000 },
        { -0.5, 0.25, 1.5, 4.0 }, { -0.5, 0.25, 1.5, 4.0 } };
    for (int c = 0; c < 4; c++) putv(p->bg + c * ES[t], t, BG[t][c]);
}
static void defparams(P *p, const F *f, int k) {
    memset(p, 0, sizeof(*p));
    genkernel(p, f, k);
    defbg(p, f->st);
    p->fl = kvImageEdgeExtend;
    p->scale = f->fam == F_SEPS ? 257.0f : 1.0f;
    if (f->fam == F_I16M) p->ib[1] = 128 * p->div[1], p->ib[2] = -300, p->ib[3] = 40;
    if (f->fam == F_FKM) p->fb[1] = 0.5f, p->fb[2] = -0.25f, p->fb[3] = 1.0f / 3.0f;
}

// ---- two-fill runner: destinations are OA[0..nd-1], sources SRC[0..ns-1] ----
typedef struct { size_t w, h, rb; int nch, t; } D;
typedef vImage_Error (*go_t)(const void *);
typedef struct { vImage_Error rc, rc2; size_t unwritten, unstable, past; int srcmod; } R;
static int ewritten(int j, size_t off, int t) {
    if (off + ES[t] > SLOT) return 0;
    for (int b = 0; b < ES[t]; b++)
        if (!WR[j][off + b]) return 0;
    return 1;
}
static size_t eoff(const D *d, size_t x, size_t y, int c) { return y * d->rb + (x * d->nch + c) * ES[d->t]; }
static R run(go_t go, const void *ctx, int ns, int nd, const D *d) {
    R r = { 0 };
    memcpy(SRC0, SRC, (size_t)ns * SLOT);
    for (int j = 0; j < nd; j++) memset(OA[j], 0xAA, SLOT);
    fflush(stdout);
    r.rc = go(ctx);
    for (int j = 0; j < nd; j++) memcpy(OB[j], OA[j], SLOT), memset(OA[j], 0x55, SLOT);
    r.rc2 = go(ctx);
    r.srcmod = memcmp(SRC0, SRC, (size_t)ns * SLOT) != 0;
    static uint8_t in[SLOT];
    for (int j = 0; j < nd; j++) {
        for (size_t p = 0; p < SLOT; p++) WR[j][p] = !(OB[j][p] == 0xAA && OA[j][p] == 0x55);
        memset(in, 0, SLOT);
        for (size_t y = 0; y < d[j].h && y < SLOT; y++)
            for (size_t x = 0; x < d[j].w * d[j].nch * ES[d[j].t] && y * d[j].rb + x < SLOT; x++) in[y * d[j].rb + x] = 1;
        for (size_t p = 0; p < SLOT; p++) {
            if (!WR[j][p]) continue;
            if (!in[p]) r.past++;
            else if (OA[j][p] != OB[j][p]) r.unstable++;
        }
        for (size_t y = 0; y < d[j].h; y++)
            for (size_t x = 0; x < d[j].w; x++)
                for (int c = 0; c < d[j].nch; c++) r.unwritten += !ewritten(j, eoff(&d[j], x, y, c), d[j].t);
        memcpy(OA[j], OB[j], SLOT);
    }
    return r;
}
static void status(const R *r) {
    printf(" rc=%zd", r->rc);
    if (r->rc2 != r->rc) printf(" rc_second=%zd", r->rc2);
    printf(" unwritten=%zu", r->unwritten);
    if (r->unstable) printf(" unstable=%zu", r->unstable);
    if (r->past) printf(" past_end=%zu", r->past);
    if (r->srcmod) printf(" source_modified=1");
}
// the whole destination rectangle, only what was written
static void printimg(const char *key, int j, const D *d) {
    printf(" %s=", key);
    for (size_t y = 0; y < d->h; y++) {
        if (y) printf("/");
        for (size_t x = 0; x < d->w; x++) {
            if (x) printf(",");
            for (int c = 0; c < d->nch; c++) {
                size_t o = eoff(d, x, y, c);
                if (ewritten(j, o, d->t)) printf("%0*x", 2 * ES[d->t], bitsat(OA[j] + o, d->t));
                else printf("%.*s", 2 * ES[d->t], "........");
            }
        }
    }
}
// hash over the written elements of destination j, and their number
static size_t hashimg(int j, const D *d, uint64_t *h) {
    size_t n = 0;
    for (size_t y = 0; y < d->h; y++)
        for (size_t x = 0; x < d->w; x++)
            for (int c = 0; c < d->nch; c++) {
                size_t o = eoff(d, x, y, c);
                if (ewritten(j, o, d->t)) *h = fnv(*h, bitsat(OA[j] + o, d->t), ES[d->t]), n++;
            }
    return n;
}

// ---- difference bookkeeping ----
#define MAXC 24
typedef struct { size_t n, bad; uint64_t ulp; int nf; struct { uint16_t x, y; uint8_t c; uint32_t got, want; } f[10]; } St;
static St ST[MAXC];
static void tally(int i, uint32_t got, uint32_t want, int t, size_t x, size_t y, int c) {
    St *s = &ST[i];
    s->n++;
    if (got == want) return;
    s->bad++;
    if (t == T_F16 || t == T_F32) {
        uint64_t u = ulpdist(got, want, t);
        if (u > s->ulp) s->ulp = u;
    }
    if (s->nf < 10) {
        s->f[s->nf].x = x, s->f[s->nf].y = y, s->f[s->nf].c = c, s->f[s->nf].got = got, s->f[s->nf].want = want;
        s->nf++;
    }
}
static void firsts(const char *key, const char *name, const St *s) {
    printf(" first_%s[%s]=", key, name);
    for (int e = 0; e < s->nf; e++)
        printf("%s%u.%u.%u:%x/%x", e ? ";" : "", s->f[e].x, s->f[e].y, s->f[e].c, s->f[e].got, s->f[e].want);
}
static void summary(const char *const *name, int nc, int flt) {
    printf(" diff=");
    int best = 0;
    for (int i = 0; i < nc; i++) {
        printf("%s%s:%zu", i ? "," : "", name[i], ST[i].bad);
        if (flt && ST[i].bad) printf("/%llu", (unsigned long long)ST[i].ulp);
        if (ST[i].bad < ST[best].bad) best = i;
    }
    if (ST[0].bad) {
        firsts("hdr", name[0], &ST[0]);
        if (best && ST[best].bad) firsts("best", name[best], &ST[best]);
    }
}

// ---- convolution candidates ----
typedef struct { const F *f; P p; D s, d; } C;
static A mkargs(const C *c, vImage_Buffer *sb, vImage_Buffer *db, const int16_t **kk16, const float **kkf) {
    const P *p = &c->p;
    *sb = (vImage_Buffer){ SRC[0], c->s.h, c->s.w, c->s.rb };
    *db = (vImage_Buffer){ OA[0], c->d.h, c->d.w, c->d.rb };
    for (int i = 0; i < 4; i++) kk16[i] = p->ik[i], kkf[i] = p->fk[i];
    return (A){ .s = sb, .d = db, .temp = NULL, .ox = p->ox, .oy = p->oy, .kh = p->kh, .kw = p->kw, .k16 = p->ik[0],
        .kf = p->fk[0], .kx = p->sx, .ky = p->sy, .kk16 = kk16, .kkf = kkf, .divs = p->div, .ibs = p->ib, .fbs = p->fb,
        .div = p->div[0], .ib = p->ib[0], .fb = p->fb[0], .scale = p->scale, .bg = p->bg, .f = p->fl };
}
typedef struct { const C *c; void *temp; } Call;
static vImage_Error cgo(const void *v) {
    const Call *q = v;
    vImage_Buffer sb, db;
    const int16_t *kk16[4];
    const float *kkf[4];
    A a = mkargs(q->c, &sb, &db, kk16, kkf);
    a.temp = q->temp;
    return q->c->f->call(&a);
}
static R crun(const C *c, void *temp) {
    Call q = { c, temp };
    return run(cgo, &q, 1, 1, &c->d);
}

enum { IC_HDR, IC_CONV, IC_TRUNC, IC_FLOOR, IC_FLOORHALF, IC_HALFABS, IC_AWAY, IC_EVEN, IC_BIASAFTER, IC_BIASCLAMP,
       IC_WRAP24, IC_TRUSED, IC_TRBIAS, IC_N };
static const char *const ICN[IC_N] = { "hdr", "conv", "trunc", "floor", "floorhalf", "halfabs", "halfaway", "halfeven",
    "biasafter", "biasafterclamp", "wrap24", "trunc_divused", "trunc_biasfixed" };
enum { FO_HDR, FO_BIASLAST, FO_COL, FO_REV, FO_FMA, FO_DBL, FO_ROWS, FO_COLS, FO_CONV, FO_HALF, FO_RINT, FO_TRUNC,
       FO_CEIL, FO_BIASIN, FO_TRNONE, FO_TRUSED, FO_N };
static const char *const FCN[FO_N] = { "hdr", "biaslast", "colmajor", "reverse", "fma", "double", "rowsfirst",
    "colsfirst", "conv", "halfacc", "rint", "trunc", "ceil", "scaledbias", "trunc_noscale", "trunc_divused" };

static int candlist(const C *c, int *ids) {
    const F *f = c->f;
    int n = 0, tr = (c->p.fl & kvImageTruncateKernel) != 0;
    if (isint(f)) {
        for (int i = 0; i < IC_TRUSED; i++) {
            if (issized(f) && (i == IC_CONV || i == IC_WRAP24 || i == IC_BIASAFTER || i == IC_BIASCLAMP)) continue;
            ids[n++] = i;
        }
        if (tr) ids[n++] = IC_TRUSED, ids[n++] = IC_TRBIAS;
        return n;
    }
    for (int i = 0; i <= FO_CONV; i++) ids[n++] = i;
    if (f->dt == T_F16) ids[n++] = FO_HALF;
    if (!isfloatdt(f)) ids[n++] = FO_RINT, ids[n++] = FO_TRUNC, ids[n++] = FO_CEIL;
    if (f->fam == F_SEPS) ids[n++] = FO_BIASIN;
    if (tr) ids[n++] = FO_TRNONE, ids[n++] = FO_TRUSED;
    return n;
}
// the samples under the kernel at destination element (x, y, ch); returns 0 when the kernel leaves the source
static int collect(const C *c, size_t x, size_t y, int ch, double *v, uint8_t *have, double *centre) {
    const P *p = &c->p;
    long sw = c->s.w, sh = c->s.h, cy = (long)(y + p->oy), cx = (long)(x + p->ox), inside = 1;
    *centre = getv(SRC[0] + eoff(&c->s, cx, cy, ch), c->s.t);
    for (long i = 0; i < p->kh; i++)
        for (long j = 0; j < p->kw; j++) {
            long sy = cy + i - p->kh / 2, sx = cx + j - p->kw / 2, n = i * p->kw + j;
            int out = sy < 0 || sy >= sh || sx < 0 || sx >= sw;
            have[n] = 1;
            if (out) {
                inside = 0;
                if (p->fl & kvImageBackgroundColorFill) { v[n] = getv(p->bg + ch * ES[c->s.t], c->s.t); continue; }
                if (p->fl & kvImageTruncateKernel) { have[n] = 0, v[n] = 0; continue; }
                sy = sy < 0 ? 0 : sy >= sh ? sh - 1 : sy;
                sx = sx < 0 ? 0 : sx >= sw ? sw - 1 : sx;
            }
            v[n] = getv(SRC[0] + eoff(&c->s, sx, sy, ch), c->s.t);
        }
    return (int)inside;
}
static int64_t fdiv(int64_t a, int64_t b) { return a / b - (a % b != 0 && (a % b < 0) != (b < 0)); }
static int64_t hdiv(int64_t a, int64_t b, int even) {
    int64_t q = a / b, r = llabs(a % b) * 2, ab = llabs(b);
    if (r > ab || (r == ab && (!even || q & 1))) q += (a < 0) == (b < 0) ? 1 : -1;
    return q;
}
static int64_t clampi(int64_t v, int64_t lo, int64_t hi) { return v < lo ? lo : v > hi ? hi : v; }
static int tentw(int i, int n) { return n / 2 + 1 - abs(i - n / 2); }
static void intcands(const C *c, int ch, const double *v, const uint8_t *have, const int *ids, int nc, uint32_t *want) {
    const F *f = c->f;
    const P *p = &c->p;
    int n = p->kh * p->kw, kc = f->fam == F_I16M ? ch : 0;
    int64_t s = 0, sc = 0, wt = 0, wi = 0;
    for (int i = 0; i < n; i++) {
        int64_t w = f->fam == F_BOX ? 1 : f->fam == F_TENT ? (int64_t)tentw(i / p->kw, p->kh) * tentw(i % p->kw, p->kw)
                                                           : p->ik[kc][i];
        int64_t wf = issized(f) ? w : p->ik[kc][n - 1 - i];
        wt += w;
        if (have[i]) wi += w, s += w * (int64_t)v[i], sc += wf * (int64_t)v[i];
    }
    int64_t d = issized(f) ? wt : p->div[kc], b = f->fam == F_I16B || f->fam == F_I16M ? p->ib[kc] : 0;
    if (!d) d = 1;
    int64_t dh = d, bh = b;
    if ((p->fl & kvImageTruncateKernel) && wi != wt && wt) dh = d * wi / wt, bh = b * wi / wt;
    if (!dh) dh = 1;
    for (int k = 0; k < nc; k++) {
        int64_t q;
        switch (ids[k]) {
        case IC_CONV: q = (sc + bh + dh / 2) / dh; break;
        case IC_TRUNC: q = (s + bh) / dh; break;
        case IC_FLOOR: q = fdiv(s + bh, dh); break;
        case IC_FLOORHALF: q = fdiv(s + bh + dh / 2, dh); break;
        case IC_HALFABS: q = (s + bh + llabs(dh) / 2) / dh; break;
        case IC_AWAY: q = hdiv(s + bh, dh, 0); break;
        case IC_EVEN: q = hdiv(s + bh, dh, 1); break;
        case IC_BIASAFTER: q = (s + dh / 2) / dh + bh; break;
        case IC_BIASCLAMP: q = clampi((s + dh / 2) / dh, 0, 255) + bh; break;
        case IC_WRAP24: {
            int64_t m = (s + bh) & 0xffffff;
            if (m & 0x800000) m -= 0x1000000;
            q = (m + dh / 2) / dh;
            break;
        }
        case IC_TRUSED: q = (s + b + (wi ? wi : 1) / 2) / (wi ? wi : 1); break;
        case IC_TRBIAS: q = (s + b + dh / 2) / dh; break;
        default: q = (s + bh + dh / 2) / dh;
        }
        want[k] = (uint32_t)clampi(q, 0, 255);
    }
}
// accumulates one order; bias is the start value when first, else added by the caller
static float fsum(const C *c, const float *w, const float *kx, const float *ky, const double *v, const uint8_t *have,
                  int order, float start) {
    int kh = c->p.kh, kw = c->p.kw, n = kh * kw;
    float s = start;
    switch (order) {
    case FO_COL:
        for (int j = 0; j < kw; j++)
            for (int i = 0; i < kh; i++)
                if (have[i * kw + j]) s += w[i * kw + j] * (float)v[i * kw + j];
        return s;
    case FO_REV:
        for (int i = n - 1; i >= 0; i--)
            if (have[i]) s += w[i] * (float)v[i];
        return s;
    case FO_FMA:
        for (int i = 0; i < n; i++)
            if (have[i]) s = fmaf(w[i], (float)v[i], s);
        return s;
    case FO_DBL: {
        double t = start;
        for (int i = 0; i < n; i++)
            if (have[i]) t += (double)w[i] * v[i];
        return (float)t;
    }
    case FO_ROWS:
        for (int i = 0; i < kh; i++) {
            float h = 0;
            for (int j = 0; j < kw; j++)
                if (have[i * kw + j]) h += (kx ? kx[j] : w[i * kw + j]) * (float)v[i * kw + j];
            s += ky ? ky[i] * h : h;
        }
        return s;
    case FO_COLS:
        for (int j = 0; j < kw; j++) {
            float h = 0;
            for (int i = 0; i < kh; i++)
                if (have[i * kw + j]) h += (ky ? ky[i] : w[i * kw + j]) * (float)v[i * kw + j];
            s += kx ? kx[j] * h : h;
        }
        return s;
    case FO_CONV:
        for (int i = 0; i < n; i++)
            if (have[i]) s += w[n - 1 - i] * (float)v[i];
        return s;
    case FO_HALF: {
        __fp16 t = (__fp16)start;
        for (int i = 0; i < n; i++)
            if (have[i]) t = (__fp16)(t + (__fp16)((__fp16)w[i] * (__fp16)v[i]));
        return (float)t;
    }
    default:
        for (int i = 0; i < n; i++)
            if (have[i]) s += w[i] * (float)v[i];
        return s;
    }
}
static uint32_t finish(double x, int t, int round) {
    if (t == T_F16 || t == T_F32) return bitsof(x, t);
    double top = t == T_U8 ? 255 : 65535;
    float y = (float)x;
    y = round == FO_RINT ? rintf(y) : round == FO_TRUNC ? truncf(y) : round == FO_CEIL ? ceilf(y) : floorf(y + 0.5f);
    return y >= top ? (uint32_t)top : y > 0 ? (uint32_t)y : 0;
}
static void fltcands(const C *c, int ch, const double *v, const uint8_t *have, const int *ids, int nc, uint32_t *want) {
    const F *f = c->f;
    const P *p = &c->p;
    static float w[KMAX];
    int n = p->kh * p->kw, kc = f->fam == F_FKM ? ch : 0;
    float wt = 0, wi = 0, bias = p->fb[kc];
    for (int i = 0; i < n; i++) {
        w[i] = issep(f) ? p->sy[i / p->kw] * p->sx[i % p->kw] : p->fk[kc][i];
        wt += w[i];
        if (have[i]) wi += w[i];
    }
    const float *kx = issep(f) ? p->sx : NULL, *ky = issep(f) ? p->sy : NULL;
    int tr = (p->fl & kvImageTruncateKernel) && wi != wt && wi != 0;
    float fac = tr ? wt / wi : 1;
    for (int k = 0; k < nc; k++) {
        int id = ids[k], order = id == FO_BIASLAST ? FO_HDR : id <= FO_HALF ? id : FO_HDR;
        float use = id == FO_TRNONE ? 1 : id == FO_TRUSED ? (wi != 0 ? 1 / wi : 1) : fac;
        int first = use == 1 && id != FO_BIASLAST && f->fam != F_SEPS;
        float s = fsum(c, w, kx, ky, v, have, order, first ? bias : 0);
        if (use != 1) s *= use;
        if (f->fam == F_SEPS) s = id == FO_BIASIN ? p->scale * (s + bias) : p->scale * s + bias;
        else if (!first) s += bias;
        want[k] = finish(s, f->dt, id);
    }
}
// runs one case; prints status, hash and the candidate differences. show: also the whole destination as out=
static void creport(C *c, int show) {
    const F *f = c->f;
    R r = crun(c, NULL);
    status(&r);
    uint64_t h = FNV0;
    size_t cmp = hashimg(0, &c->d, &h);
    printf(" compared=%zu", cmp);
    if (cmp) printf(" hash=%016llx", (unsigned long long)h);
    if (show) printimg("out", 0, &c->d);
    if (r.rc || !cmp) return;
    int ids[MAXC], nc = candlist(c, ids);
    const char *names[MAXC];
    for (int k = 0; k < nc; k++) names[k] = isint(f) ? ICN[ids[k]] : FCN[ids[k]];
    memset(ST, 0, sizeof(ST));
    static double v[KMAX];
    static uint8_t have[KMAX];
    for (size_t y = 0; y < c->d.h; y++)
        for (size_t x = 0; x < c->d.w; x++)
            for (int ch = 0; ch < f->nch; ch++) {
                size_t o = eoff(&c->d, x, y, ch);
                if (!ewritten(0, o, c->d.t)) continue;
                double centre;
                int inside = collect(c, x, y, ch, v, have, &centre);
                uint32_t want[MAXC], got = bitsat(OA[0] + o, c->d.t);
                if (!inside && (c->p.fl & kvImageCopyInPlace))
                    for (int k = 0; k < nc; k++) want[k] = bitsof(centre, c->d.t);
                else if (isint(f))
                    intcands(c, ch, v, have, ids, nc, want);
                else
                    fltcands(c, ch, v, have, ids, nc, want);
                for (int k = 0; k < nc; k++) tally(k, got, want[k], c->d.t, x, y, ch);
            }
    summary(names, nc, isfloatdt(f));
}

// ---- convolution groups ----
static D mkd(size_t w, size_t h, int nch, int t) { return (D){ w, h, w * nch * ES[t] + 16, nch, t }; }
static void setup(C *c, const F *f, int k, size_t sw, size_t sh, size_t dw, size_t dh, int img) {
    c->f = f;
    defparams(&c->p, f, k);
    c->s = mkd(sw, sh, f->nch, f->st);
    c->d = mkd(dw, dh, f->nch, f->dt);
    fill(SRC[0], c->s.rb, img, f->st, f->nch, sw, sh, 55);
}
static void head(const F *f, const char *group) {
    printf("%s %s%s", f->name, group, f->comparison ? " case=comparison" : "");
}
static void kdesc(const C *c) {
    const F *f = c->f;
    printf(" k=%s(%ux%u) flags=%x off=%zu,%zu", c->p.kname, c->p.kh, c->p.kw, (unsigned)c->p.fl, c->p.ox, c->p.oy);
    if (f->fam == F_I16 || f->fam == F_I16B) printf(" div=%d", c->p.div[0]);
    if (f->fam == F_I16B) printf(" bias=%d", c->p.ib[0]);
    if (f->fam == F_I16M)
        printf(" divs=%d,%d,%d,%d biases=%d,%d,%d,%d", c->p.div[0], c->p.div[1], c->p.div[2], c->p.div[3], c->p.ib[0],
               c->p.ib[1], c->p.ib[2], c->p.ib[3]);
    if (f->fam == F_FKB || f->fam == F_SEP || f->fam == F_SEPS) printf(" bias=%g", c->p.fb[0]);
    if (f->fam == F_FKM) printf(" biases=%g,%g,%g,%g", c->p.fb[0], c->p.fb[1], c->p.fb[2], c->p.fb[3]);
    if (f->fam == F_SEPS) printf(" scale=%g", c->p.scale);
}

typedef int (*group_fn)(int fi, int i);
static C G;

static int g_data(int fi, int i) {
    static const int SET[][2] = { { I_NOISE, 0 }, { I_NOISE, 1 }, { I_NOISE, 2 }, { I_NOISE, 3 }, { I_NOISE, 4 },
        { I_NOISE, 5 }, { I_NOISE, 6 }, { I_CONST, 1 }, { I_CONST, 3 }, { I_CONST, 5 }, { I_IMPULSE, 1 }, { I_IMPULSE, 2 },
        { I_IMPULSE, 3 }, { I_RAMP, 1 }, { I_RAMP, 2 }, { I_RAMP, 3 }, { I_WIDE, 1 }, { I_WIDE, 3 } };
    const F *f = &FN[fi];
    if (i >= 18) return 0;
    setup(&G, f, SET[i][1], 67, 37, 67, 37, SET[i][0]);
    head(f, "data");
    printf(" img=%s 67x37", INAME[SET[i][0]]);
    kdesc(&G);
    creport(&G, 0);
    printf("\n");
    return 1;
}
// one impulse: every kernel weight shows as one output element
static int g_weights(int fi, int i) {
    const F *f = &FN[fi];
    if (i >= 2) return 0;
    int k = i ? 1 : issized(f) ? 2 : issep(f) ? 3 : 2, img = issized(f) || (issep(f) && !isfloatdt(f)) ? I_IMPULSE : I_ONE;
    setup(&G, f, k, 9, 7, 9, 7, img);
    if (isint(f) && !issized(f))   // divisor 1 and value 1: the output is the weight itself
        for (int c = 0; c < 4; c++) {
            G.p.div[c] = 1, G.p.ib[c] = 0;
            for (int n = 0; n < (int)(G.p.kh * G.p.kw); n++) G.p.ik[c][n] = (int16_t)(n + 1 + 40 * c);
        }
    if (!isint(f) && !issep(f))
        for (int c = 0; c < 4; c++) {
            G.p.fb[c] = 0;
            for (int n = 0; n < (int)(G.p.kh * G.p.kw); n++) G.p.fk[c][n] = (float)(n + 1 + 40 * c) + (f->dt == T_U8 ? 0 : 1.0f / 3);
        }
    head(f, "weights");
    printf(" img=%s 9x7", INAME[img]);
    kdesc(&G);
    creport(&G, 1);
    printf("\n");
    return 1;
}
static int g_params(int fi, int i) {
    static const int DIVS[][2] = { { 1, 0 }, { 16, 0 }, { 7, 0 }, { -4, 0 }, { 0, 0 }, { 45, 0 }, { 7, 896 }, { 16, -300 },
        { -4, 1000 }, { 1, -1000 }, { 2, 1 }, { 16, 8 }, { -7, -5 } };
    static const float BIAS[] = { 0, 128, -0.3f, 0.001f, -1000, 0.5f, 100000 };
    const F *f = &FN[fi];
    int n = isint(f) ? issized(f) ? 0 : 13 : f->fam == F_FK ? 0 : 7;
    if (i >= n) return 0;
    setup(&G, f, 1, 67, 37, 67, 37, I_NOISE);
    if (isint(f))
        for (int c = 0; c < 4; c++) {
            G.p.div[c] = DIVS[(i + c * (f->fam == F_I16M ? 3 : 0)) % 13][0];
            G.p.ib[c] = DIVS[(i + c * (f->fam == F_I16M ? 3 : 0)) % 13][1];
        }
    else {
        for (int c = 0; c < 4; c++) G.p.fb[c] = BIAS[(i + c * (f->fam == F_FKM)) % 7];
        if (f->fam == F_SEPS) {
            static const float SC[] = { 1, 257, 0.5f, -1, 0, 100.3f, 65535 };
            G.p.scale = SC[i];
        }
    }
    head(f, "params");
    printf(" img=noise 67x37");
    kdesc(&G);
    creport(&G, 0);
    printf("\n");
    return 1;
}
// a kernel of a given size, weights 1..n (general), used for kernels larger than the image and for size errors
static void sizedk(P *p, int kh, int kw) {
    p->kh = kh, p->kw = kw;
    snprintf(p->kname, sizeof(p->kname), "%dx%d", kh, kw);
    int sum = 0;
    for (int n = 0; n < kh * kw && n < KMAX; n++) {
        for (int c = 0; c < 4; c++) p->ik[c][n] = (int16_t)(1 + (n + c) % 7), p->fk[c][n] = (1 + (n + c) % 7) / 397.0f;
        sum += 1 + n % 7;
    }
    for (int j = 0; j < 64; j++) p->sx[j] = 1.0f / (kw ? kw : 1) + 0.001f * j, p->sy[j] = 1.0f / (kh ? kh : 1) + 0.002f * j;
    for (int c = 0; c < 4; c++) p->div[c] = sum ? sum : 1;
}
static int g_edge(int fi, int i) {
    static const vImage_Flags MODE[] = { 2, 4, 8, 64 };
    static const struct { int dw, dh, ox, oy, kh, kw; } E[] = { { 6, 5, 0, 0, 3, 3 }, { 6, 5, 0, 0, 3, 5 },
        { 6, 5, 0, 0, 9, 11 }, { 3, 2, 0, 0, 3, 5 }, { 3, 2, 3, 0, 3, 5 }, { 3, 2, 0, 3, 3, 5 }, { 3, 2, 3, 3, 3, 5 },
        { 3, 2, 1, 2, 3, 5 } };
    const F *f = &FN[fi];
    if (i >= 32) return 0;
    int e = i % 8;
    setup(&G, f, 1, 6, 5, E[e].dw, E[e].dh, I_NOISE);
    if (G.p.kh != (uint32_t)E[e].kh || G.p.kw != (uint32_t)E[e].kw) sizedk(&G.p, E[e].kh, E[e].kw);
    G.p.fl = MODE[i / 8], G.p.ox = E[e].ox, G.p.oy = E[e].oy;
    head(f, "edge");
    printf(" img=noise 6x5 dst=%dx%d", E[e].dw, E[e].dh);
    kdesc(&G);
    creport(&G, 1);
    printf("\n");
    return 1;
}
static int g_bigk(int fi, int i) {
    static const vImage_Flags MODE[] = { 2, 4, 8, 64 };
    const F *f = &FN[fi];
    if (i >= 8) return 0;
    size_t w = i < 4 ? 1 : 5, h = i < 4 ? 1 : 3;
    setup(&G, f, 1, w, h, w, h, I_NOISE);
    sizedk(&G.p, i < 4 ? 3 : 31, i < 4 ? 3 : 21);
    G.p.fl = MODE[i % 4];
    head(f, "bigkernel");
    printf(" img=noise %zux%zu", w, h);
    kdesc(&G);
    creport(&G, 1);
    printf("\n");
    return 1;
}
static void cshort(const C *c, void *temp) {
    R r = crun(c, temp);
    status(&r);
    uint64_t h = FNV0;
    size_t n = hashimg(0, &c->d, &h);
    printf(" written=%zu", n);
    if (n) printf(" hash=%016llx", (unsigned long long)h);
}
static int g_ksize(int fi, int i) {
    static const int KS_[][2] = { { 2, 3 }, { 3, 2 }, { 2, 2 }, { 4, 4 }, { 0, 3 }, { 3, 0 }, { 0, 0 }, { 1, 2 } };
    const F *f = &FN[fi];
    if (i >= 8) return 0;
    setup(&G, f, 1, 6, 5, 6, 5, I_NOISE);
    sizedk(&G.p, KS_[i][0], KS_[i][1]);
    head(f, "ksize");
    printf(" kh=%d kw=%d", KS_[i][0], KS_[i][1]);
    cshort(&G, NULL);
    printf("\n");
    return 1;
}
static int g_off(int fi, int i) {
    static const size_t OFF[][2] = { { 3, 3 }, { 4, 0 }, { 0, 4 }, { 4, 4 }, { 6, 0 }, { 0, 5 }, { 100, 0 }, { 0, 100 },
        { SIZE_MAX, 0 }, { 0, SIZE_MAX } };
    const F *f = &FN[fi];
    if (i >= 10) return 0;
    setup(&G, f, 1, 6, 5, 3, 2, I_NOISE);
    G.p.ox = OFF[i][0], G.p.oy = OFF[i][1];
    head(f, "offset");
    printf(" src=6x5 dst=3x2 off=%zu,%zu", G.p.ox, G.p.oy);
    cshort(&G, NULL);
    printf("\n");
    return 1;
}
static const vImage_Flags FLAGS[] = { 0, 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 0x40000000,
    8 | 1, 8 | 16, 8 | 32, 8 | 128, 8 | 256, 8 | 512, 8 | 1024, 8 | 2048, 8 | 4096, 8 | 8192, 8 | 0x40000000, 4 | 1,
    2 | 1, 64 | 1, 8 | 4, 8 | 2, 8 | 64, 4 | 2, 64 | 4 };
#define NFLAGS ((int)(sizeof(FLAGS) / sizeof(FLAGS[0])))
// each flag word against the same call with kvImageEdgeExtend alone (library against library)
static int g_flags(int fi, int i) {
    const F *f = &FN[fi];
    if (i >= NFLAGS) return 0;
    setup(&G, f, 1, 8, 6, 8, 6, I_NOISE);
    R r0 = crun(&G, NULL);
    memcpy(KEEP[0], OA[0], SLOT);
    memcpy(KEEPW[0], WR[0], SLOT);
    G.p.fl = FLAGS[i];
    R r = crun(&G, NULL);
    head(f, "flags");
    printf(" flags=%x base_rc=%zd", (unsigned)FLAGS[i], r0.rc);
    status(&r);
    uint64_t h = FNV0;
    size_t n = hashimg(0, &G.d, &h), bad[4] = { 0 }, both[4] = { 0 }, wr[4] = { 0 }, src[4] = { 0 };
    for (size_t y = 0; y < G.d.h; y++)
        for (size_t x = 0; x < G.d.w; x++)
            for (int c = 0; c < f->nch; c++) {
                size_t o = eoff(&G.d, x, y, c);
                if (!ewritten(0, o, f->dt)) continue;
                wr[c]++;
                src[c] += getv(OA[0] + o, f->dt) == getv(SRC[0] + eoff(&G.s, x, y, c), f->st);
                if (KEEPW[0][o]) both[c]++, bad[c] += !!memcmp(OA[0] + o, KEEP[0] + o, ES[f->dt]);
            }
    if (n) {
        printf(" hash=%016llx", (unsigned long long)h);
        for (int c = 0; c < f->nch; c++)
            printf(" ch%d:written=%zu,equals_src=%zu,compared_vs_base=%zu,differ_vs_base=%zu", c, wr[c], src[c], both[c],
                   bad[c]);
    }
    printf("\n");
    return 1;
}
// the size asked for (only its sign is printed), then exactly that much between guards, against a NULL temp buffer
static int g_temp(int fi, int i) {
    static const struct { int k; size_t w, h; vImage_Flags fl; } T[] = { { 1, 67, 37, 8 }, { 3, 67, 37, 8 },
        { 3, 67, 37, 4 }, { 1, 1, 1, 8 }, { 3, 67, 37, 64 }, { 6, 67, 37, 8 } };
    const F *f = &FN[fi];
    if (i >= 6) return 0;
    setup(&G, f, T[i].k, T[i].w, T[i].h, T[i].w, T[i].h, I_NOISE);
    G.p.fl = T[i].fl | kvImageGetTempBufferSize;
    head(f, "temp");
    printf(" %zux%zu", T[i].w, T[i].h);
    kdesc(&G);
    R q = crun(&G, NULL);
    uint64_t h = FNV0;
    printf(" size_positive=%d", q.rc > 0);
    if (q.rc <= 0) printf(" size_rc=%zd", q.rc);
    printf(" written_after_query=%zu", hashimg(0, &G.d, &h));
    if (q.rc >= 0 && q.rc <= (1 << 23)) {
        G.p.fl = T[i].fl;
        R a = crun(&G, NULL);
        memcpy(KEEP[0], OA[0], SLOT);
        memcpy(KEEPW[0], WR[0], SLOT);
        static uint8_t t[(1 << 23) + 4096] AL;
        memset(t, 0x77, sizeof(t));
        R b = crun(&G, t + 64);
        size_t out = 0, diff = 0, cmp = 0;
        for (size_t p = 0; p < 64; p++) out += t[p] != 0x77;
        for (size_t p = 64 + (size_t)q.rc; p < sizeof(t); p++) out += t[p] != 0x77;
        for (size_t p = 0; p < SLOT; p++)
            if (KEEPW[0][p] && WR[0][p]) cmp++, diff += OA[0][p] != KEEP[0][p];
        printf(" rc_null_temp=%zd rc=%zd temp_bytes_outside=%zu compared=%zu differ_vs_null_temp=%zu", a.rc, b.rc, out,
               cmp, diff);
    } else if (q.rc > 0)
        printf(" temp_not_run=size_above_8MB");
    printf("\n");
    return 1;
}
static int g_geom(int fi, int i) {
    static const char *const PER[] = { "narrower", "shorter", "wider", "taller", "rowBytes-short", "rowBytes0",
        "rowBytes+1" };
    static const char *const ALL[] = { "w0", "h0", "w0h0", "padded" };
    const F *f = &FN[fi];
    if (i >= 18) return 0;
    setup(&G, f, 1, 8, 6, 8, 6, I_NOISE);
    head(f, "geom");
    if (i < 14) {
        D *x = i < 7 ? &G.s : &G.d;
        switch (i % 7) {
        case 0: x->w = 5; break;
        case 1: x->h = 3; break;
        case 2: x->w = 9, x->rb += ES[x->t] * f->nch; break;
        case 3: x->h = 7; break;
        case 4: x->rb = 8 * f->nch * ES[x->t] - 1; break;
        case 5: x->rb = 0; break;
        case 6: x->rb = 8 * f->nch * ES[x->t] + 1; break;
        }
        if (i < 7) fill(SRC[0], G.s.rb, I_NOISE, f->st, f->nch, G.s.w, G.s.h, 55);
        printf(" %s-%s", i < 7 ? "src" : "dst", PER[i % 7]);
    } else {
        if (i == 14 || i == 16) G.s.w = G.d.w = 0;
        if (i == 15 || i == 16) G.s.h = G.d.h = 0;
        if (i == 17) {
            G.s.rb += 32, G.d.rb += 48;
            fill(SRC[0], G.s.rb, I_NOISE, f->st, f->nch, 8, 6, 55);
        }
        printf(" %s", ALL[i - 14]);
    }
    printf(" src=%zux%zu/%zu dst=%zux%zu/%zu", G.s.w, G.s.h, G.s.rb, G.d.w, G.d.h, G.d.rb);
    cshort(&G, NULL);
    printf("\n");
    return 1;
}
// in place against the out-of-place result of the same input (library against library)
static vImage_Error inplace_call(const C *c, size_t rb) {
    vImage_Buffer sb, db;
    const int16_t *kk16[4];
    const float *kkf[4];
    A a = mkargs(c, &sb, &db, kk16, kkf);
    db.data = SRC[0], db.rowBytes = rb;
    fflush(stdout);
    return c->f->call(&a);
}
static int g_inplace(int fi, int i) {
    static const vImage_Flags fl[] = { 8, 8 | 16, 4, 2, 64 };
    const F *f = &FN[fi];
    if (i >= 10) return 0;
    size_t w = i < 5 ? 6 : 67, h = i < 5 ? 5 : 37;
    setup(&G, f, 1, w, h, w, h, I_NOISE);
    G.p.fl = fl[i % 5];
    head(f, "inplace");
    printf(" %zux%zu flags=%x", w, h, (unsigned)G.p.fl);
    R r = crun(&G, NULL);
    memcpy(KEEP[0], OA[0], SLOT);
    memcpy(KEEPW[0], WR[0], SLOT);
    size_t rb = G.d.t == G.s.t ? G.s.rb : G.d.rb;
    vImage_Error rc = inplace_call(&G, rb);
    printf(" outofplace_rc=%zd rc=%zd", r.rc, rc);
    if (!rc) {
        size_t cmp = 0, bad = 0;
        for (size_t y = 0; y < h; y++)
            for (size_t x = 0; x < w * f->nch * ES[f->dt]; x++)
                if (KEEPW[0][y * G.d.rb + x]) cmp++, bad += SRC[0][y * rb + x] != KEEP[0][y * G.d.rb + x];
        printf(" compared_bytes=%zu differ_vs_outofplace=%zu", cmp, bad);
    }
    printf("\n");
    return 1;
}
enum { E_NOEDGE, E_2EDGE, E_FLAG, E_TMP, E_KHEVEN, E_KWEVEN, E_KZERO, E_ROIW, E_ROIH, E_OX, E_OY, E_NSRC, E_NDST,
       E_SDATA, E_DDATA, E_SRB, E_DRB, E_NULLK, E_EMPTY, NE };
static const char *const ENAME[NE] = { "noedge", "twoedges", "unknownflag", "tmpflag", "kheven", "kweven", "kh0", "roiw",
    "roih", "offx", "offy", "nullsrc", "nulldst", "srcdata0", "dstdata0", "shortsrcrb", "shortdstrb", "nullkernel",
    "empty" };
// null pointer injections shared by the order and null groups
enum { N_SRC = 1, N_DST = 2, N_SDATA = 4, N_DDATA = 8, N_KERNEL = 16, N_KY = 32, N_KELEM = 64, N_DIVS = 128,
       N_BIASES = 256, N_BG = 512 };
static vImage_Error nullcall(const C *c, unsigned nulls) {
    vImage_Buffer sb, db;
    const int16_t *kk16[4];
    const float *kkf[4];
    A a = mkargs(c, &sb, &db, kk16, kkf);
    if (nulls & N_SRC) a.s = NULL;
    if (nulls & N_DST) a.d = NULL;
    if (nulls & N_SDATA) sb.data = NULL;
    if (nulls & N_DDATA) db.data = NULL;
    if (nulls & N_KERNEL) a.k16 = NULL, a.kf = NULL, a.kx = NULL, a.kk16 = NULL, a.kkf = NULL;
    if (nulls & N_KY) a.ky = NULL;
    if (nulls & N_KELEM) kk16[2] = NULL, kkf[2] = NULL;
    if (nulls & N_DIVS) a.divs = NULL;
    if (nulls & N_BIASES) a.ibs = NULL, a.fbs = NULL;
    if (nulls & N_BG) a.bg = NULL;
    fflush(stdout);
    return c->f->call(&a);
}
static void inject(C *c, unsigned *nulls, int e) {
    P *p = &c->p;
    switch (e) {
    case E_NOEDGE: p->fl &= ~(vImage_Flags)(2 | 4 | 8 | 64); break;
    case E_2EDGE: p->fl |= kvImageBackgroundColorFill | kvImageEdgeExtend; break;
    case E_FLAG: p->fl |= 0x40000000; break;
    case E_TMP: p->fl |= kvImageGetTempBufferSize; break;
    case E_KHEVEN: p->kh = 2; break;
    case E_KWEVEN: p->kw = 4; break;
    case E_KZERO: p->kh = 0; break;
    case E_ROIW: c->d.w = c->s.w + 1, c->d.rb = c->d.w * c->d.nch * ES[c->d.t] + 16; break;
    case E_ROIH: c->d.h = c->s.h + 1; break;
    case E_OX: p->ox = c->s.w; break;
    case E_OY: p->oy = c->s.h; break;
    case E_NSRC: *nulls |= N_SRC; break;
    case E_NDST: *nulls |= N_DST; break;
    case E_SDATA: *nulls |= N_SDATA; break;
    case E_DDATA: *nulls |= N_DDATA; break;
    case E_SRB: c->s.rb = 3 * c->s.nch * ES[c->s.t] - 1; break;
    case E_DRB: c->d.rb = 2 * c->d.nch * ES[c->d.t] - 1; break;
    case E_NULLK: *nulls |= N_KERNEL; break;
    case E_EMPTY: c->d.w = c->d.h = 0; break;
    }
}
static int g_order(int fi, int i) {
    const F *f = &FN[fi];
    int list[NE], n = 0;
    for (int e = 0; e < NE; e++)
        if (!(issized(f) && e == E_NULLK)) list[n++] = e;
    int a = -1, b = -1;
    if (i < n) a = list[i];
    else if (i < n + n * (n - 1) / 2) {
        int k = i - n;
        for (int x = 0; x < n && a < 0; x++) {
            if (k < n - 1 - x) a = list[x], b = list[x + 1 + k];
            else k -= n - 1 - x;
        }
    } else
        return 0;
    setup(&G, f, 1, 6, 5, 3, 2, I_NOISE);
    unsigned nulls = 0;
    // empty is applied last so that it also clears the size that roi enlarged
    if (a != E_EMPTY) inject(&G, &nulls, a);
    if (b >= 0) inject(&G, &nulls, b);
    if (a == E_EMPTY) inject(&G, &nulls, a);
    printf(" %s%s%s=", ENAME[a], b < 0 ? "" : "+", b < 0 ? "" : ENAME[b]);
    memset(OA[0], 0xAA, SLOT);
    vImage_Error rc = nullcall(&G, nulls);
    size_t wr = 0;
    for (size_t x = 0; x < SLOT; x++) wr += OA[0][x] != 0xAA;
    printf("%zd%s", rc, wr ? "*" : "");
    return 1;
}
static int g_null(int fi, int i) {
    static const struct { const char *name; unsigned bits; } NU[] = { { "src", N_SRC }, { "dst", N_DST },
        { "srcdata", N_SDATA }, { "dstdata", N_DDATA }, { "kernel", N_KERNEL }, { "kernelY", N_KY },
        { "kernel[2]", N_KELEM }, { "divisors", N_DIVS }, { "biases", N_BIASES }, { "background", N_BG },
        { "srcdata+dstdata", N_SDATA | N_DDATA }, { "all", ~0u } };
    const F *f = &FN[fi];
    if (i >= 12) return 0;
    int multi = f->fam == F_I16M || f->fam == F_FKM;
    // background is a pointer only where the pixel is an array
    int skip = (i == 4 && issized(f)) || (i == 5 && !issep(f)) || (i == 6 && !multi) || (i == 7 && f->fam != F_I16M) ||
               (i == 8 && !multi) || (i == 9 && f->nch == 1);
    if (skip) return 1;
    setup(&G, f, 1, 6, 5, 6, 5, I_NOISE);
    G.p.fl = kvImageBackgroundColorFill;
    head(f, "null");
    printf(" %s", NU[i].name);
    unsigned bits = NU[i].bits;
    if (i == 11 && f->nch == 1) bits &= ~(unsigned)N_BG;
    memset(OA[0], 0xAA, SLOT);
    vImage_Error rc = nullcall(&G, bits);
    size_t wr = 0;
    for (size_t x = 0; x < SLOT; x++) wr += OA[0][x] != 0xAA;
    printf(" rc=%zd changed_bytes=%zu\n", rc, wr);
    return 1;
}

// ---- matrix multiply (W14, Transform.h) ----
#define MAXP 256
typedef struct {
    int ns, nd, div, hasPre, hasPost;
    int16_t m[25], pre[5];
    int32_t post[5];
    float fm[25], fpre[5], fpost[5];
    vImage_Flags fl;
} MP;
typedef struct {
    const vImage_Buffer **srcs, **dsts;
    const vImage_Buffer *s, *d;
    uint32_t ns, nd;
    const int16_t *m16, *pre16;
    const int32_t *post32;
    const float *mf, *pref, *postf;
    int32_t div, post1;
    float post1f;
    vImage_Flags f;
} MA;
typedef vImage_Error (*mcall_t)(const MA *);
#define WM(n, ...) static vImage_Error n(const MA *a) { return __VA_ARGS__; }
WM(m1, vImageMatrixMultiply_Planar16S(a->srcs, a->dsts, a->ns, a->nd, a->m16, a->div, a->pre16, a->post32, a->f))
WM(m2, vImageMatrixMultiply_Planar8(a->srcs, a->dsts, a->ns, a->nd, a->m16, a->div, a->pre16, a->post32, a->f))
WM(m3, vImageMatrixMultiply_PlanarF(a->srcs, a->dsts, a->ns, a->nd, a->mf, a->pref, a->postf, a->f))
WM(m4, vImageMatrixMultiply_ARGB8888(a->s, a->d, a->m16, a->div, a->pre16, a->post32, a->f))
WM(m5, vImageMatrixMultiply_ARGBFFFF(a->s, a->d, a->mf, a->pref, a->postf, a->f))
WM(m6, vImageMatrixMultiply_ARGB8888ToPlanar8(a->s, a->d, a->m16, a->div, a->pre16, a->post1, a->f))
WM(m7, vImageMatrixMultiply_ARGBFFFFToPlanarF(a->s, a->d, a->mf, a->pref, a->post1f, a->f))

enum { M_PLANAR, M_ARGB, M_TOPLANAR };
typedef struct { const char *name; mcall_t call; int kind, t; } MF;
static const MF MFN[] = {
    { "MatrixMultiply_Planar16S", m1, M_PLANAR, T_S16 },
    { "MatrixMultiply_Planar8", m2, M_PLANAR, T_U8 },
    { "MatrixMultiply_PlanarF", m3, M_PLANAR, T_F32 },
    { "MatrixMultiply_ARGB8888", m4, M_ARGB, T_U8 },
    { "MatrixMultiply_ARGBFFFF", m5, M_ARGB, T_F32 },
    { "MatrixMultiply_ARGB8888ToPlanar8", m6, M_TOPLANAR, T_U8 },
    { "MatrixMultiply_ARGBFFFFToPlanarF", m7, M_TOPLANAR, T_F32 },
};
#define NMFN ((int)(sizeof(MFN) / sizeof(MFN[0])))
_Static_assert(NMFN == 7, "W14 has 7 functions");

typedef struct {
    const MF *f;
    MP p;
    D s[NPL], d[NPL];
} MC;
static int nsb(const MC *c) { return c->f->kind == M_PLANAR ? (c->p.ns > NPL ? NPL : c->p.ns) : 1; }
static int ndb(const MC *c) { return c->f->kind == M_PLANAR ? (c->p.nd > NPL ? NPL : c->p.nd) : 1; }
typedef struct {
    vImage_Buffer sb[NPL], db[NPL];
    const vImage_Buffer *sp[MAXP], *dp[MAXP];
} Bufs;
static MA margs(const MC *c, Bufs *b) {
    const MP *p = &c->p;
    for (int i = 0; i < NPL; i++) {
        b->sb[i] = (vImage_Buffer){ SRC[i], c->s[i].h, c->s[i].w, c->s[i].rb };
        b->db[i] = (vImage_Buffer){ OA[i], c->d[i].h, c->d[i].w, c->d[i].rb };
    }
    for (int i = 0; i < MAXP; i++) b->sp[i] = &b->sb[i < NPL ? i : 0], b->dp[i] = &b->db[i < NPL ? i : 0];
    return (MA){ .srcs = b->sp, .dsts = b->dp, .s = &b->sb[0], .d = &b->db[0], .ns = p->ns, .nd = p->nd, .m16 = p->m,
        .pre16 = p->hasPre ? p->pre : NULL, .post32 = p->hasPost ? p->post : NULL, .mf = p->fm,
        .pref = p->hasPre ? p->fpre : NULL, .postf = p->hasPost ? p->fpost : NULL, .div = p->div,
        .post1 = p->hasPost ? p->post[0] : 0, .post1f = p->hasPost ? p->fpost[0] : 0, .f = p->fl };
}
static vImage_Error mgo(const void *v) {
    const MC *c = v;
    static Bufs b;
    MA a = margs(c, &b);
    return c->f->call(&a);
}
static R mrun(const MC *c) { return run(mgo, c, nsb(c), ndb(c), c->d); }

static const char *const MKNAME[] = { "identity", "reverse", "mixed", "large", "random", "max" };
static void matrix(MC *c, int k) {
    MP *p = &c->p;
    int ns = p->ns, nd = p->nd, kind = c->f->kind, flt = c->f->t == T_F32;
    seed(900 + k);
    for (int s = 0; s < 5; s++)
        for (int d = 0; d < 5; d++) {
            int i = kind == M_TOPLANAR ? s : s * (nd > 0 ? nd : 1) + d, v;
            if (i >= 25 || (kind == M_TOPLANAR && d)) continue;
            int dd = kind == M_TOPLANAR ? 0 : d;
            if (k == 0) v = s == dd ? p->div : 0;
            else if (k == 1) v = s + dd == (kind == M_TOPLANAR ? ns : nd) - 1 ? p->div : 0;
            else if (k == 2) v = (int)((s * 7 + dd * 3 + 1) % 11) * 19 - 77;
            else if (k == 3) v = 700 + 111 * s - 37 * dd;
            else if (k == 4) v = (int)(rnd() % 601) - 250;
            else v = 32767;
            p->m[i] = (int16_t)v;
            p->fm[i] = k == 0 ? s == dd : k == 1 ? v != 0 : k == 5 ? (i % 2 ? -1.0e7f : 1.0e7f) + 0.1f * i : v / 197.0f;
        }
    for (int i = 0; i < 5; i++) {
        p->pre[i] = (int16_t)(k == 5 ? 32767 : -16 * (i + 1) + (i == 2 ? 200 : 0));
        p->post[i] = k == 5 ? 100000 : 1000 * (i + 1) - 2500 + 3 * i;
        p->fpre[i] = flt ? -0.1f * (i + 1) + (i == 2 ? 1.3f : 0) : 0;
        p->fpost[i] = 0.25f * i - 0.3f;
    }
}
// ns/nd are fixed by the function for the interleaved forms
static void msetup(MC *c, const MF *f, int ns, int nd, int k, int div, size_t w, size_t h, int img) {
    memset(c, 0, sizeof(*c));
    c->f = f;
    if (f->kind != M_PLANAR) ns = 4, nd = f->kind == M_ARGB ? 4 : 1;
    c->p.ns = ns, c->p.nd = nd, c->p.div = div, c->p.hasPre = c->p.hasPost = 1;
    matrix(c, k);
    int sch = f->kind == M_PLANAR ? 1 : 4, dch = f->kind == M_ARGB ? 4 : 1;
    for (int i = 0; i < NPL; i++) {
        c->s[i] = mkd(w, h, sch, f->t), c->d[i] = mkd(w, h, dch, f->t);
        fill(SRC[i], c->s[i].rb, img, f->t, sch, w, h, 55 + 11 * i);
    }
}
static void mhead(const MF *f, const char *group) { printf("%s %s", f->name, group); }
static void mdesc(const MC *c, int k) {
    printf(" matrix=%s planes=%dx%d pre=%s post=%s flags=%x", MKNAME[k], c->p.ns, c->p.nd, c->p.hasPre ? "given" : "null",
           c->p.hasPost ? "given" : "null", (unsigned)c->p.fl);
    if (c->f->t != T_F32) printf(" div=%d", c->p.div);
}

enum { MC_HDR, MC_TRANSPOSED, MC_NULLHALF, MC_ROUND, MC_FLOOR, MC_FLOORHALF, MC_AWAY, MC_EVEN, MC_NOPRE, MC_POSTAFTER,
       MC_WRAP32, MC_CLAMPSYM, MC_N };
static const char *const MCN[MC_N] = { "hdr", "transposed", "nullposthalf", "round", "floor", "floorhalf", "halfaway",
    "halfeven", "nopre", "postafter", "wrap32", "clampsym" };
enum { MF_HDR, MF_DESC, MF_POSTFIRST, MF_DBL, MF_FMA, MF_FMAPOST, MF_PREPOST, MF_TRANSPOSED, MF_N };
static const char *const MFCN[MF_N] = { "hdr", "descending", "postfirst", "double", "fma", "fmapostfirst",
    "preaspost", "transposed" };

static uint32_t mwant(const MC *c, int id, int d, const double *in) {
    const MP *p = &c->p;
    int ns = p->ns, nd = p->nd, t = c->f->t, top = c->f->kind == M_TOPLANAR;
    if (t == T_F32) {
        float post = !p->hasPost ? 0 : p->fpost[top ? 0 : d], pp = post;
        float s = id == MF_POSTFIRST || id == MF_FMAPOST ? post : 0;
        double sd = 0;
        for (int k = 0; k < ns; k++) {
            int i = id == MF_DESC ? ns - 1 - k : k;
            float m = p->fm[top ? i : id == MF_TRANSPOSED ? d * ns + i : i * nd + d];
            float pre = p->hasPre ? p->fpre[i] : 0, x = (float)in[i];
            if (id == MF_PREPOST) s += x * m, pp += pre * m;
            else if (id == MF_FMA || id == MF_FMAPOST) s = fmaf(x + pre, m, s);
            else if (id == MF_DBL) sd += ((double)x + pre) * m;
            else s += (x + pre) * m;
        }
        if (id == MF_DBL) return bitsof((float)(sd + post), T_F32);
        if (id == MF_PREPOST) return bitsof(s + pp, T_F32);
        if (id != MF_POSTFIRST && id != MF_FMAPOST) s += post;
        return bitsof(s, T_F32);
    }
    int64_t s = 0, div = p->div ? p->div : 1, post = !p->hasPost ? 0 : p->post[top ? 0 : d], q;
    for (int i = 0; i < ns; i++) {
        int m = p->m[top ? i : id == MC_TRANSPOSED ? d * ns + i : i * nd + d];
        int pre = p->hasPre && id != MC_NOPRE ? p->pre[i] : 0;
        s += ((int64_t)in[i] + pre) * m;
    }
    if (id == MC_POSTAFTER) q = s / div + post;
    else {
        s += post;
        if (id == MC_NULLHALF && !p->hasPost) s += div / 2;
        if (id == MC_WRAP32) s = (int32_t)(uint32_t)(uint64_t)s;
        q = id == MC_ROUND ? (s + div / 2) / div : id == MC_FLOOR ? fdiv(s, div) : id == MC_FLOORHALF ? fdiv(s + div / 2, div)
          : id == MC_AWAY ? hdiv(s, div, 0) : id == MC_EVEN ? hdiv(s, div, 1) : s / div;
    }
    if (t == T_U8) return (uint32_t)clampi(q, 0, 255);
    return (uint32_t)(uint16_t)clampi(q, id == MC_CLAMPSYM ? -32767 : -32768, 32767);
}
static void mreport(MC *c, int show) {
    R r = mrun(c);
    status(&r);
    int nd = ndb(c), flt = c->f->t == T_F32;
    uint64_t h = FNV0;
    size_t cmp = 0;
    for (int j = 0; j < nd; j++) cmp += hashimg(j, &c->d[j], &h);
    printf(" compared=%zu", cmp);
    if (cmp) printf(" hash=%016llx", (unsigned long long)h);
    if (show)
        for (int j = 0; j < nd; j++) {
            char key[8];
            snprintf(key, sizeof(key), "out%d", j);
            printimg(key, j, &c->d[j]);
        }
    if (r.rc || !cmp || c->p.ns > NPL || c->p.nd > NPL) return;
    int ids[MAXC], nc = 0;
    const char *names[MAXC];
    for (int k = 0; k < (flt ? MF_N : MC_N); k++) {
        if (!flt && k == MC_CLAMPSYM && c->f->t != T_S16) continue;
        if (c->f->kind == M_TOPLANAR && k == (flt ? MF_TRANSPOSED : MC_TRANSPOSED)) continue;
        ids[nc] = k, names[nc++] = flt ? MFCN[k] : MCN[k];
    }
    memset(ST, 0, sizeof(ST));
    for (int j = 0; j < nd; j++)
        for (size_t y = 0; y < c->d[j].h; y++)
            for (size_t x = 0; x < c->d[j].w; x++)
                for (int ch = 0; ch < c->d[j].nch; ch++) {
                    size_t o = eoff(&c->d[j], x, y, ch);
                    if (!ewritten(j, o, c->d[j].t)) continue;
                    double in[5];
                    for (int i = 0; i < c->p.ns; i++)
                        in[i] = c->f->kind == M_PLANAR ? getv(SRC[i] + eoff(&c->s[i], x, y, 0), c->f->t)
                                                       : getv(SRC[0] + eoff(&c->s[0], x, y, i), c->f->t);
                    int plane = c->f->kind == M_ARGB ? ch : j;
                    uint32_t got = bitsat(OA[j] + o, c->d[j].t);
                    // the channel field of first_*= is the destination plane or channel
                    for (int k = 0; k < nc; k++) tally(k, got, mwant(c, ids[k], plane, in), c->d[j].t, x, y, plane);
                }
    summary(names, nc, flt);
}

static MC M;
static int g_mdata(int fi, int i) {
    static const int IMG[] = { I_NOISE, I_RAMP, I_CONST, I_IMPULSE, I_WIDE };
    const MF *f = &MFN[fi];
    if (i >= 26) return 0;
    int k = i < 25 ? i % 5 : 5, img = i < 25 ? IMG[i / 5] : I_WIDE;
    msetup(&M, f, 4, 4, k, 256, 67, 37, img);
    mhead(f, "data");
    printf(" img=%s 67x37", INAME[img]);
    mdesc(&M, k);
    mreport(&M, 0);
    printf("\n");
    return 1;
}
// every plane count and every combination of NULL and given biases
static int g_mplanes(int fi, int i) {
    const MF *f = &MFN[fi];
    int counts = f->kind == M_PLANAR ? 16 : 1;
    if (i >= 4 * counts) return 0;
    int c = i / 4;
    msetup(&M, f, f->kind == M_PLANAR ? 1 + c / 4 : 4, 1 + c % 4, 2, 16, 67, 37, I_NOISE);
    M.p.hasPre = i & 1, M.p.hasPost = !!(i & 2);
    mhead(f, "planes");
    printf(" img=noise 67x37");
    mdesc(&M, 2);
    mreport(&M, 0);
    printf("\n");
    return 1;
}
static int g_mdiv(int fi, int i) {
    static const int DIV[] = { 1, 16, 256, 7, -4, 0, -1, 2, 1 << 20 };
    const MF *f = &MFN[fi];
    if (f->t == T_F32 || i >= 18) return 0;
    msetup(&M, f, 3, 3, i < 9 ? 4 : 2, DIV[i % 9], 67, 37, I_NOISE);
    M.p.hasPost = i % 2, M.p.hasPre = i < 9;
    mhead(f, "divisor");
    printf(" img=noise 67x37");
    mdesc(&M, i < 9 ? 4 : 2);
    mreport(&M, 0);
    printf("\n");
    return 1;
}
// small images printed in full: unit matrix positions show the matrix layout
static int g_mshow(int fi, int i) {
    const MF *f = &MFN[fi];
    if (i >= 4) return 0;
    msetup(&M, f, i < 2 ? 3 : 2, i < 2 ? 2 : 3, 2, 1, 5, 2, i % 2 ? I_NOISE : I_CONST);
    for (int n = 0; n < 25; n++) M.p.m[n] = (int16_t)(n < 16 ? n % 7 - 2 : 1), M.p.fm[n] = M.p.m[n];
    M.p.hasPre = M.p.hasPost = 0;
    mhead(f, "show");
    printf(" img=%s 5x2 weights=(index%%7)-2", INAME[i % 2 ? I_NOISE : I_CONST]);
    mdesc(&M, 2);
    mreport(&M, 1);
    printf("\n");
    return 1;
}
static void mshort(const MC *c) {
    R r = mrun(c);
    status(&r);
    uint64_t h = FNV0;
    size_t n = 0;
    for (int j = 0; j < ndb(c); j++) n += hashimg(j, &c->d[j], &h);
    printf(" written=%zu", n);
    if (n) printf(" hash=%016llx", (unsigned long long)h);
}
static int g_mcount(int fi, int i) {
    static const int CNT[][2] = { { 5, 5 }, { 0, 3 }, { 3, 0 }, { 0, 0 }, { 256, 1 }, { 1, 256 }, { 255, 1 }, { 1, 255 } };
    const MF *f = &MFN[fi];
    if (f->kind != M_PLANAR || i >= 8) return 0;
    msetup(&M, f, 3, 3, 2, 16, 6, 5, I_NOISE);
    M.p.ns = CNT[i][0], M.p.nd = CNT[i][1];
    mhead(f, "planecount");
    printf(" planes=%dx%d", M.p.ns, M.p.nd);
    if (M.p.ns > 5 || M.p.nd > 5) {
        // matrix and bias arrays of the full length; all destinations alias the first buffers
        static int16_t bm[512], bpre[256];
        static int32_t bpost[256];
        static float bfm[512], bfpre[256], bfpost[256];
        static Bufs b;
        MA a = margs(&M, &b);
        a.m16 = bm, a.pre16 = bpre, a.post32 = bpost, a.mf = bfm, a.pref = bfpre, a.postf = bfpost;
        fflush(stdout);
        printf(" rc=%zd", f->call(&a));
    } else
        mshort(&M);
    printf("\n");
    return 1;
}
static int g_mgeom(int fi, int i) {
    static const char *const PER[] = { "narrower", "shorter", "wider", "taller", "rowBytes-short", "rowBytes0",
        "rowBytes+1" };
    static const char *const ALL[] = { "w0", "h0", "w0h0", "padded" };
    static const int WHICH[] = { 0, 1, 2, 3 };   // first source, second source, first destination, second destination
    const MF *f = &MFN[fi];
    if (i >= 32) return 0;
    msetup(&M, f, 3, 3, 2, 16, 8, 6, I_NOISE);
    mhead(f, "geom");
    if (i < 28) {
        int b = WHICH[i / 7], idx = b % 2;
        if (f->kind != M_PLANAR && idx) return 1;
        D *x = b < 2 ? &M.s[idx] : &M.d[idx];
        int el = x->nch * ES[x->t];
        switch (i % 7) {
        case 0: x->w = 5; break;
        case 1: x->h = 3; break;
        case 2: x->w = 9, x->rb += el; break;
        case 3: x->h = 7; break;
        case 4: x->rb = 8 * el - 1; break;
        case 5: x->rb = 0; break;
        case 6: x->rb = 8 * el + 1; break;
        }
        if (b < 2) fill(SRC[idx], x->rb, I_NOISE, f->t, x->nch, x->w, x->h, 55 + 11 * idx);
        printf(" %s%d-%s %zux%zu/%zu", b < 2 ? "src" : "dst", idx, PER[i % 7], x->w, x->h, x->rb);
    } else {
        int what = i - 28;
        for (int n = 0; n < NPL; n++) {
            if (what == 0 || what == 2) M.s[n].w = M.d[n].w = 0;
            if (what == 1 || what == 2) M.s[n].h = M.d[n].h = 0;
            if (what == 3) {
                M.s[n].rb += 8 * ES[f->t] * n, M.d[n].rb += 4 * ES[f->t] * (n + 1);
                fill(SRC[n], M.s[n].rb, I_NOISE, f->t, M.s[n].nch, 8, 6, 55 + 11 * n);
            }
        }
        printf(" %s", ALL[what]);
    }
    mshort(&M);
    printf("\n");
    return 1;
}
static int g_mflags(int fi, int i) {
    static const vImage_Flags fl[] = { 0, 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 0x40000000,
        16 | 128, 128 | 0x40000000 };
    const MF *f = &MFN[fi];
    if (i >= 18) return 0;
    msetup(&M, f, 3, 3, 2, 16, 6, 5, I_NOISE);
    R r0 = mrun(&M);
    uint64_t h0 = FNV0;
    for (int j = 0; j < ndb(&M); j++) hashimg(j, &M.d[j], &h0);
    M.p.fl = fl[i];
    mhead(f, "flags");
    printf(" flags=%x base_rc=%zd", (unsigned)fl[i], r0.rc);
    R r = mrun(&M);
    status(&r);
    uint64_t h = FNV0;
    size_t n = 0;
    for (int j = 0; j < ndb(&M); j++) n += hashimg(j, &M.d[j], &h);
    printf(" written=%zu", n);
    if (n) printf(" hash=%016llx same_as_base=%d", (unsigned long long)h, h == h0);
    printf("\n");
    return 1;
}
// destination j uses the memory of source (j + shift); compared with the out-of-place result of the same input
static int g_minplace(int fi, int i) {
    const MF *f = &MFN[fi];
    if (i >= 6) return 0;
    int shift = i % 3 == 2 ? 1 : 0;
    size_t w = i < 3 ? 67 : 1024, h = i < 3 ? 37 : 16;
    msetup(&M, f, 3, 3, 2, 16, w, h, I_NOISE);
    M.p.fl = i % 3 == 1 ? 0 : kvImageDoNotTile;
    mhead(f, "inplace");
    printf(" %zux%zu flags=%x shift=%d", w, h, (unsigned)M.p.fl, shift);
    R r = mrun(&M);
    int nd = ndb(&M), ns = nsb(&M);
    for (int j = 0; j < nd; j++) memcpy(KEEP[j], OA[j], SLOT), memcpy(KEEPW[j], WR[j], SLOT);
    static Bufs b;
    MA a = margs(&M, &b);
    for (int j = 0; j < nd; j++) b.db[j].data = SRC[(j + shift) % ns], b.db[j].rowBytes = M.s[(j + shift) % ns].rb;
    fflush(stdout);
    vImage_Error rc = f->call(&a);
    printf(" outofplace_rc=%zd rc=%zd", r.rc, rc);
    if (!rc)
        for (int j = 0; j < nd; j++) {
            int s = (j + shift) % ns;
            size_t cmp = 0, bad = 0;
            for (size_t y = 0; y < h; y++)
                for (size_t x = 0; x < w * M.d[j].nch * ES[f->t]; x++)
                    if (KEEPW[j][y * M.d[j].rb + x]) cmp++, bad += SRC[s][y * M.s[s].rb + x] != KEEP[j][y * M.d[j].rb + x];
            printf(" d%d:compared_bytes=%zu,differ_vs_outofplace=%zu", j, cmp, bad);
        }
    printf("\n");
    return 1;
}
enum { ME_FLAG, ME_TMP, ME_EMPTY, ME_ROIW, ME_ROIH, ME_MISMATCH, ME_NS0, ME_ND0, ME_DIV0, ME_NSRC, ME_NDST, ME_SDATA,
       ME_DDATA, ME_SRB, ME_DRB, ME_NULLM, MNE };
static const char *const MENAME[MNE] = { "unknownflag", "tmpflag", "empty", "roiw", "roih", "dstmismatch", "ns0", "nd0",
    "div0", "nullsrc", "nulldst", "srcdata0", "dstdata0", "shortsrcrb", "shortdstrb", "nullmatrix" };
enum { MN_SRCS = 1, MN_DSTS = 2, MN_SELEM = 4, MN_DELEM = 8, MN_SDATA = 16, MN_DDATA = 32, MN_MATRIX = 64,
       MN_PRE = 128, MN_POST = 256 };
static vImage_Error mnullcall(const MC *c, unsigned nulls) {
    static Bufs b;
    MA a = margs(c, &b);
    if (nulls & MN_SRCS) a.srcs = NULL, a.s = c->f->kind == M_PLANAR ? a.s : NULL;
    if (nulls & MN_DSTS) a.dsts = NULL, a.d = c->f->kind == M_PLANAR ? a.d : NULL;
    if (nulls & MN_SELEM) b.sp[1] = NULL;
    if (nulls & MN_DELEM) b.dp[1] = NULL;
    if (nulls & MN_SDATA) b.sb[0].data = NULL;
    if (nulls & MN_DDATA) b.db[0].data = NULL;
    if (nulls & MN_MATRIX) a.m16 = NULL, a.mf = NULL;
    if (nulls & MN_PRE) a.pre16 = NULL, a.pref = NULL;
    if (nulls & MN_POST) a.post32 = NULL, a.postf = NULL;
    fflush(stdout);
    return c->f->call(&a);
}
static size_t mchanged(const MC *c) {
    size_t n = 0;
    for (int j = 0; j < ndb(c); j++)
        for (size_t x = 0; x < SLOT; x++) n += OA[j][x] != 0xAA;
    return n;
}
static int g_morder(int fi, int i) {
    const MF *f = &MFN[fi];
    int list[MNE], n = 0;
    for (int e = 0; e < MNE; e++) {
        if (f->kind != M_PLANAR && (e == ME_MISMATCH || e == ME_NS0 || e == ME_ND0)) continue;
        if (f->t == T_F32 && e == ME_DIV0) continue;
        list[n++] = e;
    }
    int a = -1, b = -1;
    if (i < n) a = list[i];
    else if (i < n + n * (n - 1) / 2) {
        int k = i - n;
        for (int x = 0; x < n && a < 0; x++) {
            if (k < n - 1 - x) a = list[x], b = list[x + 1 + k];
            else k -= n - 1 - x;
        }
    } else
        return 0;
    msetup(&M, f, 3, 3, 2, 16, 3, 2, I_NOISE);
    for (int j = 0; j < NPL; j++) M.s[j].w = 6, M.s[j].h = 5, M.s[j].rb = 6 * M.s[j].nch * ES[f->t] + 16;
    unsigned nulls = 0;
    int e[2] = { a, b };
    if (a == ME_EMPTY) e[0] = b, e[1] = a;   // empty is applied last
    for (int k = 0; k < 2; k++)
        switch (e[k]) {
        case ME_FLAG: M.p.fl |= 0x40000000; break;
        case ME_TMP: M.p.fl |= kvImageGetTempBufferSize; break;
        case ME_EMPTY:
            for (int j = 0; j < NPL; j++) M.d[j].w = M.d[j].h = 0;
            break;
        case ME_ROIW:
            for (int j = 0; j < NPL; j++) M.d[j].w = 7, M.d[j].rb = 7 * M.d[j].nch * ES[f->t] + 16;
            break;
        case ME_ROIH:
            for (int j = 0; j < NPL; j++) M.d[j].h = 6;
            break;
        case ME_MISMATCH: M.d[1].w += 1; break;
        case ME_NS0: M.p.ns = 0; break;
        case ME_ND0: M.p.nd = 0; break;
        case ME_DIV0: M.p.div = 0; break;
        case ME_NSRC: nulls |= MN_SRCS; break;
        case ME_NDST: nulls |= MN_DSTS; break;
        case ME_SDATA: nulls |= MN_SDATA; break;
        case ME_DDATA: nulls |= MN_DDATA; break;
        case ME_SRB: M.s[0].rb = 3 * M.s[0].nch * ES[f->t] - 1; break;
        case ME_DRB: M.d[0].rb = 2 * M.d[0].nch * ES[f->t] - 1; break;
        case ME_NULLM: nulls |= MN_MATRIX; break;
        }
    printf(" %s%s%s=", MENAME[a], b < 0 ? "" : "+", b < 0 ? "" : MENAME[b]);
    for (int j = 0; j < NPL; j++) memset(OA[j], 0xAA, SLOT);
    vImage_Error rc = mnullcall(&M, nulls);
    printf("%zd%s", rc, mchanged(&M) ? "*" : "");
    return 1;
}
static int g_mnull(int fi, int i) {
    static const struct { const char *name; unsigned bits; int planar; } NU[] = { { "srcs", MN_SRCS, 0 },
        { "dsts", MN_DSTS, 0 }, { "srcs[1]", MN_SELEM, 1 }, { "dsts[1]", MN_DELEM, 1 }, { "srcdata", MN_SDATA, 0 },
        { "dstdata", MN_DDATA, 0 }, { "matrix", MN_MATRIX, 0 }, { "pre", MN_PRE, 0 }, { "post", MN_POST, 0 },
        { "all", ~0u, 0 } };
    const MF *f = &MFN[fi];
    if (i >= 10) return 0;
    if (NU[i].planar && f->kind != M_PLANAR) return 1;
    msetup(&M, f, 3, 3, 2, 16, 6, 5, I_NOISE);
    mhead(f, "null");
    printf(" %s", NU[i].name);
    for (int j = 0; j < NPL; j++) memset(OA[j], 0xAA, SLOT);
    vImage_Error rc = mnullcall(&M, NU[i].bits);
    printf(" rc=%zd changed_bytes=%zu\n", rc, mchanged(&M));
    return 1;
}

// ---- runner: the cases run in a child; after a crash a new child goes on with the next case ----
typedef struct { const char *name; group_fn fn; int oneline; } Group;
static const Group CG[] = { { "data", g_data, 0 }, { "weights", g_weights, 0 }, { "params", g_params, 0 },
    { "edge", g_edge, 0 }, { "bigkernel", g_bigk, 0 }, { "ksize", g_ksize, 0 }, { "offset", g_off, 0 },
    { "flags", g_flags, 0 }, { "temp", g_temp, 0 }, { "geom", g_geom, 0 }, { "inplace", g_inplace, 0 },
    { "order", g_order, 1 }, { "null", g_null, 0 } };
static const Group MG[] = { { "data", g_mdata, 0 }, { "planes", g_mplanes, 0 }, { "divisor", g_mdiv, 0 },
    { "show", g_mshow, 0 }, { "planecount", g_mcount, 0 }, { "geom", g_mgeom, 0 }, { "flags", g_mflags, 0 },
    { "inplace", g_minplace, 0 }, { "order", g_morder, 1 }, { "null", g_mnull, 0 } };
static volatile int *next;
static int crashes;
static int run_group(const Group *g, int fi, const char *fname) {
    *next = 0;
    for (;;) {
        fflush(stdout);
        pid_t p = fork();
        if (p < 0) { printf("FORK failed\n"); return 0; }
        if (p == 0) {
            alarm(60);
            if (g->oneline) printf("%s %s", fname, g->name);
            for (int i = *next;; i++) {
                *next = i;
                if (!g->fn(fi, i)) break;
                fflush(stdout);
            }
            if (g->oneline) printf("\n");
            fflush(stdout);
            *next = -1;
            _exit(0);
        }
        int st;
        if (waitpid(p, &st, 0) != p) { printf("WAIT failed\n"); return 0; }
        if (*next == -1) return 1;
        printf(" CRASH case=%d %s=%d group=%s function=%s\n", *next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st), g->name, fname);
        if (++crashes > 6000) { printf("too many crashes\n"); return 0; }
        *next += 1;
    }
}

int main(void) {
    struct rlimit nocore = { 0, 0 };
    setrlimit(RLIMIT_CORE, &nocore);
    next = mmap(NULL, sizeof(*next), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANON, -1, 0);
    if (next == MAP_FAILED) { printf("mmap failed\n"); return 1; }
    int ok = 1;
    for (int i = 0; i < NFN && ok; i++)
        for (size_t g = 0; g < sizeof(CG) / sizeof(CG[0]) && ok; g++) ok = run_group(&CG[g], i, FN[i].name);
    for (int i = 0; i < NMFN && ok; i++)
        for (size_t g = 0; g < sizeof(MG) / sizeof(MG[0]) && ok; g++) ok = run_group(&MG[g], i, MFN[i].name);
    printf("XM2-55 %s functions=%d crashes=%d\n", ok ? "done" : "stopped", NFN + NMFN, crashes);
    return !ok;
}
