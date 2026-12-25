#import "tabsvc-common.h"
static void tb(const char *tag, NSWindow *w, NSTabViewController *c) {
    spin(0.5);
    NSToolbar *t = [w toolbar];
    OUT("%s: window.toolbar=%s window.title=%s contentView is c.view=%d contentViewController is c=%d c.view frame=%s", tag, t ? "yes" : "nil", S([w title]),
        [w contentView] == [c view], [w contentViewController] == c, S(NSStringFromRect([[c view] frame])));
    if (!t) return;
    NSMutableArray *ids = [NSMutableArray array];
    for (NSToolbarItem *i in [t items]) [ids addObject:[NSString stringWithFormat:@"%@('%@' target is c=%d has target=%d has action=%d)", [i itemIdentifier], [i label], [i target] == c, [i target] != nil, [i action] != NULL]];
    OUT("   toolbar identifier=%s delegate is c=%d displayMode=%ld sizeMode=%ld allowsUserCustomization=%d visible=%d\n   items=%s\n   selectedItemIdentifier=%s visibleItems=%lu",
        S([t identifier]), (id)[t delegate] == (id)c, (long)[t displayMode], (long)[t sizeMode], [t allowsUserCustomization], [t isVisible],
        S([ids componentsJoinedByString:@" "]), S([t selectedItemIdentifier]), (unsigned long)[[t visibleItems] count]);
}
int main(void) { @autoreleasepool {
    setup();
    NSTabViewController *u = [[NSTabViewController alloc] init]; [u setTabStyle:NSTabViewControllerTabStyleToolbar];
    NSTabViewItem *x = item(@"One"), *y = item(@"Two"); [x setIdentifier:@"one"]; [u addTabViewItem:x]; [u addTabViewItem:y];
    NSToolbar *free = [[NSToolbar alloc] initWithIdentifier:@"unattached"]; id<NSToolbarDelegate> d = (id<NSToolbarDelegate>)u;
    OUT("unattached toolbar, delegate methods called directly (item one has identifier 'one', item two has none):");
    TRY("allowed", OUT("   allowed=%s", S([d toolbarAllowedItemIdentifiers:free])));
    TRY("default", OUT("   default=%s", S([d toolbarDefaultItemIdentifiers:free])));
    TRY("selectable", OUT("   selectable=%s", S([d toolbarSelectableItemIdentifiers:free])));
    TRY("itemFor one", OUT("   itemForItemIdentifier:one -> %s", S([[d toolbar:free itemForItemIdentifier:@"one" willBeInsertedIntoToolbar:YES] itemIdentifier])));
    for (int style = 0; style < 4; style++) {
        NSTabViewControllerTabStyle st = style == 3 ? NSTabViewControllerTabStyleUnspecified : (NSTabViewControllerTabStyle)style;
        OUT("===== style %ld in a window", (long)st);
        NSTabViewController *c = [[NSTabViewController alloc] init]; [c setTabStyle:st];
        NSTabViewItem *i0 = item(@"Alpha"), *i1 = item(@"Beta"); [i0 setIdentifier:@"alpha"]; [i1 setIdentifier:@"beta"];
        [c addTabViewItem:i0]; [c addTabViewItem:i1];
        NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 420, 320) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO];
        [w setReleasedWhenClosed:NO]; [w setContentViewController:c];
        tb("contentViewController set, not shown", w, c);
        [w orderFront:nil]; tb("shown", w, c);
        [c setSelectedTabViewItemIndex:1]; tb("selected index 1", w, c);
        NSToolbar *t = [w toolbar];
        for (NSToolbarItem *i in [t items]) if ([[i itemIdentifier] isEqual:@"alpha"] && [i action]) { [NSApp sendAction:[i action] to:[i target] from:i]; tb("after sending the 'alpha' toolbar item's action", w, c); }
        [c addTabViewItem:item(@"Gamma")]; tb("item Gamma added", w, c);
        [c setTabStyle:NSTabViewControllerTabStyleSegmentedControlOnTop]; tb("style changed to segmented on top", w, c);
        [w orderOut:nil];
    }
    OUT("===== toolbar style, window already has its own toolbar");
    NSTabViewController *c = [[NSTabViewController alloc] init]; [c setTabStyle:NSTabViewControllerTabStyleToolbar]; [c addTabViewItem:item(@"Alpha")];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 420, 320) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    [w setReleasedWhenClosed:NO]; NSToolbar *mine = [[NSToolbar alloc] initWithIdentifier:@"mine"]; [w setToolbar:mine];
    [w setContentViewController:c]; [w orderFront:nil]; tb("own toolbar kept?", w, c); OUT("   window.toolbar is mine=%d", [w toolbar] == mine);
}}
