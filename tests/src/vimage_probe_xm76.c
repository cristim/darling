// CFLAGS: -w -framework Accelerate
// XM2-76: typed shears and rotations of vImage. shear: 52 functions, scale, slope, translation and edge flags. offs: region
// offsets with a slope. kern: filters made from our own tent kernel. rot: vImageRotate_*. rotaff: the affine warp with the
// same rotation about the centres, to compare. errs: argument checks. The functions are looked up by their exported names;
// declarations follow developer.apple.com/documentation/accelerate. A function that is absent prints rc=absent.
//
// Line format: "XM76 <group> #<case> key=value ... rc=N rows=R", then R lines "XM76 <group> #<case> row=Y v=hex", then
// "XM76 <group> end cases=N crashes=M".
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
        printf("XM76 %s #%d row=%zu v=", g, i, y);
        for (size_t x = 0; x < n; x++) {
            uint32_t v = 0;
            memcpy(&v, (const uint8_t *)d->data + y * d->rowBytes + x * EL[t], EL[t]);
            printf("%0*x", EL[t] * 2, v);
        }
        printf("\n");
    }
}

typedef const vImage_Buffer *Buf;
typedef struct { const char *name; int t, ch, dbl; } Kind;   // dbl: there is a D form too
static const Kind K[15] = {
    { "PlanarF", T_F32, 1, 1 }, { "Planar8", T_U8, 1, 1 }, { "Planar16F", T_F16, 1, 1 }, { "ARGB8888", T_U8, 4, 1 },
    { "ARGBFFFF", T_F32, 4, 1 }, { "ARGB16U", T_U16, 4, 1 }, { "ARGB16S", T_S16, 4, 1 }, { "ARGB16F", T_F16, 4, 1 },
    { "CbCr16F", T_F16, 2, 1 }, { "CbCr16U", T_U16, 2, 1 }, { "CbCr16S", T_S16, 2, 1 }, { "CbCr8", T_U8, 2, 0 },
    { "Planar16U", T_U16, 1, 0 }, { "Planar16S", T_S16, 1, 0 }, { "XRGB2101010W", T_X10, 1, 0 } };
#define NSH 52                                          // 15 float and 11 double forms, horizontal and vertical
static const int ROT[9] = { 0, 1, 2, 3, 4, 5, 6, 7, 8 };   // kinds that vImageRotate_ and vImageAffineWarp_ have
static const uint8_t B8[4] = { 11, 22, 33, 44 };
static const uint16_t BU[4] = { 1111, 2222, 3333, 4444 }, BH[4] = { 0x3000, 0x3400, 0x3600, 0x3800 };
static const int16_t BS[4] = { -1111, 2222, -3333, 4444 };
static const float BF[4] = { 0.125f, 0.25f, 0.375f, 0.5f };
static const void *bg_of(int t) { return t == T_F32 ? (const void *)BF : t == T_U8 ? B8 : t == T_S16 ? (const void *)BS : t == T_F16 ? BH : BU; }

// one call with the background passed as this kind declares it: by value for one channel, else a pointer
#define PASS(HEADT, HEADV) \
    if (k->ch > 1) return ((vImage_Error (*)(HEADT, const void *, vImage_Flags))fn) (HEADV, bg, fl); \
    if (k->t == T_F32) return ((vImage_Error (*)(HEADT, float, vImage_Flags))fn) (HEADV, BF[0], fl); \
    if (k->t == T_U8) return ((vImage_Error (*)(HEADT, uint8_t, vImage_Flags))fn) (HEADV, B8[0], fl); \
    if (k->t == T_S16) return ((vImage_Error (*)(HEADT, int16_t, vImage_Flags))fn) (HEADV, BS[0], fl); \
    if (k->t == T_X10) return ((vImage_Error (*)(HEADT, uint32_t, vImage_Flags))fn) (HEADV, 0x12345678u, fl); \
    return ((vImage_Error (*)(HEADT, uint16_t, vImage_Flags))fn) (HEADV, k->t == T_F16 ? BH[0] : BU[0], fl);
#define COMMA ,
static vImage_Error shear_f(void *fn, const Kind *k, Buf s, Buf d, size_t ox, size_t oy, float tr, float sl, ResamplingFilter f, const void *bg, vImage_Flags fl) {
    PASS(Buf COMMA Buf COMMA size_t COMMA size_t COMMA float COMMA float COMMA ResamplingFilter, s COMMA d COMMA ox COMMA oy COMMA tr COMMA sl COMMA f)
}
static vImage_Error shear_d(void *fn, const Kind *k, Buf s, Buf d, size_t ox, size_t oy, double tr, double sl, ResamplingFilter f, const void *bg, vImage_Flags fl) {
    PASS(Buf COMMA Buf COMMA size_t COMMA size_t COMMA double COMMA double COMMA ResamplingFilter, s COMMA d COMMA ox COMMA oy COMMA tr COMMA sl COMMA f)
}
static vImage_Error rotate(void *fn, const Kind *k, Buf s, Buf d, float angle, const void *bg, vImage_Flags fl) {
    PASS(Buf COMMA Buf COMMA void * COMMA float, s COMMA d COMMA NULL COMMA angle)
}
static vImage_Error affine(void *fn, const Kind *k, Buf s, Buf d, const vImage_AffineTransform *m, const void *bg, vImage_Flags fl) {
    PASS(Buf COMMA Buf COMMA void * COMMA const vImage_AffineTransform *, s COMMA d COMMA NULL COMMA m)
}
static char NAME[96];
static void *find(const char *stem, const char *kind) {
    snprintf(NAME, sizeof(NAME), "%s_%s", stem, kind);
    return dlsym(RTLD_DEFAULT, NAME);
}
typedef struct { void *fn; const Kind *k; int vert, dbl; } Shear;
static Shear shear_at(int n) {   // n in [0, 52)
    int vert = n % 2, j = n / 2, dbl = j >= 15;
    const Kind *k = &K[dbl ? j - 15 : j];
    static const char *const STEM[2][2] = { { "vImageHorizontalShear", "vImageVerticalShear" }, { "vImageHorizontalShearD", "vImageVerticalShearD" } };
    return (Shear){ find(STEM[dbl][vert], k->name), k, vert, dbl };
}
static vImage_Error shear(const Shear *h, Buf s, Buf d, size_t ox, size_t oy, double tr, double sl, ResamplingFilter f, const void *bg, vImage_Flags fl) {
    return h->dbl ? shear_d(h->fn, h->k, s, d, ox, oy, tr, sl, f, bg, fl) : shear_f(h->fn, h->k, s, d, ox, oy, (float)tr, (float)sl, f, bg, fl);
}
static vImage_Buffer image(uint8_t *mem, const Kind *k, int w, int h, int random) {
    vImage_Buffer b = mk(mem, EL[k->t] * k->ch, w, h);
    if (random) lcg_state = 19, fill_random(&b, k->t, (size_t)w * k->ch);
    else memset(b.data, 0xA5, b.height * b.rowBytes);
    return b;
}
static void result(const char *g, int i, vImage_Error rc, const vImage_Buffer *d, const Kind *k) {
    printf(" rc=%zd", rc);
    if (rc) printf(" rows=0\n");
    else rows(g, i, d, k->t, d->width * k->ch);
}
static void intro(const char *g, int i, const vImage_Buffer *s, const vImage_Buffer *d) {
    printf("XM76 %s #%d fn=%s src=%zux%zu dst=%zux%zu", g, i, NAME, (size_t)s->width, (size_t)s->height, (size_t)d->width, (size_t)d->height);
}
#define BGF kvImageBackgroundColorFill
#define EXT kvImageEdgeExtend
#define HQF kvImageHighQualityResampling
static const struct { float scale; double slope, tr; vImage_Flags fl; } SV[8] = {   // scale 0: a NULL filter
    { 1, 0, 0, BGF }, { 1, 0.25, 0.3, BGF }, { 1, 0.25, 0.3, EXT }, { 1, 0.25, 0.3, 0 }, { 0.7f, -0.4, 1.6, BGF | HQF },
    { 1.4f, 0, -2.25, EXT }, { 1, 0.25, 0.3, BGF | EXT }, { 0, 0.25, 0.3, BGF } };
static int g_shear(int i) {
    if (i >= NSH * 8) return 0;
    Shear h = shear_at(i / 8);
    int v = i % 8;   // v 0: the identity between equal sizes, with a NaN in float and half images: a copy or a filter?
    vImage_Buffer s = image(SMEM, h.k, 17, 13, 1), d = image(DMEM, h.k, v ? h.vert ? 15 : 19 : 17, v ? h.vert ? 16 : 11 : 13, 0);
    if (!v && (h.k->t == T_F32 || h.k->t == T_F16)) put(&s, h.k->t, 8 * h.k->ch, 6, h.k->t == T_F16 ? 0x7e00 : NAN);
    intro("shear", i, &s, &d);
    printf(" scale=%.9g slope=%g tr=%g flags=%x", SV[v].scale, SV[v].slope, SV[v].tr, (unsigned)SV[v].fl);
    if (!h.fn) { printf(" rc=absent rows=0\n"); return 1; }
    ResamplingFilter f = SV[v].scale ? vImageNewResamplingFilter(SV[v].scale, SV[v].fl & HQF) : NULL;
    if (SV[v].scale && !f) { printf(" rc=nofilter rows=0\n"); return 1; }
    fflush(stdout);
    result("shear", i, shear(&h, &s, &d, 0, 0, SV[v].tr, SV[v].slope, f, bg_of(h.k->t), SV[v].fl | kvImageDoNotTile), &d, h.k);
    if (f) vImageDestroyResamplingFilter(f);
    return 1;
}
static int g_offs(int i) {   // PlanarF and ARGB8888, both axes, float and D
    static const int O[6][2] = { { 1, 0 }, { 0, 1 }, { 3, 2 }, { 5, 0 }, { 0, 4 }, { 6, 5 } };
    static const int F[8] = { 0, 1, 6, 7, 30, 31, 36, 37 };
    if (i >= 8 * 6 * 2) return 0;
    Shear h = shear_at(F[i / 12]);
    const int *o = O[i / 2 % 6];
    double slope = i % 2 ? 0.3 : 0;
    vImage_Buffer s = image(SMEM, h.k, 17, 13, 1), d = image(DMEM, h.k, 9, 7, 0);
    intro("offs", i, &s, &d);
    printf(" ox=%d oy=%d slope=%g", o[0], o[1], slope);
    if (!h.fn) { printf(" rc=absent rows=0\n"); return 1; }
    ResamplingFilter f = vImageNewResamplingFilter(1, 0);
    fflush(stdout);
    result("offs", i, shear(&h, &s, &d, o[0], o[1], 0.3, slope, f, bg_of(h.k->t), BGF | kvImageDoNotTile), &d, h.k);
    vImageDestroyResamplingFilter(f);
    return 1;
}
static void tent(const float *x, float *y, unsigned long n, void *u) {
    for (unsigned long i = 0; i < n; i++) y[i] = fabsf(x[i]) < 1 ? 1 - fabsf(x[i]) : 0;
}
static int g_kern(int i) {
    static const float S[5] = { 1, 0.5f, 0.7f, 1.5f, 2 };
    static const float W[2] = { 1, 2 };
    static const int F[4] = { 0, 1, 2, 3 };   // PlanarF and Planar8, both axes
    if (i >= 4 * 5 * 2) return 0;
    Shear h = shear_at(F[i / 10]);
    float sc = S[i / 2 % 5], w = W[i % 2];
    vImage_Buffer s = image(SMEM, h.k, 17, 13, 1), d = image(DMEM, h.k, h.vert ? 15 : 19, h.vert ? 16 : 11, 0);
    intro("kern", i, &s, &d);
    printf(" scale=%.9g width=%g", sc, w);
    if (!h.fn) { printf(" rc=absent rows=0\n"); return 1; }
    fflush(stdout);
    size_t need = vImageGetResamplingFilterSize(sc, tent, w, 0);
    ResamplingFilter f = need ? malloc(need) : NULL;
    if (!f || vImageNewResamplingFilterForFunctionUsingBuffer(f, sc, tent, w, NULL, 0)) { printf(" rc=nofilter rows=0\n"); return 1; }
    result("kern", i, shear(&h, &s, &d, 0, 0, 0.3, 0, f, bg_of(h.k->t), EXT | kvImageDoNotTile), &d, h.k);
    free(f);
    return 1;
}
static const float ANG[8] = { 0, 0.3f, 1.57079637f, -1.57079637f, 3.14159274f, 1, -2.5f, 0.785398185f };
static int g_rot(int i) {
    if (i >= 9 * 8 * 4) return 0;
    const Kind *k = &K[ROT[i / 32]];
    void *fn = find("vImageRotate", k->name);
    vImage_Buffer s = image(SMEM, k, 17, 12, 1), d = image(DMEM, k, 19, 15, 0);
    vImage_Flags fl = (i & 1 ? HQF : 0) | (i & 2 ? EXT : BGF);
    intro("rot", i, &s, &d);
    printf(" angle=%.9g flags=%x", ANG[i / 4 % 8], (unsigned)fl);
    if (!fn) { printf(" rc=absent rows=0\n"); return 1; }
    fflush(stdout);
    result("rot", i, rotate(fn, k, &s, &d, ANG[i / 4 % 8], bg_of(k->t), fl | kvImageDoNotTile), &d, k);
    return 1;
}
static int g_rotaff(int i) {   // the rot cases of PlanarF and Planar8, as affine warps; the sign of the angle both ways
    if (i >= 2 * 8 * 4 * 2) return 0;
    int r = i / 2, neg = i % 2;
    const Kind *k = &K[ROT[r / 32]];
    void *fn = find("vImageAffineWarp", k->name);
    vImage_Buffer s = image(SMEM, k, 17, 12, 1), d = image(DMEM, k, 19, 15, 0);
    vImage_Flags fl = (r & 1 ? HQF : 0) | (r & 2 ? EXT : BGF);
    double a = neg ? -(double)ANG[r / 4 % 8] : ANG[r / 4 % 8], c = cos(a), n = sin(a);
    vImage_AffineTransform m = { c, n, -n, c, 9.5 - (c * 8.5 - n * 6), 7.5 - (n * 8.5 + c * 6) };
    intro("rotaff", i, &s, &d);
    printf(" rot=%d neg=%d flags=%x m=%.9g,%.9g,%.9g,%.9g,%.9g,%.9g", r, neg, (unsigned)fl, m.a, m.b, m.c, m.d, m.tx, m.ty);
    if (!fn) { printf(" rc=absent rows=0\n"); return 1; }
    fflush(stdout);
    result("rotaff", i, affine(fn, k, &s, &d, &m, bg_of(k->t), fl | kvImageDoNotTile), &d, k);
    return 1;
}
// errs: 10 shears and 3 rotations, 17 kinds of bad or unusual arguments; the kinds that may crash come last
static int g_errs(int i) {
    static const int F[10] = { 0, 1, 2, 4, 5, 6, 7, 28, 30, 31 };
    static const int R[3] = { 0, 1, 3 };
    if (i >= 13 * 17) return 0;
    int e = i / 13, n = i % 13, isrot = n >= 10;
    Shear h = isrot ? (Shear){ find("vImageRotate", K[R[n - 10]].name), &K[R[n - 10]], 0, 0 } : shear_at(F[n]);
    vImage_Buffer s = image(SMEM, h.k, 17, 13, 1), d = image(DMEM, h.k, 15, 11, 0);
    Buf sp = &s, dp = &d;
    size_t ox = 0, oy = 0, px = EL[h.k->t] * h.k->ch, bytes = d.height * d.rowBytes;
    double tr = 0.3, sl = 0.25;
    vImage_Flags fl = BGF | kvImageDoNotTile;
    ResamplingFilter f = vImageNewResamplingFilter(1, 0), use = f;
    const void *bg = bg_of(h.k->t);
    switch (e) {
    case 0: d.width = 0; break;
    case 1: d.height = 0; break;
    case 2: s.width = 0; break;
    case 3: s.height = 0; break;
    case 4: if (h.vert) oy = 13; else ox = 17; break;
    case 5: if (h.vert) ox = 3; else oy = 3; break;       // fewer source lines left than the destination has
    case 6: d.rowBytes = 14 * px; break;                  // rows overlap by one pixel
    case 7: s.rowBytes = 16 * px; break;
    case 8: fl |= 0x40000000; break;
    case 9: fl |= kvImageLeaveAlphaUnchanged; break;
    case 10: fl |= kvImageGetTempBufferSize; break;
    case 11: tr = NAN; break;
    case 12: sl = INFINITY; break;
    case 13: use = NULL; break;
    case 14: bg = NULL; break;
    case 15: sp = NULL; break;
    case 16: dp = NULL; break;
    }
    intro("errs", i, &s, &d);
    printf(" e=%d", e);
    if (!h.fn) { printf(" rc=absent rows=0\n"); return 1; }
    fflush(stdout);
    vImage_Error rc = isrot ? rotate(h.fn, h.k, sp, dp, e == 11 ? NAN : e == 12 ? INFINITY : 0.3f, bg, fl) : shear(&h, sp, dp, ox, oy, tr, sl, use, bg, fl);
    size_t changed = 0;
    for (size_t b = 0; b < bytes; b++) changed += ((const uint8_t *)d.data)[b] != 0xA5;
    printf(" rc=%zd rows=0 changed=%zu\n", rc, changed);
    vImageDestroyResamplingFilter(f);
    return 1;
}

// ---- runner: the cases run in a child; after a crash or timeout a new child goes on with the next case ----
typedef struct { const char *name; int (*fn)(int); int maxcrash; } Group;
static const Group GROUPS[] = {
    { "shear", g_shear, 120 }, { "offs", g_offs, 10 }, { "kern", g_kern, 10 }, { "rot", g_rot, 10 }, { "rotaff", g_rotaff, 10 },
    { "errs", g_errs, 90 },   // last: may leave state behind; its crashes are answers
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
    printf("cut: %s XM76\n", group);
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
        printf("\nXM76 %s #%d CRASH %s=%d\n", g->name, sh->next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
        crashes++;
        sh->cases++;
        sh->next++;
        if (++mine > g->maxcrash) { cut(g->name); return; }   // too many crashes: the other groups still count
        if (now() - start > BUDGET) { sh->cut = 1; break; }
    }
    if (sh->cut) { printf("\n"); cut(g->name); return; }
    printf("XM76 %s end cases=%d crashes=%d\n", g->name, sh->cases, mine);
    parts++;
}

int main(void) {
    struct rlimit nocore = { 0, 0 };
    setrlimit(RLIMIT_CORE, &nocore);
    sh = mmap(NULL, sizeof(*sh), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANON, -1, 0);
    if (sh == MAP_FAILED) { printf("mmap failed\n"); return 1; }
    start = now();
    for (int q = 0; q < NGR; q++) run_part(&GROUPS[q]);
    printf("XM2-76 done parts=%d cut=%d crashes=%d seconds=%.0f\n", parts, cuts, crashes, now() - start);
    int ok = !failed && !cuts && parts == NGR;
    printf("%s\n", ok ? "VALID" : "INVALID");
    return !ok;
}
