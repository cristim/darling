#import "tabs-common.h"
static void run(const char *name, NSString *rIdent, NSWindowTabbingMode rMode, BOOL autoAllowed, BOOL preGroup) {
    OUT("== %s (receiver identifier=%s mode=%ld allowsAutomaticWindowTabbing=%d preGroup=%d)", name, S(rIdent), (long)rMode, autoAllowed, preGroup);
    [NSWindow setAllowsAutomaticWindowTabbing:autoAllowed];
    NSString *p = [NSString stringWithUTF8String:name];
    NSWindow *r = mk([p stringByAppendingString:@"_R"], rIdent); [r setTabbingMode:rMode];
    NSWindow *same1 = mk([p stringByAppendingString:@"_same1"], rIdent), *same2 = mk([p stringByAppendingString:@"_same2"], rIdent);
    NSWindow *hidden = mk([p stringByAppendingString:@"_hidden"], rIdent);
    NSWindow *other = mk([p stringByAppendingString:@"_other"], @"Other");
    NSWindow *dis = mk([p stringByAppendingString:@"_disallowed"], rIdent); [dis setTabbingMode:NSWindowTabbingModeDisallowed];
    NSWindow *none = mk([p stringByAppendingString:@"_noident"], nil);
    NSWindow *e1 = mk([p stringByAppendingString:@"_e1"], rIdent), *e2 = mk([p stringByAppendingString:@"_e2"], rIdent);
    NSWindow *mini = mk([p stringByAppendingString:@"_mini"], rIdent);
    NSArray *ws = @[r, same1, same2, hidden, other, dis, none, e1, e2, mini];
    for (NSWindow *w in ws) if (w != hidden) [w orderFront:nil];
    [e1 addTabbedWindow:e2 ordered:NSWindowAbove];   // an already tabbed pair
    if (preGroup) [r addTabbedWindow:same1 ordered:NSWindowAbove];
    spin(0.3); [mini miniaturize:nil]; spin(0.6);
    OUT("ordered before: %s", S(nms([NSApp orderedWindows])));
    OUT("miniaturized: %d", [mini isMiniaturized]);
    TRY("merge", [r mergeAllWindows:nil]); spin(0.5);
    OUT("receiver tabbedWindows=%s selected=%s", S(nms([r tabbedWindows])), S(nm([[r tabGroup] selectedWindow])));
    for (NSWindow *w in ws) OUT("   %s | miniaturized=%d", S(wst(w)), [w isMiniaturized]);
    for (NSWindow *w in ws) { TRY("cleanup", [[w tabGroup] removeWindow:w]); [w orderOut:nil]; }
}
int main(void) { @autoreleasepool {
    setup();
    run("M1", @"Docs", NSWindowTabbingModeAutomatic, YES, NO);
    run("M2", @"Docs", NSWindowTabbingModeAutomatic, YES, YES);
    run("M3", nil, NSWindowTabbingModeAutomatic, YES, NO);
    run("M4", @"Docs", NSWindowTabbingModeDisallowed, YES, NO);
    run("M5", @"Docs", NSWindowTabbingModePreferred, YES, NO);
    run("M6", @"Docs", NSWindowTabbingModeAutomatic, NO, NO);
    NSWindow *lone = mk(@"LONE", @"Lone"); [lone orderFront:nil]; spin(0.3); TRY("lone merge", [lone mergeAllWindows:nil]); OUT("lone merge: %s", S(wst(lone)));
}}
