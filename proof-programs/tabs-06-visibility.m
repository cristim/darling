#import "tabs-common.h"
static NSArray *fresh(const char *prefix, int n, int showCount) {
    NSMutableArray *r = [NSMutableArray array];
    for (int i = 0; i < n; i++) {
        NSWindow *w = mk([NSString stringWithFormat:@"%s%d", prefix, i], [NSString stringWithFormat:@"%s", prefix]);
        [w setFrameOrigin:NSMakePoint(100 + 60 * i, 100 + 40 * i)];
        [r addObject:w];
        if (i < showCount) [w orderFront:nil];
    }
    return r;
}
static void V(const char *tag, NSArray *ws) {
    spin(0.35);
    NSMutableArray *r = [NSMutableArray array];
    for (NSWindow *w in ws)
        [r addObject:[NSString stringWithFormat:@"%@(vis=%d key=%d miniaturized=%d frame=%@)", nm(w), [w isVisible], [w isKeyWindow], [w isMiniaturized], NSStringFromRect([w frame])]];
    OUT("%s:\n   %s\n   group of first: %s\n   tabbedWindows of first: %s", tag, S([r componentsJoinedByString:@"\n   "]), S(gst([[ws objectAtIndex:0] tabGroup])), S(nms([[ws objectAtIndex:0] tabbedWindows])));
}
int main(void) { @autoreleasepool {
    setup();
    NSArray *s1 = fresh("S1_", 2, 1); V("S1 start: first shown, second hidden", s1);
    [s1[0] addTabbedWindow:s1[1] ordered:NSWindowAbove]; V("S1 after first.add(second)", s1);
    NSArray *s2 = fresh("S2_", 2, 2); V("S2 start: both shown, different frames", s2);
    [s2[0] addTabbedWindow:s2[1] ordered:NSWindowAbove]; V("S2 after first.add(second)", s2);
    [[s2[0] tabGroup] setSelectedWindow:s2[1]]; V("S2 setSelectedWindow:second", s2);
    [[s2[0] tabGroup] setSelectedWindow:s2[0]]; V("S2 setSelectedWindow:first", s2);
    NSArray *s4 = fresh("S4_", 3, 1); [s4[0] addTabbedWindow:s4[1] ordered:NSWindowAbove]; [s4[0] addTabbedWindow:s4[2] ordered:NSWindowAbove]; V("S4 three tabs, first selected", s4);
    [s4[1] orderFront:nil]; V("S4 [second orderFront:]", s4);
    [s4[2] makeKeyAndOrderFront:nil]; V("S4 [third makeKeyAndOrderFront:]", s4);
    [s4[0] orderBack:nil]; V("S4 [first orderBack:] (not selected)", s4);
    [s4[2] orderOut:nil]; V("S4 [selected third orderOut:]", s4);
    [s4[2] orderFront:nil]; V("S4 [third orderFront:] again", s4);
    NSArray *s5 = fresh("S5_", 4, 1); for (int i = 1; i < 4; i++) [s5[0] addTabbedWindow:s5[i] ordered:NSWindowAbove];
    [[s5[0] tabGroup] setSelectedWindow:s5[1]]; V("S5 four tabs, second selected", s5);
    [s5[1] close]; V("S5 close selected second (middle)", s5);
    [[s5[0] tabGroup] setSelectedWindow:s5[3]]; V("S5 select last", s5);
    [s5[3] close]; V("S5 close selected last", s5);
    [[s5[0] tabGroup] setSelectedWindow:s5[0]]; [s5[2] close]; V("S5 close an unselected tab", s5);
    NSArray *s6 = fresh("S6_", 3, 1); [s6[0] addTabbedWindow:s6[1] ordered:NSWindowAbove]; [s6[0] addTabbedWindow:s6[2] ordered:NSWindowAbove];
    [[s6[0] tabGroup] removeWindow:s6[0]]; V("S6 group.removeWindow:(selected first)", s6); V("S6 same, from the removed window's side", @[s6[0], s6[1], s6[2]]);
    NSArray *s7 = fresh("S7_", 3, 1); [s7[0] addTabbedWindow:s7[1] ordered:NSWindowAbove]; [s7[0] addTabbedWindow:s7[2] ordered:NSWindowAbove];
    [s7[1] moveTabToNewWindow:nil]; V("S7 moveTabToNewWindow: of an unselected tab", s7);
    [s7[0] moveTabToNewWindow:nil]; V("S7 moveTabToNewWindow: of the selected tab", s7);
    NSArray *s8 = fresh("S8_", 2, 0); [s8[0] addTabbedWindow:s8[1] ordered:NSWindowAbove]; V("S8 two hidden tabs", s8);
    [s8[1] orderFront:nil]; V("S8 [second orderFront:] on a hidden group", s8);
    [s8[0] orderFront:nil]; V("S8 [first orderFront:]", s8);
    OUT("NSApp.windows contains S8_1: %d; orderedWindows contains S8_1: %d", [[NSApp windows] containsObject:s8[1]], [[NSApp orderedWindows] containsObject:s8[1]]);
}}
