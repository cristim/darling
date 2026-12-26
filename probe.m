// Public AppKit API only: zero-size views with safe area insets, and views with alignment rect insets.
#import <AppKit/AppKit.h>
#define R(r) [NSStringFromRect(r) UTF8String]
@interface Aligned : NSView
@end
@implementation Aligned
- (NSEdgeInsets)alignmentRectInsets { return NSEdgeInsetsMake(3, 5, 7, 11); }
@end
static NSEdgeInsets I(CGFloat t, CGFloat l, CGFloat b, CGFloat r) { return NSEdgeInsetsMake(t, l, b, r); }
static void show(const char *tag, NSView *v)
{
    NSEdgeInsets i = v.safeAreaInsets;
    printf("%s view=%s insets=%g,%g,%g,%g rect=%s guide=%s\n", tag, R(v.frame), i.top, i.left, i.bottom, i.right, R(v.safeAreaRect), R(v.safeAreaLayoutGuide.frame));
    for (NSLayoutConstraint *c in v.constraints)
        if (c.firstItem == v.safeAreaLayoutGuide || c.secondItem == v.safeAreaLayoutGuide)
            printf("   %s a1=%ld a2=%ld rel=%ld const=%g prio=%g active=%d\n", c.firstItem == v ? "view-first" : "guide-first", (long)c.firstAttribute, (long)c.secondAttribute, (long)c.relation, c.constant, c.priority, c.active);
}
static NSView *pin(NSView *host)
{
    NSView *s = [NSView new]; s.translatesAutoresizingMaskIntoConstraints = NO; [host addSubview: s];
    NSLayoutGuide *g = host.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints: @[[s.topAnchor constraintEqualToAnchor: g.topAnchor], [s.leftAnchor constraintEqualToAnchor: g.leftAnchor],
        [s.bottomAnchor constraintEqualToAnchor: g.bottomAnchor], [s.rightAnchor constraintEqualToAnchor: g.rightAnchor]]];
    return s;
}
int main(void)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0); dup2(1, 2);
        [NSApplication sharedApplication];
        // Z1: autoresizing 0x0 view, guide only; Z2: with a subview pinned to the guide; then grown.
        for (int pinned = 0; pinned < 2; pinned++) {
            NSView *z = [[NSView alloc] initWithFrame: NSZeroRect];
            z.additionalSafeAreaInsets = I(10, 20, 30, 40);
            NSView *s = pinned ? pin(z) : nil; (void)z.safeAreaLayoutGuide;
            [z layoutSubtreeIfNeeded]; show(pinned ? "Z2 zero pinned" : "Z1 zero", z);
            if (s) printf("   sub=%s\n", R(s.frame));
            z.frame = NSMakeRect(0, 0, 200, 100); [z layoutSubtreeIfNeeded]; show("   grown", z);
            if (s) printf("   sub=%s\n", R(s.frame));
        }
        // Z3: 0x0 view inside an autolayout parent with no size constraints: is it pushed open?
        NSView *p = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 300, 200)], *f = [NSView new];
        f.translatesAutoresizingMaskIntoConstraints = NO; [p addSubview: f];
        [f.leftAnchor constraintEqualToAnchor: p.leftAnchor].active = YES; [f.topAnchor constraintEqualToAnchor: p.topAnchor].active = YES;
        f.additionalSafeAreaInsets = I(10, 20, 30, 40); (void)f.safeAreaLayoutGuide;
        printf("Z3 fitting=%s\n", [NSStringFromSize(f.fittingSize) UTF8String]);
        [p layoutSubtreeIfNeeded]; show("Z3 floating", f);
        NSView *fs = pin(f); [p layoutSubtreeIfNeeded]; show("Z3 floating pinned", f); printf("   sub=%s\n", R(fs.frame));
        // Z4: required zero size.
        NSView *q = [NSView new]; q.translatesAutoresizingMaskIntoConstraints = NO; [p addSubview: q];
        [q.widthAnchor constraintEqualToConstant: 0].active = YES; [q.heightAnchor constraintEqualToConstant: 0].active = YES;
        q.additionalSafeAreaInsets = I(10, 20, 30, 40); (void)q.safeAreaLayoutGuide;
        [p layoutSubtreeIfNeeded]; show("Z4 required zero", q);
        // A: alignment insets 3,5,7,11, autoresizing and constrained, without and with safe area insets.
        for (int mode = 0; mode < 2; mode++) {
            Aligned *a = [[Aligned alloc] initWithFrame: NSMakeRect(20, 30, 100, 60)]; [p addSubview: a];
            if (mode) {
                a.translatesAutoresizingMaskIntoConstraints = NO;
                [NSLayoutConstraint activateConstraints: @[[a.leftAnchor constraintEqualToAnchor: p.leftAnchor constant: 20], [a.topAnchor constraintEqualToAnchor: p.topAnchor constant: 30],
                    [a.widthAnchor constraintEqualToConstant: 100], [a.heightAnchor constraintEqualToConstant: 60]]];
            }
            NSView *s = pin(a);
            [p layoutSubtreeIfNeeded]; show(mode ? "A2 constrained" : "A1 autoresizing", a); printf("   sub=%s\n", R(s.frame));
            a.additionalSafeAreaInsets = I(10, 20, 15, 25);
            [p layoutSubtreeIfNeeded]; show("   with insets", a); printf("   sub=%s\n", R(s.frame));
        }
    }
    return 0;
}
