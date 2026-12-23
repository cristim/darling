// CFLAGS: -framework CoreGraphics -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// The display gamma calls of Quartz Display Services and CGDisplayGetDrawingContext. The only table loaded is the one
// just read. On a Mac CGDisplayRestoreColorSyncSettings is not called, as it would drop a ramp that another program
// (a night light tool) has set.
//
// The rows under DARLING state what Darling does, which loads no gamma ramp, and are built with -DDARLING=1 only.
// None of the rows has been run on a Mac.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>

static int failures;

static void expect(int ok, const char *what)
{
    printf("%s: %s\n", ok ? "PASS" : "FAIL", what);
    failures += !ok;
}

static int inUnitRange(const CGGammaValue *table, uint32_t count)
{
    for (uint32_t i = 0; i < count; i++)
        if (!(table[i] >= 0 && table[i] <= 1))
            return 0;
    return 1;
}

int main(void)
{
    CGDirectDisplayID display = CGMainDisplayID();
    CGGammaValue red[1024], green[1024], blue[1024];
    uint32_t capacity = CGDisplayGammaTableCapacity(display);
    uint32_t count = 0;
    expect(capacity > 0 && capacity <= 1024, "the capacity is usable");
    if (failures)
        return 1;

    expect(CGDisplayGetDrawingContext(display) == NULL, "no drawing context without a capture");

#ifdef DARLING
    // The values are written, and the result says that no ramp can be loaded.
    const CGError readResult = kCGErrorNotImplemented;
#else
    const CGError readResult = kCGErrorSuccess;
#endif
    CGError error = CGGetDisplayTransferByTable(display, capacity, red, green, blue, &count);
    expect(error == readResult && count > 0 && count <= capacity, "the table is read");
    if (error != readResult || count == 0 || count > capacity)
        return 1;
    expect(inUnitRange(red, count) && inUnitRange(green, count) && inUnitRange(blue, count), "entries are in 0..1");
    expect(red[count - 1] > red[0], "the red ramp rises");

    CGGammaValue v[9] = {-1, -1, -1, -1, -1, -1, -1, -1, -1};
    error = CGGetDisplayTransferByFormula(display, &v[0], &v[1], &v[2], &v[3], &v[4], &v[5], &v[6], &v[7], &v[8]);
    expect(error == readResult, "the formula is read");
    for (int c = 0; c < 9; c += 3)
        expect(v[c] >= 0 && v[c] <= v[c + 1] && v[c + 1] <= 1 && v[c + 2] > 0, "a channel is in the documented ranges");

    error = CGSetDisplayTransferByTable(display, count, red, green, blue);
#ifdef DARLING
    expect(error == kCGErrorNotImplemented, "setting a table says that it failed");
    expect(count == 256, "256 samples");
    int identity = 1;
    for (uint32_t i = 0; i < count; i++)
        identity &= red[i] == (CGGammaValue) i / 255 && green[i] == red[i] && blue[i] == red[i];
    expect(identity, "the table read is the identity ramp");
    for (int c = 0; c < 9; c += 3)
        expect(v[c] == 0 && v[c + 1] == 1 && v[c + 2] == 1, "the formula read is the identity");

    CGGammaValue two[3][2];
    uint32_t small = 0;
    expect(CGGetDisplayTransferByTable(display, 2, two[0], two[1], two[2], &small) == readResult && small == 2 &&
               two[0][0] == 0 && two[0][1] == 1,
           "a small table holds both ends of the ramp");

    uint8_t bytes[2] = {0, 255};
    expect(CGSetDisplayTransferByByteTable(display, 2, bytes, bytes, bytes) == kCGErrorNotImplemented,
           "setting a byte table says that it failed");
    expect(CGSetDisplayTransferByFormula(display, 0, 1, 1, 0, 1, 1, 0, 1, 1) == kCGErrorNotImplemented,
           "setting a formula says that it failed");

    expect(CGSetDisplayTransferByTable(display, 0, red, green, blue) == kCGErrorIllegalArgument, "an empty table");
    expect(CGSetDisplayTransferByTable(display, count, red, NULL, blue) == kCGErrorIllegalArgument, "a NULL table");
    expect(CGSetDisplayTransferByFormula(display, 0, 1, 0, 0, 1, 1, 0, 1, 1) == kCGErrorIllegalArgument,
           "an exponent of 0");
    expect(CGSetDisplayTransferByFormula(display, 0, 1, 1, 1, 0, 1, 0, 1, 1) == kCGErrorIllegalArgument,
           "a minimum above the maximum");
    expect(CGGetDisplayTransferByTable(display, 0, red, green, blue, &count) == kCGErrorIllegalArgument,
           "no room for a table");
    expect(CGGetDisplayTransferByTable(display, 2, red, green, blue, NULL) == kCGErrorIllegalArgument,
           "no sample count");
    expect(CGGetDisplayTransferByTable(0xdeadbeef, 2, red, green, blue, &count) == kCGErrorIllegalArgument,
           "reading an unknown display");
    expect(CGSetDisplayTransferByTable(0xdeadbeef, 2, red, green, blue) == kCGErrorIllegalArgument,
           "setting an unknown display");

    expect(CGDisplayCapture(display) == kCGErrorSuccess && CGDisplayGetDrawingContext(display) == NULL,
           "no drawing context for a captured display either");
    CGDisplayRelease(display);
    CGDisplayRestoreColorSyncSettings();
#else
    expect(error == kCGErrorSuccess, "the table just read is set");
#endif

    printf(failures ? "FAILED\n" : "PASS\n");
    return failures != 0;
}
