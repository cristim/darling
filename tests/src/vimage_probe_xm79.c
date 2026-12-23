// CFLAGS: -w -framework Accelerate
// XM2-79: vImagePNGDecompressionFilter (png, pngerr), the four vImageRichardsonLucyDeConvolve functions (rl: iterations and kernels;
// rledge: edges and regions; rlimage: zeros; rldiv: divisors; rlmore; rltile; rlzero) and vImageConvolve(WithBias)_ARGB16F (conv).
// errs: arguments of the last six. Declarations follow developer.apple.com/documentation/accelerate.
//
// Line format: "XM79 <group> #<case> key=value ... rc=N rows=R", then R lines "XM79 <group> #<case> row=Y v=hex", then
// "XM79 <group> end cases=N crashes=M".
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
        printf("XM79 %s #%d row=%zu v=", g, i, y);
        for (size_t x = 0; x < n; x++) {
            uint32_t v = 0;
            memcpy(&v, (const uint8_t *)d->data + y * d->rowBytes + x * EL[t], EL[t]);
            printf("%0*x", EL[t] * 2, v);
        }
        printf("\n");
    }
}

typedef const vImage_Buffer *Buf;
typedef vImagePixelCount N;
// declarations from Apple's public pages; the functions are looked up so that one that is missing prints rc=absent
typedef vImage_Error (*PngF)(Buf, N, N, uint32_t, uint32_t, uint32_t, vImage_Flags);
typedef vImage_Error (*RlF)(Buf, Buf, void *, N, N, const float *, const float *, uint32_t, uint32_t, uint32_t, uint32_t, float, uint32_t, vImage_Flags);
typedef vImage_Error (*RlFFFF)(Buf, Buf, void *, N, N, const float *, const float *, uint32_t, uint32_t, uint32_t, uint32_t, const float *, uint32_t, vImage_Flags);
typedef vImage_Error (*Rl8)(Buf, Buf, void *, N, N, const int16_t *, const int16_t *, uint32_t, uint32_t, uint32_t, uint32_t, int32_t, int32_t, uint8_t, uint32_t, vImage_Flags);
typedef vImage_Error (*Rl8888)(Buf, Buf, void *, N, N, const int16_t *, const int16_t *, uint32_t, uint32_t, uint32_t, uint32_t, int32_t, int32_t, const uint8_t *, uint32_t, vImage_Flags);
typedef vImage_Error (*Conv)(Buf, Buf, void *, N, N, const float *, uint32_t, uint32_t, const uint16_t *, vImage_Flags);
typedef vImage_Error (*ConvB)(Buf, Buf, void *, N, N, const float *, uint32_t, uint32_t, float, const uint16_t *, vImage_Flags);
static PngF png;
static RlF rlf;
static RlFFFF rlffff;
static Rl8 rl8;
static Rl8888 rl8888;
static Conv conv;
static ConvB convb;
static void lookup(void) {
    png = (PngF)dlsym(RTLD_DEFAULT, "vImagePNGDecompressionFilter");
    rlf = (RlF)dlsym(RTLD_DEFAULT, "vImageRichardsonLucyDeConvolve_PlanarF");
    rlffff = (RlFFFF)dlsym(RTLD_DEFAULT, "vImageRichardsonLucyDeConvolve_ARGBFFFF");
    rl8 = (Rl8)dlsym(RTLD_DEFAULT, "vImageRichardsonLucyDeConvolve_Planar8");
    rl8888 = (Rl8888)dlsym(RTLD_DEFAULT, "vImageRichardsonLucyDeConvolve_ARGB8888");
    conv = (Conv)dlsym(RTLD_DEFAULT, "vImageConvolve_ARGB16F");
    convb = (ConvB)dlsym(RTLD_DEFAULT, "vImageConvolveWithBias_ARGB16F");
}
#define BGF kvImageBackgroundColorFill
#define EXT kvImageEdgeExtend
#define DNT kvImageDoNotTile
#define TMP kvImageGetTempBufferSize
static const vImage_Flags EDGE[4] = { kvImageCopyInPlace, kvImageTruncateKernel, BGF, EXT };
// prints the result; the caller has printed the header without its end
static int result(const char *g, int i, vImage_Error rc, const vImage_Buffer *d, int t, size_t n) {
    printf(" rc=%zd", rc);
    if (rc) printf(" rows=0\n");
    else rows(g, i, d, t, n);
    return 1;
}
#define ABSENT(f) if (!(f)) { printf(" rc=absent rows=0\n"); return 1; } fflush(stdout)

// ---- PNG: whole buffers with 5 bytes of padding a row are printed, so a write outside the scanlines or the width shows
static int png_case(const char *g, int i, uint32_t bpp, uint32_t type, size_t w, size_t first, size_t count, uint32_t method, vImage_Flags fl) {
    size_t bytes = (w * bpp + 7) / 8 + 5, h = 9;
    vImage_Buffer b = { DMEM + MARGIN, h, w, bytes };
    vImage_Buffer all = { DMEM + MARGIN, h, bytes, bytes };
    lcg_state = 7 + bpp, fill_random(&all, T_U8, bytes);
    printf("XM79 %s #%d dst=%zux%zu bpp=%u type=%u w=%zu first=%zu count=%zu method=%u flags=%x", g, i, bytes, h, bpp, type, w, first, count, method, (unsigned)fl);
    ABSENT(png);
    return result(g, i, png(&b, first, count, bpp, method, type, fl), &all, T_U8, bytes);
}
static int g_png(int i) {
    static const uint32_t BPP[12] = { 1, 2, 4, 8, 16, 24, 32, 48, 64, 96, 128, 12 };
    static const int R[3][2] = { { 0, 9 }, { 3, 4 }, { 8, 1 } };
    return i < 12 * 6 * 3 && png_case("png", i, BPP[i / 18], i / 3 % 6, 21, R[i % 3][0], R[i % 3][1], 0, DNT);
}
static int g_pngerr(int i) {
    static const struct { uint32_t bpp, type, w, first, count, method, fl; } C[] = {
        { 24, 1, 21, 0, 9, 1, 0 }, { 24, 6, 21, 0, 9, 0, 0 }, { 24, 1, 21, 5, 9, 0, 0 }, { 24, 2, 21, 9, 1, 0, 0 }, { 24, 1, 21, 0, 0, 0, 0 },
        { 0, 1, 21, 0, 9, 0, 0 }, { 40, 1, 21, 0, 9, 0, 0 }, { 24, 1, 0, 0, 9, 0, 0 }, { 24, 2, 21, 0, 9, 0, 0x8000 }, { 24, 2, 21, 0, 9, 0, TMP },
        { 24, 2, 21, 0, 9, 0, EXT }, { 256, 1, 5, 0, 9, 0, 0 }, { 24, 4, 1, 0, 9, 0, 0 }, { 32, 3, 300, 0, 9, 0, 0 } };
    return i < 14 && png_case("pngerr", i, C[i].bpp, C[i].type, C[i].w, C[i].first, C[i].count, C[i].method, C[i].fl);
}

// ---- Richardson-Lucy
typedef struct { int h, w; float f[15]; } K;
// one tap; a cross; no symmetry; one tap away from the centre (shows which way a kernel is applied); 3 x 5; not normalised
static const K KS[7] = { { 1, 1, { 1 } }, { 3, 3, { 1, 2, 1, 2, 4, 2, 1, 2, 1 } }, { 3, 3, { 5, 1, 0, 3, 4, 1, 0, 2, 0 } }, { 3, 3, { 0, 0, 16, 0, 0, 0, 0, 0, 0 } },
    { 3, 5, { 1, 1, 2, 1, 0, 0, 2, 3, 2, 1, 1, 0, 1, 1, 0 } }, { 3, 3, { 2, 4, 2, 4, 8, 4, 2, 4, 2 } },
    { 3, 3, { 0, -2, 0, -2, 24, -2, 0, -2, 0 } } };   // the last one has negative taps
static float kf[2][15];
static int16_t k8[2][15];
// kernel k in slot 0 and its rotation by half a turn in slot 1: over 16 as floats, whole numbers for the 8 bit functions
static void kernels(int k) {
    int n = KS[k].h * KS[k].w;
    for (int j = 0; j < n; j++) {
        kf[0][j] = kf[1][n - 1 - j] = k ? KS[k].f[j] / 16 : KS[k].f[j];
        k8[0][j] = k8[1][n - 1 - j] = (int16_t)KS[k].f[j];
    }
}
static const float BGFV[4] = { 0.5f, 0.25f, 0.75f, 1 };
static const uint8_t BG8[4] = { 90, 40, 200, 255 };
static const uint16_t HBG[4] = { 0x3800, 0x3400, 0x3a00, 0x3c00 };
// t: 0 PlanarF, 1 ARGBFFFF, 2 Planar8, 3 ARGB8888. second: 0 NULL, 1 the kernel turned round, 2 the kernel itself, 3 kernel 1.
// image: 0 random from a quarter of the range up, 1 random with zeros, 2 one bright pixel on a dark level, 3 one value,
// 4 as 0 with a block of 7 x 7 zeros, wider than any kernel. div, div2: -1 is the sum of the taps. temp: pass a buffer of
// the size the function asks for. hash: print a hash of every row in place of its pixels
static uint8_t TMEM[ARENA] __attribute__((aligned(64)));
static int rl_case(const char *g, int i, int t, const int *z, int k, int second, int iter, int image, int div, int div2, int temp, int hash, vImage_Flags fl) {
    int ch = t & 1 ? 4 : 1, e = t < 2 ? T_F32 : T_U8;
    vImage_Buffer s = mk(SMEM, ch * EL[e], z[0], z[1]), d = mk(DMEM, ch * EL[e], z[2], z[3]);
    int cx = (int)s.width / 2, cy = (int)s.height / 2;
    lcg_state = 23;
    for (int y = 0; y < (int)s.height; y++)
        for (int x = 0; x < (int)s.width * ch; x++) {
            double r = (lcg() >> 24) / 256.0, v = 0.25 + r * 0.75;
            int px = x / ch;
            if (image == 1) v = r < 0.3 ? 0 : r;
            else if (image == 2) v = y == cy && px == cx ? 0.9 : 0.1;
            else if (image == 3) v = 0.5;
            else if (image == 4 && abs(px - cx) < 4 && abs(y - cy) < 4) v = 0;
            put(&s, e, x, y, e == T_F32 ? v : (double)(int)(v * 255));
        }
    memset(d.data, 0xA5, d.height * d.rowBytes);
    kernels(k);
    uint32_t h = KS[k].h, w = KS[k].w, h2 = second ? h : 0, w2 = second ? w : 0;
    const float *f2 = second ? kf[second == 1] : NULL;
    const int16_t *i2 = second ? k8[second == 1] : NULL;
    static float f3[9];
    static int16_t i3[9];
    if (second == 3) {
        for (int j = 0; j < 9; j++) f3[j] = KS[1].f[j] / 16, i3[j] = (int16_t)KS[1].f[j];
        f2 = f3, i2 = i3, h2 = w2 = 3;
    }
    int32_t sum = k ? 16 : 1, dv = div < 0 ? sum : div, dv2 = div2 < 0 ? sum : div2;
    printf("XM79 %s #%d t=%d src=%dx%d dst=%dx%d off=%d,%d k=%d second=%d iter=%d image=%d div=%d div2=%d temp=%d flags=%x", g, i, t, z[0], z[1], z[2], z[3], z[4], z[5], k, second, iter, image, (int)dv, (int)dv2, temp, (unsigned)fl);
    vImage_Error rc = 0;
    for (int pass = temp ? 0 : 1; pass < 2; pass++) {   // pass 0 asks for the size
        vImage_Flags f = pass ? fl : fl | TMP;
        void *tmp = temp && pass ? TMEM : NULL;
        if (t == 0) { ABSENT(rlf); rc = rlf(&s, &d, tmp, z[4], z[5], kf[0], f2, h, w, h2, w2, BGFV[0], iter, f); }
        else if (t == 1) { ABSENT(rlffff); rc = rlffff(&s, &d, tmp, z[4], z[5], kf[0], f2, h, w, h2, w2, BGFV, iter, f); }
        else if (t == 2) { ABSENT(rl8); rc = rl8(&s, &d, tmp, z[4], z[5], k8[0], i2, h, w, h2, w2, dv, dv2, BG8[0], iter, f); }
        else { ABSENT(rl8888); rc = rl8888(&s, &d, tmp, z[4], z[5], k8[0], i2, h, w, h2, w2, dv, dv2, BG8, iter, f); }
        if (!pass) {
            printf(" size=%zd", rc);
            if (rc < 0 || rc > ARENA) { printf(" rc=%zd rows=0\n", rc < 0 ? rc : -1); return 1; }
            memset(TMEM, 0xA5, ARENA);
        }
    }
    if (!hash || rc) return result(g, i, rc, &d, e, d.width * ch);
    printf(" rc=0 rows=%zu\n", d.height);
    for (size_t y = 0; y < d.height; y++) {
        uint64_t a = 14695981039346656037ull;
        for (size_t x = 0; x < d.width * ch * EL[e]; x++) a = (a ^ ((uint8_t *)d.data)[y * d.rowBytes + x]) * 1099511628211ull;
        printf("XM79 %s #%d row=%zu v=%016llx\n", g, i, y, (unsigned long long)a);
    }
    return 1;
}
static const int Z[4][6] = { { 17, 13, 17, 13, 0, 0 }, { 17, 13, 9, 7, 4, 3 }, { 17, 13, 9, 7, 0, 0 }, { 17, 13, 9, 7, 8, 6 } };
static const int IT[5] = { 1, 2, 3, 5, 10 };
static int g_rl(int i) {        // the iteration: type, kernel, second kernel, count
    return i < 4 * 6 * 3 * 5 && rl_case("rl", i, i / 90, Z[0], i / 15 % 6, i / 5 % 3, IT[i % 5], 0, -1, -1, 0, 0, EXT | DNT);
}
static int g_rledge(int i) {    // edge styles and regions of interest
    return i < 4 * 4 * 4 * 3 && rl_case("rledge", i, i / 48, Z[i / 12 % 4], i / 3 % 4 == 0 ? 1 : i / 3 % 4 == 1 ? 2 : 4, i / 3 % 4 == 3 ? 0 : 1, i % 3 + 1, 0, -1, -1, 0, 0, EDGE[(i / 3 + i / 12) % 4] | DNT);
}
static int g_rlimage(int i) {   // zeros, so that the blurred estimate is 0 where the image is (4) or is not (1 with kernel 3)
    return i < 4 * 4 * 2 * 2 && rl_case("rlimage", i, i / 16, Z[0], i / 2 % 2 + 2, 1, i % 2 ? 3 : 1, i / 4 % 4 + 1, -1, -1, 0, 0, EXT | DNT);
}
static int g_rldiv(int i) {     // which divisor belongs to which convolution, also without a second kernel
    static const int D[6][2] = { { 16, 7 }, { 7, 16 }, { 32, 16 }, { 1, 16 }, { 16, 0 }, { 0, 16 } };
    return i < 2 * 6 * 2 * 2 && rl_case("rldiv", i, i / 24 + 2, Z[0], 2, i / 2 % 2, i % 2 ? 3 : 1, 0, D[i / 4 % 6][0], D[i / 4 % 6][1], 0, 0, EXT | DNT);
}
static int g_rlmore(int i) {    // a second kernel of another size, negative taps, our own temporary buffer
    static const int C[3][3] = { { 4, 3, 0 }, { 6, 1, 0 }, { 2, 1, 1 } };
    return i < 4 * 3 * 2 && rl_case("rlmore", i, i / 6, Z[0], C[i / 2 % 3][0], C[i / 2 % 3][1], i % 2 ? 3 : 1, 0, -1, -1, C[i / 2 % 3][2], 0, EXT | DNT);
}
static int g_rltile(int i) {    // does the result of a large image depend on kvImageDoNotTile?
    static const int big[6] = { 512, 400, 512, 400, 0, 0 };
    return i < 4 * 2 && rl_case("rltile", i, i / 2, big, 2, 1, 3, 0, -1, -1, 0, 1, EXT | (i % 2 ? DNT : 0));
}
static int g_rlzero(int i) {    // no iterations: may crash, loop or leave the destination alone
    return i < 4 * 2 * 2 && rl_case("rlzero", i, i / 4, Z[i / 2 % 2], 2, i % 2, 0, 0, -1, -1, 0, 0, EXT | DNT);
}

// ---- vImageConvolve_ARGB16F and WithBias
static int g_conv(int i) {
    static const vImage_Flags MORE[4] = { 0, kvImageLeaveAlphaUnchanged, 4096 /* kvImageUseFP16Accumulator */, DNT };
    if (i >= 2 * 4 * 4 * 4 * 4) return 0;
    int bias = i / 256, k = (int[]){ 0, 1, 2, 4 }[i / 64 % 4];
    const int *z = Z[i % 4];
    vImage_Flags fl = EDGE[i / 16 % 4] | MORE[i / 4 % 4];
    vImage_Buffer s = mk(SMEM, 8, z[0], z[1]), d = mk(DMEM, 8, z[2], z[3]);
    lcg_state = 31, fill_random(&s, T_F16, s.width * 4);
    memset(d.data, 0xA5, d.height * d.rowBytes);
    kernels(k);
    printf("XM79 conv #%d bias=%d src=%dx%d dst=%dx%d off=%d,%d k=%d flags=%x", i, bias, z[0], z[1], z[2], z[3], z[4], z[5], k, (unsigned)fl);
    vImage_Error rc;
    if (bias) { ABSENT(convb); rc = convb(&s, &d, NULL, z[4], z[5], kf[0], KS[k].h, KS[k].w, 0.3f, HBG, fl); }
    else { ABSENT(conv); rc = conv(&s, &d, NULL, z[4], z[5], kf[0], KS[k].h, KS[k].w, HBG, fl); }
    return result("conv", i, rc, &d, T_F16, d.width * 4);
}

// ---- arguments: only the return code and whether the destination changed
static int g_errs(int i) {
    static const char *W[] = { "plain", "null src", "null dest", "null src data", "null dest data", "null kernel", "even height", "even width", "zero height", "no edge style",
        "two edge styles", "unknown flag", "temp size", "temp size, null kernel", "offset x", "offset y", "dest wider", "dest higher", "empty dest", "even second height",
        "zero divisor", "null background", "source empty", "alpha flag", "in place",
        "zero second divisor", "null second kernel", "even second width" };
    enum { NW = sizeof(W) / sizeof(W[0]) };
    int t = 0, c = 0;
    for (int n = -1;; ) {   // case i of those that mean something for the type: 0 to 3 as above, 4 and 5 the convolutions
        int integer = t == 2 || t == 3, needless = ((c == 20 || c == 25) && !integer) || (c == 21 && !(t & 1) && t < 4) || ((c == 19 || c > 25) && t > 3);
        if (!needless && ++n == i) break;
        if (++c == NW && (c = 0, ++t == 6)) return 0;
    }
    int half = t > 3, ch = half || t & 1 ? 4 : 1, el = half ? 2 : t < 2 ? 4 : 1;
    vImage_Buffer s = mk(SMEM, ch * el, 17, 13), d = mk(DMEM, ch * el, 9, 7);
    lcg_state = 29, fill_random(&s, half ? T_F16 : t < 2 ? T_F32 : T_U8, 17 * ch);
    memset(d.data, 0xA5, 9 * 7 * ch * el);
    kernels(2);
    Buf ps = &s, pd = &d;
    const float *f = kf[0];
    const int16_t *q = k8[0];
    uint32_t h = 3, w = 3, h2 = 3, w2 = 3;
    int32_t dv = 16, dv2 = 16;
    const float *f2 = kf[1];
    const int16_t *q2 = k8[1];
    N x = 0, y = 0;
    vImage_Flags fl = BGF | DNT;
    const void *bg = half ? (const void *)HBG : t < 2 ? (const void *)BGFV : (const void *)BG8;
    switch (c) {
        case 1: ps = NULL; break;
        case 2: pd = NULL; break;
        case 3: s.data = NULL; break;
        case 4: d.data = NULL; break;
        case 5: case 13: f = NULL, q = NULL; if (c == 13) fl |= TMP; break;
        case 6: h = 2; break;
        case 7: w = 2; break;
        case 8: h = 0; break;
        case 9: fl = DNT; break;
        case 10: fl = BGF | EXT | DNT; break;
        case 11: fl |= 0x8000; break;
        case 12: fl |= TMP; break;
        case 14: x = 9; break;
        case 15: y = 7; break;
        case 16: d.width = 18; break;
        case 17: d.height = 14; break;
        case 18: d.width = 0; break;
        case 19: h2 = 2; break;
        case 20: dv = 0; break;
        case 21: bg = NULL; break;
        case 22: s.width = 0; break;
        case 23: fl |= kvImageLeaveAlphaUnchanged; break;
        case 24: d.data = s.data; d.rowBytes = s.rowBytes; break;
        case 25: dv2 = 0; break;
        case 26: f2 = NULL, q2 = NULL; break;
        case 27: w2 = 2; break;
    }
    printf("XM79 errs #%d t=%d what=%s", i, t, W[c]);
    memcpy(TMEM, SMEM + MARGIN, 17 * 13 * ch * el);
    vImage_Error rc;
    if (t == 0) { ABSENT(rlf); rc = rlf(ps, pd, NULL, x, y, f, f2, h, w, h2, w2, 0.5f, 2, fl); }
    else if (t == 1) { ABSENT(rlffff); rc = rlffff(ps, pd, NULL, x, y, f, f2, h, w, h2, w2, bg, 2, fl); }
    else if (t == 2) { ABSENT(rl8); rc = rl8(ps, pd, NULL, x, y, q, q2, h, w, h2, w2, dv, dv2, 90, 2, fl); }
    else if (t == 3) { ABSENT(rl8888); rc = rl8888(ps, pd, NULL, x, y, q, q2, h, w, h2, w2, dv, dv2, bg, 2, fl); }
    else if (t == 4) { ABSENT(conv); rc = conv(ps, pd, NULL, x, y, f, h, w, bg, fl); }
    else { ABSENT(convb); rc = convb(ps, pd, NULL, x, y, f, h, w, 0.3f, bg, fl); }
    int changed = 0;
    for (size_t j = 0; j < 9 * 7 * (size_t)(ch * el); j++) changed += c == 24 ? SMEM[MARGIN + j] != TMEM[j] : DMEM[MARGIN + j] != 0xA5;
    printf(" changed=%d rc=%zd rows=0\n", changed, rc);
    return 1;
}

// ---- runner: the cases run in a child; after a crash or timeout a new child goes on with the next case ----
typedef struct { const char *name; int (*fn)(int); int maxcrash; } Group;
static const Group GROUPS[] = {
    { "png", g_png, 20 }, { "pngerr", g_pngerr, 14 }, { "rl", g_rl, 10 }, { "rledge", g_rledge, 10 }, { "rlimage", g_rlimage, 10 },
    { "rldiv", g_rldiv, 48 }, { "rlmore", g_rlmore, 10 }, { "rltile", g_rltile, 8 }, { "conv", g_conv, 10 },
    { "errs", g_errs, 100 }, { "rlzero", g_rlzero, 16 },   // last: their crashes are answers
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
    printf("cut: %s XM79\n", group);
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
        printf("\nXM79 %s #%d CRASH %s=%d\n", g->name, sh->next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
        crashes++;
        sh->cases++;
        sh->next++;
        if (++mine > g->maxcrash) { cut(g->name); return; }   // too many crashes: the other groups still count
        if (now() - start > BUDGET) { sh->cut = 1; break; }
    }
    if (sh->cut) { printf("\n"); cut(g->name); return; }
    printf("XM79 %s end cases=%d crashes=%d\n", g->name, sh->cases, mine);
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
    printf("XM2-79 done parts=%d cut=%d crashes=%d seconds=%.0f\n", parts, cuts, crashes, now() - start);
    int ok = !failed && !cuts && parts == NGR;
    printf("%s\n", ok ? "VALID" : "INVALID");
    return !ok;
}
