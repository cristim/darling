// CFLAGS: -w -framework Accelerate
// Prints the results of Darling's own vImage; proof branch only.
// XM2-69: results of vImage gamma, lookup table, piecewise, multidimensional table and flood fill functions (package W18)
// and of the 1/2/4-bit conversions (W09 without the indexed forms), 43 functions. Public API only, declared in the
// MacOSX26.2 SDK vImage.framework/Headers (Transform.h, Conversion.h). Candidates come from those headers' formulas and
// close variants. libsystem_m in the guest is Darling's: a match with a powf candidate means Darling's powf, not Apple's.
// Not probed: vImageCreateRGBColorSpaceWithPrimariesAndTransferFunction and
// vImageCreateMonochromeColorSpaceWithWhitePointAndTransferFunction (vImage_CVUtilities.h), because the guest's
// CoreGraphics is Darling's, so they would not show Apple's behaviour.
//
// Order: the normal data of all functions first, then the create, refs, errors, order and null groups. Each part ends
// with "<function> <group> end cases=N crashes=M", or is reported as "cut: <group> <function>" when the time is used up.
//
// Line format: <function> <group> #<case> key=value ...; the last line of a function is "<function> end cases=...".
// rc= result (rc_second= if the second run differs); wr= bytes written; past_end= bytes written outside the destination
// rows; hash= over the destination area, unwritten bytes marked; nanhash= the same for float output with every NaN
// replaced by 7fc00000; at= index:input>output at fixed element positions; differ: name=mismatches/max_distance (ulp for
// float, units otherwise; NaN against NaN with another payload is counted in nanpay=, not as a mismatch).
// Raw values are hex, one token per element (memory order, float as bits), rows '/'; ".." = never written.
#include <Accelerate/Accelerate.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#ifdef __ARM_NEON
#include <arm_neon.h>
#endif
#pragma STDC FP_CONTRACT OFF

// Not in Darling's header yet, so these parts of the output are placeholders and are left out of the comparison.
typedef void *vImage_MultidimensionalTable;
typedef int vImageMDTableUsageHint, vImage_InterpolationMethod;
enum { kvImageMDTableHint_16Q12 = 1, kvImageMDTableHint_Float = 2, kvImageFullInterpolation = 1 };
#define vImageMultidimensionalTable_Create(...) NULL
#define vImageMultidimensionalTable_Retain(t) ((vImage_Error)-99999)
#define vImageMultidimensionalTable_Release(t) ((vImage_Error)-99999)
#define vImageMultiDimensionalInterpolatedLookupTable_PlanarF(...) ((vImage_Error)-99999)
#define vImageMultiDimensionalInterpolatedLookupTable_Planar16Q12(...) ((vImage_Error)-99999)

enum { T8, T16, TQ, TF, TB, T32, T64 };
enum { FL16, FL24, FL48, FL96, FL128, FLF, FLF8, FL64, FLP16, FINT, FG8F, FGF8, FGFF, FPG, FSPG, FPOLY, FSPOLY, FRAT,
       FSUBIN, FSUBOUT };

typedef struct {
    const void *table;
    vImagePixelCount entries;
    float maxf, minf;
    GammaFunction g;
    const float *ex, *lin;
    float gamma, bnd;
    int bndi, dither;
    const float **top, **bot;
    const float *bounds;
    uint32_t order, border, log2n;
    void *tmp;
} P;
typedef vImage_Error (*call_t)(const vImage_Buffer *, const vImage_Buffer *, const P *, vImage_Flags);
#define W(n, ...) static vImage_Error n(const vImage_Buffer *s, const vImage_Buffer *d, const P *p, vImage_Flags f) { (void)p; return __VA_ARGS__; }

W(c01, vImageLookupTable_Planar8toPlanar16(s, d, (const Pixel_16U *)p->table, f))
W(c02, vImageLookupTable_Planar8toPlanar24(s, d, (const uint32_t *)p->table, f))
W(c03, vImageLookupTable_Planar8toPlanar48(s, d, (const uint64_t *)p->table, f))
W(c04, vImageLookupTable_Planar8toPlanar96(s, d, (const Pixel_FFFF *)p->table, f))
W(c05, vImageLookupTable_Planar8toPlanar128(s, d, (const Pixel_FFFF *)p->table, f))
W(c06, vImageLookupTable_Planar8toPlanarF(s, d, (const Pixel_F *)p->table, f))
W(c07, vImageLookupTable_PlanarFtoPlanar8(s, d, (const Pixel_8 *)p->table, f))
W(c08, vImageLookupTable_8to64U(s, d, (const uint64_t *)p->table, f))
W(c09, vImageLookupTable_Planar16(s, d, (const Pixel_16U *)p->table, f))
W(c10, vImageInterpolatedLookupTable_PlanarF(s, d, (const Pixel_F *)p->table, p->entries, p->maxf, p->minf, f))
W(c11, vImageGamma_Planar8toPlanarF(s, d, p->g, f))
W(c12, vImageGamma_PlanarFtoPlanar8(s, d, p->g, f))
W(c13, vImageGamma_PlanarF(s, d, p->g, f))
W(c14, vImagePiecewiseGamma_Planar8(s, d, p->ex, p->gamma, p->lin, (Pixel_8)p->bndi, f))
W(c15, vImagePiecewiseGamma_Planar8toPlanar16Q12(s, d, p->ex, p->gamma, p->lin, (Pixel_8)p->bndi, f))
W(c16, vImagePiecewiseGamma_Planar16Q12(s, d, p->ex, p->gamma, p->lin, (Pixel_16S)p->bndi, f))
W(c17, vImagePiecewiseGamma_Planar16Q12toPlanar8(s, d, p->ex, p->gamma, p->lin, (Pixel_16S)p->bndi, f))
W(c18, vImagePiecewiseGamma_Planar8toPlanarF(s, d, p->ex, p->gamma, p->lin, (Pixel_8)p->bndi, f))
W(c19, vImagePiecewiseGamma_PlanarF(s, d, p->ex, p->gamma, p->lin, p->bnd, f))
W(c20, vImagePiecewiseGamma_PlanarFtoPlanar8(s, d, p->ex, p->gamma, p->lin, p->bnd, f))
W(c21, vImageSymmetricPiecewiseGamma_Planar16Q12(s, d, p->ex, p->gamma, p->lin, (Pixel_16S)p->bndi, f))
W(c22, vImageSymmetricPiecewiseGamma_PlanarF(s, d, p->ex, p->gamma, p->lin, p->bnd, f))
W(c23, vImagePiecewisePolynomial_PlanarF(s, d, p->top, p->bounds, p->order, p->log2n, f))
W(c24, vImagePiecewisePolynomial_Planar8toPlanarF(s, d, p->top, p->bounds, p->order, p->log2n, f))
W(c25, vImagePiecewisePolynomial_PlanarFtoPlanar8(s, d, p->top, p->bounds, p->order, p->log2n, f))
W(c26, vImageSymmetricPiecewisePolynomial_PlanarF(s, d, p->top, p->bounds, p->order, p->log2n, f))
W(c27, vImagePiecewiseRational_PlanarF(s, d, p->top, p->bot, p->bounds, p->order, p->border, p->log2n, f))
W(c28, vImageConvert_Planar1toPlanar8(s, d, f))
W(c29, vImageConvert_Planar2toPlanar8(s, d, f))
W(c30, vImageConvert_Planar8toPlanar1(s, d, p->tmp, p->dither, f))
W(c31, vImageConvert_Planar8toPlanar2(s, d, p->tmp, p->dither, f))
W(c32, vImageConvert_Planar8toPlanar4(s, d, p->tmp, p->dither, f))

// it/ot element types, ib/ob bits per pixel
typedef struct { const char *name; call_t call; uint8_t fam, it, ot; uint16_t ib, ob; } F;
static const F FN[] = {
    { "LookupTable_Planar8toPlanar16", c01, FL16, T8, T16, 8, 16 },
    { "LookupTable_Planar8toPlanar24", c02, FL24, T8, T8, 8, 24 },
    { "LookupTable_Planar8toPlanar48", c03, FL48, T8, T16, 8, 48 },
    { "LookupTable_Planar8toPlanar96", c04, FL96, T8, T32, 8, 96 },
    { "LookupTable_Planar8toPlanar128", c05, FL128, T8, T32, 8, 128 },
    { "LookupTable_Planar8toPlanarF", c06, FLF, T8, TF, 8, 32 },
    { "LookupTable_PlanarFtoPlanar8", c07, FLF8, TF, T8, 32, 8 },
    { "LookupTable_8to64U", c08, FL64, T8, T64, 8, 64 },
    { "LookupTable_Planar16", c09, FLP16, T16, T16, 16, 16 },
    { "InterpolatedLookupTable_PlanarF", c10, FINT, TF, TF, 32, 32 },
    { "Gamma_Planar8toPlanarF", c11, FG8F, T8, TF, 8, 32 },
    { "Gamma_PlanarFtoPlanar8", c12, FGF8, TF, T8, 32, 8 },
    { "Gamma_PlanarF", c13, FGFF, TF, TF, 32, 32 },
    { "PiecewiseGamma_Planar8", c14, FPG, T8, T8, 8, 8 },
    { "PiecewiseGamma_Planar8toPlanar16Q12", c15, FPG, T8, TQ, 8, 16 },
    { "PiecewiseGamma_Planar16Q12", c16, FPG, TQ, TQ, 16, 16 },
    { "PiecewiseGamma_Planar16Q12toPlanar8", c17, FPG, TQ, T8, 16, 8 },
    { "PiecewiseGamma_Planar8toPlanarF", c18, FPG, T8, TF, 8, 32 },
    { "PiecewiseGamma_PlanarF", c19, FPG, TF, TF, 32, 32 },
    { "PiecewiseGamma_PlanarFtoPlanar8", c20, FPG, TF, T8, 32, 8 },
    { "SymmetricPiecewiseGamma_Planar16Q12", c21, FSPG, TQ, TQ, 16, 16 },
    { "SymmetricPiecewiseGamma_PlanarF", c22, FSPG, TF, TF, 32, 32 },
    { "PiecewisePolynomial_PlanarF", c23, FPOLY, TF, TF, 32, 32 },
    { "PiecewisePolynomial_Planar8toPlanarF", c24, FPOLY, T8, TF, 8, 32 },
    { "PiecewisePolynomial_PlanarFtoPlanar8", c25, FPOLY, TF, T8, 32, 8 },
    { "SymmetricPiecewisePolynomial_PlanarF", c26, FSPOLY, TF, TF, 32, 32 },
    { "PiecewiseRational_PlanarF", c27, FRAT, TF, TF, 32, 32 },
    { "Convert_Planar1toPlanar8", c28, FSUBIN, TB, T8, 1, 8 },
    { "Convert_Planar2toPlanar8", c29, FSUBIN, TB, T8, 2, 8 },
    { "Convert_Planar8toPlanar1", c30, FSUBOUT, T8, TB, 8, 1 },
    { "Convert_Planar8toPlanar2", c31, FSUBOUT, T8, TB, 8, 2 },
    { "Convert_Planar8toPlanar4", c32, FSUBOUT, T8, TB, 8, 4 },
};
#define NFN ((int)(sizeof(FN) / sizeof(FN[0])))
_Static_assert(sizeof(FN) / sizeof(FN[0]) == 32, "32 pointwise functions");
static const int ESZ[] = { 1, 2, 2, 4, 1, 4, 8 };

// ---- buffers ----
#define SLOT (1 << 19)
#define AL64 __attribute__((aligned(64)))
static uint8_t IN[SLOT] AL64, OA[SLOT] AL64, OB[SLOT] AL64, ONE[4096] AL64, TMP[1 << 20] AL64;
static uint8_t TMEM[65536 * 8] AL64;       // lookup tables of every integer form
static float FTM[1 << 16] AL64;            // interpolation table, used from FTM + FTOFF
#define FTOFF 4096
static float CO[16][20], BO[16][20], BND[17];
static const float *COP[16], *BOP[16];
static float EX3[3], LIN2[2];
static GammaFunction GDEF;
static int GTYPE;
static float GEXP = 2.2f;

static uint64_t rs;
static void seed(uint64_t s) { rs = 0x9e3779b97f4a7c15ULL ^ (s * 0x2545f4914f6cdd1dULL); }
static uint32_t rnd(void) { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return (uint32_t)(rs >> 16); }
static float u2f(uint32_t u) { float x; memcpy(&x, &u, 4); return x; }
static uint32_t f2u(float x) { uint32_t u; memcpy(&u, &x, 4); return u; }
static int isnanu(uint32_t u) { return (u & 0x7fffffffu) > 0x7f800000u; }
static uint64_t fnvb(uint64_t h, unsigned v) {
    h = (h ^ (v & 255)) * 1099511628211ULL;
    return (h ^ (v >> 8)) * 1099511628211ULL;
}
#define FNV0 1469598103934665603ULL
static uint64_t ld(const uint8_t *p, int n) { uint64_t v = 0; memcpy(&v, p, n); return v; }

static const uint32_t SPF[] = {
    0x00000000, 0x80000000, 0x3f800000, 0xbf800000, 0x3f000000, 0xbf000000, 0x7f800000, 0xff800000, 0x7fc00001, 0x7fa00002,
    0xffc00003, 0x00000001, 0x80000001, 0x007fffff, 0x00800000, 0x7f7fffff, 0xff7fffff, 0x3f7fffff, 0x3f800001, 0x40000000,
    0x437f0000, 0x43800000, 0x3e800000, 0x3e7fffff, 0x3e800001, 0x39800000, 0x397fffff, 0x3f7ff000, 0x40ffffff, 0xc1000000 };
#define NSPF ((int)(sizeof(SPF) / sizeof(SPF[0])))

// input element i of the "all values" image (mode 0), of the random image (1) and of the raw-bit image (2)
static uint32_t inval(int t, int mode, size_t i) {
    uint32_t r = rnd();
    if (mode == 0) {
        if (t == TF) {
            if (i < (size_t)NSPF) return SPF[i];
            return f2u((float)((long)((i - NSPF) % 1536) - 256) / 1024.0f);
        }
        return (uint32_t)i & (t == T16 || t == TQ ? 65535 : 255);
    }
    if (t == TF) {
        if (mode == 2) return r;
        return r % 16 == 0 ? SPF[(r >> 4) % NSPF] : f2u((float)(r >> 8) / 11184810.0f - 0.25f);
    }
    return r & (t == T16 || t == TQ ? 65535 : 255);
}
static size_t rowlen(int bits, size_t w) { return (w * bits + 7) / 8; }
static void fill_in(const F *f, const vImage_Buffer *s, int mode, uint64_t sd) {
    seed(sd);
    size_t n = rowlen(f->ib, s->width) / ESZ[f->it], i = 0;
    for (size_t y = 0; y < s->height; y++)
        for (size_t x = 0; x < n; x++, i++) {
            uint32_t v = inval(f->it, mode, i);
            memcpy((uint8_t *)s->data + y * s->rowBytes + x * ESZ[f->it], &v, ESZ[f->it]);
        }
}

// ---- parameters ----
static void set_poly(float scale, uint32_t order, uint32_t log2n) {
    int n = 1 << (log2n > 4 ? 4 : log2n);
    seed(77 + order * 31 + log2n);
    for (int s = 0; s < 16; s++) {
        double pw = 1;
        for (int k = 0; k < 20; k++) {
            CO[s][k] = (float)(((int)(rnd() % 2001) - 1000) / 997.0 / pw);
            BO[s][k] = (float)((k ? (rnd() % 1000) / 2999.0 : 1.0 + (rnd() % 1000) / 1999.0) / pw);
            pw *= scale;
        }
        COP[s] = CO[s], BOP[s] = BO[s];
    }
    for (int i = 0; i <= 16; i++) BND[i] = scale * (i <= n ? i : n) / n;
}
static void scale8(const F *f) {
    if (f->fam != FPOLY || f->ot != T8) return;
    for (int s = 0; s < 16; s++) {
        for (int k = 0; k < 20; k++) CO[s][k] *= 128.0f;
        CO[s][0] += 127.5f;
    }
}
static void init_tables(void) {
    seed(4242);
    for (size_t i = 0; i < sizeof(TMEM); i++) TMEM[i] = (uint8_t)rnd();
    for (size_t i = 0; i < sizeof(FTM) / 4; i++) FTM[i] = (float)(rnd() % 30001) / 10000.0f - 1.0f;
}
static void defp(const F *f, P *p) {
    memset(p, 0, sizeof(*p));
    p->table = f->fam == FINT ? (const void *)(FTM + FTOFF) : (const void *)TMEM;
    p->entries = 256, p->maxf = 1, p->minf = 0;
    EX3[0] = 0.9f, EX3[1] = 0.1f, EX3[2] = 0.05f, LIN2[0] = 0.25f, LIN2[1] = 0.01f;
    p->ex = EX3, p->lin = LIN2, p->gamma = 2.2f, p->bnd = 0.25f, p->bndi = f->it == TQ ? 1024 : 64;
    p->order = 3, p->border = 2, p->log2n = 1;
    set_poly(f->it == T8 ? 255.0f : 1.0f, 3, 1);
    scale8(f);
    p->top = COP, p->bot = BOP, p->bounds = BND;
    if (f->fam == FG8F || f->fam == FGF8 || f->fam == FGFF) {
        if (!GDEF) GDEF = vImageCreateGammaFunction(2.2f, kvImageGamma_UseGammaValue, kvImageNoFlags);
        p->g = GDEF;
        GTYPE = 0, GEXP = 2.2f;
    }
}

// ---- running a call over two fills ----
typedef struct { vImage_Error rc, rc2; } R;
static size_t outlen(const vImage_Buffer *d) {
    size_t n = d->rowBytes * d->height + 64;
    return n > SLOT ? SLOT : n;
}
static R run(const F *f, const vImage_Buffer *s, vImage_Buffer *d, const P *p, vImage_Flags fl) {
    R r;
    size_t n = outlen(d);
    void *keep = d->data;
    memset(OA, 0xAA, n);
    memset(OB, 0x55, n);
    fflush(stdout);
    if (keep) d->data = OA;
    r.rc = f->call(s, d, p, fl);
    if (keep) d->data = OB;
    r.rc2 = f->call(s, d, p, fl);
    d->data = keep;
    return r;
}
static void prc(const R *r) {
    printf(" rc=%zd", r->rc);
    if (r->rc2 != r->rc) printf(" rc_second=%zd", r->rc2);
}
static int written(size_t o) { return !(OA[o] == 0xAA && OB[o] == 0x55); }
// hash of the destination area (unwritten marked) and, for float output, the same with every NaN made 7fc00000
static void hashes(const F *f, const vImage_Buffer *d, uint64_t *h, uint64_t *hn) {
    size_t n = outlen(d);
    *h = *hn = FNV0;
    for (size_t o = 0; o < n; o++) *h = fnvb(*h, written(o) ? OA[o] : 256);
    if (f->ot != TF) return;
    for (size_t o = 0; o + 4 <= n; o += 4) {
        uint32_t v = (uint32_t)ld(OA + o, 4);
        if (isnanu(v)) v = 0x7fc00000;
        for (int b = 0; b < 4; b++) *hn = fnvb(*hn, written(o + b) ? (v >> (8 * b)) & 255 : 256);
    }
}
static void summary(const F *f, const vImage_Buffer *d) {
    size_t n = outlen(d), row = rowlen(f->ob, d->width), wr = 0, past = 0;
    uint64_t h, hn;
    for (size_t o = 0; o < n; o++) {
        int w = written(o);
        wr += w;
        if (w && !(d->rowBytes && o / d->rowBytes < d->height && o % d->rowBytes < row)) past++;
    }
    hashes(f, d, &h, &hn);
    printf(" wr=%zu past_end=%zu hash=%016llx", wr, past, (unsigned long long)h);
    if (f->ot == TF) printf(" nanhash=%016llx", (unsigned long long)hn);
}
static void prow(const uint8_t *base, size_t rb, size_t rows, size_t n, int es, int mark) {
    for (size_t y = 0; y < rows; y++) {
        if (y) printf("/");
        for (size_t x = 0; x < n; x++) {
            size_t o = y * rb + x * es;
            int w = 1;
            if (mark) {
                w = 0;
                for (int i = 0; i < es; i++) w |= written(o + i);
            }
            if (!w) printf("%s..", x ? "," : "");
            else printf("%s%0*llx", x ? "," : "", es * 2, (unsigned long long)ld(base + o, es));
        }
    }
}
static void print_in(const F *f, const vImage_Buffer *s) {
    printf(" in=");
    prow((const uint8_t *)s->data, s->rowBytes, s->height, rowlen(f->ib, s->width) / ESZ[f->it], ESZ[f->it], 0);
}
static void print_out(const F *f, const vImage_Buffer *d) {
    printf(" got=");
    prow(OA, d->rowBytes, d->height, rowlen(f->ob, d->width) / ESZ[f->ot], ESZ[f->ot], 1);
}
static const size_t AT[] = { 0, 1, 2, 3, 6, 7, 8, 15, 16, 31, 33, 63, 64, 127, 128, 255, 256, 511, 1000, 2047, 4095, 16384,
                             32767, 32768, 49152 };
static void print_at(const F *f, const vImage_Buffer *s, const vImage_Buffer *d) {
    // the input element is found by the destination width: the source may be wider
    size_t n = rowlen(f->ob, d->width) / ESZ[f->ot], in = rowlen(f->ib, d->width) / ESZ[f->it];
    if (!n || !d->height) return;
    size_t total = n * d->height;
    printf(" at=");
    for (size_t i = 0; i < sizeof(AT) / sizeof(AT[0]) + 2; i++) {
        size_t k = i < sizeof(AT) / sizeof(AT[0]) ? AT[i] : total - (i - sizeof(AT) / sizeof(AT[0])) - 1;
        if (k >= total) continue;
        size_t y = k / n, x = k % n, xi = x * in / n;
        printf("%s%zu:%llx>", i ? "," : "", k,
               (unsigned long long)ld((const uint8_t *)s->data + y * s->rowBytes + xi * ESZ[f->it], ESZ[f->it]));
        {
            size_t o = y * d->rowBytes + x * ESZ[f->ot];
            printf("%llx", (unsigned long long)ld(OA + o, ESZ[f->ot]));
        }
    }
}

// ---- candidates ----
#define NC 6
static float recip_est(float a, int steps) {
#ifdef __ARM_NEON
    float32x4_t x = vdupq_n_f32(a), r = vrecpeq_f32(x);
    for (int i = 0; i < steps; i++) r = vmulq_f32(r, vrecpsq_f32(x, r));
    return vgetq_lane_f32(r, 0);
#else
    (void)steps;
    return 1 / a;
#endif
}
// rounding: 0 ties to even, 1 half up, 2 truncate. NaN gives 0 (a guess; the raw cases show the real value).
static long rnd_(float v, int mode) {
    if (isnan(v)) return 0;
    return mode == 0 ? lrintf(v) : mode == 1 ? (long)floorf(v + 0.5f) : (long)v;
}
static uint64_t to8(float v, float scale, int mode) {
    v *= scale;
    float x = v < 0 ? 0 : v > 255 ? 255 : v;
    return (uint64_t)rnd_(x, mode);
}
static uint64_t toq(float v, int mode) {
    float x = v * 4096.0f;
    x = x < -32768 ? -32768 : x > 32767 ? 32767 : x;
    return (uint16_t)(int16_t)rnd_(x, mode);
}
static uint64_t enc(int ot, float v, float scale8, int mode) {
    return ot == TF ? f2u(v) : ot == TQ ? toq(v, mode) : to8(v, scale8, mode);
}
static float curve(int type, float g, float x) {
    switch (type) {
    case 2: g = 5.0f / 9; break;
    case 3: g = 9.0f / 5; break;
    case 4: g = 5.0f / 11; break;
    case 5: g = 11.0f / 5; break;
    case 6: return x < 0.03928f ? x / 12.92f : powf((x + 0.055f) / 1.055f, 2.4f);
    case 7: return x < 0.00304f ? 12.92f * x : 1.055f * powf(x, 1 / 2.4f) - 0.055f;
    case 8: g = 11.0f / 9; break;
    case 9: g = 9.0f / 11; break;
    case 10: return x < 0.081f ? x / 4.5f : powf((x + 0.099f) / 1.099f, 1 / 0.45f);
    case 11: return x < 0.018f ? 4.5f * x : 1.099f * powf(x, 0.45f) - 0.099f;
    }
    return copysignf(powf(fabsf(x), g), x);
}
static double horner(const float *c, uint32_t order, float x, int how) {
    if (how == 3) {
        double r = c[order];
        for (int k = (int)order - 1; k >= 0; k--) r = r * x + c[k];
        return r;
    }
    float r = c[order];
    if (how == 2) {
        float pw = 1, sum = c[0];
        for (uint32_t k = 1; k <= order; k++) pw *= x, sum += c[k] * pw;
        return sum;
    }
    for (int k = (int)order - 1; k >= 0; k--) r = how == 1 ? fmaf(r, x, c[k]) : r * x + c[k];
    return r;
}
static int segment(const P *p, float x, int low) {
    int n = 1 << p->log2n, s = 0;
    while (s + 1 < n && (low ? x > p->bounds[s + 1] : x >= p->bounds[s + 1])) s++;
    return s;
}
static float clampb(const P *p, float x) {
    float lo = p->bounds[0], hi = p->bounds[1 << p->log2n];
    if (x < lo) x = lo;
    if (x > hi) x = hi;
    return x;
}
static const char *const N_TAB[] = { "hdr", "from0", NULL };
static const char *const N_F8[] = { "hdr", "round4095", "trunc4095", "round4096", NULL };
static const char *const N_INT[] = { "hdr", "fma_hi", "fma_lo", "lerp", "fma_lerp", "prescale", NULL };
static const char *const N_G[] = { "hdr", "otherclamp", "double", NULL };
static const char *const N_PG[] = { "hdr", "fma", "double", "half_up", "trunc", "greater", NULL };
static const char *const N_SPG[] = { "hdr", "noclamp", "fma", "double", "half_up", "greater", NULL };
static const char *const N_PO[] = { "hdr", "fma", "powsum", "double", "half_up", "lowseg", NULL };
static const char *const N_SPO[] = { "hdr", "fma", "powsum", "double", "abs_value", "lowseg", NULL };
static const char *const N_RAT[] = { "hdr", "fma", "recip", "frecpe2", "frecpe1", "double", NULL };
static const char *const N_SI[] = { "hdr", NULL };
static const char *const N_SO[] = { "hdr", "trunc", "half128", NULL };
static const char *const *names_of(int fam) {
    switch (fam) {
    case FLF8: return N_F8;
    case FINT: return N_INT;
    case FG8F: case FGF8: case FGFF: return N_G;
    case FPG: return N_PG;
    case FSPG: return N_SPG;
    case FPOLY: return N_PO;
    case FSPOLY: return N_SPO;
    case FRAT: return N_RAT;
    case FSUBIN: return N_SI;
    case FSUBOUT: return N_SO;
    default: return N_TAB;
    }
}
// expected output element x of a row under every candidate; returns the number of candidates, 0 if x cannot be judged
static int cand(const F *f, const P *p, const uint8_t *row, size_t x, size_t width, uint64_t *w) {
    if (f->fam == FSUBIN) {
        unsigned bits = f->ib, byte = row[x * bits / 8], sh = 8 - bits - (x * bits) % 8;
        w[0] = ((byte >> sh) & ((1u << bits) - 1)) * (bits == 1 ? 255 : 85);
        return 1;
    }
    if (f->fam == FSUBOUT) {
        unsigned bits = f->ob, per = 8 / bits, m = (1u << bits) - 1;
        if ((x + 1) * per > width) return 0;
        w[0] = w[1] = w[2] = 0;
        for (unsigned i = 0; i < per; i++) {
            unsigned v = row[x * per + i];
            w[0] = (w[0] << bits) | ((v * m + 127) / 255);
            w[1] = (w[1] << bits) | (v >> (8 - bits));
            w[2] = (w[2] << bits) | ((v * m + 128) / 255);
        }
        return 3;
    }
    // element of the input that feeds output element x
    int per = f->ob / 8 / ESZ[f->ot];
    size_t xi = x, c = 0;
    if (f->fam == FL24 || f->fam == FL48 || f->fam == FL96 || f->fam == FL128) xi = x / per, c = x % per;
    uint32_t v = (uint32_t)ld(row + xi * ESZ[f->it], ESZ[f->it]);
    float in = f->it == TF ? u2f(v) : f->it == TQ ? (int16_t)v / 4096.0f : (float)v;
    const uint8_t *t = (const uint8_t *)p->table;
    switch (f->fam) {
    case FL16: case FLP16: w[0] = ld(t + 2 * v, 2); return 1;
    case FL24: w[0] = t[4 * v + 1 + c], w[1] = t[4 * v + c]; return 2;
    case FL48: w[0] = ld(t + 8 * v + 2 * (1 + c), 2), w[1] = ld(t + 8 * v + 2 * c, 2); return 2;
    case FL96: w[0] = ld(t + 16 * v + 4 * (1 + c), 4), w[1] = ld(t + 16 * v + 4 * c, 4); return 2;
    case FL128: w[0] = ld(t + 16 * v + 4 * c, 4); return 1;
    case FLF: w[0] = ld(t + 4 * v, 4); return 1;
    case FL64: w[0] = ld(t + 8 * v, 8); return 1;
    case FLF8: {
        float a = fminf(fmaxf(in * 4096.0f, 0), 4095), b = fminf(fmaxf(in * 4095.0f, 0), 4095);
        w[0] = t[(int)a], w[1] = t[lrintf(b)], w[2] = t[(int)b], w[3] = t[(int)fminf(floorf(a + 0.5f), 4095)];
        return 4;
    }
    case FINT: {
        const float *tab = (const float *)p->table;
        long n = (long)p->entries;
        if (n < 1 || !(p->maxf > p->minf)) return 0;
        float cl = fmaxf(fminf(in, p->maxf), p->minf);
        float fi = (float)(n - 1) * (cl - p->minf) / (p->maxf - p->minf);
        float fr = fi - floorf(fi);
        long i = (long)fi;
        if (i < 0 || i >= n) return 0;
        float a = tab[i], b = tab[i + 1];
        w[0] = f2u(a * (1.0f - fr) + b * fr), w[1] = f2u(fmaf(b, fr, a * (1.0f - fr))), w[2] = f2u(fmaf(a, 1.0f - fr, b * fr));
        w[3] = f2u(a + fr * (b - a)), w[4] = f2u(fmaf(fr, b - a, a));
        float g = (cl - p->minf) * ((float)(n - 1) / (p->maxf - p->minf)), gr = g - floorf(g);
        long j = (long)g;
        w[5] = j >= 0 && j < n ? f2u(tab[j] * (1.0f - gr) + tab[j + 1] * gr) : w[0];
        return 6;
    }
    case FG8F: case FGF8: case FGFF: {
        float z = f->it == T8 ? in / 255.0f : in, cl = fminf(fmaxf(z, 0), 1);
        float a = curve(GTYPE, GEXP, GTYPE == 0 ? z : cl), b = curve(GTYPE, GEXP, GTYPE == 0 ? cl : z);
        float d = GTYPE <= 1 ? (float)copysign(pow(fabs((double)(GTYPE ? cl : z)), (double)GEXP), GTYPE ? cl : z) : a;
        w[0] = enc(f->ot, a, 255, 0), w[1] = enc(f->ot, b, 255, 0), w[2] = enc(f->ot, d, 255, 0);
        return 3;
    }
    case FPG: case FSPG: {
        float z = f->it == T8 ? in / 255.0f : in;
        int sym = f->fam == FSPG;
        float y = sym ? fabsf(z) : z, sg = sym ? copysignf(1.0f, z) : 1.0f;
        int ge, gt;
        if (f->it == TF) ge = y >= p->bnd, gt = y > p->bnd;
        else {
            int iv = f->it == TQ ? (int16_t)v : (int)v;
            if (sym) iv = abs(iv);
            ge = iv >= p->bndi, gt = iv > p->bndi;
        }
        float lin = p->lin[0] * y + p->lin[1], s = p->ex[0] * y + p->ex[1];
        float expo = powf(s, p->gamma) + p->ex[2], r = ge ? expo : lin;
        float rf = ge ? powf(fmaf(p->ex[0], y, p->ex[1]), p->gamma) + p->ex[2] : fmaf(p->lin[0], y, p->lin[1]);
        float rd = ge ? (float)(pow((double)p->ex[0] * y + p->ex[1], p->gamma) + p->ex[2])
                      : (float)((double)p->lin[0] * y + p->lin[1]);
        if (!sym) {
            w[0] = enc(f->ot, r, 255, 0), w[1] = enc(f->ot, rf, 255, 0), w[2] = enc(f->ot, rd, 255, 0);
            w[3] = enc(f->ot, r, 255, 1), w[4] = enc(f->ot, r, 255, 2), w[5] = enc(f->ot, gt ? expo : lin, 255, 0);
        } else {
#define MX(q) (((q) > 0 ? (q) : 0) * sg)
            w[0] = enc(f->ot, MX(r), 255, 0), w[1] = enc(f->ot, r * sg, 255, 0), w[2] = enc(f->ot, MX(rf), 255, 0);
            w[3] = enc(f->ot, MX(rd), 255, 0), w[4] = enc(f->ot, MX(r), 255, 1), w[5] = enc(f->ot, MX(gt ? expo : lin), 255, 0);
        }
        return 6;
    }
    default: break;
    }
    if (p->log2n > 4 || p->order > 19 || p->border > 19) return 0;
    int sym = f->fam == FSPOLY;
    float y = sym ? fabsf(in) : in, sg = sym ? copysignf(1.0f, in) : 1.0f;
    float z = clampb(p, y);
    int s = segment(p, z, 0), sl = segment(p, z, 1);
    if (f->fam == FRAT) {
        float a = (float)horner(p->top[s], p->order, z, 0), b = (float)horner(p->bot[s], p->border, z, 0);
        float af = (float)horner(p->top[s], p->order, z, 1), bf = (float)horner(p->bot[s], p->border, z, 1);
        w[0] = f2u(a / b), w[1] = f2u(af / bf), w[2] = f2u(a * (1 / b)), w[3] = f2u(a * recip_est(b, 2));
        w[4] = f2u(a * recip_est(b, 1));
        w[5] = f2u((float)(horner(p->top[s], p->order, z, 3) / horner(p->bot[s], p->border, z, 3)));
        return 6;
    }
    float h0 = (float)horner(p->top[s], p->order, z, 0);
    for (int how = 0; how < 4; how++) w[how] = enc(f->ot, (float)horner(p->top[s], p->order, z, how) * sg, 1, 0);
    w[4] = sym ? enc(f->ot, fabsf(h0) * sg, 1, 0) : enc(f->ot, h0, 1, 1);
    w[5] = enc(f->ot, (float)horner(p->top[sl], p->order, z, 0) * sg, 1, 0);
    return 6;
}
static uint64_t dist(int ot, uint64_t a, uint64_t b) {
    if (ot == TF) {
        int64_t x = (int64_t)(a & 0x7fffffff), y = (int64_t)(b & 0x7fffffff);
        if (a >> 31) x = -x;
        if (b >> 31) y = -y;
        return (uint64_t)(x > y ? x - y : y - x);
    }
    if (ot == TQ) return (uint64_t)abs((int)(int16_t)a - (int)(int16_t)b);
    return a > b ? a - b : b - a;
}
static void judge(const F *f, const P *p, const vImage_Buffer *s, const vImage_Buffer *d) {
    const char *const *nm = names_of(f->fam);
    size_t cnt[NC] = { 0 }, compared = 0, nanpay = 0, n = rowlen(f->ob, d->width) / ESZ[f->ot];
    uint64_t mx[NC] = { 0 }, w[NC];
    int nc = 0, nex = 0;
    char ex[256] = "";
    for (size_t y = 0; y < d->height; y++)
        for (size_t x = 0; x < n; x++) {
            int m = cand(f, p, (const uint8_t *)s->data + y * s->rowBytes, x, d->width, w);
            if (!m) continue;
            if (m > nc) nc = m;
            compared++;
            uint64_t got = ld(OA + y * d->rowBytes + x * ESZ[f->ot], ESZ[f->ot]);
            for (int j = 0; j < m; j++) {
                if (got == w[j]) continue;
                if (f->ot == TF && isnanu((uint32_t)got) && isnanu((uint32_t)w[j])) { nanpay += !j; continue; }
                cnt[j]++;
                uint64_t dd = dist(f->ot, got, w[j]);
                if (dd > mx[j]) mx[j] = dd;
                if (!j && nex < 4) {
                    size_t xi = x * (rowlen(f->ib, d->width) / ESZ[f->it]) / n;
                    nex++;
                    snprintf(ex + strlen(ex), sizeof(ex) - strlen(ex), " %zu:%llx>%llx/%llx", y * n + x,
                             (unsigned long long)ld((const uint8_t *)s->data + y * s->rowBytes + xi * ESZ[f->it], ESZ[f->it]),
                             (unsigned long long)got, (unsigned long long)w[j]);
                }
            }
        }
    printf(" compared=%zu nanpay=%zu differ:", compared, nanpay);
    for (int j = 0; j < nc; j++) printf(" %s=%zu/%llu", nm[j], cnt[j], (unsigned long long)mx[j]);
    if (nex) printf(" hdr_ex=%s", ex + 1);
}

// ---- shared setup ----
typedef struct { vImage_Buffer s, d; P p; } G;
static void setup(const F *f, G *g, size_t w, size_t h, size_t sw, size_t sh, size_t spad, size_t dpad) {
    defp(f, &g->p);
    g->s = (vImage_Buffer){ IN, sh, sw, rowlen(f->ib, sw) + spad };
    g->d = (vImage_Buffer){ OA, h, w, rowlen(f->ob, w) + dpad };
}

// ---- pointwise groups ----
static int p_data(int fi, int i) {
    const F *f = &FN[fi];
    if (i >= (f->it == TF ? 3 : 2)) return 0;
    size_t w = f->it == T16 || f->it == TQ ? 512 : f->it == TF ? 128 : f->it == TB ? 512 / f->ib : 64;
    size_t h = f->it == T16 || f->it == TQ ? 128 : f->it == TB ? 4 : 16;
    G g;
    setup(f, &g, w, h, w, h, i ? 3 * ESZ[f->it] : 0, i ? 5 * ESZ[f->ot] : 0);
    fill_in(f, &g.s, i, 100 + i);
    printf("%s data #%d w=%zu h=%zu input=%s", f->name, i, w, h, i == 0 ? "all" : i == 1 ? "random" : "rawbits");
    R r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
    prc(&r);
    if (!r.rc) {
        summary(f, &g.d);
        judge(f, &g.p, &g.s, &g.d);
        print_at(f, &g.s, &g.d);
    }
    printf("\n");
    return 1;
}
// widths 1..33: each result against the same pixels done one at a time (sub-byte input or output: against hdr).
// Per width: rc,differences,bytes past the rows,hash[,nanhash] and the first differences as @element:wide/single.
static int p_width(int fi, int i) {
    const F *f = &FN[fi];
    if (i) return 0;
    printf("%s width #0", f->name);
    for (size_t w = 1; w <= 33; w++) {
        G g;
        setup(f, &g, w, 3, w, 3, 3 * ESZ[f->it], 7 * ESZ[f->ot]);
        fill_in(f, &g.s, 1, 200 + w);
        fflush(stdout);
        R r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
        size_t diff = 0, past = 0, row = rowlen(f->ob, w), n = row / ESZ[f->ot];
        uint64_t h, hn;
        char ex[128] = "";
        int nex = 0;
        for (size_t o = 0; o < outlen(&g.d); o++)
            if (written(o) && !(o / g.d.rowBytes < 3 && o % g.d.rowBytes < row)) past++;
        int sub = f->it == TB || f->ot == TB;
        for (size_t y = 0; !r.rc && y < 3; y++)
            for (size_t x = 0; x < (sub ? n : w); x++) {
                uint64_t want[NC];
                size_t per = sub ? 1 : f->ob / 8 / ESZ[f->ot];
                if (sub) {
                    if (!cand(f, &g.p, (const uint8_t *)g.s.data + y * g.s.rowBytes, x, w, want)) continue;
                } else {
                    vImage_Buffer s1 = { (uint8_t *)g.s.data + y * g.s.rowBytes + x * (f->ib / 8), 1, 1, f->ib / 8 };
                    vImage_Buffer d1 = { ONE, 1, 1, f->ob / 8 };
                    memset(ONE, 0xAA, 64);
                    f->call(&s1, &d1, &g.p, kvImageDoNotTile);
                }
                for (size_t c = 0; c < per; c++) {
                    size_t e = x * per + c;
                    uint64_t a = ld(OA + y * g.d.rowBytes + e * ESZ[f->ot], ESZ[f->ot]);
                    uint64_t b = sub ? want[0] : ld(ONE + c * ESZ[f->ot], ESZ[f->ot]);
                    if (a == b || (f->ot == TF && isnanu((uint32_t)a) && isnanu((uint32_t)b))) continue;
                    diff++;
                    if (nex < 2)
                        nex++, snprintf(ex + strlen(ex), sizeof(ex) - strlen(ex), "@%zu:%llx/%llx", y * n + e,
                                        (unsigned long long)a, (unsigned long long)b);
                }
            }
        hashes(f, &g.d, &h, &hn);
        printf(" %zu:%zd,%zu,%zu,%08x", w, r.rc, diff, past, (unsigned)h);
        if (f->ot == TF) printf(",%08x", (unsigned)hn);
        printf("%s", ex);
        if (w == 33 && !r.rc) print_at(f, &g.s, &g.d);   // exact values beside the hashes
    }
    printf("\n");
    return 1;
}
// small cases with every value: #0 special and boundary inputs, #1 widths 13 (sub-byte tail), #2 the same, tail bits inverted
static int p_raw(int fi, int i) {
    const F *f = &FN[fi];
    if (i >= 3) return 0;
    if (i == 2 && f->it != TB && f->ot != TB) return 0;
    size_t w = i == 0 ? (f->it == TF ? NSPF : f->it == TB ? 32 / f->ib : 24) : 13;
    size_t h = i == 0 ? 1 : 2;
    G g;
    setup(f, &g, w, h, w, h, 2 * ESZ[f->it], 2 * ESZ[f->ot]);
    fill_in(f, &g.s, i == 0 && f->it == TF ? 0 : 1, 300);
    if (i == 0 && f->it != TF && f->it != TB) {
        static const uint16_t V8[] = { 0, 1, 2, 3, 4, 7, 15, 16, 31, 63, 64, 65, 85, 127, 128, 129, 170, 191, 192, 253, 254, 255, 36, 219 };
        static const uint16_t V16[] = { 0, 1, 255, 256, 1023, 1024, 1025, 4095, 4096, 4097, 32766, 32767, 32768, 32769, 61440, 64511,
                                        64512, 64513, 65279, 65280, 65534, 65535, 12345, 54321 };
        for (size_t x = 0; x < w; x++) memcpy((uint8_t *)g.s.data + x * ESZ[f->it], f->it == T8 ? &V8[x] : &V16[x], ESZ[f->it]);
    }
    if (i == 2 && f->it == TB)
        for (size_t y = 0; y < h; y++) {
            unsigned used = (w * f->ib) % 8;
            if (used) ((uint8_t *)g.s.data)[y * g.s.rowBytes + rowlen(f->ib, w) - 1] ^= (uint8_t)(0xff >> used);
        }
    printf("%s raw #%d w=%zu h=%zu", f->name, i, w, h);
    print_in(f, &g.s);
    R r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
    prc(&r);
    if (!r.rc) {
        print_out(f, &g.d);
        if (f->ot == TB) {
            printf(" over55=");
            prow(OB, g.d.rowBytes, h, rowlen(f->ob, w), 1, 0);
        }
    }
    printf("\n");
    return 1;
}
static const vImage_Flags FLAGS[] = { 0, 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 0x40000000, 0x80000000u };
static int p_flags(int fi, int i) {
    const F *f = &FN[fi];
    if (i) return 0;
    printf("%s flags #0", f->name);
    uint64_t h0 = 0;
    for (int q = 0; q < 16; q++) {
        G g;
        setup(f, &g, 37, 9, 37, 9, 0, 0);
        fill_in(f, &g.s, 1, 400);
        printf(" %x:", (unsigned)FLAGS[q]);
        R r = run(f, &g.s, &g.d, &g.p, FLAGS[q]);
        uint64_t h = FNV0;
        int wr = 0;
        for (size_t o = 0; o < outlen(&g.d); o++) h = fnvb(h, written(o) ? OA[o] : 256), wr |= written(o);
        if (!q) h0 = h;
        printf("%zd,%s", r.rc, !wr ? "nowrite" : h == h0 ? "same" : "differs");
        if (wr && (!q || h != h0)) print_at(f, &g.s, &g.d);
    }
    printf("\n");
    return 1;
}
// destination data = source data with one rowBytes; #0 equal padding, #1 padded with DoNotTile off, #2 7x2
static int p_inplace(int fi, int i) {
    const F *f = &FN[fi];
    if (i >= 3) return 0;
    size_t w = i == 2 ? 7 : 67, h = i == 2 ? 2 : 33;
    vImage_Flags fl = i == 1 ? kvImageNoFlags : kvImageDoNotTile;
    static uint8_t ref[SLOT], keep[SLOT];
    G g;
    setup(f, &g, w, h, w, h, 0, 0);
    size_t rb = rowlen(f->ib, w) > rowlen(f->ob, w) ? rowlen(f->ib, w) : rowlen(f->ob, w);
    rb = (rb + 31) & ~(size_t)15;
    g.s.rowBytes = g.d.rowBytes = rb;
    fill_in(f, &g.s, 1, 500);
    R r = run(f, &g.s, &g.d, &g.p, fl);
    memcpy(ref, OA, outlen(&g.d));
    memcpy(keep, IN, rb * h);
    g.d.data = IN;
    printf("%s inplace #%d w=%zu h=%zu flags=%x", f->name, i, w, h, (unsigned)fl);
    fflush(stdout);
    vImage_Error rc = f->call(&g.s, &g.d, &g.p, fl);
    size_t diff = 0, untouched = 0, row = rowlen(f->ob, w);
    int nex = 0;
    char ex[200] = "";
    for (size_t y = 0; y < h; y++)
        for (size_t x = 0; x < row; x++) {
            size_t o = y * rb + x;
            if (IN[o] == ref[o]) continue;
            diff++;
            untouched += IN[o] == keep[o];
            if (nex < 6) nex++, snprintf(ex + strlen(ex), sizeof(ex) - strlen(ex), " %zu:%02x/%02x(src %02x)", o, IN[o], ref[o], keep[o]);
        }
    memcpy(IN, keep, rb * h);
    printf(" rc=%zd rc_outofplace=%zd differ_bytes=%zu unchanged_among_them=%zu%s\n", rc, r.rc, diff, untouched, ex);
    return 1;
}
static int p_geom(int fi, int i) {
    static const struct { int w, h, sw, sh, spad, dpad, srb, drb; const char *name; } GC[] = {
        { 13, 5, 13, 5, 32, 0, -1, -1, "src-padded" }, { 13, 5, 13, 5, 0, 48, -1, -1, "dst-padded" },
        { 13, 5, 13, 5, 1, 3, -1, -1, "odd-rowbytes" }, { 9, 3, 21, 7, 0, 0, -1, -1, "dst-smaller" },
        { 21, 5, 13, 5, 0, 0, -1, -1, "src-narrower" }, { 13, 5, 13, 4, 0, 0, -1, -1, "src-shorter" },
        { 0, 0, 13, 5, 0, 0, -1, -1, "dst-empty" }, { 13, 0, 13, 5, 0, 0, -1, -1, "dst-h0" }, { 0, 5, 13, 5, 0, 0, -1, -1, "dst-w0" },
        { 0, 0, 0, 0, 0, 0, -1, -1, "both-empty" }, { 1, 1, 1, 1, 0, 0, -1, -1, "1x1" }, { 1, 9, 1, 9, 0, 0, -1, -1, "1x9" },
        { 13, 5, 13, 5, 0, 0, 2, -1, "src-rowbytes-2" }, { 13, 5, 13, 5, 0, 0, -1, 2, "dst-rowbytes-2" },
        { 13, 5, 13, 5, 0, 0, 0, -1, "src-rowbytes-0" }, { 13, 5, 13, 5, 0, 0, -1, 0, "dst-rowbytes-0" } };
    const F *f = &FN[fi];
    if (i >= 16) return 0;
    G g;
    int sp = GC[i].spad == 1 ? ESZ[f->it] : GC[i].spad, dp = GC[i].dpad == 3 ? 3 * ESZ[f->ot] : GC[i].dpad;
    setup(f, &g, GC[i].w, GC[i].h, GC[i].sw, GC[i].sh, sp, dp);
    fill_in(f, &g.s, 1, 600);
    if (GC[i].srb >= 0) g.s.rowBytes = GC[i].srb;
    if (GC[i].drb >= 0) g.d.rowBytes = GC[i].drb;
    printf("%s geom #%d %s", f->name, i, GC[i].name);
    R r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
    prc(&r);
    summary(f, &g.d);
    if (!r.rc) print_at(f, &g.s, &g.d);
    printf("\n");
    return 1;
}
// error precedence: one or two faults at once
enum { E_NONE, E_SMALL, E_FLAG, E_DATA, E_DDATA, E_ROW, E_EMPTY, E_PARAM, E_NPTR, NE };
static const char *const ENAME[] = { "ok", "srcsmall", "badflag", "nullsrcdata", "nulldstdata", "shortrow", "empty", "badparam", "nullparam" };
static void inject(const F *f, G *g, int e) {
    if (e == E_SMALL) g->s.height--, g->s.width--;
    if (e == E_DATA) g->s.data = NULL;
    if (e == E_DDATA) g->d.data = NULL;
    if (e == E_ROW) g->s.rowBytes = 1;
    if (e == E_EMPTY) g->s.width = g->s.height = g->d.width = g->d.height = 0;
    if (e == E_PARAM) {
        g->p.entries = 0, g->p.minf = 1, g->p.maxf = 0;
        g->p.dither = 99, g->p.order = 0, g->p.log2n = 0, g->p.gamma = NAN;
    }
    if (e == E_NPTR) {
        g->p.table = NULL, g->p.g = NULL, g->p.ex = NULL, g->p.top = NULL;
    }
    (void)f;
}
static int p_order(int fi, int i) {
    const F *f = &FN[fi];
    int k = 0;
    for (int a = 0; a < NE; a++)
        for (int b = a; b < NE; b++) {
            if (a == E_NONE && b != a) continue;
            // NULL data crashes often: only alone and with a bad flag
            if ((a == E_DATA || b == E_DATA || a == E_DDATA || b == E_DDATA) && !(a == b || a == E_FLAG || b == E_FLAG)) continue;
            if (k++ != i) continue;
            G g;
            setup(f, &g, 12, 4, 12, 4, 0, 0);
            fill_in(f, &g.s, 1, 700);
            vImage_Flags fl = kvImageDoNotTile;
            // empty last so that it also clears a reduced size
            if (a != E_EMPTY) inject(f, &g, a);
            if (b != a) inject(f, &g, b);
            if (a == E_EMPTY) inject(f, &g, a);
            if (a == E_FLAG || b == E_FLAG) fl |= 0x40000000;
            printf("%s order #%d %s%s%s=", f->name, i, ENAME[a], b == a ? "" : "+", b == a ? "" : ENAME[b]);
            size_t n = rowlen(f->ob, 12) * 4 + 64;
            memset(OA, 0xAA, n);
            fflush(stdout);
            vImage_Error rc = f->call(&g.s, &g.d, &g.p, fl);
            int mod = 0;
            for (size_t o = 0; o < n; o++) mod |= OA[o] != 0xAA;
            printf("%zd%s\n", rc, mod ? "*" : "");
            return 1;
        }
    return 0;
}
static int p_null(int fi, int i) {
    const F *f = &FN[fi];
    if (i >= 8) return 0;
    G g;
    setup(f, &g, 12, 4, 12, 4, 0, 0);
    fill_in(f, &g.s, 1, 800);
    const vImage_Buffer *s = &g.s, *d = &g.d;
    const char *what = "";
    int poly = f->fam == FPOLY || f->fam == FSPOLY || f->fam == FRAT, pg = f->fam == FPG || f->fam == FSPG;
    if (i == 0) s = NULL, what = "src";
    if (i == 1) d = NULL, what = "dest";
    if (i == 2) g.s.data = NULL, what = "srcdata";
    if (i == 3) g.d.data = NULL, what = "dstdata";
    if (i == 4) {
        if (poly) g.p.top = NULL, what = "coefficients";
        else if (pg) g.p.ex = NULL, what = "exponentialCoeffs";
        else if (f->fam == FG8F || f->fam == FGF8 || f->fam == FGFF) g.p.g = NULL, what = "gamma";
        else if (f->fam == FSUBIN || f->fam == FSUBOUT) return 1;
        else g.p.table = NULL, what = "table";
    }
    if (i == 5) {
        if (poly) g.p.bounds = NULL, what = "boundaries";
        else if (pg) g.p.lin = NULL, what = "linearCoeffs";
        else return 1;
    }
    if (i == 6) {
        if (!poly) return 1;
        COP[1] = NULL, what = "coefficients[1]";
    }
    if (i == 7) {
        if (f->fam != FRAT) return 1;
        g.p.bot = NULL, what = "bottomCoefficients";
    }
    printf("%s null #%d %s", f->name, i, what);
    size_t n = rowlen(f->ob, 12) * 4 + 64;
    memset(OA, 0xAA, n);
    fflush(stdout);
    vImage_Error rc = f->call(s, d, &g.p, kvImageDoNotTile);
    int mod = 0;
    for (size_t o = 0; o < n; o++) mod |= OA[o] != 0xAA;
    printf(" rc=%zd%s\n", rc, mod ? " destination_modified=1" : "");
    return 1;
}

// ---- parameter sweeps: every value of a small case, hash and candidates of a larger one ----
static int TIES;   // 1: small and large inputs are k+0.5 and their neighbours, 2: integers k
static void domain(const F *f, const P *p, float *lo, float *hi) {
    float a = 0, b = 1, m = 0.25f;
    if (f->fam == FPOLY || f->fam == FSPOLY || f->fam == FRAT) {
        float sc = f->it == T8 ? 255.0f : 1.0f;
        a = p->bounds[0], b = p->bounds[1 << p->log2n];
        if (!isfinite(a)) a = 0;
        if (!isfinite(b)) b = sc;
        if (!(b > a)) a = 0, b = sc;
    } else if (f->fam == FINT && isfinite(p->minf) && isfinite(p->maxf) && p->maxf > p->minf)
        a = p->minf, b = p->maxf;
    else if (f->fam == FG8F || f->fam == FGF8 || f->fam == FGFF)
        m = 0.5f;
    *lo = a - m * (b - a), *hi = b + m * (b - a);
    if (f->fam == FSPOLY || f->fam == FSPG) *lo = -*hi;
}
// 512 floats: specials, segment boundaries with their neighbours, then one random full-mantissa value per stratum
static void spread(const F *f, const P *p) {
    float lo, hi, v[512];
    int k = 0, poly = f->fam == FPOLY || f->fam == FSPOLY || f->fam == FRAT;
    for (; k < NSPF; k++) v[k] = u2f(SPF[k]);
    int nb = poly ? (1 << p->log2n) + 1 : f->fam == FPG || f->fam == FSPG ? 1 : 0;
    for (int j = 0; j < nb; j++) {
        float x = poly ? p->bounds[j] : p->bnd;
        v[k++] = x, v[k++] = nextafterf(x, -INFINITY), v[k++] = nextafterf(x, INFINITY);
    }
    domain(f, p, &lo, &hi);
    seed(901);
    for (int first = k; k < 512; k++)
        v[k] = lo + (hi - lo) * (((float)(k - first) + (float)(rnd() >> 8) / 16777216.0f) / (float)(512 - first));
    memcpy(IN, v, sizeof(v));
}
static void ties(size_t n) {
    for (size_t x = 0; x < n; x++) {
        float v = (float)(x % 256) + (TIES == 1 ? 0.5f : 0.0f);
        if (TIES == 1 && x >= 256) v = nextafterf(v, x % 512 >= 384 ? INFINITY : -INFINITY);
        memcpy(IN + 4 * x, &v, 4);
    }
}
static void sweep(const F *f, const P *p) {
    G g;
    size_t w = f->it == TF ? NSPF : 24;
    g.p = *p;
    g.s = (vImage_Buffer){ IN, 1, w, rowlen(f->ib, w) };
    g.d = (vImage_Buffer){ OA, 1, w, rowlen(f->ob, w) };
    fill_in(f, &g.s, 0, 900);
    if (f->it == T8)
        for (size_t x = 0; x < w; x++) IN[x] = (uint8_t)(x < 8 ? x : x >= 16 ? 248 + x - 16 : 60 + x);
    if (f->it == TQ)
        for (size_t x = 0; x < w; x++) {
            static const int16_t V[] = { 0, 1, -1, 2, -2, 1023, 1024, 1025, -1023, -1024, -1025, 4095, 4096, 4097, -4096, 8192,
                                         -8192, 32767, -32767, -32768, 100, -100, 2048, -2048 };
            memcpy(IN + 2 * x, &V[x], 2);
        }
    if (TIES) ties(w), print_in(f, &g.s);
    R r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
    prc(&r);
    if (r.rc) return;
    print_out(f, &g.d);
    g.s.width = g.d.width = 512, g.s.rowBytes = rowlen(f->ib, 512), g.d.rowBytes = rowlen(f->ob, 512);
    fill_in(f, &g.s, 0, 901);
    if (f->it == T16 || f->it == TQ)   // spread over the whole 16-bit range
        for (size_t x = 0; x < 512; x++) {
            uint16_t v = (uint16_t)(x * 128 + x % 128);
            memcpy(IN + 2 * x, &v, 2);
        }
    if (TIES) ties(512);
    else if (f->it == TF) spread(f, &g.p);
    r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
    printf(" big:");
    prc(&r);
    if (r.rc) return;
    summary(f, &g.d);
    judge(f, &g.p, &g.s, &g.d);
    print_at(f, &g.s, &g.d);
}
static int p_inputs(int fi, int i) {   // the inputs of every sweep line of this function
    const F *f = &FN[fi];
    if (i) return 0;
    printf("%s inputs #0", f->name);
    P p;
    defp(f, &p);
    size_t w = f->it == TF ? NSPF : 24;
    vImage_Buffer s = { IN, 1, w, rowlen(f->ib, w) };
    fill_in(f, &s, 0, 900);
    if (f->it == T8)
        for (size_t x = 0; x < w; x++) IN[x] = (uint8_t)(x < 8 ? x : x >= 16 ? 248 + x - 16 : 60 + x);
    if (f->it != TQ) print_in(f, &s);
    else printf(" in=q12 0,1,-1,2,-2,1023,1024,1025,-1023,-1024,-1025,4095,4096,4097,-4096,8192,-8192,32767,-32767,-32768,100,-100,2048,-2048");
    printf("\n");
    return 1;
}
static const float GAMMAS[] = { 0.25f, 0.4545f, 1.0f, 1.8f, 2.2f, 0.0f, -1.0f, -2.2f, NAN, 12.5f, INFINITY, 12.0f, -12.0f };
static int p_gamma(int fi, int i) {
    const F *f = &FN[fi];
    static const int BADT[] = { -1, 12, 1000 };
    int type;
    float g;
    if (i < 26) type = i / 13, g = GAMMAS[i % 13];
    else if (i < 46) type = 2 + (i - 26) / 2, g = (i & 1) ? 2.2f : 1.0f;
    else if (i < 49) type = BADT[i - 46], g = 2.2f;
    else return 0;
    P p;
    defp(f, &p);
    GTYPE = type, GEXP = g;
    printf("%s gamma #%d type=%d exponent=%08x", f->name, i, type, f2u(g));
    fflush(stdout);
    p.g = vImageCreateGammaFunction(g, type, kvImageNoFlags);
    printf(" created=%d", p.g != NULL);
    if (p.g) {
        sweep(f, &p);
        // the fixed curves and two generic half precision exponents: every 8-bit input, and 1024 floats i/1023
        if (((i >= 26 && i < 46 && (i & 1)) || i == 14 || i == 17) && f->fam != FGF8) {
            size_t n = f->it == T8 ? 256 : 1024;
            vImage_Buffer s = { IN, 1, n, rowlen(f->ib, n) }, d = { OA, 1, n, rowlen(f->ob, n) };
            for (size_t x = 0; x < n; x++) {
                float v = (float)x / 1023.0f;
                if (f->it == T8) IN[x] = (uint8_t)x;
                else memcpy(IN + 4 * x, &v, 4);
            }
            R r = run(f, &s, &d, &p, kvImageDoNotTile);
            printf(" all=%zu:", n);
            prc(&r);
            if (!r.rc) print_out(f, &d);
        }
        vImageDestroyGammaFunction(p.g);
    }
    printf("\n");
    return 1;
}
static int p_pg(int fi, int i) {
    static const struct { float e0, e1, e2, g, l0, l1, bnd; int bi8, bq; } C[] = {
        { 1, 0, 0, 1, 1, 0, 0.5f, 128, 2048 }, { 1, 0, 0, 2.2f, 1, 0, 0, 0, 0 }, { 1, 0, 0, 0.45f, 4.5f, 0, 2.0f, 255, 8192 },
        { 1.099f, 0, -0.099f, 0.45f, 4.5f, 0, 0.018f, 5, 74 }, { 0.9479f, 0.0521f, 0, 2.4f, 0.0774f, 0, 0.04045f, 10, 166 },
        { 1, -0.5f, 0, 2.2f, 1, 0, 0.25f, 64, 1024 }, { 1, -0.5f, 0, 2, 1, 0, 0.25f, 64, 1024 }, { 1, 0, 0, 0, 1, 0, 0.5f, 128, 2048 },
        { 1, 0, 0, -1, 1, 0, 0, 0, 0 }, { 1, 0, 0, NAN, 1, 0, 0.5f, 128, 2048 }, { -1, 0, 2, 0.5f, -1, 1, 0.5f, 128, 2048 },
        { 100, 0, -3, 1.5f, 100, -5, 0.5f, 128, 2048 }, { 1, 0, 0, 2.2f, 1, 0, -INFINITY, 1, -1024 },
        { 1, 0, 0, 2.2f, 1, 0, NAN, 200, 32767 }, { INFINITY, 0, 0, 2.2f, NAN, 0, 0.5f, 128, -32768 } };
    const F *f = &FN[fi];
    if (i >= 15) return 0;
    P p;
    defp(f, &p);
    EX3[0] = C[i].e0, EX3[1] = C[i].e1, EX3[2] = C[i].e2, LIN2[0] = C[i].l0, LIN2[1] = C[i].l1;
    p.gamma = C[i].g, p.bnd = C[i].bnd, p.bndi = f->it == TQ ? C[i].bq : C[i].bi8;
    printf("%s params #%d exp=%08x,%08x,%08x gamma=%08x lin=%08x,%08x boundary=", f->name, i, f2u(EX3[0]), f2u(EX3[1]),
           f2u(EX3[2]), f2u(p.gamma), f2u(LIN2[0]), f2u(LIN2[1]));
    if (f->it == TF) printf("%08x", f2u(p.bnd));
    else printf("%d", p.bndi);
    sweep(f, &p);
    printf("\n");
    return 1;
}
static int p_poly(int fi, int i) {
    static const struct { uint32_t o, bo, l; int kind; } C[] = {
        { 0, 0, 0, 0 }, { 1, 1, 0, 0 }, { 2, 2, 0, 0 }, { 3, 3, 0, 0 }, { 4, 1, 0, 0 }, { 5, 2, 0, 0 }, { 6, 0, 0, 0 }, { 7, 7, 0, 0 },
        { 8, 2, 0, 0 }, { 9, 9, 0, 0 }, { 15, 3, 0, 0 }, { 0, 0, 1, 0 }, { 1, 1, 1, 0 }, { 3, 2, 2, 0 }, { 2, 1, 3, 0 }, { 3, 0, 4, 0 },
        { 7, 7, 2, 0 }, { 1, 1, 2, 1 }, { 1, 1, 2, 2 }, { 1, 1, 1, 3 }, { 1, 1, 1, 4 }, { 1, 1, 1, 5 }, { 1, 1, 0, 6 }, { 1, 0, 0, 7 } };
    static const char *const KN[] = { "even", "on-inputs", "unsorted", "infinite", "nan-inner", "equal", "reversed", "zero-bottom" };
    const F *f = &FN[fi];
    int f8 = f->fam == FPOLY && f->ot == T8, rat = f->fam == FRAT;
    if (i >= 24 + (f8 ? 2 : rat ? 1 : 0)) return 0;
    P p;
    defp(f, &p);
    TIES = 0;
    if (i >= 24) {
        for (int s = 0; s < 16; s++)
            for (int k = 0; k < 20; k++) CO[s][k] = BO[s][k] = 0;
        p.log2n = 0;
        if (f8) {   // y = x (i = 24, inputs k+0.5) and y = x + 0.5 (i = 25, inputs k)
            TIES = i - 23;
            CO[0][0] = i == 24 ? 0.0f : 0.5f, CO[0][1] = 1;
            p.order = 1, BND[0] = -1, BND[1] = 300;
            printf("%s params #%d ties c0=%08x c1=3f800000 bounds=-1,300", f->name, i, f2u(CO[0][0]));
            sweep(f, &p);
            TIES = 0;
        } else {   // 1 / x alone, on [1,2): every output
            CO[0][0] = 1, BO[0][1] = 1;
            p.order = 0, p.border = 1, BND[0] = 1, BND[1] = 2;
            vImage_Buffer s = { IN, 1, 1024, 4096 }, d = { OA, 1, 1024, 4096 };
            seed(902);
            for (int x = 0; x < 1024; x++) {
                float v = 1.0f + ((float)x + (float)(rnd() >> 8) / 16777216.0f) / 1024.0f;
                memcpy(IN + 4 * x, &v, 4);
            }
            printf("%s params #%d one-over-x", f->name, i);
            R r = run(f, &s, &d, &p, kvImageDoNotTile);
            prc(&r);
            if (!r.rc) {
                summary(f, &d);
                judge(f, &p, &s, &d);
                print_in(f, &s);
                print_out(f, &d);
            }
        }
        printf("\n");
        return 1;
    }
    float sc = f->it == T8 ? 255.0f : 1.0f;
    set_poly(sc, C[i].o, C[i].l);
    scale8(f);
    p.order = C[i].o, p.border = C[i].bo, p.log2n = C[i].l;
    int n = 1 << p.log2n, k = C[i].kind;
    if (k == 1) {   // boundaries that are inputs of the small case
        for (int j = 0; j <= n; j++) BND[j] = f->it == T8 ? (float)(j == 0 ? 2 : j == n ? 251 : 66 + 2 * j) : (float)(j - 2) * 0.25f;
    }
    if (k == 2) BND[1] = 0.75f * sc, BND[2] = 0.25f * sc;
    if (k == 3) BND[0] = -INFINITY, BND[n] = INFINITY;
    if (k == 4) BND[1] = NAN;
    if (k == 5) BND[1] = BND[0];
    if (k == 6) BND[0] = sc, BND[n] = 0;
    if (k == 7) {
        for (int j = 0; j < 20; j++) BO[0][j] = 0;
        p.order = 1, p.border = 0;
    }
    printf("%s params #%d order=%u bottom_order=%u log2segments=%u %s bounds=", f->name, i, p.order, p.border, p.log2n, KN[k]);
    for (int j = 0; j <= n; j++) printf("%s%08x", j ? "," : "", f2u(BND[j]));
    printf(" c0=");
    for (uint32_t j = 0; j <= p.order && j < 10; j++) printf("%s%08x", j ? "," : "", f2u(CO[0][j]));
    sweep(f, &p);
    printf("\n");
    return 1;
}
static int p_interp(int fi, int i) {
    static const struct { long n; float mx, mn; } C[] = {
        { 1, 1, 0 }, { 2, 1, 0 }, { 3, 1, 0 }, { 5, 1, 0 }, { 17, 1, 0 }, { 256, 1, 0 }, { 257, 1, 0 }, { 4096, 1, 0 },
        { 2, 255, 0 }, { 11, 0.75f, -0.25f }, { 11, 1, 1 }, { 11, 0, 1 }, { 11, INFINITY, 0 }, { 11, 1, -INFINITY },
        { 11, NAN, 0 }, { 11, 1, NAN }, { 0, 1, 0 } };
    const F *f = &FN[fi];
    static const long IDX[] = { 2, 11, 256, 4096 };
    static float FTI[4100];
    if (i >= 21) return 0;
    P p;
    defp(f, &p);
    if (i >= 17) {
        for (int j = 0; j < 4100; j++) FTI[j] = (float)j;
        p.table = FTI, p.entries = (vImagePixelCount)IDX[i - 17];
        printf("%s params #%d entries=%ld max=3f800000 min=00000000 table=index", f->name, i, IDX[i - 17]);
        sweep(f, &p);
        printf("\n");
        return 1;
    }
    p.entries = (vImagePixelCount)C[i].n, p.maxf = C[i].mx, p.minf = C[i].mn;
    printf("%s params #%d entries=%ld max=%08x min=%08x table=", f->name, i, C[i].n, f2u(p.maxf), f2u(p.minf));
    for (long j = 0; j <= C[i].n && j < 8; j++) printf("%s%08x", j ? "," : "", f2u(FTM[FTOFF + j]));
    if (C[i].n >= 8) printf(" table_last=%08x,%08x", f2u(FTM[FTOFF + C[i].n - 1]), f2u(FTM[FTOFF + C[i].n]));
    sweep(f, &p);
    printf("\n");
    return 1;
}
// dithering of Planar8toPlanar1/2/4
static int p_dither(int fi, int i) {
    const F *f = &FN[fi];
    static const int D[] = { 0, 1, 2, 3, 4, 1 | (1 << 28), 2 | (1 << 28), 3 | (1 << 28), 5, -1, 99, 2 | (2 << 28) };
    static const int V[] = { 0, 1, 42, 64, 85, 127, 128, 170, 200, 254, 255 };
    int nd = (int)(sizeof(D) / sizeof(D[0]));
    if (i >= nd * 3) return 0;
    int di = i / 3, what = i % 3;
    G g;
    size_t w = what == 0 ? 13 : what == 1 ? 33 : 67, h = what == 0 ? 3 : what == 1 ? 8 : 40;
    setup(f, &g, w, h, w, h, 0, 1);
    g.p.dither = D[di];
    printf("%s dither #%d dither=%x %s", f->name, i, (unsigned)D[di], what == 0 ? "constants" : what == 1 ? "ramp" : "random");
    if (D[di] >= 0 && (D[di] & 0x0fffffff) == 1) {   // the output differs between calls: only rc and whether it repeats
        static uint8_t first[SLOT];
        fill_in(f, &g.s, 1, 950);
        R r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
        size_t n = g.d.rowBytes * h;
        memcpy(first, OA, n);
        R r2 = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
        prc(&r);
        printf(" second_call_same=%d\n", r2.rc == r.rc && !memcmp(first, OA, n));
        return 1;
    }
    if (what == 0) {
        for (int k = 0; k < 11; k++) {
            memset(IN, V[k], g.s.rowBytes * h);
            fflush(stdout);
            R r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
            printf(" v%d:rc=%zd", V[k], r.rc);
            if (r.rc) break;
            print_out(f, &g.d);
            printf(" over55=");
            prow(OB, g.d.rowBytes, h, rowlen(f->ob, w), 1, 0);
        }
    } else {
        for (size_t y = 0; y < h; y++)
            for (size_t x = 0; x < w; x++) IN[y * g.s.rowBytes + x] = (uint8_t)(x * 255 / (w - 1));
        if (what == 2) fill_in(f, &g.s, 1, 950);
        fflush(stdout);
        R r = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
        prc(&r);
        if (!r.rc) {
            summary(f, &g.d);
            if (D[di] == 0) judge(f, &g.p, &g.s, &g.d);
            print_out(f, &g.d);
            static uint8_t first[SLOT];
            size_t n = g.d.rowBytes * h;
            memcpy(first, OA, n);
            R r2 = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
            printf(" second_call_same=%d", r2.rc == r.rc && !memcmp(first, OA, n));
            // with the queried temp buffer and a guard behind it
            vImage_Error need = f->call(&g.s, &g.d, &g.p, kvImageGetTempBufferSize);
            printf(" tempsize=%zd", need);
            if (need >= 0 && (size_t)need + 256 <= sizeof(TMP)) {
                memset(TMP, 0x5A, (size_t)need + 256);
                g.p.tmp = TMP;
                R r3 = run(f, &g.s, &g.d, &g.p, kvImageDoNotTile);
                size_t over = 0;
                for (size_t o = (size_t)need; o < (size_t)need + 256; o++) over += TMP[o] != 0x5A;
                printf(" rc_temp=%zd temp_same=%d temp_overrun=%zu", r3.rc, !memcmp(first, OA, n), over);
            }
        }
    }
    printf("\n");
    return 1;
}

// ---- gamma function objects ----
static int x_gammafn(int fi, int i) {
    (void)fi;
    static const vImage_Flags CF[] = { 0, 16, 128, 256, 0x40000000 };
    if (i < 5) {
        printf("GammaFunction create #%d flags=%x", i, (unsigned)CF[i]);
        fflush(stdout);
        GammaFunction g = vImageCreateGammaFunction(2.2f, kvImageGamma_UseGammaValue, CF[i]);
        printf(" created=%d\n", g != NULL);
        if (g) vImageDestroyGammaFunction(g);
        return 1;
    }
    if (i == 5) {
        printf("GammaFunction destroy #5 NULL");
        fflush(stdout);
        vImageDestroyGammaFunction(NULL);
        printf(" returned=1\n");
        return 1;
    }
    return 0;
}

// ---- multidimensional tables ----
static uint16_t MDD[1 << 17];
static float PIN[4][256], POUT[4][264];
static int16_t QIN[4][256], QOUT[4][264];
typedef struct { uint32_t ns, nd; uint8_t n[4]; } Shape;
static const Shape SH[] = {
    { 1, 1, { 2 } }, { 1, 3, { 17 } }, { 2, 2, { 3, 5 } }, { 3, 3, { 9, 9, 9 } }, { 3, 4, { 5, 3, 2 } },
    { 4, 3, { 3, 3, 3, 3 } }, { 1, 1, { 4 } }, { 3, 1, { 4, 6, 7 } }, { 3, 3, { 2, 2, 2 } }, { 1, 1, { 1 } } };
#define NSH ((int)(sizeof(SH) / sizeof(SH[0])))
static void mdfill(const Shape *s, int bin) {
    size_t tot = s->nd;
    for (uint32_t i = 0; i < s->ns; i++) tot *= s->n[i];
    seed(1000 + tot);
    for (size_t i = 0; i < sizeof(MDD) / 2; i++) MDD[i] = (uint16_t)rnd();
    if (bin)
        for (size_t i = 0; i < sizeof(MDD) / 2; i++) MDD[i] = (i < 2 ? i : MDD[i] & 1) ? 65535 : 0;
}
static int m_create(int fi, int i) {
    (void)fi;
    static const char *const CN[] = { "ok-both", "ok-float", "ok-q12", "hint0", "hint4", "hint7", "nsrc0", "ndst0", "entries0",
                                      "entries1", "null-data", "null-entries", "null-err", "null-err-bad", "flag-donottile",
                                      "flag-bad", "flag-temp", "nsrc5", "ndst9" };
    if (i >= 19) return 0;
    static uint8_t e[8];
    memset(e, 3, sizeof(e));
    const uint16_t *data = MDD;
    const uint8_t *entries = e;
    uint32_t ns = 3, nd = 3;
    int hint = 3;
    vImage_Flags fl = 0;
    vImage_Error err = 12345, *ep = &err;
    if (i == 1) hint = 2;
    if (i == 2) hint = 1;
    if (i == 3) hint = 0;
    if (i == 4) hint = 4;
    if (i == 5) hint = 7;
    if (i == 6) ns = 0;
    if (i == 7) nd = 0;
    if (i == 8) e[1] = 0;
    if (i == 9) e[1] = 1;
    if (i == 10) data = NULL;
    if (i == 11) entries = NULL;
    if (i == 12) ep = NULL;
    if (i == 13) ep = NULL, hint = 0;
    if (i == 14) fl = kvImageDoNotTile;
    if (i == 15) fl = 0x40000000;
    if (i == 16) fl = kvImageGetTempBufferSize;
    if (i == 17) ns = 5;
    if (i == 18) nd = 9;
    printf("MultidimensionalTable create #%d %s", i, CN[i]);
    fflush(stdout);
    vImage_MultidimensionalTable t = vImageMultidimensionalTable_Create(data, ns, nd, entries, (vImageMDTableUsageHint)hint, fl, ep);
    printf(" table=%d err=%zd", t != NULL, err);
    if (t) {
        fflush(stdout);
        printf(" retain=%zd", vImageMultidimensionalTable_Retain(t));
        printf(" release=%zd", vImageMultidimensionalTable_Release(t));
        printf(" release_last=%zd", vImageMultidimensionalTable_Release(t));
    }
    printf("\n");
    return 1;
}
static int m_refs(int fi, int i) {
    (void)fi;
    if (i >= 2) return 0;
    printf("MultidimensionalTable null_%s #%d", i ? "release" : "retain", i);
    fflush(stdout);
    vImage_Error rc = i ? vImageMultidimensionalTable_Release(NULL) : vImageMultidimensionalTable_Retain(NULL);
    printf(" rc=%zd\n", rc);
    return 1;
}
// candidates of one output value in [0,1]: nearest, multilinear, simplex along the grey diagonal
static void mdwant(const Shape *s, const float *x, uint32_t c, float *w) {
    long stride[4];
    float fr[4];
    long st = s->nd;
    for (int i = (int)s->ns - 1; i >= 0; i--) stride[i] = st, st *= s->n[i];
    long near = c, b0 = c;
    for (uint32_t i = 0; i < s->ns; i++) {
        float v = x[i] < 0 || isnan(x[i]) ? 0 : x[i] > 1 ? 1 : x[i];
        float g = v * (s->n[i] - 1);
        long k = (long)g;
        if (k > s->n[i] - 2) k = s->n[i] - 2;
        if (k < 0) k = 0;
        fr[i] = s->n[i] > 1 ? g - k : 0;
        if (s->n[i] < 2) stride[i] = 0;
        near += lrintf(g) * stride[i], b0 += k * stride[i];
    }
    w[0] = MDD[near] / 65535.0f;
    double full = 0;
    for (int m = 0; m < (1 << s->ns); m++) {
        double wt = 1;
        long o = b0;
        for (uint32_t i = 0; i < s->ns; i++) {
            if (m >> i & 1) wt *= fr[i], o += stride[i];
            else wt *= 1 - fr[i];
        }
        full += wt * MDD[o] / 65535.0;
    }
    w[1] = (float)full;
    int used = 0;
    long o = b0;
    double prev = MDD[o] / 65535.0, acc = prev;
    for (uint32_t step = 0; step < s->ns; step++) {
        int best = -1;
        for (uint32_t i = 0; i < s->ns; i++)
            if (!(used >> i & 1) && (best < 0 || fr[i] > fr[best])) best = (int)i;
        used |= 1 << best;
        o += stride[best];
        double cur = MDD[o] / 65535.0;
        acc += fr[best] * (cur - prev);
        prev = cur;
    }
    w[2] = (float)acc;
}
static void mdinputs(int raw) {
    static const float S[] = { 0, 1, 0.5f, 0.25f, 0.75f, -0.5f, 1.5f, NAN, INFINITY, -INFINITY, 0.125f, 0.999f, 1.0f / 3, 0.1f, 0.9f, -0.0f };
    static const int16_t SQ[] = { 0, 4096, 2048, 1024, 3072, -2048, 6144, 32767, -32768, 1, 512, 4095, 1365, 410, 3686, -1 };
    seed(1100 + raw);
    for (int c = 0; c < 4; c++)
        for (int x = 0; x < 256; x++) {
            if (x < 16) PIN[c][x] = S[(x + c * (x > 4 ? 3 : 0)) % 16], QIN[c][x] = SQ[(x + c * (x > 4 ? 3 : 0)) % 16];
            else PIN[c][x] = (float)(rnd() % 1000001) / 1000000.0f, QIN[c][x] = (int16_t)(rnd() % 4097);
        }
}
static int m_interp(int fi, int i) {
    (void)fi;
    if (i >= NSH * 2 * 3 + 12) return 0;
    int bin = i >= NSH * 6;   // the last 12 cases: tables of 0 and 65535 only
    const Shape *s = bin ? &SH[(i - NSH * 6) / 6 ? 3 : 0] : &SH[i / 6];
    int q = (i / 3) % 2, method = i % 3;
    mdfill(s, bin);
    mdinputs(0);
    printf("MultidimensionalTable interp #%d %s%s nsrc=%u ndst=%u n=%u,%u,%u,%u method=%d", i, q ? "Planar16Q12" : "PlanarF",
           bin ? " table=0/65535" : "", s->ns, s->nd, s->n[0], s->n[1], s->n[2], s->n[3], method);
    fflush(stdout);
    vImage_Error err = 12345;
    vImage_MultidimensionalTable t = vImageMultidimensionalTable_Create(MDD, s->ns, s->nd, s->n,
        q ? kvImageMDTableHint_16Q12 : kvImageMDTableHint_Float, kvImageNoFlags, &err);
    printf(" create=%zd", err);
    if (!t) { printf("\n"); return 1; }
    vImage_Buffer in[4], out[4];
    size_t es = q ? 2 : 4;
    for (int c = 0; c < 4; c++) {
        in[c] = (vImage_Buffer){ q ? (void *)QIN[c] : (void *)PIN[c], 1, 256, 256 * es };
        out[c] = (vImage_Buffer){ q ? (void *)QOUT[c] : (void *)POUT[c], 1, 256, 256 * es };
    }
    memset(POUT, 0xAA, sizeof(POUT));
    memset(QOUT, 0xAA, sizeof(QOUT));
    fflush(stdout);
    vImage_Error need = q ? vImageMultiDimensionalInterpolatedLookupTable_Planar16Q12(in, out, NULL, t, (vImage_InterpolationMethod)method, kvImageGetTempBufferSize)
                          : vImageMultiDimensionalInterpolatedLookupTable_PlanarF(in, out, NULL, t, (vImage_InterpolationMethod)method, kvImageGetTempBufferSize);
    vImage_Error rc = q ? vImageMultiDimensionalInterpolatedLookupTable_Planar16Q12(in, out, NULL, t, (vImage_InterpolationMethod)method, kvImageDoNotTile)
                        : vImageMultiDimensionalInterpolatedLookupTable_PlanarF(in, out, NULL, t, (vImage_InterpolationMethod)method, kvImageDoNotTile);
    printf(" tempsize=%zd rc=%zd", need, rc);
    if (!rc) {
        uint64_t h = FNV0, hn = FNV0;
        for (uint32_t c = 0; c < s->nd; c++)
            for (int x = 0; x < 256; x++) {
                uint32_t v = q ? (uint16_t)QOUT[c][x] : f2u(POUT[c][x]);
                uint32_t vn = !q && isnanu(v) ? 0x7fc00000 : v;
                h = fnvb(fnvb(h, v & 65535), v >> 16), hn = fnvb(fnvb(hn, vn & 65535), vn >> 16);
            }
        printf(" hash=%016llx nanhash=%016llx got=", (unsigned long long)h, (unsigned long long)hn);
        for (uint32_t c = 0; c < s->nd; c++) {
            if (c) printf("/");
            for (int x = 0; x < (s->ns == 1 || s->ns == 3 ? 256 : 24); x++)
                if (q) printf("%s%04x", x ? "," : "", (uint16_t)QOUT[c][x]);
                else printf("%s%08x", x ? "," : "", f2u(POUT[c][x]));
        }
        static const char *const MN[] = { "nearest", "multilinear", "simplex" };
        double mx[3] = { 0 };
        size_t cnt[3] = { 0 };
        for (uint32_t c = 0; c < s->nd; c++)
            for (int x = 0; x < 256; x++) {
                float v[4], w[3];
                for (uint32_t k = 0; k < s->ns; k++) v[k] = q ? QIN[k][x] / 4096.0f : PIN[k][x];
                mdwant(s, v, c, w);
                for (int j = 0; j < 3; j++) {
                    double e = q ? fabs((double)QOUT[c][x] - lrintf(w[j] * 4096.0f)) : fabs((double)POUT[c][x] - w[j]);
                    cnt[j] += e != 0;
                    if (e > mx[j]) mx[j] = e;
                }
            }
        printf(" differ:");
        for (int j = 0; j < 3; j++) printf(" %s=%zu/%.3g", MN[j], cnt[j], mx[j]);
        size_t over = 0;
        for (int c = 0; c < 4; c++)
            for (int x = 256; x < 264; x++) over += q ? (uint16_t)QOUT[c][x] != 0xAAAA : f2u(POUT[c][x]) != 0xAAAAAAAAu;
        printf(" past_end=%zu", over);
    }
    printf("\n");
    vImageMultidimensionalTable_Release(t);
    return 1;
}
static int m_inputs(int fi, int i) {
    (void)fi;
    if (i) return 0;
    mdinputs(0);
    printf("MultidimensionalTable inputs #0 float=");
    for (int c = 0; c < 4; c++)
        for (int x = 0; x < 256; x++) printf("%s%08x", x ? "," : c ? "/" : "", f2u(PIN[c][x]));
    printf(" q12=");
    for (int c = 0; c < 4; c++)
        for (int x = 0; x < 256; x++) printf("%s%04x", x ? "," : c ? "/" : "", (uint16_t)QIN[c][x]);
    printf("\n");
    // the data of each table, so that exact results can be recomputed
    for (int k = 0; k < NSH + 2; k++) {
        const Shape *s = &SH[k < NSH ? k : k == NSH ? 0 : 3];
        mdfill(s, k >= NSH);
        size_t tot = s->nd;
        for (uint32_t j = 0; j < s->ns; j++) tot *= s->n[j];
        printf("MultidimensionalTable table #%d words=%zu:", k, tot);
        for (size_t j = 0; j < tot; j++) printf("%s%04x", j ? "," : "", MDD[j]);
        printf("\n");
    }
    return 1;
}
// widths 1..33, three padded rows: each element against the same input in the 256-wide one-row call.
// Per width: rc,differences,changed padding bytes and the first difference as @element:got/wide.
static int m_width(int fi, int i) {
    (void)fi;
    static uint8_t src[4][3 * 37 * 4], dst[4][3 * 37 * 4 + 64];
    if (i >= 12) return 0;
    const Shape *s = &SH[i / 6 ? 3 : 1];
    int q = (i / 3) % 2, method = i % 3;
    size_t es = q ? 2 : 4;
    mdfill(s, 0);
    mdinputs(0);
    printf("MultidimensionalTable width #%d %s nsrc=%u ndst=%u method=%d", i, q ? "Planar16Q12" : "PlanarF", s->ns, s->nd, method);
    fflush(stdout);
    vImage_Error err = 12345;
    vImage_MultidimensionalTable t = vImageMultidimensionalTable_Create(MDD, s->ns, s->nd, s->n,
        q ? kvImageMDTableHint_16Q12 : kvImageMDTableHint_Float, kvImageNoFlags, &err);
    printf(" create=%zd", err);
    if (!t) { printf("\n"); return 1; }
    vImage_Buffer in[4], out[4];
    for (int c = 0; c < 4; c++) {
        in[c] = (vImage_Buffer){ q ? (void *)QIN[c] : (void *)PIN[c], 1, 256, 256 * es };
        out[c] = (vImage_Buffer){ q ? (void *)QOUT[c] : (void *)POUT[c], 1, 256, 256 * es };
    }
    vImage_Error ref = q ? vImageMultiDimensionalInterpolatedLookupTable_Planar16Q12(in, out, NULL, t, (vImage_InterpolationMethod)method, kvImageDoNotTile)
                         : vImageMultiDimensionalInterpolatedLookupTable_PlanarF(in, out, NULL, t, (vImage_InterpolationMethod)method, kvImageDoNotTile);
    printf(" ref=%zd", ref);
    for (size_t w = 1; !ref && w <= 33; w++) {
        size_t rb = (w + 4) * es;
        for (int c = 0; c < 4; c++) {
            memset(dst[c], 0xAA, sizeof(dst[c]));
            for (size_t y = 0; y < 3; y++)
                for (size_t x = 0; x < w; x++)
                    memcpy(src[c] + y * rb + x * es, (const uint8_t *)(q ? (void *)QIN[c] : (void *)PIN[c]) + (y * 33 + x) * es, es);
            in[c] = (vImage_Buffer){ src[c], 3, w, rb };
            out[c] = (vImage_Buffer){ dst[c], 3, w, rb };
        }
        fflush(stdout);
        vImage_Error rc = q ? vImageMultiDimensionalInterpolatedLookupTable_Planar16Q12(in, out, NULL, t, (vImage_InterpolationMethod)method, kvImageDoNotTile)
                            : vImageMultiDimensionalInterpolatedLookupTable_PlanarF(in, out, NULL, t, (vImage_InterpolationMethod)method, kvImageDoNotTile);
        size_t diff = 0, past = 0;
        char ex[64] = "";
        for (uint32_t c = 0; c < s->nd; c++) {
            for (size_t o = 0; o < sizeof(dst[c]); o++)
                if (!(o < 3 * rb && o % rb < w * es)) past += dst[c][o] != 0xAA;
            for (size_t y = 0; !rc && y < 3; y++)
                for (size_t x = 0; x < w; x++) {
                    uint32_t a = (uint32_t)ld(dst[c] + y * rb + x * es, es);
                    uint32_t b = q ? (uint16_t)QOUT[c][y * 33 + x] : f2u(POUT[c][y * 33 + x]);
                    if (a == b || (!q && isnanu(a) && isnanu(b))) continue;
                    if (!diff++) snprintf(ex, sizeof(ex), "@%u,%zu,%zu:%x/%x", c, x, y, a, b);
                }
        }
        printf(" %zu:%zd,%zu,%zu%s", w, rc, diff, past, ex);
    }
    printf("\n");
    vImageMultidimensionalTable_Release(t);
    return 1;
}
static int m_errors(int fi, int i) {
    (void)fi;
    static const char *const CN[] = { "method3", "method-1", "wrong-hint", "badflag", "srcsmall", "src-heights-differ",
        "dst-widths-differ", "null-table", "null-srcs", "null-dests", "empty", "inplace", "temp-guard", "badflag+method3",
        "null-table+badflag", "srcsmall+method3", "Q12-wrong-hint", "dst-smaller" };
    if (i >= 18) return 0;
    const Shape *s = &SH[3];
    mdfill(s, 0);
    mdinputs(1);
    int q = i == 16;
    printf("MultidimensionalTable error #%d %s", i, CN[i]);
    fflush(stdout);
    vImage_Error err = 0;
    vImage_MultidimensionalTable t = vImageMultidimensionalTable_Create(MDD, s->ns, s->nd, s->n,
        i == 2 ? kvImageMDTableHint_16Q12 : kvImageMDTableHint_Float, kvImageNoFlags, &err);
    if (!t) { printf(" create=%zd\n", err); return 1; }
    vImage_Buffer in[4], out[4];
    for (int c = 0; c < 4; c++) {
        in[c] = (vImage_Buffer){ q ? (void *)QIN[c] : (void *)PIN[c], 1, 64, 1024 };
        out[c] = (vImage_Buffer){ q ? (void *)QOUT[c] : (void *)POUT[c], 1, 64, 1024 };
    }
    memset(POUT, 0xAA, sizeof(POUT));
    memset(QOUT, 0xAA, sizeof(QOUT));
    int method = 1;
    vImage_Flags fl = kvImageDoNotTile;
    const vImage_Buffer *ip = in, *op = out;
    vImage_MultidimensionalTable use = t;
    void *tmp = NULL;
    vImage_Error need = 0;
    if (i == 0 || i == 13 || i == 15) method = 3;
    if (i == 1) method = -1;
    if (i == 3 || i == 13 || i == 14) fl |= 0x40000000;
    if (i == 4 || i == 15) for (int c = 0; c < 3; c++) in[c].width = 63;
    if (i == 5) in[1].height = 0;
    if (i == 6) out[1].width = 63;
    if (i == 7 || i == 14) use = NULL;
    if (i == 8) ip = NULL;
    if (i == 9) op = NULL;
    if (i == 10) for (int c = 0; c < 4; c++) in[c].width = out[c].width = 0;
    if (i == 11) for (int c = 0; c < 3; c++) out[c].data = in[c].data;
    if (i == 17) for (int c = 0; c < 3; c++) out[c].width = 7;
    if (i == 12) {
        need = vImageMultiDimensionalInterpolatedLookupTable_PlanarF(in, out, NULL, t, kvImageFullInterpolation, kvImageGetTempBufferSize);
        if (need >= 0 && (size_t)need + 256 <= sizeof(TMP)) memset(TMP, 0x5A, (size_t)need + 256), tmp = TMP;
    }
    vImage_Error rc = q ? vImageMultiDimensionalInterpolatedLookupTable_Planar16Q12(ip, op, tmp, use, (vImage_InterpolationMethod)method, fl)
                        : vImageMultiDimensionalInterpolatedLookupTable_PlanarF(ip, op, tmp, use, (vImage_InterpolationMethod)method, fl);
    int mod = 0;
    for (int c = 0; c < 4; c++)
        for (int x = 0; x < 264; x++) mod |= q ? (uint16_t)QOUT[c][x] != 0xAAAA : f2u(POUT[c][x]) != 0xAAAAAAAAu;
    printf(" rc=%zd wrote=%d", rc, mod);
    if (i == 11 && !rc)
        for (int c = 0; c < 3; c++)
            printf(" inplace%d=%08x,%08x,%08x,%08x", c, f2u(PIN[c][0]), f2u(PIN[c][1]), f2u(PIN[c][16]), f2u(PIN[c][63]));
    if (i == 12 && tmp) {
        size_t over = 0;
        for (size_t o = (size_t)need; o < (size_t)need + 256; o++) over += TMP[o] != 0x5A;
        printf(" tempsize=%zd temp_overrun=%zu", need, over);
    }
    printf("\n");
    vImageMultidimensionalTable_Release(t);
    return 1;
}

// ---- flood fill ----
static const char *const FFN[] = { "FloodFill_Planar8", "FloodFill_Planar16U", "FloodFill_ARGB8888", "FloodFill_ARGB16U" };
static const int PSZ[] = { 1, 2, 4, 8 };
// colours 0..2 differ from colour 0 in one channel only (the last, then the first); 3 is the fill value
static void colour(int kind, int k, uint8_t *c) {
    static const uint16_t V[4][4] = { { 1, 2, 3, 4 }, { 1, 2, 3, 5 }, { 2, 2, 3, 4 }, { 9, 8, 7, 6 } };
    static const uint16_t V1[4] = { 10, 11, 0x800a, 200 };
    if (kind == 0) c[0] = (uint8_t)(k == 2 ? 12 : V1[k]);
    else if (kind == 1) memcpy(c, &V1[k], 2);
    else if (kind == 2) for (int i = 0; i < 4; i++) c[i] = (uint8_t)V[k][i];
    else memcpy(c, V[k], 8);
}
static void fill_call(int kind, const vImage_Buffer *b, void *tmp, vImagePixelCount x, vImagePixelCount y, const uint8_t *c,
                      int conn, vImage_Flags fl, vImage_Error *rc) {
    uint16_t c16[4] = { 0 };
    uint8_t c8[4] = { 0 };
    if (c) memcpy(c16, c, PSZ[kind] > 1 ? PSZ[kind] : 1), memcpy(c8, c, kind == 2 ? 4 : 1);
    if (kind == 0) *rc = vImageFloodFill_Planar8(b, tmp, x, y, c8[0], conn, fl);
    else if (kind == 1) *rc = vImageFloodFill_Planar16U(b, tmp, x, y, c16[0], conn, fl);
    else if (kind == 2) *rc = vImageFloodFill_ARGB8888(b, tmp, x, y, c ? c8 : NULL, conn, fl);
    else *rc = vImageFloodFill_ARGB16U(b, tmp, x, y, c ? c16 : NULL, conn, fl);
}
static const char *const PATN[] = { "checker", "diagonal", "random2", "random3", "uniform", "comb", "spiral" };
static int pat(int p, int x, int y, int w, int h) {
    if (p == 0) return (x + y) & 1;
    if (p == 1) return (x - y) % 4 == 0 ? 0 : 1;
    if (p == 2) return rnd() % 8 < 3;
    if (p == 3) return rnd() % 3;
    if (p == 4) return 0;
    if (p == 5) return (x & 1) && y != ((x >> 1) & 1 ? 0 : h - 1);
    int ring = x < y ? x : y;
    if (w - 1 - x < ring) ring = w - 1 - x;
    if (h - 1 - y < ring) ring = h - 1 - y;
    return (ring & 1) && !(x == ring && y == ring + 1);
}
static uint8_t FFREF[SLOT];
static void ref_fill(uint8_t *img, size_t rb, int w, int h, int ps, int sx, int sy, const uint8_t *nv, int conn) {
    static int q[1 << 15];
    static uint8_t seen[1 << 15];
    uint8_t old[8];
    memcpy(old, img + sy * rb + sx * ps, ps);
    memset(seen, 0, (size_t)w * h);
    int head = 0, tail = 0;
    q[tail++] = sy * w + sx, seen[sy * w + sx] = 1;
    while (head < tail) {
        int x = q[head] % w, y = q[head] / w;
        head++;
        memcpy(img + y * rb + x * ps, nv, ps);
        for (int dy = -1; dy <= 1; dy++)
            for (int dx = -1; dx <= 1; dx++) {
                int nx = x + dx, ny = y + dy;
                if ((conn == 4 && dx && dy) || nx < 0 || ny < 0 || nx >= w || ny >= h || seen[ny * w + nx]) continue;
                if (memcmp(img + ny * rb + nx * ps, old, ps)) continue;
                seen[ny * w + nx] = 1, q[tail++] = ny * w + nx;
            }
    }
}
static void draw(int kind, int p, int w, int h, size_t rb) {
    int ps = PSZ[kind];
    seed(1200 + p + 7 * w);
    memset(IN, 0xCD, rb * h + 64);
    for (int y = 0; y < h; y++)
        for (int x = 0; x < w; x++) {
            uint8_t c[8];
            colour(kind, pat(p, x, y, w, h), c);
            memcpy(IN + y * rb + x * ps, c, ps);
        }
}
static int f_fill(int kind, int i) {
    static const struct { int w, h; } SZ[] = { { 12, 7 }, { 67, 45 }, { 33, 3 }, { 1, 9 }, { 17, 1 }, { 1, 1 } };
    if (i >= 6 * 7 * 2) return 0;
    int sz = i / 14, p = (i / 2) % 7, conn = i % 2 ? 8 : 4, ps = PSZ[kind];
    int w = SZ[sz].w, h = SZ[sz].h;
    size_t rb = (size_t)w * ps + 3 * ps;
    int sx = p == 0 || p == 6 ? 0 : w / 2, sy = p == 0 || p == 6 ? 0 : h / 2;
    draw(kind, p, w, h, rb);
    memcpy(FFREF, IN, rb * h + 64);
    uint8_t nv[8];
    colour(kind, 3, nv);
    vImage_Buffer b = { IN, h, w, rb };
    printf("%s fill #%d %s %dx%d conn=%d seed=%d,%d", FFN[kind], i, PATN[p], w, h, conn, sx, sy);
    int show = sz == 0 && (p == 2 || p == 3 || p == 5);
    if (show) {
        printf(" in=");
        prow(IN, rb, h, w, ps, 0);
    }
    fflush(stdout);
    vImage_Error rc;
    fill_call(kind, &b, NULL, sx, sy, nv, conn, kvImageNoFlags, &rc);
    ref_fill(FFREF, rb, w, h, ps, sx, sy, nv, conn);
    size_t diff = 0;
    uint64_t hh = FNV0;
    for (size_t o = 0; o < rb * h + 64; o++) diff += IN[o] != FFREF[o], hh = fnvb(hh, IN[o]);
    printf(" rc=%zd differ_bytes_from_ref=%zu hash=%016llx", rc, diff, (unsigned long long)hh);
    int nex = 0;
    for (size_t o = 0; o < rb * h + 64 && nex < 8; o++)
        if (IN[o] != FFREF[o]) printf("%s%zu,%zu:%02x/%02x", nex++ ? " " : " mismatch_byte_x,y=", o % rb, o / rb, IN[o], FFREF[o]);
    if (show) {
        printf(" got=");
        prow(IN, rb, h, w, ps, 0);
    }
    printf("\n");
    return 1;
}
static int f_errors(int kind, int i) {
    static const char *const CN[] = { "seedx=w", "seedy=h", "seed-huge", "conn0", "conn6", "conn-4", "conn5", "temp", "flag16",
        "flag128", "flag256", "badflag", "new=old", "null-srcdest", "null-data", "w0", "h0", "shortrow", "null-newvalue",
        "conn0+badflag", "seedx=w+badflag", "seedx=w+conn0", "null-data+conn0", "temp+conn0", "w0+conn0", "w0+badflag" };
    if (i >= 26) return 0;
    if (i == 18 && kind < 2) return 1;
    int ps = PSZ[kind], w = 9, h = 5;
    size_t rb = (size_t)w * ps + 3 * ps;
    draw(kind, 4, w, h, rb);
    memcpy(FFREF, IN, rb * h + 64);
    uint8_t nv[8];
    colour(kind, 3, nv);
    vImage_Buffer b = { IN, h, w, rb }, *bp = &b;
    const uint8_t *np = nv;
    void *tmp = NULL;
    vImagePixelCount sx = 2, sy = 2;
    int conn = 4;
    vImage_Flags fl = 0;
    if (i == 0 || i == 20 || i == 21) sx = w;
    if (i == 1) sy = h;
    if (i == 2) sx = sy = ~(vImagePixelCount)0;
    if (i == 3 || i == 19 || i == 21 || i == 22 || i == 23 || i == 24) conn = 0;
    if (i == 4) conn = 6;
    if (i == 5) conn = -4;
    if (i == 6) conn = 5;
    if (i == 7 || i == 23) tmp = TMP;
    if (i == 8) fl = 16;
    if (i == 9) fl = 128;
    if (i == 10) fl = 256;
    if (i == 11 || i == 19 || i == 20 || i == 25) fl = 0x40000000;
    if (i == 12) colour(kind, 0, nv);
    if (i == 13) bp = NULL;
    if (i == 14 || i == 22) b.data = NULL;
    if (i == 15 || i == 24 || i == 25) b.width = 0;
    if (i == 16) b.height = 0;
    if (i == 17) b.rowBytes = ps;
    if (i == 18) np = NULL;
    printf("%s error #%d %s", FFN[kind], i, CN[i]);
    fflush(stdout);
    vImage_Error rc;
    fill_call(kind, bp, tmp, sx, sy, np, conn, fl, &rc);
    size_t changed = 0;
    for (size_t o = 0; o < rb * h + 64; o++) changed += IN[o] != FFREF[o];
    printf(" rc=%zd changed_bytes=%zu\n", rc, changed);
    return 1;
}

// ---- runner: the cases run in a child; after a crash or timeout a new child goes on with the next case ----
typedef int (*group_fn)(int, int);
typedef struct { const char *name; group_fn fn; } Group;
#define SHARED { "data", p_data }, { "width", p_width }, { "raw", p_raw }, { "flags", p_flags }, { "inplace", p_inplace }, \
    { "geom", p_geom }, { "order", p_order }, { "null", p_null }
static const Group G_TAB[] = { SHARED, { NULL, NULL } };
static const Group G_INT[] = { { "inputs", p_inputs }, { "params", p_interp }, SHARED, { NULL, NULL } };
static const Group G_GAM[] = { { "inputs", p_inputs }, { "gamma", p_gamma }, SHARED, { NULL, NULL } };
static const Group G_PGR[] = { { "inputs", p_inputs }, { "params", p_pg }, SHARED, { NULL, NULL } };
static const Group G_POL[] = { { "inputs", p_inputs }, { "params", p_poly }, SHARED, { NULL, NULL } };
static const Group G_DIT[] = { { "dither", p_dither }, SHARED, { NULL, NULL } };
static const Group G_GFN[] = { { "create", x_gammafn }, { NULL, NULL } };
static const Group G_MDT[] = { { "inputs", m_inputs }, { "create", m_create }, { "refs", m_refs }, { "interp", m_interp },
                               { "width", m_width }, { "errors", m_errors }, { NULL, NULL } };
static const Group G_FF[] = { { "fill", f_fill }, { "errors", f_errors }, { NULL, NULL } };

static volatile struct { int next, cases, cut; } *sh;
static int crashes, giveups, cuts, parts, failed;
static double now(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}
#define BUDGET 100.0
static double start;
static void cut(const char *name, const char *group) {
    printf("cut: %s %s\n", group, name);
    cuts++;
}
// one group of one function
static void run_part(const char *name, const Group *gr, int arg) {
    if (now() - start > BUDGET) { cut(name, gr->name); return; }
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
                if (!gr->fn(arg, sh->next)) break;
                sh->cases++;
                fflush(stdout);
            }
            fflush(stdout);
            _exit(0);
        }
        int st;
        if (waitpid(p, &st, 0) != p) { printf("WAIT failed\n"); failed = 1; return; }
        if (WIFEXITED(st) && !WEXITSTATUS(st)) break;
        printf("\n%s %s #%d CRASH %s=%d\n", name, gr->name, sh->next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
        crashes++;
        sh->cases++;
        sh->next++;
        if (++mine > 30) { printf("%s %s GIVEUP too many crashes\n", name, gr->name); giveups++; return; }
        if (now() - start > BUDGET) { sh->cut = 1; break; }
    }
    if (sh->cut) { printf("\n"); cut(name, gr->name); return; }
    printf("%s %s end cases=%d crashes=%d\n", name, gr->name, sh->cases, mine);
    parts++;
}
// late: the groups that mostly probe errors and may crash or hang
static void run_unit(const char *name, const Group *gr, int arg, int late) {
    static const char *const LATE[] = { "create", "refs", "errors", "order", "null" };
    for (; gr->name; gr++) {
        int l = 0;
        for (int i = 0; i < 5; i++) l |= !strcmp(gr->name, LATE[i]);
        if (l == late) run_part(name, gr, arg);
    }
}

int main(void) {
    struct rlimit nocore = { 0, 0 };
    setrlimit(RLIMIT_CORE, &nocore);
    sh = mmap(NULL, sizeof(*sh), PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANON, -1, 0);
    if (sh == MAP_FAILED) { printf("mmap failed\n"); return 1; }
    init_tables();
    start = now();
    for (int late = 0; late < 2; late++) {
        run_unit("GammaFunction", G_GFN, 0, late);
        run_unit("MultidimensionalTable", G_MDT, 0, late);
        for (int k = 0; k < 4; k++) run_unit(FFN[k], G_FF, k, late);
        for (int i = 0; i < NFN; i++) {
            int fam = FN[i].fam;
            const Group *g = fam == FINT ? G_INT : fam == FG8F || fam == FGF8 || fam == FGFF ? G_GAM : fam == FPG || fam == FSPG ? G_PGR
                           : fam == FPOLY || fam == FSPOLY || fam == FRAT ? G_POL : fam == FSUBOUT ? G_DIT : G_TAB;
            run_unit(FN[i].name, g, i, late);
        }
    }
    printf("XM2-69 done parts=%d cut=%d crashes=%d giveup=%d seconds=%.0f\n", parts, cuts, crashes, giveups, now() - start);
    return giveups || failed;
}
