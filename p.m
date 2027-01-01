// NSTableColumn made with init and with initWithIdentifier:. Public AppKit only. Prints numbers, yes/no, lengths.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#include <float.h>

static void show(const char *tag, NSTableColumn *c) {
    if (c == nil) {
        printf("R %s nil\n", tag);
        return;
    }
    id ident = c.identifier;
    printf("R %s width=%g min=%g max=%g maxIsFLTMAX=%d mask=%lu editable=%d hidden=%d header=%d data=%d dataEditable=%d ident=%ld\n",
           tag, (double) c.width, (double) c.minWidth, (double) c.maxWidth, c.maxWidth == FLT_MAX,
           (unsigned long) c.resizingMask, c.isEditable, c.isHidden, c.headerCell != nil, c.dataCell != nil,
           [c.dataCell isEditable], ident ? (long) [ident length] : -1L);
    c.width = 290;
    printf("R %s after290 width=%g\n", tag, (double) c.width);
}

static int calls;
static long passed;

@interface Plain : NSTableColumn
@end
@implementation Plain
- (instancetype) initWithIdentifier: (NSString *) identifier {
    calls++;
    passed = identifier ? (long) identifier.length : -1;
    return [super initWithIdentifier: identifier];
}
@end

// An override that goes to -init instead: counts whether -init comes back to it (stopped at 3).
@interface ViaInit : NSTableColumn
@end
@implementation ViaInit
- (instancetype) initWithIdentifier: (NSString *) identifier {
    if (++calls >= 3)
        return self;
    return [super init];
}
@end

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        show("init", [[NSTableColumn alloc] init]);
        show("empty", [[NSTableColumn alloc] initWithIdentifier: @""]);
        show("c", [[NSTableColumn alloc] initWithIdentifier: @"c"]);

        calls = 0;
        passed = -2;
        Plain *p = [[Plain alloc] init];
        printf("R plain-init calls=%d passed=%ld\n", calls, passed);
        show("plain-init", p);

        calls = 0;
        ViaInit *v = [[ViaInit alloc] init];
        printf("R viainit-init calls=%d\n", calls);
        show("viainit-init", v);

        calls = 0;
        v = [[ViaInit alloc] initWithIdentifier: @"c"];
        printf("R viainit-c calls=%d\n", calls);
        show("viainit-c", v);
        puts("R end");
    }
    return 0;
}
