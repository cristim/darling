#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdio.h>
#define MSG(R, ...) ((R (*)(__VA_ARGS__))objc_msgSend)
static void spin(void) { [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 0.5]]; }
static void enc(Class c, BOOL meta, const char *s) {
    SEL sel = sel_registerName(s);
    Method m = meta ? class_getClassMethod(c, sel) : class_getInstanceMethod(c, sel);
    printf("enc %c%s: %s\n", meta ? '+' : '-', s, m ? method_getTypeEncoding(m) : "absent");
}
static void font(const char *tag, NSFont *f) {
    if (!f) { printf("%s nil\n", tag); return; }
    CGFloat s = [f pointSize];
    NSDictionary *t = [[f fontDescriptor] objectForKey: NSFontTraitsAttribute];
    printf("%s size %g weight %g traits %u eq system %d label %d menu %d message %d toolTip %d\n", tag, s,
        [t[NSFontWeightTrait] doubleValue], [[f fontDescriptor] symbolicTraits], [f isEqual: [NSFont systemFontOfSize: s]],
        [f isEqual: [NSFont labelFontOfSize: s]], [f isEqual: [NSFont menuFontOfSize: s]], [f isEqual: [NSFont messageFontOfSize: s]],
        [f isEqual: [NSFont toolTipsFontOfSize: s]]);
}
static void fonts(void) {
    Class c = [NSFont class];
    enc(c, YES, "toolbarLabelFontSizeForToolbarSize:"); enc(c, YES, "toolbarLabelFontOfSize:");
    for (NSUInteger m = 0; m < 5; m++) {
        @try { printf("sizeFor %lu: %g\n", (unsigned long)m, (double)MSG(CGFloat, id, SEL, NSUInteger)(c, sel_registerName("toolbarLabelFontSizeForToolbarSize:"), m)); }
        @catch (NSException *e) { printf("sizeFor %lu exception\n", (unsigned long)m); }
    }
    CGFloat sizes[] = {0, -1, 1, 9.5, 13, 30};
    for (int i = 0; i < 6; i++) { char tag[32]; snprintf(tag, 32, "ofSize %g:", sizes[i]); font(tag, MSG(id, id, SEL, CGFloat)(c, sel_registerName("toolbarLabelFontOfSize:"), sizes[i])); }
}
static void overlay(void) {
    Class c = NSClassFromString(@"NSTextIndicatorOverlay");
    printf("overlay class %d\n", c != Nil);
    enc(c, YES, "setMaskReferenceClassNames:"); enc(c, YES, "maskReferenceClassNames");
    SEL s = sel_registerName("setMaskReferenceClassNames:");
    id args[] = {@[@"NSView"], [NSSet setWithObject: @"NSView"], @[], nil};
    for (int i = 0; i < 4; i++) {
        @try { MSG(void, id, SEL, id)(c, s, args[i]); printf("set %d ok\n", i);
            if (class_getClassMethod(c, sel_registerName("maskReferenceClassNames"))) {
                id v = MSG(id, id, SEL)(c, sel_registerName("maskReferenceClassNames"));
                printf("get %d nil %d same %d equal %d array %d set %d count %lu\n", i, v == nil, v == args[i], [v isEqual: args[i]],
                    [v isKindOfClass: [NSArray class]], [v isKindOfClass: [NSSet class]], v ? (unsigned long)[v count] : 0);
            }
        } @catch (NSException *e) { printf("set %d exception\n", i); }
    }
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
static void labelEncoding(void) {
    Class c = [NSToolbarItem class];
    enc(c, NO, "_setAllPossibleLabelsToFit:"); enc(c, NO, "_allPossibleLabelsToFit");
    enc([NSToolbarItemGroup class], NO, "_allPossibleLabelsToFit");
}
static void show(const char *tag, id item) {
    Method m = class_getInstanceMethod([NSToolbarItem class], sel_registerName("_allPossibleLabelsToFit"));
    if (!m) return;
    char r[16]; method_getReturnType(m, r, sizeof r);
    if (r[0] == '@') {
        id v = MSG(id, id, SEL)(item, sel_registerName("_allPossibleLabelsToFit"));
        printf("%s nil %d array %d set %d count %lu equalsPossible %d\n", tag, v == nil, [v isKindOfClass: [NSArray class]],
            [v isKindOfClass: [NSSet class]], v ? (unsigned long)[v count] : 0, [v isEqual: [item possibleLabels]]);
    } else printf("%s value %d\n", tag, MSG(BOOL, id, SEL)(item, sel_registerName("_allPossibleLabelsToFit")));
}
static void measure(int variant) {
    Bar *d = [Bar new];
    NSSet *labels = [NSSet setWithObjects: @"x", @"WWWWWWWWWWWWWWWWWWWW", nil];
    for (NSString *i in @[@"a", @"b"]) {
        NSToolbarItem *it = [[NSToolbarItem alloc] initWithItemIdentifier: i];
        it.label = @"x";
        it.view = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 20, 20)];
        [it.view.widthAnchor constraintEqualToConstant: 20].active = YES;
        [it.view.heightAnchor constraintEqualToConstant: 20].active = YES;
        if ([i isEqual: @"a"]) d->a = it; else d->b = it;
    }
    Method m = class_getInstanceMethod([NSToolbarItem class], sel_registerName("_setAllPossibleLabelsToFit:"));
    char t[16] = "";
    if (m) method_getArgumentType(m, 2, t, sizeof t);
    /* 0: nothing; 1: possibleLabels only; 2: the private setter too; 3: the private setter alone */
    if (variant == 1 || variant == 2) d->a.possibleLabels = labels;
    if ((variant == 2 || variant == 3) && m) {
        show("before", d->a);
        if (t[0] == '@') MSG(void, id, SEL, id)(d->a, sel_registerName("_setAllPossibleLabelsToFit:"), labels);
        else MSG(void, id, SEL, BOOL)(d->a, sel_registerName("_setAllPossibleLabelsToFit:"), YES);
        show("after", d->a);
        NSToolbarItem *copy = [d->a copy];
        show("copy", copy);
    }
    show("getter", d->a);
    printf("variant %d possible count %lu\n", variant, (unsigned long)d->a.possibleLabels.count);
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 900, 300) styleMask: NSWindowStyleMaskTitled | NSWindowStyleMaskResizable backing: NSBackingStoreBuffered defer: NO];
    w.releasedWhenClosed = NO;
    if (@available(macOS 11, *)) w.toolbarStyle = NSWindowToolbarStyleExpanded;
    NSToolbar *tb = [[NSToolbar alloc] initWithIdentifier: [NSString stringWithFormat: @"t%d", variant]];
    tb.delegate = d; tb.displayMode = NSToolbarDisplayModeIconAndLabel;
    w.toolbar = tb;
    [w makeKeyAndOrderFront: nil]; spin();
    NSRect a = [d->a.view convertRect: d->a.view.bounds toView: nil], b = [d->b.view convertRect: d->b.view.bounds toView: nil];
    printf("variant %d distance %g superWidth %g %g\n", variant, b.origin.x - a.origin.x, d->a.view.superview.frame.size.width, d->b.view.superview.frame.size.width);
    [w close];
}
static void frames(const char *tag, NSSplitViewController *c) {
    printf("%s:", tag);
    for (NSView *v in c.splitView.subviews) printf(" [%g w%g hidden %d]", v.frame.origin.x, v.frame.size.width, v.isHidden);
    printf("\n");
    if ([c respondsToSelector: @selector(splitView:shouldHideDividerAtIndex:)])
        for (NSInteger i = 0; i + 1 < (NSInteger)c.splitViewItems.count; i++)
            printf("%s shouldHide %ld %d\n", tag, (long)i, [c splitView: c.splitView shouldHideDividerAtIndex: i]);
    for (NSInteger i = 0; i + 1 < (NSInteger)c.splitViewItems.count; i++) {
        NSView *v = c.splitView.subviews[i];
        NSRect drawn = NSMakeRect(NSMaxX(v.frame), 0, c.splitView.dividerThickness, 300);
        NSRect r = [c splitView: c.splitView effectiveRect: drawn forDrawnRect: drawn ofDividerAtIndex: i];
        printf("%s effective %ld w%g same %d zero %d\n", tag, (long)i, r.size.width, NSEqualRects(r, drawn), NSIsEmptyRect(r));
    }
}
static void split(int count, NSSplitViewDividerStyle style) {
    Class cls = [NSSplitViewController class];
    enc(cls, NO, "setHidesLastDivider:"); enc(cls, NO, "hidesLastDivider");
    SEL set = sel_registerName("setHidesLastDivider:"), get = sel_registerName("hidesLastDivider");
    NSSplitViewController *c = [NSSplitViewController new];
    c.splitView.dividerStyle = style;
    for (int i = 0; i < count; i++) {
        NSViewController *vc = [NSViewController new];
        vc.view = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 300)];
        [c addSplitViewItem: [NSSplitViewItem splitViewItemWithViewController: vc]];
    }
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(100, 100, 600, 300) styleMask: NSWindowStyleMaskTitled backing: NSBackingStoreBuffered defer: NO];
    w.releasedWhenClosed = NO;
    c.view.frame = NSMakeRect(0, 0, 600, 300);
    [w.contentView addSubview: c.view];
    [w makeKeyAndOrderFront: nil];
    [w.contentView layoutSubtreeIfNeeded]; spin();
    printf("items %d thickness %g hidesDefault %d\n", count, c.splitView.dividerThickness, MSG(BOOL, id, SEL)(c, get));
    frames("off", c);
    MSG(void, id, SEL, BOOL)(c, set, YES);
    [c.splitView adjustSubviews]; [w.contentView layoutSubtreeIfNeeded]; spin();
    printf("hides %d thickness %g\n", MSG(BOOL, id, SEL)(c, get), c.splitView.dividerThickness);
    frames("on", c);
    c.splitViewItems.lastObject.collapsed = YES; spin();
    frames("on-lastCollapsed", c);
    c.splitViewItems.lastObject.collapsed = NO; spin();
    MSG(void, id, SEL, BOOL)(c, set, NO); spin();
    frames("off-again", c);
    [w close];
}
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy: NSApplicationActivationPolicyRegular];
        @try { fonts(); } @catch (NSException *e) { puts("fonts exception"); }
        @try { overlay(); } @catch (NSException *e) { puts("overlay exception"); }
        @try { labelEncoding(); for (int v = 0; v < 4; v++) measure(v); } @catch (NSException *e) { printf("labels exception %s\n", e.name.UTF8String); }
        for (int n = 2; n <= 3; n++)
            @try { split(n, NSSplitViewDividerStyleThin); } @catch (NSException *e) { printf("split exception %s\n", e.name.UTF8String); }
    }
    return 0;
}
