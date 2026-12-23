// CFLAGS: -w -framework Accelerate
// XM2-73: what G-XM70 left open about the resampling core of vImageScale_* and the affine warps (packages W04, W11):
// the vertical position arithmetic, the exact float weights, the integer weights and rounding, and whether the affine
// warps use the same filter. Public API only (vImage Geometry.h, vImage_Types.h): every number printed is a result of an
// exported function, or an argument it passed to our own kernel callback. No filter object is read.
//
// Line format: XM73 <group> #<case> key=value ...   ("XM73 <group> end cases=N crashes=M" ends a part). Values are raw
// hex, fixed width, without separators inside a row; rows are separated by '/'.
//
// ramp/off/tr: the source holds its own index along the filtered axis. With the default filter the output gives the
// phase and position of each destination element; with our kernel (two taps with weights 1-(c+1)/4096 and (c+1)/4096,
// c = number of the kernel call) it gives them exactly: value = index of the first of the two taps + (c+1)/4096.
// wt: a 1.0 impulse on zeros returns each weight itself (the other terms are zero times a weight); the "ones" lines
// give the sum of each weight row, which shows a renormalisation at run time if there is one.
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

enum { T_U8, T_U16, T_S16, T_F32 };
static const int ESZ[] = { 1, 2, 2, 4 };

#define ARENA (1 << 22)
#define MARGIN 4096
static uint8_t SMEM[ARENA] __attribute__((aligned(64))), DMEM[ARENA] __attribute__((aligned(64)));
static uint8_t KMEM[1 << 20] __attribute__((aligned(64)));

static vImage_Buffer mk(uint8_t *mem, int t, size_t w, size_t h) {
    if (!w || !h || w > 4096 || h > 4096 || w * h * ESZ[t] + 2 * MARGIN > ARENA) {
        printf("\nALLOC %zux%zu\n", w, h);
        fflush(stdout);
        _exit(3);
    }
    return (vImage_Buffer){ mem + MARGIN, h, w, w * ESZ[t] };
}
static void put(const vImage_Buffer *b, int t, size_t x, size_t y, double v) {
    uint8_t *p = (uint8_t *)b->data + y * b->rowBytes + x * ESZ[t];
    if (t == T_F32) { float f = (float)v; memcpy(p, &f, 4); }
    else if (t == T_U8) *p = (uint8_t)v;
    else if (t == T_U16) { uint16_t u = (uint16_t)v; memcpy(p, &u, 2); }
    else { int16_t i = (int16_t)v; memcpy(p, &i, 2); }
}
static uint32_t raw(const vImage_Buffer *b, int t, size_t x, size_t y) {
    uint32_t v = 0;
    memcpy(&v, (const uint8_t *)b->data + y * b->rowBytes + x * ESZ[t], ESZ[t]);
    return v;
}
// fill with v; fill_index writes the index along the axis (0 = x, 1 = y) times k
static void fill(const vImage_Buffer *b, int t, double v) {
    for (size_t y = 0; y < b->height; y++)
        for (size_t x = 0; x < b->width; x++) put(b, t, x, y, v);
}
static void fill_index(const vImage_Buffer *b, int t, int axis, double k) {
    for (size_t y = 0; y < b->height; y++)
        for (size_t x = 0; x < b->width; x++) put(b, t, x, y, k * (double)(axis ? y : x));
}
// the line across the axis at index pos gets v
static void line(const vImage_Buffer *b, int t, int axis, size_t pos, double v) {
    size_t n = axis ? b->width : b->height;
    for (size_t i = 0; i < n; i++) put(b, t, axis ? i : pos, axis ? pos : i, v);
}

static long outsize(void) {
    struct stat st;
    fflush(stdout);
    return fstat(1, &st) || !S_ISREG(st.st_mode) ? 0 : (long)st.st_size;
}
#define TOO_BIG (outsize() > 14000000)
static void dump(const vImage_Buffer *d, int t) {
    if (TOO_BIG) { printf(" v=omitted_for_size"); return; }
    printf(" v=");
    for (size_t y = 0; y < d->height; y++) {
        if (y) printf("/");
        for (size_t x = 0; x < d->width; x++) printf("%0*x", ESZ[t] * 2, raw(d, t, x, y));
    }
}
// the first line along the axis, and the number of elements of the other lines that differ from it
static void dump_line(const vImage_Buffer *d, int t, int axis) {
    size_t n = axis ? d->height : d->width, m = axis ? d->width : d->height, uneven = 0;
    for (size_t j = 0; j < m; j++)
        for (size_t i = 0; i < n; i++)
            uneven += raw(d, t, axis ? j : i, axis ? i : j) != raw(d, t, axis ? 0 : i, axis ? i : 0);
    if (TOO_BIG) { printf(" v=omitted_for_size"); return; }
    printf(" v=");
    for (size_t i = 0; i < n; i++) printf("%0*x", ESZ[t] * 2, raw(d, t, axis ? 0 : i, axis ? i : 0));
    printf(" uneven=%zu", uneven);
}

// ---- our own kernel ----
static int kcalls, klog;
static void px(const float *x, unsigned long i) {
    uint32_t v;
    memcpy(&v, &x[i], 4);
    printf("%08x", v);
}
static void enc(const float *x, float *y, unsigned long n, void *u) {
    (void)u;
    int c = kcalls++;
    if (klog && n) {
        printf(" c%d:%lu:", c, n);
        if (c < 2)
            for (unsigned long i = 0; i < n && i < 128; i++) px(x, i);
        else
            px(x, 0), px(x, n - 1);
    }
    for (unsigned long i = 0; i < n; i++) y[i] = 0;
    if (n < 2) {
        if (n) y[0] = 1;
        return;
    }
    float f = (float)(c + 1) / 4096.0f;
    y[n / 2 - 1] = 1.0f - f;
    y[n / 2] = f;
}
#define HQ(q) ((q) ? kvImageHighQualityResampling : kvImageNoFlags)
static ResamplingFilter mkfilter(float s, int custom, int hq) {
    if (!custom) return vImageNewResamplingFilter(s, HQ(hq));
    float w = hq ? 5 : 3;   // with a caller kernel the width says it, and Geometry.h asks for kvImageNoFlags
    size_t n = vImageGetResamplingFilterSize(s, enc, w, kvImageNoFlags);
    if (!n || n > sizeof(KMEM)) return NULL;
    kcalls = 0;
    if (vImageNewResamplingFilterForFunctionUsingBuffer((ResamplingFilter)KMEM, s, enc, w, NULL, kvImageNoFlags)) return NULL;
    return (ResamplingFilter)KMEM;
}
static vImage_Error shear(int t, int axis, const vImage_Buffer *s, const vImage_Buffer *d, size_t off, float tr,
                          float slope, ResamplingFilter f, vImage_Flags fl) {
    size_t ox = axis ? 0 : off, oy = axis ? off : 0;
    if (t == T_F32)
        return axis ? vImageVerticalShear_PlanarF(s, d, ox, oy, tr, slope, f, 0.0f, fl)
                    : vImageHorizontalShear_PlanarF(s, d, ox, oy, tr, slope, f, 0.0f, fl);
    if (t == T_U8)
        return axis ? vImageVerticalShear_Planar8(s, d, ox, oy, tr, slope, f, 0, fl)
                    : vImageHorizontalShear_Planar8(s, d, ox, oy, tr, slope, f, 0, fl);
    if (t == T_U16)
        return axis ? vImageVerticalShear_Planar16U(s, d, ox, oy, tr, slope, f, 0, fl)
                    : vImageHorizontalShear_Planar16U(s, d, ox, oy, tr, slope, f, 0, fl);
    return axis ? vImageVerticalShear_Planar16S(s, d, ox, oy, tr, slope, f, 0, fl)
                : vImageHorizontalShear_Planar16S(s, d, ox, oy, tr, slope, f, 0, fl);
}
static vImage_Error scale(int t, const vImage_Buffer *s, const vImage_Buffer *d, vImage_Flags fl) {
    if (t == T_F32) return vImageScale_PlanarF(s, d, NULL, fl);
    if (t == T_U8) return vImageScale_Planar8(s, d, NULL, fl);
    if (t == T_U16) return vImageScale_Planar16U(s, d, NULL, fl);
    return vImageScale_Planar16S(s, d, NULL, fl);
}
#define EXT (kvImageEdgeExtend | kvImageDoNotTile)

// ---- ramp: one long ramp through shear (our kernel, default) and Scale ----
static const int VR[][2] = { { 36, 12 }, { 30, 20 }, { 28, 20 }, { 20, 30 }, { 31, 47 }, { 47, 31 }, { 29, 41 },
                             { 13, 97 }, { 97, 13 }, { 384, 128 }, { 480, 320 }, { 448, 320 }, { 320, 480 },
                             { 470, 310 }, { 310, 470 }, { 512, 384 }, { 384, 512 }, { 171, 512 }, { 500, 190 }, { 509, 67 },
                             { 512, 150 } };
#define NVR 21
enum { OP_SHEAR_ENC, OP_SHEAR_DEF, OP_SCALE };
static void ramp_case(int op, int axis, int sn, int dn, int hq, int cross, size_t off, float tr, size_t len,
                      vImage_Flags tile) {
    vImage_Buffer s = mk(SMEM, T_F32, axis ? cross : sn, axis ? sn : cross);
    vImage_Buffer d = mk(DMEM, T_F32, axis ? cross : (int)len, axis ? (int)len : cross);
    fill_index(&s, T_F32, axis, 1);
    fill(&d, T_F32, -1);
    vImage_Error rc;
    if (op == OP_SCALE)
        rc = scale(T_F32, &s, &d, tile | HQ(hq));
    else {
        ResamplingFilter f = mkfilter((float)dn / (float)sn, op == OP_SHEAR_ENC, hq);
        if (!f) { printf(" filter=NULL\n"); return; }
        printf(" calls=%d", kcalls);
        rc = shear(T_F32, axis, &s, &d, off, tr, 0.0f, f, kvImageEdgeExtend | tile);
        if (op == OP_SHEAR_DEF) vImageDestroyResamplingFilter(f);
    }
    printf(" rc=%zd", rc);
    if (!rc) dump_line(&d, T_F32, axis);
    printf("\n");
}
static int g_ramp(int i) {
    if (i >= NVR * 6 * 2 * 3) return 0;
    int lay = i % 3, hq = i / 3 % 2, v = i / 6 % 6, r = i / 36;
    int axis = v < 3, op = v % 3;
    int cross = lay == 2 ? 1024 : 1;
    vImage_Flags tile = lay == 0 ? kvImageDoNotTile : kvImageNoFlags;
    int sn = VR[r][0], dn = VR[r][1];
    printf("XM73 ramp #%d op=%d axis=%d %d>%d hq=%d cross=%d dnt=%d", i, op, axis, sn, dn, hq, cross, lay == 0);
    ramp_case(op, axis, sn, dn, hq, cross, 0, 0.0f, dn, tile);
    return 1;
}
// ---- off: start rows of a shear, with the full and with a shorter destination ----
static const int OFF[] = { 1, 2, 3, 4, 5, 7, 8, 12 };
static int g_off(int i) {
    if (i >= 9 * 2 * 8 * 2) return 0;
    int shorter = i % 2, o = OFF[i / 2 % 8], axis = i / 16 % 2, r = i / 32;
    int sn = VR[r][0], dn = VR[r][1];
    int len = dn;
    if (shorter) len = sn - o < 1 ? 1 : sn - o < dn ? sn - o : dn;
    printf("XM73 off #%d axis=%d %d>%d off=%d len=%d", i, axis, sn, dn, o, len);
    ramp_case(OP_SHEAR_ENC, axis, sn, dn, 0, 1, o, 0.0f, len, kvImageDoNotTile);
    return 1;
}
static const float TR[] = { 0.25f, 1.0f / 3.0f, -7.5f, 100.0f };
static int g_tr(int i) {
    if (i >= 9 * 2 * 4) return 0;
    int k = i % 4, axis = i / 4 % 2, r = i / 8;
    int sn = VR[r][0], dn = VR[r][1];
    uint32_t bits;
    memcpy(&bits, &TR[k], 4);
    printf("XM73 tr #%d axis=%d %d>%d tr=%08x", i, axis, sn, dn, bits);
    ramp_case(OP_SHEAR_ENC, axis, sn, dn, 0, 1, 0, TR[k], dn, kvImageDoNotTile);
    return 1;
}
// ---- imp: Scale, vertical, one case per source row: the full row matrix ----
static const int IR[][2] = { { 36, 12 }, { 30, 20 }, { 28, 20 }, { 20, 30 }, { 31, 47 }, { 97, 13 }, { 13, 97 } };
static int g_imp(int i) {
    int k = i;
    for (int r = 0; r < 7; r++)
        for (int hq = 0; hq < 2; hq++) {
            int sn = IR[r][0], dn = IR[r][1];
            if (k >= sn) { k -= sn; continue; }
            vImage_Buffer s = mk(SMEM, T_F32, 1, sn), d = mk(DMEM, T_F32, 1, dn);
            fill(&s, T_F32, 0);
            put(&s, T_F32, 0, k, 1);
            printf("XM73 imp #%d %d>%d hq=%d row=%d", i, sn, dn, hq, k);
            vImage_Error rc = scale(T_F32, &s, &d, kvImageDoNotTile | HQ(hq));
            printf(" rc=%zd", rc);
            if (!rc) dump_line(&d, T_F32, 1);
            printf("\n");
            return 1;
        }
    return 0;
}
// ---- xlog: the positions vImage asks our kernel for ----
static const int RATIO[][2] = { { 24, 24 }, { 16, 32 }, { 32, 16 }, { 20, 30 }, { 30, 20 }, { 36, 12 }, { 28, 20 },
                                { 31, 47 }, { 47, 31 }, { 29, 41 }, { 97, 13 }, { 13, 97 } };
static int g_xlog(int i) {
    if (i >= (12 + NVR) * 2) return 0;
    int hq = i % 2, k = i / 2;
    const int *g = k < 12 ? RATIO[k] : VR[k - 12];
    printf("XM73 xlog #%d %d>%d hq=%d", i, g[0], g[1], hq);
    klog = 1;
    ResamplingFilter f = mkfilter((float)g[1] / (float)g[0], 1, hq);
    klog = 0;
    if (!f) printf(" filter=NULL\n");
    else
        printf(" calls=%d extent=%zu\n", kcalls, (size_t)vImageGetResamplingFilterExtent(f, kvImageNoFlags));
    return 1;
}
// ---- wt, itab: many phases in one call: every line across the axis is the same, a slope of 1/LINES shifts each one ----
#define LINES 128
typedef struct { int sn, dn, len, n, pos; } Geo;
// taps n, destination length len, source length sn and the impulse position that lands in the middle
static Geo geo(float s, int hq, int axis) {
    Geo g;
    float ss = s < 1 ? s : 1;
    g.n = (int)floorf((hq ? 10.0f : 6.0f) / ss + 0.5f);
    g.dn = g.len = (int)(g.n * s) + 8;
    g.sn = (int)(g.dn / s) + g.n + 8;
    double mid = (g.dn / 2 + 0.5) / s - 0.5;
    g.pos = (int)floor((axis ? g.sn - 0.5 - (g.dn / 2 - 0.5) / s : mid) + 0.5);
    return g;
}
static void phase_case(int t, int axis, float s, int hq, Geo g, double base, double a, double b, int two) {
    vImage_Buffer src = mk(SMEM, t, axis ? LINES : g.sn, axis ? g.sn : LINES);
    vImage_Buffer d = mk(DMEM, t, axis ? LINES : g.len, axis ? g.len : LINES);
    fill(&src, t, base);
    if (two >= 0) {
        line(&src, t, axis, g.pos, a);
        if (two) line(&src, t, axis, g.pos + 1, b);
    }
    fill(&d, t, 0);
    ResamplingFilter f = mkfilter(s, 0, hq);
    if (!f) { printf(" filter=NULL\n"); return; }
    // the lines cover one destination pixel; the quarter step keeps every element off a rounding or truncation tie
    vImage_Error rc = shear(t, axis, &src, &d, 0, 1.0f / (4 * LINES), 1.0f / LINES, f, EXT);
    vImageDestroyResamplingFilter(f);
    printf(" sn=%d pos=%d rc=%zd", g.sn, g.pos, rc);
    if (!rc) dump(&d, t);
    printf("\n");
}
static int g_wt(int i) {
    if (i >= 12 * 2 * 2) return 0;
    int ones = i % 2, hq = i / 2 % 2, r = i / 4;
    float s = (float)RATIO[r][1] / (float)RATIO[r][0];
    printf("XM73 wt #%d %d>%d hq=%d ones=%d", i, RATIO[r][0], RATIO[r][1], hq, ones);
    phase_case(T_F32, 0, s, hq, geo(s, hq, 0), ones ? 1 : 0, 1, 0, ones ? -1 : 0);
    return 1;
}
static const double AMP[3][4] = { { 255, 128, 101, 1 }, { 65535, 32768, 12345, 1 }, { 32767, -32768, 12345, -1 } };
static const double VMAXI[3] = { 255, 65535, 32767 }, VMINI[3] = { 0, 0, -32768 };
static const double PAIR[3][3][2] = { { { 255, 255 }, { 101, 53 }, { 1, 1 } },
                                      { { 65535, 65535 }, { 12345, 54321 }, { 1, 1 } },
                                      { { 32767, 32767 }, { 12345, -23456 }, { 1, 1 } } };
static const double CST[3][4] = { { 1, 127, 254, 255 }, { 1, 32767, 65534, 65535 }, { 1, -1, -32768, 32767 } };
// content k of type t: 0-3 impulse on 0, 4 darkest impulse on the maximum, 5-7 two neighbours, 8-11 constant
static void content(int t, int k, double *base, double *a, double *b, int *two) {
    *base = 0, *a = 0, *b = 0, *two = 0;
    if (k < 4) *a = AMP[t][k];
    else if (k == 4) *base = VMAXI[t], *a = VMINI[t];
    else if (k < 8) *a = PAIR[t][k - 5][0], *b = PAIR[t][k - 5][1], *two = 1;
    else *base = CST[t][k - 8], *two = -1;
}
static const float IS[] = { 1.0f, 0.5f, 20.0f / 30.0f };
static int g_itab(int i) {
    if (i >= 3 * 2 * 6 * 12) return 0;
    int k = i % 12, fi = i / 12 % 6, axis = i / 72 % 2, t = i / 144;
    int hq = fi % 2;
    float s = IS[fi / 2];
    double base, a, b;
    int two;
    content(t, k, &base, &a, &b, &two);
    printf("XM73 itab #%d t=%d axis=%d filter=%d hq=%d k=%d", i, t, axis, fi / 2, hq, k);
    phase_case(t, axis, s, hq, geo(s, hq, axis), base, a, b, two);
    return 1;
}
static const int SR[][2] = { { 16, 32 }, { 32, 16 }, { 30, 20 }, { 36, 12 } };
static int g_iscale(int i) {
    if (i >= 3 * 4 * 2 * 2 * 9) return 0;
    int k = i % 9, hq = i / 9 % 2, axis = i / 18 % 2, r = i / 36 % 4, t = i / 144;
    int sn = SR[r][0], dn = SR[r][1];
    double base, a, b;
    int two;
    content(t, k, &base, &a, &b, &two);
    vImage_Buffer s = mk(SMEM, t, axis ? 1 : sn, axis ? sn : 1), d = mk(DMEM, t, axis ? 1 : dn, axis ? dn : 1);
    fill(&s, t, base);
    if (two >= 0) line(&s, t, axis, sn / 2, a);
    if (two > 0) line(&s, t, axis, sn / 2 + 1, b);
    printf("XM73 iscale #%d t=%d axis=%d %d>%d hq=%d k=%d", i, t, axis, sn, dn, hq, k);
    vImage_Error rc = scale(t, &s, &d, kvImageDoNotTile | HQ(hq));
    printf(" rc=%zd", rc);
    if (!rc) dump_line(&d, t, axis);
    printf("\n");
    return 1;
}
// ---- two: both passes non-trivial: Scale of a random image, whole destination ----
static const int TW[][4] = { { 20, 15, 30, 10 }, { 18, 12, 12, 18 } };
static int g_two(int i) {
    if (i >= 4 * 2 * 2) return 0;
    int hq = i % 2, k = i / 2 % 2, t = i / 4;
    const int *g = TW[k];
    vImage_Buffer s = mk(SMEM, t, g[0], g[1]), d = mk(DMEM, t, g[2], g[3]);
    uint32_t r = 1;   // LCG
    for (size_t y = 0; y < s.height; y++)
        for (size_t x = 0; x < s.width; x++) {
            r = r * 1664525u + 1013904223u;
            double v = t == T_U8 ? r >> 24 : t == T_U16 ? r >> 16 : t == T_S16 ? (int)(r >> 16) - 32768
                                                                              : (r >> 8) / 16777216.0;
            put(&s, t, x, y, v);
        }
    fill(&d, t, 0);
    printf("XM73 two #%d t=%d %dx%d>%dx%d hq=%d", i, t, g[0], g[1], g[2], g[3], hq);
    vImage_Error rc = scale(t, &s, &d, kvImageDoNotTile | HQ(hq));
    printf(" rc=%zd", rc);
    if (!rc) dump(&d, t);
    printf("\n");
    return 1;
}
// ---- affine: fn 0 float matrix, 1 double matrix, 2 Planar8; one axis changes, the source is constant across it ----
static vImage_Error warp(int fn, const vImage_Buffer *s, const vImage_Buffer *d, int axis, double scl, double t,
                         double slope, int hq) {
    // (x', y') = (a x + c y + tx, b x + d y + ty); slope is the term that moves the filtered axis along the other one
    double a = axis ? 1 : scl, dd = axis ? scl : 1, b = axis ? slope : 0, c = axis ? 0 : slope;
    double tx = axis ? 0 : t, ty = axis ? t : 0;
    vImage_Flags fl = EXT | HQ(hq);
    if (fn == 1) {
        vImage_AffineTransform_Double m = { a, b, c, dd, tx, ty };
        return vImageAffineWarpD_PlanarF(s, d, NULL, &m, 0.0f, fl);
    }
    vImage_AffineTransform m = { (float)a, (float)b, (float)c, (float)dd, (float)tx, (float)ty };
    if (fn == 2) return vImageAffineWarp_Planar8(s, d, NULL, &m, 0, fl);
    return vImageAffineWarp_PlanarF(s, d, NULL, &m, 0.0f, fl);
}
// source: sn along the axis, sm across; destination: dn along, dm across
static void warp_case(int fn, int axis, int hq, double scl, double t, double slope, int ramp, int sn, int sm, int dn,
                      int dm, int whole) {
    int ty = fn == 2 ? T_U8 : T_F32;
    vImage_Buffer s = mk(SMEM, ty, axis ? sm : sn, axis ? sn : sm), d = mk(DMEM, ty, axis ? dm : dn, axis ? dn : dm);
    if (ramp) fill_index(&s, ty, axis, ty == T_U8 ? 3 : 1);
    else {
        fill(&s, ty, 0);
        line(&s, ty, axis, sn / 2, ty == T_U8 ? 255 : 1);
    }
    fill(&d, ty, 0);
    vImage_Error rc = warp(fn, &s, &d, axis, scl, t, slope, hq);
    printf(" rc=%zd", rc);
    if (!rc) {
        if (whole) dump(&d, ty);
        else dump_line(&d, ty, axis);
    }
    printf("\n");
}
static int g_atr(int i) {
    if (i >= 4 * 384) return 0;
    int q = i % 384, hq = i / 384 % 2, axis = i / 768;
    int fn = q < 256 ? 0 : q < 320 ? 1 : 2;
    int k = q < 256 ? q : (q - (q < 320 ? 256 : 320)) * 4;
    printf("XM73 atr #%d fn=%d axis=%d hq=%d t=%d/256", i, fn, axis, hq, k);
    warp_case(fn, axis, hq, 1, k / 256.0, 0, 0, 32, 32, 32, 1, 0);
    return 1;
}
static const double AS[] = { 2, 0.5, 2.0 / 3, 1.5, 1.0 / 3, 5.0 / 7, 1.25 };
static int g_asc(int i) {
    if (i >= 3 * 2 * 2 * 7 * 2 * 2) return 0;
    int ramp = i % 2, tk = i / 2 % 2, a = i / 4 % 7, hq = i / 28 % 2, axis = i / 56 % 2, fn = i / 112;
    printf("XM73 asc #%d fn=%d axis=%d hq=%d a=%d tk=%d ramp=%d", i, fn, axis, hq, a, tk, ramp);
    warp_case(fn, axis, hq, AS[a], tk ? 0.3 : 0, 0, ramp, 64, 64, 64, 1, 0);
    return 1;
}
static const double SL[] = { 1.0 / 64, 1.0 / 256, 0.3 };
static int g_ash(int i) {
    if (i >= 3 * 2 * 2 * 3) return 0;
    int k = i % 3, hq = i / 3 % 2, axis = i / 6 % 2, fn = i / 12;
    printf("XM73 ash #%d fn=%d axis=%d hq=%d slope=%d", i, fn, axis, hq, k);
    warp_case(fn, axis, hq, 1, 0, SL[k], 0, 32, 64, 32, 64, 1);
    return 1;
}
static const double AL[] = { 0.7, 1.3, 1.0 / 3 };
static int g_along(int i) {
    if (i >= 2 * 2 * 3) return 0;
    int k = i % 3, axis = i / 3 % 2, fn = i / 6;
    printf("XM73 along #%d fn=%d axis=%d a=%d", i, fn, axis, k);
    warp_case(fn, axis, 0, AL[k], 0.1, 0, 1, 512, 4, 512, 1, 0);
    return 1;
}

// ---- runner: the cases run in a child; after a crash or timeout a new child goes on with the next case ----
typedef struct { const char *name; int (*fn)(int); } Group;
static const Group GROUPS[] = {
    { "xlog", g_xlog }, { "ramp", g_ramp }, { "off", g_off }, { "tr", g_tr }, { "imp", g_imp }, { "wt", g_wt },
    { "itab", g_itab }, { "iscale", g_iscale }, { "two", g_two }, { "atr", g_atr }, { "asc", g_asc }, { "ash", g_ash },
    { "along", g_along },
};
#define NGR ((int)(sizeof(GROUPS) / sizeof(GROUPS[0])))
static volatile struct { int next, cases, cut; } *sh;
static int crashes, cuts, parts, failed;
static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}
#define BUDGET 200.0
static double start;
static void cut(const char *group) {
    printf("cut: %s XM73\n", group);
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
        printf("\nXM73 %s #%d CRASH %s=%d\n", g->name, sh->next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
        crashes++;
        sh->cases++;
        sh->next++;
        if (++mine > 30) { cut(g->name); return; }   // too many crashes: the other groups still count
        if (now() - start > BUDGET) { sh->cut = 1; break; }
    }
    if (sh->cut) { printf("\n"); cut(g->name); return; }
    printf("XM73 %s end cases=%d crashes=%d\n", g->name, sh->cases, mine);
    parts++;
}

int main(void) {
    struct rlimit nocore = { 0, 0 };
    setrlimit(RLIMIT_CORE, &nocore);
    sh = mmap(NULL, sizeof(*sh), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANON, -1, 0);
    if (sh == MAP_FAILED) { printf("mmap failed\n"); return 1; }
    start = now();
    for (int q = 0; q < NGR; q++) run_part(&GROUPS[q]);
    printf("XM2-73 done parts=%d cut=%d crashes=%d seconds=%.0f\n", parts, cuts, crashes, now() - start);
    return failed;
}
