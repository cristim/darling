// CFLAGS: -w -framework Accelerate
// XM2-75: what G-XM74 left open about the affine warps and Scale. flips: a negative vertical scale with and without
// shear. general: large general matrices through every D and CG entry. halfbits: Planar16F moved by k/64 pixels.
// nans, snans: how far one NaN reaches, by scale and axis (affine, Scale). ties: |a| = |b|, and sources one pixel wide
// or high. Public API only.
//
// Line format: "XM75 <group> #<case> key=value ... rc=N rows=R", then R lines "XM75 <group> #<case> row=Y v=hex" with
// elements in fixed width hex, then "XM75 <group> end cases=N crashes=M".
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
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
// ---- every Scale and affine entry point behind one signature ----
typedef vImage_Error (*entry_fn)(const vImage_Buffer *, const vImage_Buffer *, const double *, vImage_Flags);
#define SC(id, call) \
    static vImage_Error id(const vImage_Buffer *s, const vImage_Buffer *d, const double *m, vImage_Flags fl) { \
        (void)m; return call; }
SC(s0, vImageScale_PlanarF(s, d, NULL, fl))
SC(s1, vImageScale_ARGBFFFF(s, d, NULL, fl))
SC(s2, vImageScale_Planar16F(s, d, NULL, fl))
SC(s3, vImageScale_CbCr16F(s, d, NULL, fl))
SC(s4, vImageScale_ARGB16F(s, d, NULL, fl))
SC(s5, vImageScale_Planar16U(s, d, NULL, fl))
SC(s6, vImageScale_CbCr16U(s, d, NULL, fl))
SC(s7, vImageScale_ARGB16U(s, d, NULL, fl))
SC(s8, vImageScale_Planar16S(s, d, NULL, fl))
SC(s9, vImageScale_ARGB16S(s, d, NULL, fl))
SC(s10, vImageScale_CbCr8(s, d, NULL, fl))
SC(s11, vImageScale_XRGB2101010W(s, d, NULL, fl))
// background: a different value in every channel
static const float BGF[4] = { 0.125f, 0.25f, 0.375f, 0.5f };
static const uint8_t BG8[4] = { 11, 22, 33, 44 };
static const uint16_t BGU[4] = { 1111, 2222, 3333, 4444 };
static const int16_t BGS[4] = { -1111, 2222, -3333, 4444 };
static const uint16_t BGH[4] = { 0x3000, 0x3400, 0x3600, 0x3800 };
#define AW(id, type, call) \
    static vImage_Error id(const vImage_Buffer *s, const vImage_Buffer *d, const double *m, vImage_Flags fl) { \
        type t; \
        if (m) t = (type){ m[0], m[1], m[2], m[3], m[4], m[5] }; \
        const type *tp = m ? &t : NULL; \
        return call; }
#define AF_(id, call) AW(id, vImage_AffineTransform, call)
#define AD_(id, call) AW(id, vImage_AffineTransform_Double, call)
#define AC_(id, call) AW(id, vImage_CGAffineTransform, call)
AF_(f0, vImageAffineWarp_PlanarF(s, d, NULL, tp, BGF[0], fl))
AF_(f1, vImageAffineWarp_ARGBFFFF(s, d, NULL, tp, BGF, fl))
AF_(f2, vImageAffineWarp_Planar8(s, d, NULL, tp, BG8[0], fl))
AF_(f3, vImageAffineWarp_ARGB8888(s, d, NULL, tp, BG8, fl))
AF_(f4, vImageAffineWarp_ARGB16U(s, d, NULL, tp, BGU, fl))
AF_(f5, vImageAffineWarp_ARGB16S(s, d, NULL, tp, BGS, fl))
AF_(f6, vImageAffineWarp_Planar16F(s, d, NULL, tp, BGH[0], fl))
AF_(f7, vImageAffineWarp_CbCr16F(s, d, NULL, tp, BGH, fl))
AF_(f8, vImageAffineWarp_ARGB16F(s, d, NULL, tp, BGH, fl))
AD_(d0, vImageAffineWarpD_PlanarF(s, d, NULL, tp, BGF[0], fl))
AD_(d1, vImageAffineWarpD_ARGBFFFF(s, d, NULL, tp, BGF, fl))
AD_(d2, vImageAffineWarpD_Planar8(s, d, NULL, tp, BG8[0], fl))
AD_(d3, vImageAffineWarpD_ARGB8888(s, d, NULL, tp, BG8, fl))
AD_(d4, vImageAffineWarpD_ARGB16U(s, d, NULL, tp, BGU, fl))
AD_(d5, vImageAffineWarpD_ARGB16S(s, d, NULL, tp, BGS, fl))
AD_(d6, vImageAffineWarpD_Planar16F(s, d, NULL, tp, BGH[0], fl))
AD_(d7, vImageAffineWarpD_CbCr16F(s, d, NULL, tp, BGH, fl))
AD_(d8, vImageAffineWarpD_ARGB16F(s, d, NULL, tp, BGH, fl))
AC_(c0, vImageAffineWarpCG_PlanarF(s, d, NULL, tp, BGF[0], fl))
AC_(c1, vImageAffineWarpCG_ARGBFFFF(s, d, NULL, tp, BGF, fl))
AC_(c2, vImageAffineWarpCG_Planar8(s, d, NULL, tp, BG8[0], fl))
AC_(c3, vImageAffineWarpCG_ARGB8888(s, d, NULL, tp, BG8, fl))
AC_(c4, vImageAffineWarpCG_ARGB16U(s, d, NULL, tp, BGU, fl))
AC_(c5, vImageAffineWarpCG_ARGB16S(s, d, NULL, tp, BGS, fl))
// t = element type, ch = elements per pixel, aff = takes a matrix
static const struct { const char *name; entry_fn fn; int t, ch, aff; } FN[36] = {
    { "s.F", s0, T_F32, 1, 0 }, { "s.FFFF", s1, T_F32, 4, 0 }, { "s.16F", s2, T_F16, 1, 0 }, { "s.CbCr16F", s3, T_F16, 2, 0 },
    { "s.ARGB16F", s4, T_F16, 4, 0 }, { "s.16U", s5, T_U16, 1, 0 }, { "s.CbCr16U", s6, T_U16, 2, 0 },
    { "s.ARGB16U", s7, T_U16, 4, 0 }, { "s.16S", s8, T_S16, 1, 0 }, { "s.ARGB16S", s9, T_S16, 4, 0 },
    { "s.CbCr8", s10, T_U8, 2, 0 }, { "s.XRGB10W", s11, T_X10, 1, 0 },
    { "f.F", f0, T_F32, 1, 1 }, { "f.FFFF", f1, T_F32, 4, 1 }, { "f.8", f2, T_U8, 1, 1 }, { "f.8888", f3, T_U8, 4, 1 },
    { "f.16U", f4, T_U16, 4, 1 }, { "f.16S", f5, T_S16, 4, 1 }, { "f.16F", f6, T_F16, 1, 1 }, { "f.CbCr16F", f7, T_F16, 2, 1 },
    { "f.ARGB16F", f8, T_F16, 4, 1 },
    { "d.F", d0, T_F32, 1, 1 }, { "d.FFFF", d1, T_F32, 4, 1 }, { "d.8", d2, T_U8, 1, 1 }, { "d.8888", d3, T_U8, 4, 1 },
    { "d.16U", d4, T_U16, 4, 1 }, { "d.16S", d5, T_S16, 4, 1 }, { "d.16F", d6, T_F16, 1, 1 }, { "d.CbCr16F", d7, T_F16, 2, 1 },
    { "d.ARGB16F", d8, T_F16, 4, 1 },
    { "c.F", c0, T_F32, 1, 1 }, { "c.FFFF", c1, T_F32, 4, 1 }, { "c.8", c2, T_U8, 1, 1 }, { "c.8888", c3, T_U8, 4, 1 },
    { "c.16U", c4, T_U16, 4, 1 }, { "c.16S", c5, T_S16, 4, 1 },
};

static void rows(const char *g, int i, const vImage_Buffer *d, int t, size_t n) {
    printf(" rows=%zu\n", d->height);
    for (size_t y = 0; y < d->height; y++) {
        printf("XM75 %s #%d row=%zu v=", g, i, y);
        for (size_t x = 0; x < n; x++) {
            uint32_t v = 0;
            memcpy(&v, (const uint8_t *)d->data + y * d->rowBytes + x * EL[t], EL[t]);
            printf("%0*x", EL[t] * 2, v);
        }
        printf("\n");
    }
}
// maps the source centre to the destination centre, then shifts
static void centred(const double *w, int sw, int sh, int dw, int dh, double tx, double ty, double *m) {
    for (int k = 0; k < 4; k++) m[k] = w[k];
    m[4] = dw / 2.0 - (w[0] * sw / 2.0 + w[2] * sh / 2.0) + tx;
    m[5] = dh / 2.0 - (w[1] * sw / 2.0 + w[3] * sh / 2.0) + ty;
}
static int fn_of(const char *name) {
    for (int f = 0; f < 36; f++) if (!strcmp(FN[f].name, name)) return f;
    _exit(4);
}
// one call, its result line and its rows
static void call(const char *g, int i, int f, const vImage_Buffer *s, const vImage_Buffer *d, const double *m, vImage_Flags fl) {
    memset(d->data, 0xA5, d->height * d->rowBytes);
    printf(" fn=%s src=%zux%zu dst=%zux%zu flags=%x", FN[f].name, (size_t)s->width, (size_t)s->height, (size_t)d->width,
           (size_t)d->height, (unsigned)fl);
    if (m) printf(" m=%.17g,%.17g,%.17g,%.17g,%.17g,%.17g", m[0], m[1], m[2], m[3], m[4], m[5]);
    fflush(stdout);
    vImage_Error rc = FN[f].fn(s, d, m, fl | kvImageDoNotTile);
    printf(" rc=%zd", rc);
    if (rc) printf(" rows=0\n");
    else rows(g, i, d, FN[f].t, d->width * FN[f].ch);
}
#define HQ(on) ((on) ? kvImageHighQualityResampling : 0)
#define EDGE(ext) ((ext) ? kvImageEdgeExtend : kvImageBackgroundColorFill)

static const double FM[8][4] = { { 1, 0, 0, -0.75 }, { 1, 0, 0, -1.25 }, { 1, 0, 0, -2 }, { 1, 0.3, 0, -0.75 },
    { 1, 0, 0.3, -1.25 }, { 1, 0.3, -0.3, -1.25 }, { 0.8, -0.3, 0.3, -2 }, { -1, 0.3, 0.3, 0.75 } };
static int g_flips(int i) {
    if (i >= 8 * 2 * 2) return 0;
    int f = fn_of("f.8");
    vImage_Buffer s = mk(SMEM, 1, 67, 45), d = mk(DMEM, 1, 71, 39);
    lcg_state = 11;
    fill_random(&s, T_U8, 67);
    double m[6];
    centred(FM[i / 4], 67, 45, 71, 39, 0.3, 0.7, m);
    printf("XM75 flips #%d", i);
    call("flips", i, f, &s, &d, m, HQ(i & 1) | EDGE(i & 2));
    return 1;
}

static const double GM[5][6] = { { 0.86602540378443865, 0.5, -0.5, 0.86602540378443865, 20, -5 },
    { 0.5, 0.33, -0.33, 0.5, 25.3, 4.7 }, { 1, 0.11, 0.23, 1, -3.4, 2.1 }, { 1.44, 0, 0, 1.51, 0, 0 }, { 1, 0, 0, 1, 0.3, 0.7 } };
static int g_general(int i) {   // the 15 D and CG entries are FN[21..35]
    if (i >= 15 * 5 * 2) return 0;
    int f = 21 + i / 10, t = FN[f].t, ch = FN[f].ch;
    vImage_Buffer s = mk(SMEM, EL[t] * ch, 67, 45), d = mk(DMEM, EL[t] * ch, 71, 39);
    lcg_state = 13;
    fill_random(&s, t, 67 * ch);
    printf("XM75 general #%d", i);
    call("general", i, f, &s, &d, GM[i / 2 % 5], HQ(i & 1) | kvImageBackgroundColorFill);
    return 1;
}

static int g_halfbits(int i) {
    if (i >= 64 * 2) return 0;
    int f = fn_of("f.16F"), axis = i / 64;
    vImage_Buffer s = mk(SMEM, 2, axis ? 3 : 40, axis ? 40 : 3), d = mk(DMEM, 2, axis ? 3 : 40, axis ? 40 : 3);
    for (int y = 0; y < s.height; y++)
        for (int x = 0; x < s.width; x++) put(&s, T_F16, x, y, 0x3000 + 0x55 * (axis ? y : x));   // a ramp of raw bits
    double m[6] = { 1, 0, 0, 1, axis ? 0 : i % 64 / 64.0, axis ? i % 64 / 64.0 : 0 };
    printf("XM75 halfbits #%d", i);
    call("halfbits", i, f, &s, &d, m, kvImageEdgeExtend);
    return 1;
}

static void nan_source(const vImage_Buffer *s, int t, int ch) {   // finite values, and a NaN in channel 0 of pixel 8,6
    for (int y = 0; y < s->height; y++)
        for (int x = 0; x < s->width * ch; x++) put(s, t, x, y, t == T_F16 ? 0x3400 + (x * 7 + y * 13) % 512 : 0.25 + (x * 7 + y * 13) % 64 / 128.0);
    put(s, t, 8 * ch, 6, t == T_F16 ? 0x7e00 : NAN);
}
static const double NM[11][4] = {   // horizontal scale, vertical scale, tx, ty
    { 1, 1, 0, 0 }, { 1, 1, 0.5, 0 }, { 1, 1, 0, 0.5 }, { 1, 1, 0.5, 0.5 }, { 1, 0.5, 0, 0 }, { 0.5, 1, 0, 0 },
    { 0.5, 0.5, 0, 0 }, { 1, 2, 0, 0 }, { 2, 1, 0, 0 }, { 1, 0.7, 0, 0 }, { 0.7, 1, 0, 0 } };
// A vertical scale that is not 1 goes without a translation, so that the last vertical pass has nothing left to do.
// Two more cases: a double vertical scale that is 1 as a float, without and with a translation.
static int g_nans(int i) {
    static const char *const F[] = { "f.F", "f.16F", "f.CbCr16F", "f.ARGB16F" };
    if (i >= 4 * 11 * 2 + 2) return 0;
    if (i >= 88) {
        vImage_Buffer s = mk(SMEM, 4, 17, 13), d = mk(DMEM, 4, 17, 13);
        nan_source(&s, T_F32, 1);
        double m[6] = { 1, 0, 0, 1 + 0x1p-30, 0, i == 88 ? 0 : 0.5 };
        printf("XM75 nans #%d", i);
        call("nans", i, fn_of("d.F"), &s, &d, m, kvImageBackgroundColorFill);
        return 1;
    }
    int f = fn_of(F[i / 22]), t = FN[f].t, ch = FN[f].ch;
    const double *n = NM[i / 2 % 11], w[4] = { n[0], 0, 0, n[1] };
    vImage_Buffer s = mk(SMEM, EL[t] * ch, 17, 13), d = mk(DMEM, EL[t] * ch, 17, n[1] == 2 ? 26 : 13);
    nan_source(&s, t, ch);
    double m[6];
    centred(w, 17, 13, 17, 13, n[2], n[3], m);
    if (n[1] != 1) m[5] = 0;
    printf("XM75 nans #%d", i);
    call("nans", i, f, &s, &d, m, HQ(i & 1) | kvImageBackgroundColorFill);
    return 1;
}
static int g_snans(int i) {
    static const int SZ[][2] = { { 17, 7 }, { 9, 13 }, { 9, 7 }, { 17, 26 }, { 34, 13 }, { 17, 9 }, { 12, 13 } };
    static const char *const F[] = { "s.F", "s.FFFF", "s.16F", "s.CbCr16F", "s.ARGB16F" };
    if (i >= 5 * 7 * 2) return 0;
    int f = fn_of(F[i / 14]), t = FN[f].t, ch = FN[f].ch;
    vImage_Buffer s = mk(SMEM, EL[t] * ch, 17, 13), d = mk(DMEM, EL[t] * ch, SZ[i / 2 % 7][0], SZ[i / 2 % 7][1]);
    nan_source(&s, t, ch);
    printf("XM75 snans #%d", i);
    call("snans", i, f, &s, &d, NULL, HQ(i & 1));
    return 1;
}

static const double TI[8][4] = { { 1, 1, -1, 1 }, { 1, -1, 1, 1 }, { -1, 1, 1, 1 }, { 0.7, 0.7, -0.7, 0.7 },
    { 0.7, -0.7, 0.7, 0.7 }, { -0.7, -0.7, 0.7, -0.7 }, { 1.3, 0, 0, 1.3 }, { 0.9, 0.35, -0.3, 1.15 } };
static int g_ties(int i) {
    static const int SZ[][2] = { { 16, 13 }, { 1, 13 }, { 16, 1 } };
    if (i >= 8 * 3 * 2) return 0;
    int f = fn_of("f.F"), sw = SZ[i / 2 % 3][0], sh = SZ[i / 2 % 3][1];
    vImage_Buffer s = mk(SMEM, 4, sw, sh), d = mk(DMEM, 4, 24, 21);
    lcg_state = 17;
    fill_random(&s, T_F32, sw);
    double m[6];
    centred(TI[i / 6], sw, sh, 24, 21, 0.3, 0.7, m);
    printf("XM75 ties #%d", i);
    call("ties", i, f, &s, &d, m, HQ(i & 1) | kvImageBackgroundColorFill);
    return 1;
}

// ---- runner: the cases run in a child; after a crash or timeout a new child goes on with the next case ----
typedef struct { const char *name; int (*fn)(int); int maxcrash; } Group;
static const Group GROUPS[] = {
    { "flips", g_flips, 8 }, { "general", g_general, 20 }, { "halfbits", g_halfbits, 8 }, { "nans", g_nans, 8 },
    { "snans", g_snans, 8 }, { "ties", g_ties, 8 },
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
    printf("cut: %s XM75\n", group);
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
        printf("\nXM75 %s #%d CRASH %s=%d\n", g->name, sh->next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
        crashes++;
        sh->cases++;
        sh->next++;
        if (++mine > g->maxcrash) { cut(g->name); return; }   // too many crashes: the other groups still count
        if (now() - start > BUDGET) { sh->cut = 1; break; }
    }
    if (sh->cut) { printf("\n"); cut(g->name); return; }
    printf("XM75 %s end cases=%d crashes=%d\n", g->name, sh->cases, mine);
    parts++;
}

int main(void) {
    struct rlimit nocore = { 0, 0 };
    setrlimit(RLIMIT_CORE, &nocore);
    sh = mmap(NULL, sizeof(*sh), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANON, -1, 0);
    if (sh == MAP_FAILED) { printf("mmap failed\n"); return 1; }
    start = now();
    for (int q = 0; q < NGR; q++) run_part(&GROUPS[q]);
    printf("XM2-75 done parts=%d cut=%d crashes=%d seconds=%.0f\n", parts, cuts, crashes, now() - start);
    int ok = !failed && !cuts && !crashes && parts == NGR;
    printf("%s\n", ok ? "VALID" : "INVALID");
    return !ok;
}
