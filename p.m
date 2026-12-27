// Which rows are selected after clicks with modifier keys. Prints row numbers only.
#import <AppKit/AppKit.h>
@interface Source : NSObject <NSTableViewDataSource, NSTableViewDelegate> { @public int changed; }
@end
@implementation Source
- (NSInteger)numberOfRowsInTableView:(NSTableView *)t { return 8; }
- (id)tableView:(NSTableView *)t objectValueForTableColumn:(NSTableColumn *)c row:(NSInteger)r { return @"x"; }
- (void)tableViewSelectionDidChange:(NSNotification *)n { changed++; }
@end
static NSTableView *table; static NSWindow *window; static Source *source;
static void click(NSInteger row, NSEventModifierFlags flags) {
    NSRect r = [table rectOfRow:row]; NSPoint p = [table convertPoint:NSMakePoint(20, NSMidY(r)) toView:nil];
    static NSInteger number = 0; number++;
    static NSTimeInterval time = 0; time = MAX(time + 5, NSProcessInfo.processInfo.systemUptime);
    NSEvent *up = [NSEvent mouseEventWithType:NSEventTypeLeftMouseUp location:p modifierFlags:flags timestamp:time + 0.05 windowNumber:window.windowNumber context:nil eventNumber:number clickCount:1 pressure:0];
    NSEvent *down = [NSEvent mouseEventWithType:NSEventTypeLeftMouseDown location:p modifierFlags:flags timestamp:time windowNumber:window.windowNumber context:nil eventNumber:number clickCount:1 pressure:1];
    [NSApp postEvent:up atStart:NO]; [window sendEvent:down];
    NSEvent *e; while ((e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:0.02] inMode:NSDefaultRunLoopMode dequeue:YES])) [NSApp sendEvent:e];
}
static void run(const char *name, BOOL multiple, BOOL empty, NSString *steps) {
    table.allowsMultipleSelection = multiple; table.allowsEmptySelection = YES; [table deselectAll:nil]; table.allowsEmptySelection = empty;
    source->changed = 0; printf("%s m%d e%d:", name, multiple, empty);
    for (NSString *s in [steps componentsSeparatedByString:@" "]) {
        NSEventModifierFlags f = 0; NSInteger row = [[s substringFromIndex:s.length - 1] integerValue];
        if ([s containsString:@"c"]) f |= NSEventModifierFlagCommand; if ([s containsString:@"s"]) f |= NSEventModifierFlagShift;
        if ([s containsString:@"o"]) f |= NSEventModifierFlagOption;
        click(row, f); NSMutableString *o = [NSMutableString string]; [table.selectedRowIndexes enumerateIndexesUsingBlock:^(NSUInteger i, BOOL *st) { [o appendFormat:@"%lu", i]; }];
        printf(" %s={%s}/%ld", s.UTF8String, o.UTF8String, table.selectedRow);
    }
    printf(" changes %d\n", source->changed);
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    table = [[NSTableView alloc] initWithFrame:NSMakeRect(0, 0, 300, 300)]; NSTableColumn *c = [[NSTableColumn alloc] initWithIdentifier:@"a"]; c.width = 250; c.editable = NO; [table addTableColumn:c];
    source = [Source new]; table.dataSource = source; table.delegate = source; [window.contentView addSubview:table]; [window makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; [table reloadData]; [window makeFirstResponder:table];
    for (int e = 1; e >= 0; e--) for (int m = 1; m >= 0; m--) {
        run("command", m, e, @"1 c3 c5 c3 c1 c5 c5");
        run("option", m, e, @"1 o3 o3 o5");
        run("shift", m, e, @"3 s5 s1 s2 s6 1");
        run("shift first", m, e, @"s4 s6");
        run("command shift", m, e, @"1 c3 s5 s4 cs7 c4 s6");
        run("shift upward", m, e, @"5 s3 s1 s7");
        run("anchor deselected", m, e, @"1 c4 c6 c4 s2");
        run("command first", m, e, @"c2 c2 c4");
    }
    printf("done\n");
} return 0; }
