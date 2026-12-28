#import <AppKit/AppKit.h>
#include <stdio.h>
#define P(...) do { printf(__VA_ARGS__); printf("\n"); } while (0)
#define T(x) @try { x; } @catch (NSException *e) { P("exception line %d %s", __LINE__, e.name.UTF8String); }
static NSSegmentedControl *make(NSSegmentStyle style, NSString *label, NSImage *img) {
    NSSegmentedControl *c = [[NSSegmentedControl alloc] initWithFrame:NSMakeRect(0, 0, 240, 32)];
    c.segmentCount = 1; c.segmentStyle = style; [c setWidth:200 forSegment:0];
    if (label) [c setLabel:label forSegment:0];
    if (img) [c setImage:img forSegment:0];
    return c;
}
static NSBitmapImageRep *render(NSView *v) {
    NSBitmapImageRep *r = [v bitmapImageRepForCachingDisplayInRect:v.bounds];
    [v cacheDisplayInRect:v.bounds toBitmapImageRep:r];
    return r;
}
static void ink(const char *tag, NSSegmentedControl *a, NSSegmentedControl *blank) {
    NSBitmapImageRep *x = render(a), *y = render(blank);
    long lo = 100000, hi = -1, n = 0; double sum = 0;
    for (long i = 0; i < x.pixelsWide; i++)
        for (long j = 0; j < x.pixelsHigh; j++)
            if (![[x colorAtX:i y:j] isEqual:[y colorAtX:i y:j]]) { if (i < lo) lo = i; if (i > hi) hi = i; sum += i; n++; }
    P("%s wide=%ld lo=%ld hi=%ld mean=%.1f n=%ld", tag, (long)x.pixelsWide, lo, hi, n ? sum / n : -1, n);
}
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSSegmentedControl *c = [[NSSegmentedControl alloc] initWithFrame:NSMakeRect(0, 0, 200, 24)];
        c.segmentCount = 2;
        T(P("default=%ld", (long)[c alignmentForSegment:0]));
        P("NSTextAlignment left=%ld center=%ld right=%ld justified=%ld natural=%ld", (long)NSTextAlignmentLeft, (long)NSTextAlignmentCenter, (long)NSTextAlignmentRight, (long)NSTextAlignmentJustified, (long)NSTextAlignmentNatural);
        T([c setAlignment:NSTextAlignmentRight forSegment:1]; P("set=%ld other=%ld", (long)[c alignmentForSegment:1], (long)[c alignmentForSegment:0]));
        T(c.alignment = NSTextAlignmentLeft; P("after control alignment %ld %ld", (long)[c alignmentForSegment:0], (long)[c alignmentForSegment:1]));
        T(c.segmentCount = 3; P("new=%ld kept=%ld", (long)[c alignmentForSegment:2], (long)[c alignmentForSegment:1]));
        T([c alignmentForSegment:7]; P("get7 returned"));
        T([c setAlignment:NSTextAlignmentLeft forSegment:7]; P("set7 returned"));
        T([c alignmentForSegment:-1]; P("get-1 returned"));
        NSSegmentedCell *cell = c.cell;
        P("cell responds set=%d get=%d", [cell respondsToSelector:@selector(setAlignment:forSegment:)], [cell respondsToSelector:@selector(alignmentForSegment:)]);
        T({
            NSData *d = [NSKeyedArchiver archivedDataWithRootObject:c requiringSecureCoding:NO error:NULL];
            NSDictionary *pl = [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL];
            for (id o in pl[@"$objects"])
                if ([o isKindOfClass:[NSDictionary class]] && o[@"NSSegmentItemLabel"] != nil || ([o isKindOfClass:[NSDictionary class]] && o[@"NSSegmentItemEnabled"]))
                    P("segment key NSSegmentItemAlignment present=%d", o[@"NSSegmentItemAlignment"] != nil);
            for (id o in pl[@"$objects"])
                if ([o isKindOfClass:[NSDictionary class]] && o[@"NSSegmentItemAlignment"])
                    P("aligned segment value=%ld", (long)[o[@"NSSegmentItemAlignment"] integerValue]);
            NSSegmentedControl *u = [NSKeyedUnarchiver unarchiveObjectWithData:d];
            P("unarchived %ld %ld %ld", (long)[u alignmentForSegment:0], (long)[u alignmentForSegment:1], (long)[u alignmentForSegment:2]);
        });
        NSSegmentStyle styles[] = { NSSegmentStyleAutomatic, NSSegmentStyleTexturedRounded, NSSegmentStyleRoundRect, NSSegmentStyleSmallSquare };
        for (int s = 0; s < 4; s++) {
            T(ink("untouched", make(styles[s], @"WW", nil), make(styles[s], nil, nil)));
            for (NSTextAlignment a = 0; a <= 4; a++) {
                NSSegmentedControl *d = make(styles[s], @"WW", nil);
                T([d setAlignment:a forSegment:0]; P("style %ld align %ld", (long)styles[s], (long)a); ink("label", d, make(styles[s], nil, nil)));
            }
        }
        NSImage *img = [NSImage imageWithSize:NSMakeSize(10, 10) flipped:NO drawingHandler:^BOOL(NSRect r) { [[NSColor redColor] set]; NSRectFill(r); return YES; }];
        for (NSTextAlignment a = 0; a <= 2; a++) {
            NSSegmentedControl *d = make(NSSegmentStyleAutomatic, nil, img), *e = make(NSSegmentStyleAutomatic, @"WW", img);
            T([d setAlignment:a forSegment:0]; ink("image", d, make(NSSegmentStyleAutomatic, nil, nil)));
            T([e setAlignment:a forSegment:0]; ink("image+label", e, make(NSSegmentStyleAutomatic, nil, nil)));
        }
    }
    return 0;
}
