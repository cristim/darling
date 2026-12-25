#import "tabs-common.h"
static void geo(const char *tag, NSWindow *w) {
    spin(0.35);
    NSView *frameView = [[w contentView] superview];
    NSMutableArray *subs = [NSMutableArray array];
    for (NSView *v in [frameView subviews]) [subs addObject:[NSString stringWithFormat:@"%@%@", v == [w contentView] ? @"content " : @"", NSStringFromRect([v frame])]];
    OUT("%s %s: frame=%s contentRectForFrameRect=%s contentLayoutRect=%s contentView.frame=%s titlebarAccessories=%lu toolbar=%s tabBarVisible=%d overview=%d\n   frame view subviews: %s",
        tag, S(nm(w)), S(NSStringFromRect([w frame])), S(NSStringFromRect([w contentRectForFrameRect:[w frame]])), S(NSStringFromRect([w contentLayoutRect])),
        S(NSStringFromRect([[w contentView] frame])), (unsigned long)[[w titlebarAccessoryViewControllers] count], [w toolbar] ? "yes" : "nil", [[w tabGroup] isTabBarVisible],
        [[w tabGroup] isOverviewVisible], S([subs componentsJoinedByString:@"; "]));
}
static void item(NSWindow *w, SEL s, const char *initial) {
    NSMenuItem *mi = [[NSMenuItem alloc] initWithTitle:[NSString stringWithUTF8String:initial] action:s keyEquivalent:@""];
    BOOL r = [w validateMenuItem:mi];
    OUT("   validate %s (initial title '%s') -> %d title now '%s'", sel_getName(s), initial, r, S([mi title]));
}
int main(void) { @autoreleasepool {
    setup();
    NSWindow *a = mk(@"A", @"Docs"), *b = mk(@"B", @"Docs"), *c = mk(@"C", @"Docs");
    [a orderFront:nil]; geo("1 lone window with identifier", a);
    item(a, @selector(toggleTabBar:), "Show Tab Bar");
    TRY("toggleTabBar on lone", [a toggleTabBar:nil]); geo("2 after toggleTabBar: on a lone window", a);
    item(a, @selector(toggleTabBar:), "Show Tab Bar");
    TRY("toggleTabBar on lone again", [a toggleTabBar:nil]); geo("3 after toggleTabBar: again", a);
    [a addTabbedWindow:b ordered:NSWindowAbove]; geo("4 after A.add(B), A selected", a); geo("4 B", b);
    item(a, @selector(toggleTabBar:), "Show Tab Bar");
    TRY("toggleTabBar group", [a toggleTabBar:nil]); geo("5 after toggleTabBar: on a group of two", a); geo("5 B", b);
    TRY("toggleTabBar group again", [a toggleTabBar:nil]); geo("6 after toggleTabBar: again", a);
    [a addTabbedWindow:c ordered:NSWindowAbove]; geo("7 three tabs", a);
    [[a tabGroup] setSelectedWindow:b]; geo("8 B selected", b); geo("8 A", a);
    OUT("overview: toggleTabOverview:");
    TRY("overview toggle", [a toggleTabOverview:nil]); spin(0.6); OUT("   overview=%d tabBarVisible=%d", [[a tabGroup] isOverviewVisible], [[a tabGroup] isTabBarVisible]);
    TRY("overview toggle 2", [a toggleTabOverview:nil]); spin(0.6); OUT("   overview=%d", [[a tabGroup] isOverviewVisible]);
    TRY("setOverviewVisible:YES", [[a tabGroup] setOverviewVisible:YES]); spin(0.6); OUT("   overview=%d", [[a tabGroup] isOverviewVisible]);
    TRY("setOverviewVisible:NO", [[a tabGroup] setOverviewVisible:NO]); spin(0.3);
    [[a tabGroup] removeWindow:c]; [[a tabGroup] removeWindow:b]; geo("9 back to one tab", a);
}}
