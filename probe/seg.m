#import <AppKit/AppKit.h>
#include <stdio.h>
#define P(...) do { printf(__VA_ARGS__); printf("\n"); } while (0)
#define T(x) @try { x; } @catch (NSException *e) { P("exception line %d %s", __LINE__, e.name.UTF8String); }
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSSegmentedControl *c = [[NSSegmentedControl alloc] initWithFrame:NSMakeRect(0, 0, 200, 24)];
        c.segmentCount = 2;
        NSSegmentedCell *cell = c.cell;
        P("cell responds setInd=%d getInd=%d", [cell respondsToSelector:@selector(setShowsMenuIndicator:forSegment:)], [cell respondsToSelector:@selector(showsMenuIndicatorForSegment:)]);
        T([(id)cell setShowsMenuIndicator:YES forSegment:1]; P("set on cell, control=%d other=%d", [c showsMenuIndicatorForSegment:1], [c showsMenuIndicatorForSegment:0]));
        T([c setShowsMenuIndicator:YES forSegment:0]; P("set on control, cell=%d", [(id)cell showsMenuIndicatorForSegment:0]));
        T([(id)cell setAlignment:NSTextAlignmentRight forSegment:0]; P("align cell->control %ld", (long)[c alignmentForSegment:0]));
        T([c setAlignment:NSTextAlignmentLeft forSegment:1]; P("align control->cell %ld", (long)[(id)cell alignmentForSegment:1]));
        T(P("get7=%ld", (long)[c alignmentForSegment:7]));
        T(P("get-1=%ld", (long)[c alignmentForSegment:-1]));
        T(P("cellget7=%ld", (long)[(id)cell alignmentForSegment:7]));
        T([c setAlignment:NSTextAlignmentRight forSegment:7]; P("after set7 count=%ld a0=%ld a1=%ld", (long)c.segmentCount, (long)[c alignmentForSegment:0], (long)[c alignmentForSegment:1]));
        NSSegmentedCell *bare = [[NSSegmentedCell alloc] init];
        bare.segmentCount = 1;
        T(P("bare align=%ld", (long)[(id)bare alignmentForSegment:0]));
        T([c setAlignment:NSTextAlignmentLeft forSegment:0]; NSData *d = [NSKeyedArchiver archivedDataWithRootObject:c requiringSecureCoding:NO error:NULL];
          NSDictionary *pl = [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL];
          int n = 0; for (id o in pl[@"$objects"]) if ([o isKindOfClass:[NSDictionary class]] && o[@"NSSegmentItemAlignment"]) n++;
          NSSegmentedControl *u = [NSKeyedUnarchiver unarchiveObjectWithData:d];
          P("left archived keys=%d unarchived %ld %ld", n, (long)[u alignmentForSegment:0], (long)[u alignmentForSegment:1]));
    }
    return 0;
}
