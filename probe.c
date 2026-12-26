// What does CGSDisplayStatusQuery answer? Calls it by name with known arguments and prints the results beside those of
// the public functions for the same display. Reads no Apple code and changes no display setting.
// Prototype: CGSInternal's CGSDisplays.h (display, query), which names only query 9 (mirror status).
//   probe displays           the online displays and what the public functions say about them
//   probe ask DISPLAY QUERY  one question, twice, in a process of its own: a crash ends only that one
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void facts(CGDirectDisplayID d) {
    printf("display=%u main=%d active=%d online=%d asleep=%d builtin=%d inMirrorSet=%d alwaysInMirrorSet=%d "
           "inHWMirrorSet=%d mirrors=%u primary=%u stereo=%d opengl=%d wide=%zu high=%zu\n",
           d, CGDisplayIsMain(d), CGDisplayIsActive(d), CGDisplayIsOnline(d), CGDisplayIsAsleep(d), CGDisplayIsBuiltin(d),
           CGDisplayIsInMirrorSet(d), CGDisplayIsAlwaysInMirrorSet(d), CGDisplayIsInHWMirrorSet(d), CGDisplayMirrorsDisplay(d),
           CGDisplayPrimaryDisplay(d), CGDisplayIsStereo(d), CGDisplayUsesOpenGLAcceleration(d), CGDisplayPixelsWide(d), CGDisplayPixelsHigh(d));
}

int main(int argc, char **argv) {
    if (argc == 2 && !strcmp(argv[1], "displays")) {
        CGDirectDisplayID ids[16];
        uint32_t n = 0;
        printf("list error=%d", CGGetOnlineDisplayList(16, ids, &n));
        printf(" count=%u\n", n);
        for (uint32_t i = 0; i < n && i < 16; i++) facts(ids[i]);
        facts(0);
        facts(0x7ffffff0);
        return 0;
    }
    if (argc != 4 || strcmp(argv[1], "ask")) return 64;
    int (*status)(CGDirectDisplayID, int) = (int (*)(CGDirectDisplayID, int))dlsym(RTLD_DEFAULT, "CGSDisplayStatusQuery");
    if (!status) { puts("not exported"); return 65; }
    CGDirectDisplayID display = strcmp(argv[2], "main") ? (CGDirectDisplayID)strtoul(argv[2], NULL, 0) : CGMainDisplayID();
    int query = atoi(argv[3]);
    CGGetOnlineDisplayList(0, NULL, &(uint32_t){0}); // connects first, as an app has
    int first = status(display, query);
    // The low byte apart: a one-byte truth value leaves the rest of the register undefined.
    printf("display=%s query=%d result=%d low=%d again=%d\n", argv[2], query, first, first & 0xff, status(display, query));
    return 0;
}
