#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdio.h>
#include <dlfcn.h>
#define MSG(R, ...) ((R (*)(__VA_ARGS__))objc_msgSend)
static void spin(void) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.5]]; }
static void enc(Class c, BOOL meta, const char *s) {
    SEL sel = sel_registerName(s);
    Method m = meta ? class_getClassMethod(c, sel) : class_getInstanceMethod(c, sel);
    printf("enc %c%s: %s\n", meta ? '+' : '-', s, m ? method_getTypeEncoding(m) : "absent");
}
__attribute__((unused)) static void font(const char *tag, NSFont *f) {
    if (!f) { printf("%s nil\n", tag); return; }
    CGFloat s = [f pointSize];
    NSDictionary *t = [[f fontDescriptor] objectForKey: NSFontTraitsAttribute];
    printf("%s size %g weight %g traits %u eq system %d label %d menu %d message %d toolTip %d\n", tag, s,
        [t[NSFontWeightTrait] doubleValue], [[f fontDescriptor] symbolicTraits], [f isEqual: [NSFont systemFontOfSize: s]],
        [f isEqual: [NSFont labelFontOfSize: s]], [f isEqual: [NSFont menuFontOfSize: s]], [f isEqual: [NSFont messageFontOfSize: s]],
        [f isEqual: [NSFont toolTipsFontOfSize: s]]);
}
@interface Bar : NSObject <NSToolbarDelegate> { @public NSToolbarItem *a, *b; }
@end
@implementation Bar
- (NSArray *)toolbarDefaultItemIdentifiers: (NSToolbar *)t { return @[@"a", @"b"]; }
- (NSArray *)toolbarAllowedItemIdentifiers: (NSToolbar *)t { return @[@"a", @"b"]; }
- (NSToolbarItem *)toolbar: (NSToolbar *)t itemForItemIdentifier: (NSString *)i willBeInsertedIntoToolbar: (BOOL)f {
    return [i isEqual: @"a"] ? a : b;
}
@end

#include <dlfcn.h>
#define A(x) NSSelectorFromString(@"_allPossibleLabelsToFit")
static NSArray *get(NSToolbarItem *i) { return MSG(id, id, SEL)(i, sel_registerName("_allPossibleLabelsToFit")); }
static void set(NSToolbarItem *i, id v) { MSG(void, id, SEL, id)(i, sel_registerName("_setAllPossibleLabelsToFit:"), v); }
static NSString *const W = @"WWWWWWWWWWWWWWWWWWWW";
static void show(const char *tag, NSToolbarItem *i, id given) {
    NSArray *v = get(i);
    printf("%s nil %d array %d count %lu same %d equal %d hasShort %d hasLong %d hasOwn %d possible %lu\n", tag, v == nil, [v isKindOfClass: [NSArray class]],
        (unsigned long)v.count, v == given, [v isEqual: given], [v containsObject: @"y"], [v containsObject: W], [v containsObject: @"x"], (unsigned long)i.possibleLabels.count);
}
static void measure(int variant) {
    Bar *d = [Bar new];
    for (NSString *i in @[@"a", @"b"]) {
        NSToolbarItem *it = [[NSToolbarItem alloc] initWithItemIdentifier: i];
        it.label = @"x";
        it.view = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 20, 20)];
        [it.view.widthAnchor constraintEqualToConstant: 20].active = YES;
        [it.view.heightAnchor constraintEqualToConstant: 20].active = YES;
        if ([i isEqual: @"a"]) d->a = it; else d->b = it;
    }
    NSArray *both = @[@"y", W];
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 900, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    w.releasedWhenClosed = NO;
    w.toolbarStyle = NSWindowToolbarStyleExpanded;
    NSToolbar *tb = [[NSToolbar alloc] initWithIdentifier: [NSString stringWithFormat: @"t%d", variant]];
    tb.delegate = d; tb.displayMode = NSToolbarDisplayModeIconAndLabel;
    @try {
        if (variant == 0) { show("fresh", d->a, nil); set(d->a, both); show("set", d->a, both); }
        if (variant == 1) { set(d->a, @[W]); show("setLongOnly", d->a, nil); d->a.possibleLabels = [NSSet setWithObject: @"y"]; show("thenPossible", d->a, nil); }
        if (variant == 2) { d->a.possibleLabels = [NSSet setWithObject: W]; set(d->a, @[@"y"]); show("possibleThenSet", d->a, nil); }
        if (variant == 3) { d->a.possibleLabels = [NSSet setWithObject: W]; set(d->a, @[]); show("setEmpty", d->a, nil); set(d->a, nil); show("setNil", d->a, nil); }
    } @catch (NSException *e) { printf("variant %d set exception\n", variant); }
    w.toolbar = tb;
    [w makeKeyAndOrderFront: nil]; spin();
    printf("variant %d superWidth %g\n", variant, d->a.view.superview.frame.size.width);
    if (variant == 0) { set(d->a, @[]); spin(); printf("live cleared superWidth %g\n", d->a.view.superview.frame.size.width); set(d->a, both); spin(); printf("live set superWidth %g\n", d->a.view.superview.frame.size.width); }
    [w close];
    @try { NSToolbarItem *p = [[NSToolbarItem alloc] initWithItemIdentifier: @"c"]; set(p, both); show("copy", [p copy], both); }
    @catch (NSException *e) { puts("copy exception"); }
}
static void frames(const char *tag, NSSplitViewController *c) {
    printf("%s:", tag);
    for (NSSplitViewItem *i in c.splitViewItems) { NSView *v = i.viewController.view; NSRect r = [v convertRect: v.bounds toView: c.splitView]; printf(" [%g w%g c%d]", r.origin.x, r.size.width, i.isCollapsed); }
    printf(" hides %d shouldHide", MSG(BOOL, id, SEL)(c, sel_registerName("hidesLastDivider")));
    for (NSInteger i = 0; i + 1 < (NSInteger)c.splitViewItems.count; i++) printf(" %d", [c splitView: c.splitView shouldHideDividerAtIndex: i]);
    printf("\n");
}
static void split(int count, NSSplitViewDividerStyle style, BOOL first) {
    SEL s = sel_registerName("setHidesLastDivider:");
    NSSplitViewController *c = [NSSplitViewController new];
    c.splitView.dividerStyle = style;
    for (int i = 0; i < count; i++) {
        NSViewController *vc = [NSViewController new];
        vc.view = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 300)];
        NSSplitViewItem *it = [NSSplitViewItem splitViewItemWithViewController: vc];
        it.canCollapse = YES;
        [c addSplitViewItem: it];
    }
    MSG(void, id, SEL, BOOL)(c, s, first);
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 600, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    w.releasedWhenClosed = NO;
    c.view.frame = NSMakeRect(0, 0, 600, 300);
    [w.contentView addSubview: c.view];
    [w makeKeyAndOrderFront: nil];
    [w.contentView layoutSubtreeIfNeeded]; spin();
    printf("== items %d style %ld first %d thickness %g\n", count, (long)style, first, c.splitView.dividerThickness);
    frames("open", c);
    c.splitViewItems.lastObject.collapsed = YES; spin(); frames("lastCollapsed", c);
    MSG(void, id, SEL, BOOL)(c, s, !first); spin(); frames("toggled", c);
    [c.splitView adjustSubviews]; [w.contentView layoutSubtreeIfNeeded]; spin(); frames("adjusted", c);
    c.splitViewItems.lastObject.collapsed = NO; spin(); frames("reopened", c);
    c.splitViewItems.firstObject.collapsed = YES; spin(); frames("firstCollapsed", c);
    [w close];
}
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        NSString *const *name = dlsym(RTLD_DEFAULT, "NSAppearanceNameFunctionRow");
        printf("functionRow found %d equalsGuess %d\n", name != NULL, name && [*name isEqualToString: @"NSAppearanceNameFunctionRow"]);
        for (int v = 0; v < 4; v++) @try { measure(v); } @catch (NSException *e) { printf("measure %d exception\n", v); }
        for (int n = 2; n <= 3; n++) for (int f = 0; f < 2; f++)
            @try { split(n, NSSplitViewDividerStyleThin, f); split(n, NSSplitViewDividerStyleThick, f); } @catch (NSException *e) { printf("split exception %s\n", e.name.UTF8String); }
    }
    return 0;
}
