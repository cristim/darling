// CFLAGS: -framework CoreGraphics -framework CoreFoundation
// Prints what the display gamma calls answer where the documentation is silent. Uses exported API only.
// It may flash the screen; CGDisplayRestoreColorSyncSettings runs after every Set.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

#define UNKNOWN 0xdeadbeefu

static CGDirectDisplayID display;
static CGGammaValue red[1024], green[1024], blue[1024];

static void set(const char *what, CGError error)
{
    printf("set %s: %d\n", what, error);
    CGDisplayRestoreColorSyncSettings();
}

static void formula(const char *what, float min, float max, float gamma)
{
    set(what, CGSetDisplayTransferByFormula(display, min, max, gamma, 0, 1, 1, 0, 1, 1));
}

static void get(const char *what, CGDirectDisplayID id, uint32_t room)
{
    uint32_t count = 12345;
    for (int i = 0; i < 1024; i++)
        red[i] = green[i] = blue[i] = -1;
    CGError error = CGGetDisplayTransferByTable(id, room, red, green, blue, &count);
    printf("get %s room %u: %d count %u:", what, room, error, count);
    uint32_t shown = count == 12345 ? 0 : count;
    if (shown > room)
        shown = room;
    if (shown > 1024)
        shown = 1024;
    for (uint32_t i = 0; i < shown; i++)
        if (i < 3 || i + 3 >= shown)
            printf(" [%u]=%.6f", i, red[i]);
    printf("\n");
}

static void nullCall(int which)
{
    uint32_t count = 0;
    switch (which) {
    case 0:
        set("NULL tables", CGSetDisplayTransferByTable(display, 2, NULL, NULL, NULL));
        break;
    case 1:
        set("NULL byte tables", CGSetDisplayTransferByByteTable(display, 2, NULL, NULL, NULL));
        break;
    case 2:
        printf("get NULL count: %d\n", CGGetDisplayTransferByTable(display, 2, red, green, blue, NULL));
        break;
    case 3:
        printf("get NULL tables: %d count %u\n", CGGetDisplayTransferByTable(display, 2, NULL, NULL, NULL, &count), count);
        break;
    default:
        printf("formula NULL: %d\n",
               CGGetDisplayTransferByFormula(display, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL));
    }
}

// Run by a path: every NULL call gets its own process (this program again, not a bare fork, which CoreGraphics on
// macOS need not survive), so that a crash loses one answer only.
int main(int argc, char **argv)
{
    alarm(30);
    setvbuf(stdout, NULL, _IONBF, 0);
    display = CGMainDisplayID();
    if (argc > 1) {
        nullCall(atoi(argv[1]));
        return 0;
    }
    CGDisplayRestoreColorSyncSettings();
    uint32_t capacity = CGDisplayGammaTableCapacity(display);
    printf("capacity %u, unknown display %u\n", capacity, CGDisplayGammaTableCapacity(UNKNOWN));
    printf("context uncaptured %p, unknown %p\n", (void *) CGDisplayGetDrawingContext(display),
           (void *) CGDisplayGetDrawingContext(UNKNOWN));

    float v[9];
    CGError error = CGGetDisplayTransferByFormula(display, &v[0], &v[1], &v[2], &v[3], &v[4], &v[5], &v[6], &v[7], &v[8]);
    printf("formula %d: %f %f %f / %f %f %f / %f %f %f\n", error, v[0], v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8]);
    printf("formula of unknown display: %d\n",
           CGGetDisplayTransferByFormula(UNKNOWN, &v[0], &v[1], &v[2], &v[3], &v[4], &v[5], &v[6], &v[7], &v[8]));

    get("main", display, capacity);
    get("main", display, 1024);
    get("main", display, 16);
    get("main", display, 2);
    get("main", display, 1);
    get("main", display, 0);
    get("unknown", UNKNOWN, 2);

    static float r[1024], g[1024], b[1024];
    uint32_t count = 0;
    CGGetDisplayTransferByTable(display, capacity, r, g, b, &count);
    uint8_t bytes[3] = {0, 128, 255};
    float mild[2] = {0, 1}, wide[2] = {-0.1f, 1.1f};
    set("current table", CGSetDisplayTransferByTable(display, count, r, g, b));
    set("2 entries", CGSetDisplayTransferByTable(display, 2, mild, mild, mild));
    set("1 entry", CGSetDisplayTransferByTable(display, 1, &mild[1], &mild[1], &mild[1]));
    set("0 entries", CGSetDisplayTransferByTable(display, 0, mild, mild, mild));
    set("entries outside 0..1", CGSetDisplayTransferByTable(display, 2, wide, wide, wide));
    set("3 byte entries", CGSetDisplayTransferByByteTable(display, 3, bytes, bytes, bytes));
    set("0 byte entries", CGSetDisplayTransferByByteTable(display, 0, bytes, bytes, bytes));
    set("unknown display", CGSetDisplayTransferByTable(UNKNOWN, 2, mild, mild, mild));
    formula("identity formula", 0, 1, 1);
    formula("exponent 0", 0, 1, 0);
    formula("exponent -1", 0, 1, -1);
    formula("min above max", 1, 0.5f, 1);
    formula("min equal max", 0.5f, 0.5f, 1);
    formula("max 1.1", 0, 1.1f, 1);
    formula("min -0.1", -0.1f, 1, 1);

    printf("capture %d\n", CGDisplayCapture(display));
    printf("context captured %p\n", (void *) CGDisplayGetDrawingContext(display));
    printf("release %d\n", CGDisplayRelease(display));
    CGDisplayRestoreColorSyncSettings();

    // These may crash.
    for (int which = 0; which < 5; which++) {
        char number[2] = {(char) ('0' + which), 0};
        char *arguments[] = {argv[0], number, NULL};
        pid_t child = fork();
        if (child == 0) {
            execv(argv[0], arguments);
            _exit(127);
        }
        int status = 0;
        if (child > 0 && waitpid(child, &status, 0) == child)
            printf("NULL call %d: wait status %d\n", which, status);
    }
    CGDisplayRestoreColorSyncSettings();
    printf("done\n");
    return 0;
}
