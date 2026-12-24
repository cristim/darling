// What SLSDisplayGetCurrentHeadroom (SkyLight, no public signature) returns on a real Mac. It calls the exported function
// and looks only at registers and at its own buffers; no byte of any library is read. One call per process:
//   probe screens | probe CASE SET    CASE: main, zero, none, cid-main, control_double, control_float, control_void
#import <AppKit/AppKit.h>
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

struct regs { uint64_t x0, x1, d[8]; };

__attribute__((noinline)) static struct regs call(void *fn, const uint64_t a[8], void *result,
                                                   const uint64_t seed[8]) {
    register uint64_t x0 __asm__("x0") = a[0];
    register uint64_t x1 __asm__("x1") = a[1];
    register uint64_t x2 __asm__("x2") = a[2];
    register uint64_t x3 __asm__("x3") = a[3];
    register uint64_t x4 __asm__("x4") = a[4];
    register uint64_t x5 __asm__("x5") = a[5];
    register uint64_t x6 __asm__("x6") = a[6];
    register uint64_t x7 __asm__("x7") = a[7];
    register void *x8 __asm__("x8") = result;
    register void *x19 __asm__("x19") = fn;
    double in[8];
    memcpy(in, seed, sizeof in);
    register double d0 __asm__("d0") = in[0];
    register double d1 __asm__("d1") = in[1];
    register double d2 __asm__("d2") = in[2];
    register double d3 __asm__("d3") = in[3];
    register double d4 __asm__("d4") = in[4];
    register double d5 __asm__("d5") = in[5];
    register double d6 __asm__("d6") = in[6];
    register double d7 __asm__("d7") = in[7];
    __asm__ volatile("blr x19"
                     : "+r"(x0), "+r"(x1), "+r"(x2), "+r"(x3), "+r"(x4), "+r"(x5), "+r"(x6), "+r"(x7), "+r"(x8),
                       "+r"(x19), "+w"(d0), "+w"(d1), "+w"(d2), "+w"(d3), "+w"(d4), "+w"(d5), "+w"(d6), "+w"(d7)
                     :
                     : "x9", "x10", "x11", "x12", "x13", "x14", "x15", "x16", "x17", "x30", "v8", "v9", "v10", "v11",
                       "v12", "v13", "v14", "v15", "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23", "v24",
                       "v25", "v26", "v27", "v28", "v29", "v30", "v31", "cc", "memory");
    struct regs r = {x0, x1, {0}};
    double out[8] = {d0, d1, d2, d3, d4, d5, d6, d7};
    memcpy(r.d, out, sizeof r.d);
    return r;
}

__attribute__((noinline)) static double control_double(void) { __asm__ volatile(""); return 1.0; }
__attribute__((noinline)) static float control_float(void) { __asm__ volatile(""); return 1.0f; }
__attribute__((noinline)) static void control_void(void) { __asm__ volatile(""); }
static unsigned char bufs[9][4096];

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IOLBF, 0);
    if (argc == 2) {
        [NSApplication sharedApplication];
        for (NSScreen *s in [NSScreen screens])
            printf("screen id=0x%08x edr=%.17g potential=%.17g reference=%.17g\n",
                   [[[s deviceDescription] objectForKey:@"NSScreenNumber"] unsignedIntValue],
                   (double)s.maximumExtendedDynamicRangeColorComponentValue,
                   (double)s.maximumPotentialExtendedDynamicRangeColorComponentValue,
                   (double)s.maximumReferenceExtendedDynamicRangeColorComponentValue);
        return 0;
    }
    if (argc != 3) return 2;
    const char *c = argv[1];
    int set = argv[2][0] == 'B';
    void *h = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_NOW);
    void *fn = h ? dlsym(h, "SLSDisplayGetCurrentHeadroom") : NULL;
    if (!strcmp(c, "control_double")) fn = (void *)control_double;
    if (!strcmp(c, "control_float")) fn = (void *)control_float;
    if (!strcmp(c, "control_void")) fn = (void *)control_void;
    if (!fn) { printf("%s: no function\n", c); return 3; }
    uint32_t display = CGMainDisplayID();
    uint64_t a[8] = {display}, seed[8];
    unsigned char fill = set ? 0xc3 : 0xa5;
    memset(bufs, fill, sizeof bufs);
    for (int i = 1; i < 8; i++) a[i] = (uint64_t)(uintptr_t)bufs[i];
    for (int i = 0; i < 8; i++) seed[i] = (set ? 0x3c1db1b1b1b10000ull : 0x5eeda0a0a0a00000ull) | (unsigned)i;
    if (!strcmp(c, "zero")) a[0] = 0;
    if (!strcmp(c, "none")) a[0] = 0x7ffffff1;
    if (!strcmp(c, "cid-main")) {
        uint32_t (*cid)(void) = (uint32_t (*)(void))dlsym(h, "SLSMainConnectionID");
        if (!cid) { printf("no connection function\n"); return 3; }
        a[0] = cid(); a[1] = display;
    }
    for (int n = 1; n <= 2; n++) {
        struct regs r = call(fn, a, bufs[8], seed);
        double wide; float narrow; uint32_t low = (uint32_t)r.d[0];
        memcpy(&wide, &r.d[0], 8); memcpy(&narrow, &low, 4);
        printf("%-14s set=%c n=%d arg=0x%llx x0=0x%016llx d0=0x%016llx d1=0x%016llx seed0=0x%016llx double=%.17g float=%.9g changed=",
               c, set ? 'B' : 'A', n, a[0], r.x0, r.d[0], r.d[1], seed[0], wide, narrow);
        int any = 0;
        for (int i = 1; i <= 8; i++) {
            size_t k = 0;
            while (k < sizeof bufs[i] && bufs[i][k] == fill) k++;
            if (k < sizeof bufs[i]) { double d; float f; memcpy(&d, bufs[i], 8); memcpy(&f, bufs[i], 4); printf("x%d(%.9g|%.9g) ", i, d, f); any = 1; }
        }
        printf("%s\n", any ? "" : "-");
    }
    return 0;
}
