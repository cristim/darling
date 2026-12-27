// Black-box probe of public NSMatrix: which bit of our own archive an option changes, and what a decoded matrix answers. Numbers only.
#import <AppKit/AppKit.h>
#include <stdio.h>
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
static NSButtonCell *box(void) { NSButtonCell *b = [[[NSButtonCell alloc] initTextCell: @"x"] autorelease]; [b setButtonType: NSPushOnPushOffButton]; return b; }
static NSMatrix *make(int mode) { NSMatrix *m = [[[NSMatrix alloc] initWithFrame: NSMakeRect(0, 0, 200, 100) mode: mode prototype: box() numberOfRows: 2 numberOfColumns: 2] autorelease]; NSColor *p = [NSColor colorWithDeviceWhite: 1 alpha: 1]; [m setBackgroundColor: p]; [m setCellBackgroundColor: p]; for (int i = 0; i < 4; i++) [[[m cells] objectAtIndex: i] setTag: i]; return m; }
static NSDictionary *plist(NSMatrix *m) { return [NSPropertyListSerialization propertyListWithData: [NSKeyedArchiver archivedDataWithRootObject: m] options: 0 format: NULL error: NULL]; }
static void options(const char *n, NSMatrix *m) { printf("%s mode %d empty %d rect %d scroll %d background %d cells %d autosizes %d tab %d", n, (int) [m mode], [m allowsEmptySelection], [m isSelectionByRect], [m isAutoscroll], [m drawsBackground], [m drawsCellBackground], [m autosizesCells], [m tabKeyTraversesCells]); }
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication];
    for (int mode = 0; mode < 4; mode++) for (int o = -1; o < 14; o++) {
        NSMatrix *m = make(mode); BOOL v = o & 1;
        switch (o >> 1) { case 0: [m setAllowsEmptySelection: v]; break; case 1: [m setSelectionByRect: v]; break; case 2: [m setAutoscroll: v]; break; case 3: [m setDrawsBackground: v]; break; case 4: [m setDrawsCellBackground: v]; break; case 5: [m setAutosizesCells: v]; break; case 6: [m setTabKeyTraversesCells: v]; break; }
        if (mode && o >= 0 && o < 12) continue;
        NSDictionary *p = plist(m); unsigned flags = 0; for (id x in [p objectForKey: @"$objects"]) if ([x isKindOfClass: [NSDictionary class]] && [x objectForKey: @"NSMatrixFlags"]) flags = [[x objectForKey: @"NSMatrixFlags"] unsignedIntValue];
        printf("option %d flags %08x", o, flags); options("", m); NSMatrix *d = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: m]]; options(" decoded", d); printf("\n");
    }
    NSMatrix *r = make(NSRadioModeMatrix); [r setSelectionByRect: NO]; [r setDrawsBackground: YES]; [r setAutoscroll: YES]; [r selectCellAtRow: 1 column: 0];
    NSMatrix *e = make(NSRadioModeMatrix); [e setAllowsEmptySelection: YES]; [e deselectAllCells]; NSMatrix *ed = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: e]]; printf("radio, none on: %d\n", [ed selectedCell] ? (int) [[ed selectedCell] tag] : -1);
    NSMatrix *f = make(NSRadioModeMatrix); [[f selectedCell] setState: NSOffState]; NSMatrix *fd = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: f]]; printf("radio without empty, none on: %d states", [fd selectedCell] ? (int) [[fd selectedCell] tag] : -1); for (NSCell *c in [fd cells]) printf(" %d", (int) [c state]); printf("\n");
    NSDictionary *p = plist(r); int bad = 0; for (id x in [p objectForKey: @"$objects"]) { if ([x isKindOfClass: [NSData class]]) bad++; if ([x isKindOfClass: [NSDictionary class]] && [x objectForKey: @"NSICC"]) bad++; }
    NSData *d = [NSPropertyListSerialization dataWithPropertyList: p format: NSPropertyListBinaryFormat_v1_0 options: 0 error: NULL]; printf("archive bad %d size %d\n", bad, (int) [d length]); if (!bad) { NSString *b = [d base64EncodedStringWithOptions: 0]; printf("B64 %s\n", [b UTF8String]); }
    printf("done\n");
} return 0; }
