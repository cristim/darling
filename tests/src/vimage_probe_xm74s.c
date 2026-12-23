// CFLAGS: -w -framework Accelerate
// Prints the results of Darling's own vImage; proof branch only.
// XM2-74: the rules G-XM73 left open. vsweep/vtile: at which rows Scale's vertical pass takes one phase less (dsweep:
// the same for the vertical pass of the affine warps). quant: how
// float weights of OUR kernel become integer weights (no filter object is read, only the output). passes: order of the
// two integer passes. warp/edge: general matrices, a = 0, edge extent. types/fmt: every Scale and affine entry point.
// errs: error codes and flags. conv: kvImageTruncateKernel with a zero kept or full weight. Public API only.
//
// Line format: XM73 style: "XM74 <group> #<case> key=value ... [rc=N len=L v=hex]" and "XM74 <group> end cases=N
// crashes=M". v holds L characters: elements in fixed width hex, rows separated by '/'.
#include <Accelerate/Accelerate.h>
#include <math.h>
// not in Darling yet; the groups that need them are left out
#define vImageHorizontalShear_Planar16S(...) 1
#define vImageAffineWarpCG_ARGB16S(...) 1
#define vImageAffineWarpCG_ARGB16U(...) 1
#define vImageAffineWarpCG_ARGB8888(...) 1
#define vImageAffineWarpCG_ARGBFFFF(...) 1
#define vImageAffineWarpCG_Planar8(...) 1
#define vImageAffineWarpCG_PlanarF(...) 1
#define vImageAffineWarpD_ARGB16F(...) 1
#define vImageAffineWarpD_ARGB16S(...) 1
#define vImageAffineWarpD_ARGB16U(...) 1
#define vImageAffineWarpD_ARGB8888(...) 1
#define vImageAffineWarpD_ARGBFFFF(...) 1
#define vImageAffineWarpD_CbCr16F(...) 1
#define vImageAffineWarpD_Planar16F(...) 1
#define vImageAffineWarpD_Planar8(...) 1
#define vImageAffineWarpD_PlanarF(...) 1
#define vImageAffineWarp_ARGB16F(...) 1
#define vImageAffineWarp_ARGB16S(...) 1
#define vImageAffineWarp_ARGB16U(...) 1
#define vImageAffineWarp_ARGB8888(...) 1
#define vImageAffineWarp_ARGBFFFF(...) 1
#define vImageAffineWarp_CbCr16F(...) 1
#define vImageAffineWarp_Planar16F(...) 1
#define vImageAffineWarp_Planar8(...) 1
#define vImageAffineWarp_PlanarF(...) 1
typedef struct { float a, b, c, d, tx, ty; } vImage_AffineTransform;
#define vImageHorizontalShear_Planar8(...) 1
#define vImageHorizontalShear_PlanarF(...) 1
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
static uint8_t KMEM[1 << 20] __attribute__((aligned(64)));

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
static long outsize(void) {
    struct stat st;
    fflush(stdout);
    return fstat(1, &st) || !S_ISREG(st.st_mode) ? 0 : (long)st.st_size;
}
// rows [0, rows) of the buffer, elements [first, first + n) of each
static void dump(const vImage_Buffer *d, int t, size_t rows, size_t first, size_t n) {
    size_t len = rows * n * EL[t] * 2 + rows - 1;
    if (outsize() + (long)len > 14000000) { printf(" v=omitted_for_size"); return; }
    printf(" len=%zu v=", len);
    for (size_t y = 0; y < rows; y++) {
        if (y) printf("/");
        for (size_t x = first; x < first + n; x++) {
            uint32_t v = 0;
            memcpy(&v, (const uint8_t *)d->data + y * d->rowBytes + x * EL[t], EL[t]);
            printf("%0*x", EL[t] * 2, v);
        }
    }
}
// first column of a PlanarF result and the number of elements in other columns that differ from it; if there are
// any, also the leftmost column that has one
static void dump_column(const vImage_Buffer *d) {
    size_t uneven = 0, col = d->width;
    for (size_t y = 0; y < d->height; y++) {
        const float *row = (const float *)((const uint8_t *)d->data + y * d->rowBytes);
        for (size_t x = 1; x < d->width; x++)
            if (memcmp(row, row + x, 4)) {
                uneven++;
                if (x < col) col = x;
            }
    }
    printf(" uneven=%zu", uneven);
    if (uneven) {
        printf(" diffcol=%zu diffv=", col);
        for (size_t y = 0; y < d->height; y++) {
            uint32_t v;
            memcpy(&v, (const uint8_t *)d->data + y * d->rowBytes + col * 4, 4);
            printf("%s%08x", y ? "/" : "", v);
        }
    }
    dump(d, T_F32, d->height, 0, 1);
}

// ---- vsweep, vtile: Scale of a ramp of row numbers ----
static void vcase(int sn, int dn, int w, vImage_Flags fl) {
    vImage_Buffer s = mk(SMEM, 4, w, sn), d = mk(DMEM, 4, w, dn);
    for (int y = 0; y < sn; y++)
        for (int x = 0; x < w; x++) put(&s, T_F32, x, y, y);
    memset(d.data, 0, (size_t)dn * d.rowBytes);
    vImage_Error rc = vImageScale_PlanarF(&s, &d, NULL, fl);
    printf(" rc=%zd", rc);
    if (!rc) dump_column(&d);
    printf("\n");
}
static const int VS[][2] = { { 3, 1 }, { 3, 2 }, { 2, 3 }, { 3, 4 }, { 4, 3 } };
static const int VH[] = { 1, 2, 3, 4, 5, 7, 10, 16, 25, 40, 64, 100 };   // held-out ratios 5:3 and 7:5
static int g_vsweep(int i) {
    int k = i;
    for (int r = 0; r < 5; r++) {
        int n = 600 / VS[r][1];
        if (k >= n) { k -= n; continue; }
        int sn = VS[r][0] * (k + 1), dn = VS[r][1] * (k + 1);
        printf("XM74 vsweep #%d %d>%d", i, sn, dn);
        vcase(sn, dn, 1, kvImageDoNotTile);
        return 1;
    }
    if (k >= 2 * 12) return 0;
    int sn = (k < 12 ? 5 : 7) * VH[k % 12], dn = (k < 12 ? 3 : 5) * VH[k % 12];
    printf("XM74 vsweep #%d %d>%d", i, sn, dn);
    vcase(sn, dn, 1, kvImageDoNotTile);
    return 1;
}
static const int VD[] = { 12, 20, 30, 128, 320 }, VW[] = { 1, 3, 16, 64, 257, 1024 };
static int g_vtile(int i) {
    if (i >= 5 * 2 * 6 * 2 * 2) return 0;
    int hq = i % 2, dnt = i / 2 % 2, w = VW[i / 4 % 6], r = i / 24 % 2, dn = VD[i / 48];
    int sn = r ? dn * 3 / 2 : dn * 3;
    printf("XM74 vtile #%d %d>%d w=%d dnt=%d hq=%d", i, sn, dn, w, dnt, hq);
    vcase(sn, dn, w, (dnt ? kvImageDoNotTile : 0) | (hq ? kvImageHighQualityResampling : 0));
    return 1;
}

// ---- quant: our kernel returns chosen weights; 64 sheared lines read all 64 phases ----
#define NSET 25
static int qset, qcall;
static float replay[64][16];
static float unit(uint32_t r) { return (float)(r >> 8) / 16777216.0f; }
static float kwidth(int set) { return set == 13 ? 1.0f : set == 14 || set == 15 ? 8.0f : set == 20 ? 5.0f : 3.0f; }
// the weights of phase c for set, into y[0..n)
static void chosen(int set, int c, float *y, unsigned long n) {
    for (unsigned long i = 0; i < n; i++) y[i] = 0;
    if (n < 2 || n > 16) { if (n) y[0] = 1; return; }
    lcg_state = (uint32_t)(set * 1000 + c + 1);
    unsigned long m = n / 2 - 1;
    float half = (100.0f + c + 0.5f) / 16384.0f, t = c / 32.0f, sum = 0;
    switch (set) {
    case 0: y[m] = 0.7f; break;
    case 1: y[m] = 1.0f - half; y[m + 1] = half; break;
    case 2: y[m + 1] = (100.0f + c * 0.25f) / 16384.0f; y[m] = 1.0f - y[m + 1]; break;
    case 3: y[m + 1] = (c + 0.5f) / 16384.0f; y[m] = 1.0f - y[m + 1]; break;
    case 4: y[m + 1] = -half; y[m] = 1.0f + half; break;
    case 5: for (unsigned long i = 0; i <= c % n; i++) y[i] = 1; break;
    case 6: for (int i = 0; i < 3; i++) y[i + 1] = (float)(c + 1); break;
    case 7: y[m] = (float)(c + 1); y[m + 1] = (float)(64 - c); break;
    case 9: for (unsigned long i = 0; i < n; i++) y[i] = unit(lcg()) * (i == m || i == m + 1 ? 1.0f : -0.25f);
        y[m] += 1; break;
    case 10: for (unsigned long i = 0; i < n / 2; i++) y[i] = y[n - 1 - i] = unit(lcg()); break;
    case 16: y[1] = y[2] = (1000.0f + c + 0.5f) / 16384.0f; y[3] = 1.0f - 2.0f * y[1]; break;
    case 17: if (c & 1) { y[m] = -1; y[m + 1] = -t; } else { y[m] = 1; y[m + 1] = -1; y[0] = c / 64.0f; } break;
    case 18: y[m - 1] = y[m + 1] = -t; y[m] = 1.0f + 2.0f * t; break;
    case 19: case 20: for (unsigned long i = 0; i < n; i++) y[i] = replay[c % 64][i]; break;
    case 23: y[m - 1] = y[m] = y[m + 1] = 1.0f / 3.0f; y[m + 1] += c / 131072.0f; break;
    case 15: for (unsigned long i = 0; i <= c % n; i++) y[i] = 1; break;
    case 24: y[m] = y[m + 1] = (float)(41 + c); break;   // a half each, unless the reciprocal of the sum rounds down
    default:   // 8, 11, 12, 13, 14, 21, 22: positive random weights, 11/12/21/22 rescaled
        for (unsigned long i = 0; i < n; i++) sum += y[i] = unit(lcg());
        if (set == 11 || set == 12) for (unsigned long i = 0; i < n; i++) y[i] = y[i] / sum * (set == 11 ? 2.0f : 0.5f);
        if (set == 21 || set == 22) for (unsigned long i = 0; i < n; i++) y[i] *= set == 21 ? 1e-6f : 1e6f;
    }
}
static void kernel(const float *x, float *y, unsigned long n, void *u) {
    (void)x, (void)u;
    chosen(qset, qcall++, y, n);
}
#define QW 48
#define QM 24
#define QL (0.5f / 64.0f), (-1.0f / 64.0f)   // translate and slope: line i of 64 gets phase 63 - i
// reads the float weights of the default filter at scale 1, to replay them through our kernel
static int read_default(int hq) {
    vImage_Flags fl = hq ? kvImageHighQualityResampling : kvImageNoFlags;
    vImage_Buffer s = mk(SMEM, 4, QW, 64), d = mk(DMEM, 4, QW, 64);
    for (int y = 0; y < 64; y++)
        for (int x = 0; x < QW; x++) put(&s, T_F32, x, y, x == QM);
    ResamplingFilter f = vImageNewResamplingFilter(1.0f, fl);
    if (!f) return 0;
    vImage_Error rc = vImageHorizontalShear_PlanarF(&s, &d, 0, 0, QL, f, 0.0f, kvImageEdgeExtend | kvImageDoNotTile);
    vImageDestroyResamplingFilter(f);
    if (rc) return 0;
    int n = hq ? 10 : 6;
    for (int k = 0; k < 64; k++)
        for (int t = 0; t < n; t++)
            memcpy(&replay[k][t], (uint8_t *)d.data + (63 - k) * d.rowBytes + (QM + n / 2 - 1 - t) * 4, 4);
    return 1;
}
static int g_quant(int i) {
    static const int QT[] = { T_S16, T_U8, T_F32 };
    if (i >= NSET * 3) return 0;
    int set = i / 3, t = QT[i % 3];
    printf("XM74 quant #%d set=%d t=%d", i, set, t);
    if ((set == 19 || set == 20) && !read_default(set == 20)) { printf(" filter=NULL\n"); return 1; }
    float w = kwidth(set);
    size_t need = vImageGetResamplingFilterSize(1.0f, kernel, w, kvImageNoFlags);
    qset = set, qcall = 0;
    if (!need || need > sizeof(KMEM) ||
        vImageNewResamplingFilterForFunctionUsingBuffer((ResamplingFilter)KMEM, 1.0f, kernel, w, NULL, kvImageNoFlags)) {
        printf(" filter=NULL\n");
        return 1;
    }
    vImage_Buffer s = mk(SMEM, EL[t], QW, 64), d = mk(DMEM, EL[t], QW, 64);
    for (int y = 0; y < 64; y++)
        for (int x = 0; x < QW; x++) put(&s, t, x, y, x != QM ? 0 : t == T_S16 ? 16384 : t == T_U8 ? 255 : 1);
    memset(d.data, 0, 64 * d.rowBytes);
    ResamplingFilter f = (ResamplingFilter)KMEM;
    vImage_Flags fl = kvImageEdgeExtend | kvImageDoNotTile;
    vImage_Error rc = t == T_S16 ? vImageHorizontalShear_Planar16S(&s, &d, 0, 0, QL, f, 0, fl)
                      : t == T_U8 ? vImageHorizontalShear_Planar8(&s, &d, 0, 0, QL, f, 0, fl)
                                : vImageHorizontalShear_PlanarF(&s, &d, 0, 0, QL, f, 0.0f, fl);
    printf(" calls=%d rc=%zd", qcall, rc);
    if (!rc) dump(&d, t, 64, QM - 9, 18);
    printf("\n");
    return 1;
}

// ---- passes: Scale of a random image in both directions ----
static const int PBIG[][2] = { { 96, 24 }, { 24, 96 }, { 192, 16 }, { 16, 192 } };
static const int PRAT[][4] = { { 1, 2, 1, 2 }, { 2, 3, 3, 2 }, { 3, 2, 2, 3 }, { 2, 1, 1, 2 }, { 1, 2, 2, 1 } };
static const int PSZ[] = { 12, 16, 24, 36, 48 };
static int g_passes(int i) {
    if (i >= 45 * 3 * 2) return 0;
    int hq = i % 2, t = i / 2 % 3, q = i / 6, w0 = 24, h0 = 24, w1, h1;
    if (q < 25) w1 = PSZ[q % 5], h1 = PSZ[q / 5];
    else {
        const int *g = PBIG[(q - 25) / 5], *r = PRAT[(q - 25) % 5];
        w0 = g[0], h0 = g[1], w1 = w0 * r[0] / r[1], h1 = h0 * r[2] / r[3];
    }
    vImage_Buffer s = mk(SMEM, EL[t], w0, h0), d = mk(DMEM, EL[t], w1, h1);
    lcg_state = 1;
    fill_random(&s, t, w0);
    memset(d.data, 0, (size_t)h1 * d.rowBytes);
    vImage_Flags fl = kvImageDoNotTile | (hq ? kvImageHighQualityResampling : 0);
    printf("XM74 passes #%d t=%d %dx%d>%dx%d hq=%d", i, t, w0, h0, w1, h1, hq);
    vImage_Error rc = t == T_U8 ? vImageScale_Planar8(&s, &d, NULL, fl)
                      : t == T_U16 ? vImageScale_Planar16U(&s, &d, NULL, fl) : vImageScale_Planar16S(&s, &d, NULL, fl);
    printf(" rc=%zd", rc);
    if (!rc) dump(&d, t, h1, 0, w1);
    printf("\n");
    return 1;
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
#define AF_(id, call) SC(id, 1)
#define AD_(id, call) SC(id, 1)
#define AC_(id, call) SC(id, 1)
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
static const double TM[6] = { 0.9, 0.35, -0.3, 1.15, 1.25, -0.75 };   // a b c d tx ty
// half values that need care: zeros, one, infinities, a NaN, the smallest and largest subnormal and normal
static const uint16_t HSPECIAL[] = { 0x0000, 0x8000, 0x3c00, 0x7c00, 0xfc00, 0x7e00, 0x0001, 0x03ff, 0x0400, 0x7bff };
static int g_types(int i) {
    if (i >= 36 * 2 * 2 + 12 * 2) return 0;
    // the last 24: the 12 Scale functions again, at a size where the smaller intermediate image is vertical-first
    int vf = i >= 36 * 2 * 2, k = i - 36 * 2 * 2;
    int special = vf ? 0 : i % 2, hq = vf ? k % 2 : i / 2 % 2, f = vf ? k / 2 : i / 4;
    int t = FN[f].t, ch = FN[f].ch, aff = FN[f].aff, dw = aff ? 14 : vf ? 15 : 9, dh = aff ? 12 : vf ? 7 : 15;
    vImage_Buffer s = mk(SMEM, EL[t] * ch, 13, 11), d = mk(DMEM, EL[t] * ch, dw, dh);
    lcg_state = 7;
    fill_random(&s, t, 13 * ch);
    if (special) {   // one special element per row, on a diagonal
        for (int y = 0; y < 11; y++) {
            double v = t == T_F16 ? HSPECIAL[y % 10] : t == T_F32 ? (y & 1 ? 1e30 : -1e30) : t == T_U8 ? 255
                       : t == T_U16 ? 65535 : t == T_S16 ? (y & 1 ? 32767 : -32768) : 0xffffffffu;
            put(&s, t, (y * ch + y) % (13 * ch), y, v);
        }
    }
    memset(d.data, 0xA5, (size_t)dh * d.rowBytes);
    printf("XM74 types #%d fn=%s special=%d hq=%d dst=%dx%d", i, FN[f].name, special, hq, dw, dh);
    vImage_Flags fl = kvImageDoNotTile | (hq ? kvImageHighQualityResampling : 0) | (aff ? kvImageBackgroundColorFill : 0);
    vImage_Error rc = FN[f].fn(&s, &d, aff ? TM : NULL, fl);
    printf(" rc=%zd", rc);
    if (!rc) dump(&d, t, dh, 0, (size_t)dw * ch);
    printf("\n");
    return 1;
}
// ---- fmt: one-dimensional impulses for the formats whose arithmetic is not known ----
static const int FR[][2] = { { 16, 32 }, { 32, 16 }, { 30, 20 } };
static const uint32_t X10V[] = { 0x3fffffff, 0x3ff00000, 0x000ffc00, 0x000003ff, 0xc0000000, 0x20080200, 0x00100401,
                                 0x15555555 };
static int g_fmt(int i) {
    static const int F[] = { 10, 11, 6 };   // CbCr8, XRGB2101010W, CbCr16U
    if (i >= 3 * 3 * 2 * 8) return 0;
    int k = i % 8, axis = i / 8 % 2, r = i / 16 % 3, f = F[i / 48];
    int t = FN[f].t, ch = FN[f].ch, sn = FR[r][0], dn = FR[r][1];
    vImage_Buffer s = mk(SMEM, EL[t] * ch, axis ? 1 : sn, axis ? sn : 1), d = mk(DMEM, EL[t] * ch, axis ? 1 : dn, axis ? dn : 1);
    double top = t == T_U8 ? 255 : 65535;
    for (int p = 0; p < sn; p++)
        for (int c = 0; c < ch; c++) {
            double v;
            if (t == T_X10) v = p == sn / 2 ? X10V[k] : k == 7 ? 0x2aaaaaaa : 0;
            else if (k < 4) v = p == sn / 2 ? (c ? top - k * 61 : top / (k + 1)) : 0;
            else if (k < 6) v = p == sn / 2 ? (c ? 1 : 0) : (k == 4 ? top : top / 2);
            else v = p == sn / 2 || (k == 7 && p == sn / 2 + 1) ? top - c * 53 : c * 7;
            put(&s, t, axis ? c : p * ch + c, axis ? p : 0, v);
        }
    memset(d.data, 0, d.height * d.rowBytes);
    printf("XM74 fmt #%d fn=%s axis=%d %d>%d k=%d", i, FN[f].name, axis, sn, dn, k);
    vImage_Error rc = FN[f].fn(&s, &d, NULL, kvImageDoNotTile);
    printf(" rc=%zd", rc);
    if (!rc) dump(&d, t, d.height, 0, d.width * ch);
    printf("\n");
    return 1;
}

// ---- warp: general matrices on a 16x13 source, 24x21 destination ----
static const double WM[28][4] = {   // a b c d
    { 1, 0, 0, 1 }, { 0, 1, -1, 0 }, { -1, 0, 0, -1 }, { 0, -1, 1, 0 }, { -1, 0, 0, 1 }, { 1, 0, 0, -1 }, { 0, 1, 1, 0 },
    { 0, 1.5, -1.5, 0 }, { 0, 0.5, -2, 0 }, { 0.001, 1, -1, 0.001 }, { 0.25, 1, -1, 0.25 }, { 1, 1, -1, 0.001 },
    { 0.86602540378443865, 0.5, -0.5, 0.86602540378443865 }, { 0.70710678118654757, 0.70710678118654757, -0.70710678118654757, 0.70710678118654757 },
    { 0.5, 0.86602540378443865, -0.86602540378443865, 0.5 }, { 0.17364817766693036, 0.98480775301220802, -0.98480775301220802, 0.17364817766693036 },
    { -0.5, 0.86602540378443865, -0.86602540378443865, -0.5 }, { 1.2, 0.3, -0.4, 0.8 }, { 0.8, -0.6, 0.45, 1.3 }, { -1.25, 0, 0, 0.75 },
    { 0.75, 0, 0, -1.25 }, { 1, 0.5, 0.5, 1 }, { 1, 1, 0, 1 }, { 1, 0, 1, 1 }, { 2, 0, 0, 0.5 }, { 1, 0.3, 0, 0 }, { 0, 0, 0, 0.5 },
    { 0.3, 0.3, 0.3, 0.3 },
};
// maps the source centre to the destination centre, then shifts
static void matrix_of(const double *w, double sx, double sy, double *m) {
    const double scx = 8, scy = 6.5, dcx = 12, dcy = 10.5;   // centres of 16x13 and 24x21
    m[0] = w[0], m[1] = w[1], m[2] = w[2], m[3] = w[3];
    m[4] = dcx - (w[0] * scx + w[2] * scy) + sx;
    m[5] = dcy - (w[1] * scx + w[3] * scy) + sy;
}
static int g_warp(int i) {
    if (i >= 28 * 2 * 2 * 2 + 28 * 2) return 0;
    int u8 = i >= 224, k = u8 ? i - 224 : i;
    int ramp = k % 2, hq = u8 ? 0 : k / 2 % 2, shift = u8 ? 1 : k / 4 % 2, a = u8 ? k / 2 : k / 8;
    int t = u8 ? T_U8 : T_F32;
    vImage_Buffer s = mk(SMEM, EL[t], 16, 13), d = mk(DMEM, EL[t], 24, 21);
    for (int y = 0; y < 13; y++)
        for (int x = 0; x < 16; x++)
            put(&s, t, x, y, ramp ? x + 16 * y : x == 11 && y == 4 ? (u8 ? 255 : 1) : 0);
    memset(d.data, 0, 21 * d.rowBytes);
    double m[6];
    matrix_of(WM[a], shift ? 0.3 : 0, shift ? 0.7 : 0, m);
    printf("XM74 warp #%d t=%d a=%d shift=%d hq=%d ramp=%d", i, t, a, shift, hq, ramp);
    vImage_Flags fl = kvImageBackgroundColorFill | kvImageDoNotTile | (hq ? kvImageHighQualityResampling : 0);
    // background 0 for both types
    vImage_AffineTransform tf = { (float)m[0], (float)m[1], (float)m[2], (float)m[3], (float)m[4], (float)m[5] };
    vImage_Error rc = u8 ? vImageAffineWarp_Planar8(&s, &d, NULL, &tf, 0, fl) : vImageAffineWarp_PlanarF(&s, &d, NULL, &tf, 0.0f, fl);
    printf(" rc=%zd", rc);
    if (!rc) dump(&d, t, 21, 0, 24);
    printf("\n");
    return 1;
}
// ---- edge: a random 16x13 source partly or wholly outside what the matrix reads ----
static const double EM[8][4] = { { 1, 0, 0, 1 }, { 0.5, 0, 0, 0.5 }, { 2, 0, 0, 2 }, { 1, 0, 0.5, 1 }, { 1, 0.5, 0, 1 },
    { 0.86602540378443865, 0.5, -0.5, 0.86602540378443865 }, { 0, 1, -1, 0 }, { 1.5, 0, 0, 0.5 } };
static const double ET[3][2] = { { 0, 0 }, { -11.5, -10.25 }, { 12.5, 11.75 } };
static int g_edge(int i) {
    if (i >= 8 * 3 * 3 * 2) return 0;
    int hq = i % 2, flag = i / 2 % 3, tr = i / 6 % 3, a = i / 18;
    vImage_Buffer s = mk(SMEM, 4, 16, 13), d = mk(DMEM, 4, 24, 21);
    lcg_state = 3;
    fill_random(&s, T_F32, 16);
    memset(d.data, 0, 21 * d.rowBytes);
    double m[6];
    matrix_of(EM[a], ET[tr][0], ET[tr][1], m);
    printf("XM74 edge #%d a=%d tr=%d flag=%d hq=%d", i, a, tr, flag, hq);
    vImage_Flags fl = (flag == 0 ? kvImageBackgroundColorFill : flag == 1 ? kvImageEdgeExtend : kvImageNoFlags) |
                      kvImageDoNotTile | (hq ? kvImageHighQualityResampling : 0);
    vImage_AffineTransform tf = { (float)m[0], (float)m[1], (float)m[2], (float)m[3], (float)m[4], (float)m[5] };
    vImage_Error rc = vImageAffineWarp_PlanarF(&s, &d, NULL, &tf, 7.0f, fl);
    printf(" rc=%zd", rc);
    if (!rc) dump(&d, T_F32, 21, 0, 24);
    printf("\n");
    return 1;
}

// ---- dsweep: vertical-only affine warp of a one-column ramp; the last 20 repeat D cases through the CG entry ----
static void acase(int fn, int sn, int dn, double ty) {   // fn: 0 D, 1 float, 2 CG
    static const entry_fn E[] = { d0, f0, c0 };
    vImage_Buffer s = mk(SMEM, 4, 1, sn), d = mk(DMEM, 4, 1, dn);
    for (int y = 0; y < sn; y++) put(&s, T_F32, 0, y, y);
    memset(d.data, 0, (size_t)dn * d.rowBytes);
    double m[6] = { 1, 0, 0, (double)dn / sn, 0, ty };
    printf(" %d>%d fn=%s ty=%g", sn, dn, fn == 0 ? "D" : fn == 1 ? "F" : "CG", ty);
    vImage_Error rc = E[fn](&s, &d, m, kvImageEdgeExtend | kvImageDoNotTile);
    printf(" rc=%zd", rc);
    if (!rc) dump_column(&d);
    printf("\n");
}
#define NDS (482 * 4)   // 200 + 100 + 66 + 50 + 66 sizes, two functions, two translations
static int g_dsweep(int i) {
    if (i >= NDS + 20) return 0;
    printf("XM74 dsweep #%d", i);
    if (i >= NDS) {
        int j = i - NDS, r = j / 4, k = (j / 2 % 2 ? 120 : 30) / VS[r][1];
        acase(2, VS[r][0] * k, VS[r][1] * k, j % 2 ? 0.3 : 0);
        return 1;
    }
    int k = i / 4, r = 0;
    while (k >= 200 / VS[r][1]) k -= 200 / VS[r++][1];
    acase(i % 2, VS[r][0] * (k + 1), VS[r][1] * (k + 1), i / 2 % 2 ? 0.3 : 0);
    return 1;
}

// ---- errs: arguments, flags and error codes of the 36 entry points ----
#define NERR 24
static const vImage_Flags EFL[] = { kvImageNoFlags, kvImageLeaveAlphaUnchanged, kvImageCopyInPlace,
    kvImageBackgroundColorFill, kvImageEdgeExtend, kvImageBackgroundColorFill | kvImageEdgeExtend, kvImageTruncateKernel,
    kvImageGetTempBufferSize | kvImageEdgeExtend, 0x40000000 | kvImageEdgeExtend,
    kvImageHighQualityResampling | kvImageEdgeExtend, kvImageDoNotTile | kvImageEdgeExtend };
static int g_errs(int i) {
    if (i >= 36 * NERR) return 0;
    int e = i % NERR, f = i / NERR, px = EL[FN[f].t] * FN[f].ch;
    vImage_Buffer s = mk(SMEM, px, 8, 8), d = mk(DMEM, px, 8, 8);
    memset(s.data, 0x11, 8 * s.rowBytes);
    memset(d.data, 0xA5, 8 * d.rowBytes);
    double m[6] = { 1, 0, 0, 1, 0.5, 0.5 };
    const vImage_Buffer *sp = &s, *dp = &d;
    const double *mp = FN[f].aff ? m : NULL;
    vImage_Flags fl = e >= 12 && e < 23 ? EFL[e - 12] : kvImageEdgeExtend;
    if (e == 1) sp = NULL;
    if (e == 2) dp = NULL;
    if (e == 3) s.data = NULL;
    if (e == 4) d.data = NULL;
    if (e == 5) mp = NULL;
    if (e == 6) s.width = 0;
    if (e == 7) s.height = 0;
    if (e == 8) d.width = 0;
    if (e == 9) d.height = 0;
    if (e == 10) s.rowBytes = s.width * px - 1;
    if (e == 11) d.rowBytes = d.width * px - 1;
    uint8_t was[8 * 8 * 16];   // in place: random source bytes, so that a write of any result shows
    if (e == 23) {
        lcg_state = 5;
        for (size_t b = 0; b < 8 * 8 * (size_t)px; b++) was[b] = SMEM[MARGIN + b] = lcg() >> 24;
        d.data = s.data;
    }
    printf("XM74 errs #%d fn=%s e=%d", i, FN[f].name, e);
    fflush(stdout);
    vImage_Error rc = FN[f].fn(sp, dp, mp, fl);
    size_t changed = 0;
    // bytes of the destination that differ from what was there before (in place: the source bytes)
    for (size_t b = 0; b < 8 * 8 * (size_t)px; b++) changed += e == 23 ? SMEM[MARGIN + b] != was[b] : DMEM[MARGIN + b] != 0xA5;
    printf(" rc=%zd changed=%zu\n", rc, changed);
    return 1;
}
// ---- conv: kvImageTruncateKernel when the kept or the full kernel weight is zero ----
static const int16_t CK[3][3] = { { -1, 0, 1 }, { 1, -1, 1 }, { 2, -2, 3 } };   // the third: kept 0 with full weight 3
static const int CN[] = { 1, 2, 3, 4, 5, 8, 16, 17, 33 };
static int g_conv(int i) {
    if (i >= 3 * 3 * 2 * 9 * 2 * 2 * 2) return 0;
    int fl2 = i % 2, v = i / 2 % 2, div = i / 4 % 2 + 1, n = CN[i / 8 % 9], vert = i / 72 % 2, k = i / 144 % 3, f = i / 432;
    int ch = f == 1 ? 1 : 4, w = vert ? 3 : n, h = vert ? n : 3;
    vImage_Buffer s = mk(SMEM, ch, w, h), d = mk(DMEM, ch, w, h);
    for (int y = 0; y < h; y++)
        for (int x = 0; x < w * ch; x++)   // v: 0 distinct values, 1 two constants (printed as two=, v= is the values field)
            put(&s, T_U8, x, y, v ? (x % ch ? 100 : 200) : (37 * (x / ch) + 59 * y + 11 * (x % ch) + 5) % 251);
    memset(d.data, 0xA5, (size_t)h * d.rowBytes);
    uint32_t kh = vert ? 3 : 1, kw = vert ? 1 : 3;
    int bias = f == 2 && v ? 100 : 0;
    vImage_Flags fl = kvImageTruncateKernel | (fl2 ? kvImageLeaveAlphaUnchanged : 0);
    printf("XM74 conv #%d f=%d k=%d vert=%d n=%d div=%d two=%d la=%d bias=%d", i, f, k, vert, n, div, v, fl2, bias);
    Pixel_8888 bg = { 9, 9, 9, 9 };
    vImage_Error rc = f == 0 ? vImageConvolve_ARGB8888(&s, &d, NULL, 0, 0, CK[k], kh, kw, div, bg, fl)
                      : f == 1 ? vImageConvolve_Planar8(&s, &d, NULL, 0, 0, CK[k], kh, kw, div, 9, fl)
                               : vImageConvolveWithBias_ARGB8888(&s, &d, NULL, 0, 0, CK[k], kh, kw, div, bias, bg, fl);
    printf(" rc=%zd", rc);
    if (!rc) dump(&d, T_U8, h, 0, (size_t)w * ch);
    printf("\n");
    return 1;
}

// ---- runner: the cases run in a child; after a crash or timeout a new child goes on with the next case ----
typedef struct { const char *name; int (*fn)(int); int maxcrash; } Group;
static const Group GROUPS[] = {
    { "vtile", g_vtile, 30 }, { "passes", g_passes, 30 }, { "types", g_types, 40 }, { "fmt", g_fmt, 30 },
    { "conv", g_conv, 30 }, { "vsweep", g_vsweep, 30 }, { "errs", g_errs, 200 },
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
    printf("cut: %s XM74\n", group);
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
        printf("\nXM74 %s #%d CRASH %s=%d\n", g->name, sh->next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
        crashes++;
        sh->cases++;
        sh->next++;
        if (++mine > g->maxcrash) { cut(g->name); return; }   // too many crashes: the other groups still count
        if (now() - start > BUDGET) { sh->cut = 1; break; }
    }
    if (sh->cut) { printf("\n"); cut(g->name); return; }
    printf("XM74 %s end cases=%d crashes=%d\n", g->name, sh->cases, mine);
    parts++;
}

int main(void) {
    struct rlimit nocore = { 0, 0 };
    setrlimit(RLIMIT_CORE, &nocore);
    sh = mmap(NULL, sizeof(*sh), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANON, -1, 0);
    if (sh == MAP_FAILED) { printf("mmap failed\n"); return 1; }
    start = now();
    for (int q = 0; q < NGR; q++) run_part(&GROUPS[q]);
    printf("XM2-74 done parts=%d cut=%d crashes=%d seconds=%.0f\n", parts, cuts, crashes, now() - start);
    return failed;
}
