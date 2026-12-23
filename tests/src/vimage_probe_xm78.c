// CFLAGS: -w -framework Accelerate
// XM2-78: the geometry of vImageRotate. pos: ramps, so that a pixel tells where it was read, for 10 pairs of sizes and 16
// angles. mask: where the background begins. near: angles next to multiples of a quarter turn. imp: one bright pixel. shear: vertical ARGB8888 shears. temp: the
// documented query of the temporary buffer's size. The rotations are looked up by their exported names, the others linked; declarations follow
// developer.apple.com/documentation/accelerate. An absent function prints rc=absent.
//
// Line format: "XM78 <group> #<case> key=value ... rc=N rows=R", then R lines "XM78 <group> #<case> row=Y v=hex", then
// "XM78 <group> end cases=N crashes=M".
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
        printf("XM78 %s #%d row=%zu v=", g, i, y);
        for (size_t x = 0; x < n; x++) {
            uint32_t v = 0;
            memcpy(&v, (const uint8_t *)d->data + y * d->rowBytes + x * EL[t], EL[t]);
            printf("%0*x", EL[t] * 2, v);
        }
        printf("\n");
    }
}

typedef const vImage_Buffer *Buf;
typedef vImage_Error (*RotF)(Buf, Buf, void *, float, float, vImage_Flags);
typedef vImage_Error (*Rot8)(Buf, Buf, void *, float, uint8_t, vImage_Flags);
typedef vImage_Error (*RotP)(Buf, Buf, void *, float, const void *, vImage_Flags);
static RotF rotf;
static Rot8 rot8;
static RotP rot8888, rotffff;
static void lookup(void) {
    rotf = (RotF)dlsym(RTLD_DEFAULT, "vImageRotate_PlanarF");
    rot8 = (Rot8)dlsym(RTLD_DEFAULT, "vImageRotate_Planar8");
    rot8888 = (RotP)dlsym(RTLD_DEFAULT, "vImageRotate_ARGB8888");
    rotffff = (RotP)dlsym(RTLD_DEFAULT, "vImageRotate_ARGBFFFF");
}
#define BGF kvImageBackgroundColorFill
#define EXT kvImageEdgeExtend
#define DNT kvImageDoNotTile
#define PI 3.14159265358979323846
// source and destination sizes: both parities on each side, equal, larger and smaller
static const int G[10][4] = { { 17, 12, 19, 15 }, { 16, 12, 19, 15 }, { 17, 13, 19, 15 }, { 16, 13, 19, 15 }, { 17, 12, 18, 15 },
    { 17, 12, 19, 14 }, { 20, 20, 20, 20 }, { 21, 21, 21, 21 }, { 24, 9, 13, 22 }, { 12, 17, 19, 15 } };
static const double ANG[16] = { 0.1, 0.2, 0.3, 0.5, 0.7, 0.78, PI / 4, 0.79, 1, 1.3, PI / 2, 2, PI, -0.3, -1, -2.5 };
static const vImage_Flags TILE = DNT;

// what: 0 the column, 1 the row (counted from the top), 2 one everywhere on a background of zero, 3 random pixels: ramps give
// the position after all passes, but only a random image tells which pass a shift belongs to
static uint32_t bits_of(float a) {
    uint32_t bits;
    memcpy(&bits, &a, 4);
    return bits;
}
static int pos_case(const char *g, int i, const int *z, double angle, int what, vImage_Flags fl) {
    vImage_Buffer s = mk(SMEM, 4, z[0], z[1]), d = mk(DMEM, 4, z[2], z[3]);
    for (size_t y = 0; y < s.height; y++)
        for (size_t x = 0; x < s.width; x++) put(&s, T_F32, x, y, what == 0 ? (double)x : what == 1 ? (double)y : 1);
    if (what == 3) lcg_state = 19, fill_random(&s, T_F32, s.width);
    memset(d.data, 0xA5, d.height * d.rowBytes);
    float a = (float)angle;
    printf("XM78 %s #%d src=%dx%d dst=%dx%d angle=%08x what=%d flags=%x", g, i, z[0], z[1], z[2], z[3], bits_of(a), what, (unsigned)fl);
    if (!rotf) { printf(" rc=absent rows=0\n"); return 1; }
    fflush(stdout);
    vImage_Error rc = rotf(&s, &d, NULL, a, 0.0f, fl);
    printf(" rc=%zd", rc);
    if (rc) printf(" rows=0\n");
    else rows(g, i, &d, T_F32, d.width);
    return 1;
}
static const int WHAT[3] = { 0, 1, 3 };
static int g_pos(int i) {      // where every pixel is read from
    return i < 10 * 16 * 3 && pos_case("pos", i, G[i / 48], ANG[i / 3 % 16], WHAT[i % 3], EXT | TILE);
}
static int g_mask(int i) {     // where the background begins
    return i < 4 * 16 && pos_case("mask", i, G[i / 16 * 3], ANG[i % 16], 2, BGF | TILE);
}
static int g_near(int i) {     // angles next to multiples of a quarter turn, by units in the last place, small and large ones
    static const double B[10] = { 0, PI / 4, PI / 2, PI, -PI / 4, -PI / 2, -PI, 2 * PI, 3 * PI / 4, -3 * PI / 4 };
    static const float FAR[9] = { 5, 7, 10, 20, -7, 100, 1e-6f, 1e-4f, 1e-3f };
    if (i >= (10 * 5 + 9) * 3) return 0;
    int j = i / 3;
    float a = j < 50 ? (float)B[j / 5] : FAR[j - 50];
    if (j < 50) for (int k = j % 5 - 2; k; k += k < 0 ? 1 : -1) a = nextafterf(a, k < 0 ? -INFINITY : INFINITY);
    return pos_case("near", i, G[0], a, WHAT[i % 3], EXT | TILE);
}
static int g_imp(int i) {      // one bright pixel: the weights of the three passes
    if (i >= 4 * 2) return 0;
    static const double A[4] = { 0.3, 1, PI / 4, -2.5 };
    int hq = i % 2;
    vImage_Buffer s = mk(SMEM, 4, 25, 25), d = mk(DMEM, 4, 25, 25);
    memset(s.data, 0, s.height * s.rowBytes);
    put(&s, T_F32, 12, 12, 1);
    memset(d.data, 0xA5, d.height * d.rowBytes);
    printf("XM78 imp #%d angle=%08x hq=%d", i, bits_of((float)A[i / 2]), hq);
    if (!rotf) { printf(" rc=absent rows=0\n"); return 1; }
    fflush(stdout);
    vImage_Error rc = rotf(&s, &d, NULL, (float)A[i / 2], 0.0f, EXT | TILE | (hq ? kvImageHighQualityResampling : 0));
    printf(" rc=%zd", rc);
    if (rc) printf(" rows=0\n");
    else rows("imp", i, &d, T_F32, d.width);
    return 1;
}
// vertical ARGB8888 shears: is a position rounded to a phase of the filter, or cut off? By scale and slope; the translations
// keep the two rules apart at every scale (simulated: at least 168 of 960 bytes differ)
static int g_shear(int i) {
    static const float S[4] = { 1, 1.4f, 0.7f, 2 }, SL[3] = { 0, 1 / 1024.0f, 0.1f }, TR[2] = { 0.39f, -1.13f };
    if (i >= 4 * 3 * 2) return 0;
    vImage_Buffer s = mk(SMEM, 4, 17, 13), d = mk(DMEM, 4, 15, 16);
    lcg_state = 19, fill_random(&s, T_U8, 17 * 4);
    memset(d.data, 0xA5, d.height * d.rowBytes);
    static uint8_t bg[4] = { 11, 22, 33, 44 };
    printf("XM78 shear #%d scale=%08x slope=%08x tr=%08x", i, bits_of(S[i / 6]), bits_of(SL[i / 2 % 3]), bits_of(TR[i % 2]));
    ResamplingFilter f = vImageNewResamplingFilter(S[i / 6], 0);
    if (!f) { printf(" rc=nofilter rows=0\n"); return 1; }
    fflush(stdout);
    vImage_Error rc = vImageVerticalShear_ARGB8888(&s, &d, 0, 0, TR[i % 2], SL[i / 2 % 3], f, bg, EXT | TILE);
    printf(" rc=%zd", rc);
    if (rc) printf(" rows=0\n");
    else rows("shear", i, &d, T_U8, d.width * 4);
    vImageDestroyResamplingFilter(f);
    return 1;
}
static int g_temp(int i) {     // the documented size query, which follows the sizes of the images between the passes
    if (i >= 4 * 10 * 16) return 0;
    int t = i / 160, g = i / 16 % 10, a = i % 16;
    static const size_t PX[4] = { 4, 1, 4, 16 };
    static const float ZERO[4];
    vImage_Buffer s = mk(SMEM, PX[t], G[g][0], G[g][1]), d = mk(DMEM, PX[t], G[g][2], G[g][3]);
    vImage_Flags fl = BGF | kvImageGetTempBufferSize;
    printf("XM78 temp #%d t=%d src=%dx%d dst=%dx%d angle=%08x", i, t, G[g][0], G[g][1], G[g][2], G[g][3], bits_of((float)ANG[a]));
    if (!rotf || !rot8 || !rot8888 || !rotffff) { printf(" rc=absent rows=0\n"); return 1; }
    fflush(stdout);
    float r = (float)ANG[a];
    vImage_Error rc = t == 0 ? rotf(&s, &d, NULL, r, 0.0f, fl) : t == 1 ? rot8(&s, &d, NULL, r, 0, fl) : t == 2 ? rot8888(&s, &d, NULL, r, ZERO, fl) : rotffff(&s, &d, NULL, r, ZERO, fl);
    printf(" rc=%zd rows=0\n", rc);
    return 1;
}

// ---- runner: the cases run in a child; after a crash or timeout a new child goes on with the next case ----
typedef struct { const char *name; int (*fn)(int); int maxcrash; } Group;
static const Group GROUPS[] = {
    { "pos", g_pos, 10 }, { "mask", g_mask, 10 }, { "near", g_near, 10 }, { "imp", g_imp, 8 }, { "shear", g_shear, 8 }, { "temp", g_temp, 10 },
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
    printf("cut: %s XM78\n", group);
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
        printf("\nXM78 %s #%d CRASH %s=%d\n", g->name, sh->next, WIFSIGNALED(st) ? "signal" : "status",
               WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
        crashes++;
        sh->cases++;
        sh->next++;
        if (++mine > g->maxcrash) { cut(g->name); return; }   // too many crashes: the other groups still count
        if (now() - start > BUDGET) { sh->cut = 1; break; }
    }
    if (sh->cut) { printf("\n"); cut(g->name); return; }
    printf("XM78 %s end cases=%d crashes=%d\n", g->name, sh->cases, mine);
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
    printf("XM2-78 done parts=%d cut=%d crashes=%d seconds=%.0f\n", parts, cuts, crashes, now() - start);
    int ok = !failed && !cuts && parts == NGR;
    printf("%s\n", ok ? "VALID" : "INVALID");
    return !ok;
}
