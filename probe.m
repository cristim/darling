// Public AppKit API only: open questions about -[NSView safeAreaLayoutGuide] from the review.
#import <AppKit/AppKit.h>
#define R(r) [NSStringFromRect(r) UTF8String]
static NSView *box(CGFloat x, CGFloat y, CGFloat w, CGFloat h) { return [[NSView alloc] initWithFrame: NSMakeRect(x, y, w, h)]; }
static NSView *pinned(NSView *host, NSLayoutGuide *g)
{
    NSView *s = box(0, 0, 0, 0);
    s.translatesAutoresizingMaskIntoConstraints = NO;
    [host addSubview: s];
    [NSLayoutConstraint activateConstraints: @[[s.topAnchor constraintEqualToAnchor: g.topAnchor], [s.leadingAnchor constraintEqualToAnchor: g.leadingAnchor],
        [s.bottomAnchor constraintEqualToAnchor: g.bottomAnchor], [s.trailingAnchor constraintEqualToAnchor: g.trailingAnchor]]];
    return s;
}
int main(void)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        [NSApplication sharedApplication];
        // Q1: a sibling's constraint to the guide when the guide's view leaves.
        NSView *root = box(0, 0, 300, 200), *v = box(0, 0, 100, 100), *sib = box(0, 0, 10, 10);
        sib.translatesAutoresizingMaskIntoConstraints = NO;
        [root addSubview: v]; [root addSubview: sib];
        NSLayoutConstraint *c = [sib.topAnchor constraintEqualToAnchor: v.safeAreaLayoutGuide.topAnchor];
        c.active = YES;
        printf("Q1 before active=%d root=%lu v=%lu\n", c.active, root.constraints.count, v.constraints.count);
        [v removeFromSuperview];
        printf("Q1 after active=%d root=%lu v=%lu\n", c.active, root.constraints.count, v.constraints.count);
        [root layoutSubtreeIfNeeded];
        printf("Q1 laid out\n");
        // Q2: fittingSize with an insets change and no layout in between.
        NSView *f = box(0, 0, 100, 100);
        f.translatesAutoresizingMaskIntoConstraints = NO;
        NSView *s = pinned(f, f.safeAreaLayoutGuide);
        [s.widthAnchor constraintEqualToConstant: 40].active = YES;
        [s.heightAnchor constraintEqualToConstant: 30].active = YES;
        printf("Q2 fitting=%s\n", [NSStringFromSize(f.fittingSize) UTF8String]);
        f.additionalSafeAreaInsets = NSEdgeInsetsMake(5, 10, 15, 20);
        printf("Q2 fitting after insets=%s needsLayout=%d needsUpdate=%d\n", [NSStringFromSize(f.fittingSize) UTF8String], f.needsLayout, f.needsUpdateConstraints);
        // Q3: child guide when the parent's bounds origin moves.
        NSView *p = box(0, 0, 200, 80), *k = box(0, 0, 200, 80);
        [p addSubview: k];
        p.additionalSafeAreaInsets = NSEdgeInsetsMake(10, 10, 10, 10);
        NSLayoutGuide *kg = k.safeAreaLayoutGuide;
        [p layoutSubtreeIfNeeded];
        printf("Q3 before %s rect=%s\n", R(kg.frame), R(k.safeAreaRect));
        [p setBoundsOrigin: NSMakePoint(4, 6)];
        printf("Q3 moved rect=%s needsLayout=%d\n", R(k.safeAreaRect), p.needsLayout);
        [p layoutSubtreeIfNeeded];
        printf("Q3 after %s rect=%s\n", R(kg.frame), R(k.safeAreaRect));
        // Q4: is a decoded guide the one the accessor returns?
        NSView *a = box(0, 0, 100, 50);
        (void) a.safeAreaLayoutGuide;
        NSData *d = [NSKeyedArchiver archivedDataWithRootObject: a requiringSecureCoding: NO error: NULL];
        NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData: d error: NULL];
        u.requiresSecureCoding = NO;
        NSView *b = [u decodeObjectForKey: NSKeyedArchiveRootObjectKey];
        NSLayoutGuide *dg = b.layoutGuides.firstObject;
        printf("Q4 decoded=%s adopted=%d guides=%lu constraints=%lu\n", dg.identifier.UTF8String, b.safeAreaLayoutGuide == dg, b.layoutGuides.count, b.constraints.count);
        b.additionalSafeAreaInsets = NSEdgeInsetsMake(1, 2, 3, 4);
        [b layoutSubtreeIfNeeded];
        printf("Q4 frame=%s\n", R(dg.frame));
        // Q5: a guide the application made with the same identifier.
        NSView *m = box(0, 0, 100, 50);
        NSLayoutGuide *own = [NSLayoutGuide new];
        own.identifier = @"NSViewSafeAreaLayoutGuide";
        [m addLayoutGuide: own];
        printf("Q5 adopted=%d guides=%lu\n", m.safeAreaLayoutGuide == own, m.layoutGuides.count);
        // Q6: a view with alignment rect insets.
        NSButton *btn = [NSButton buttonWithTitle: @"Hello" target: nil action: NULL];
        btn.frame = NSMakeRect(0, 0, 100, 32);
        NSEdgeInsets ai = btn.alignmentRectInsets;
        NSLayoutGuide *bg = btn.safeAreaLayoutGuide;
        [btn layoutSubtreeIfNeeded];
        printf("Q6 alignment=%g,%g,%g,%g bounds=%s guide=%s rect=%s\n", ai.top, ai.left, ai.bottom, ai.right, R(btn.bounds), R(bg.frame), R(btn.safeAreaRect));
        // Q7: what removing the guide raises, and the state after it.
        NSView *r = box(0, 0, 10, 10);
        NSLayoutGuide *rg = r.safeAreaLayoutGuide;
        @try { [r removeLayoutGuide: rg]; } @catch (NSException *e) { printf("Q7 %s guides=%lu owner=%d\n", e.name.UTF8String, r.layoutGuides.count, rg.owningView == r); }
    }
    return 0;
}
