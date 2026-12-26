// Public AppKit API only: what -[NSView safeAreaLayoutGuide] is and how it follows the safe area.
#import <AppKit/AppKit.h>
#import <objc/runtime.h>
@interface Flip : NSView
@end
@implementation Flip
- (BOOL) isFlipped { return YES; }
@end
#define R(r) [NSStringFromRect(r) UTF8String]
static void show(const char *t, NSView *v)
{
    NSLayoutGuide *g = v.safeAreaLayoutGuide;
    NSEdgeInsets i = v.safeAreaInsets;
    printf("%s: guide=%s rect=%s insets=%g,%g,%g,%g needsLayout=%d\n", t, R(g.frame), R(v.safeAreaRect), i.top, i.left, i.bottom, i.right, v.needsLayout);
}
static void run(Class c)
{
    printf("== %s\n", class_getName(c));
    NSView *v = [[c alloc] initWithFrame: NSMakeRect(0, 0, 100, 50)];
    printf("before: guides=%lu constraints=%lu\n", v.layoutGuides.count, v.constraints.count);
    NSLayoutGuide *g = v.safeAreaLayoutGuide;
    printf("class=%s same=%d ownerIsView=%d identifier=%s\n", object_getClassName(g), g == v.safeAreaLayoutGuide, g.owningView == v, g.identifier.UTF8String);
    printf("after: guides=%lu contains=%d constraints=%lu needsLayout=%d needsUpdate=%d\n", v.layoutGuides.count, [v.layoutGuides containsObject: g], v.constraints.count, v.needsLayout, v.needsUpdateConstraints);
    show("fresh", v);
    [v layoutSubtreeIfNeeded];
    show("laid out", v);
    v.additionalSafeAreaInsets = NSEdgeInsetsMake(5, 10, 15, 20);
    show("insets set", v);
    [v layoutSubtreeIfNeeded];
    show("insets laid out", v);
    [v setFrameSize: NSMakeSize(200, 80)];
    show("resized", v);
    [v layoutSubtreeIfNeeded];
    show("resized laid out", v);
    NSView *s = [[NSView alloc] initWithFrame: NSZeroRect];
    s.translatesAutoresizingMaskIntoConstraints = NO;
    [v addSubview: s];
    NSArray *cs = @[[s.topAnchor constraintEqualToAnchor: g.topAnchor], [s.leadingAnchor constraintEqualToAnchor: g.leadingAnchor],
        [s.bottomAnchor constraintEqualToAnchor: g.bottomAnchor], [s.trailingAnchor constraintEqualToAnchor: g.trailingAnchor]];
    [NSLayoutConstraint activateConstraints: cs];
    printf("pinned: heldByView=%d constraints=%lu\n", [v.constraints containsObject: cs[0]], v.constraints.count);
    [v layoutSubtreeIfNeeded];
    printf("subview=%s\n", R(s.frame));
    show("pinned laid out", v);
    v.additionalSafeAreaInsets = NSEdgeInsetsMake(1, 2, 3, 4);
    show("insets changed", v);
    [v layoutSubtreeIfNeeded];
    printf("subview=%s\n", R(s.frame));
    [v setBoundsOrigin: NSMakePoint(7, 9)];
    [v layoutSubtreeIfNeeded];
    show("bounds origin", v);
    printf("subview=%s\n", R(s.frame));
    [v setBoundsOrigin: NSZeroPoint];
    // A child pinned to its own guide inherits the parent's safe area.
    NSView *child = [[c alloc] initWithFrame: NSMakeRect(0, 0, 200, 80)];
    [v addSubview: child];
    (void) child.safeAreaLayoutGuide;
    [v layoutSubtreeIfNeeded];
    show("child", child);
    v.additionalSafeAreaInsets = NSEdgeInsetsMake(11, 12, 13, 14);
    [v layoutSubtreeIfNeeded];
    show("child after parent insets", child);
    child.frame = NSMakeRect(20, 20, 100, 40);
    [v layoutSubtreeIfNeeded];
    show("child moved inside", child);
    v.additionalSafeAreaInsets = NSEdgeInsetsMake(0, 60, 0, 160);
    [v layoutSubtreeIfNeeded];
    show("insets wider than view", v);
    @try { [v removeLayoutGuide: g]; printf("removed: guides=%lu owner=%d again=%d\n", v.layoutGuides.count, g.owningView == v, v.safeAreaLayoutGuide == g); }
    @catch (NSException *e) { printf("remove raised %s\n", e.name.UTF8String); }
}
int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        setvbuf(stdout, NULL, _IONBF, 0);
        run([NSView class]);
        run([Flip class]);
        NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 300, 200) styleMask: NSWindowStyleMaskTitled | NSWindowStyleMaskFullSizeContentView backing: NSBackingStoreBuffered defer: YES];
        (void) w.contentView.safeAreaLayoutGuide;
        [w layoutIfNeeded];
        show("full size content", w.contentView);
        w.styleMask = NSWindowStyleMaskTitled;
        [w layoutIfNeeded];
        show("plain content", w.contentView);
        NSView *v = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 50, 50)];
        (void) v.safeAreaLayoutGuide;
        NSData *d = [NSKeyedArchiver archivedDataWithRootObject: v requiringSecureCoding: NO error: NULL];
        NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData: d error: NULL];
        u.requiresSecureCoding = NO;
        NSView *back = [u decodeObjectForKey: NSKeyedArchiveRootObjectKey];
        printf("archived: guides=%lu constraints=%lu\n", back.layoutGuides.count, back.constraints.count);
    }
    return 0;
}
