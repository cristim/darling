#import "tabs-common.h"
int main(void) { @autoreleasepool {
    setup();
    NSWindow *a = mk(@"A", @"Docs"), *b = mk(@"B", @"Docs"), *c = mk(@"C", @"Docs");
    NSArray *ws = @[a, b, c];
    [a orderFront:nil]; spin(0.3);
    for (NSNotificationName name in @[NSWindowDidBecomeKeyNotification, NSWindowDidResignKeyNotification, NSWindowDidBecomeMainNotification, NSWindowDidResignMainNotification, NSWindowDidExposeNotification, NSWindowDidMoveNotification, NSWindowDidResizeNotification, NSWindowDidUpdateNotification, NSWindowWillCloseNotification, NSWindowWillMoveNotification, NSWindowDidChangeScreenNotification, NSWindowDidChangeOcclusionStateNotification])
    [[NSNotificationCenter defaultCenter] addObserverForName:name object:nil queue:nil usingBlock:^(NSNotification *n) {
        if ([ws containsObject:[n object]]) OUT("   NOTIFY %s %s", [[n name] UTF8String], S(nm([n object])));
    }];
    OUT("A.add(B), A.add(C)");  [a addTabbedWindow:b ordered:NSWindowAbove]; [a addTabbedWindow:c ordered:NSWindowAbove]; spin(0.5);
    OUT("setSelectedWindow:B"); [[a tabGroup] setSelectedWindow:b]; spin(0.5);
    OUT("[C makeKeyAndOrderFront:]"); [c makeKeyAndOrderFront:nil]; spin(0.5);
    OUT("[C close]"); [c close]; spin(0.5);
    OUT("[B moveTabToNewWindow:]"); [b moveTabToNewWindow:nil]; spin(0.5);
    NSWindow *x = mk(@"X", @"Docs"), *y = mk(@"Y", @"Docs"); [x orderFront:nil]; [x addTabbedWindow:y ordered:NSWindowAbove]; spin(0.3);
    for (NSWindow *w in @[x, y]) {
        id t = [w valueForKey:@"tab"];
        OUT("NSWindowTab of %s: class=%s title=%s toolTip=%s accessoryView=%s attributedTitle=%s", S(nm(w)), t ? "present" : "nil", S(kv(t, @"title")), S(kv(t, @"toolTip")), S(kv(t, @"accessoryView")), S(kv(t, @"attributedTitle")));
    }
    [x setTitle:@"X renamed"]; OUT("after X.title='X renamed': tab.title=%s", S(kv([x valueForKey:@"tab"], @"title")));
    TRY("tab.title=", [[x valueForKey:@"tab"] setValue:@"Tab title set" forKey:@"title"]); OUT("after tab.title set: window.title=%s tab.title=%s", S([x title]), S(kv([x valueForKey:@"tab"], @"title")));
    TRY("tab.toolTip=", [[x valueForKey:@"tab"] setValue:@"tip" forKey:@"toolTip"]); OUT("tab.toolTip=%s", S(kv([x valueForKey:@"tab"], @"toolTip")));
    NSView *acc = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 16, 16)];
    TRY("tab.accessoryView=", [[x valueForKey:@"tab"] setValue:acc forKey:@"accessoryView"]); spin(0.3); OUT("tab.accessoryView superview=%s", [acc superview] ? "yes" : "nil");
    OUT("tab of a lone window: %s", S(kv(mk(@"Lone", @"Lone"), @"tab")));
}}
