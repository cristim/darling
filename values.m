// 1. Which keys -[NSWindow deviceDescription] has: names, and yes or no. No values are printed.
// 2. Two numbers of the display mode record of the main display, bytes 40 to 43 and 208 to 211. Nothing else of it.
#import <AppKit/AppKit.h>
#include <dlfcn.h>
#include <string.h>

static void describe(const char *what, NSWindow *window)
{
    NSDictionary *description = [window deviceDescription];
    for (NSString *key in [[description allKeys] sortedArrayUsingSelector:@selector(compare:)])
        printf("%s has key %s\n", what, [key UTF8String]);
    id number = description[@"NSScreenNumber"];
    id main = [[NSScreen mainScreen] deviceDescription][@"NSScreenNumber"];
    printf("%s has the screen number: %s\n", what, number ? "yes" : "no");
    printf("%s has a screen: %s\n", what, [window screen] ? "yes" : "no");
    printf("%s number equals the main screen's: %s\n", what, number && [number isEqual:main] ? "yes" : "no");
}

static void number(const char *what, const unsigned char *bytes)
{
    int integer;
    float real;
    memcpy(&integer, bytes, 4);
    memcpy(&real, bytes, 4);
    printf("%s as an integer %d, as a float %g\n", what, integer, real);
}

static void mode(void)
{
    int (*current)(CGDirectDisplayID, int *) = (int (*)(CGDirectDisplayID, int *))dlsym(RTLD_DEFAULT, "CGSGetCurrentDisplayMode");
    int (*describeMode)(CGDirectDisplayID, int, void *, int) = (int (*)(CGDirectDisplayID, int, void *, int))dlsym(RTLD_DEFAULT, "CGSGetDisplayModeDescriptionOfLength");
    unsigned char record[212];
    int index = -1;
    memset(record, 0xAA, sizeof(record));
    if (current == NULL || describeMode == NULL || current(CGMainDisplayID(), &index) != 0 || describeMode(CGMainDisplayID(), index, record, sizeof(record)) != 0) {
        printf("no display mode record\n");
        return;
    }
    number("bytes 40 to 43", record + 40);
    number("bytes 208 to 211", record + 208);
}

int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSRect frame = NSMakeRect(100, 100, 300, 200);
        NSWindow *window = [[NSWindow alloc] initWithContentRect:frame styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:YES];
        describe("window not shown", window);
        [window orderFront:nil];
        describe("window shown", window);
        [window setFrameOrigin:NSMakePoint(-20000, -20000)];
        describe("window off every screen", window);
        mode();
    }
    return 0;
}
