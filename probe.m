// CFLAGS: -framework Foundation -framework AppKit
// -[NSView safeAreaLayoutGuide]: one NSLayoutGuide per view, made on first access, which layout keeps at the bounds
// inside the safe area insets, also when an ancestor's insets or the view's place change (observed on macOS 26.7.3).
#import <AppKit/AppKit.h>
#include <stdarg.h>
#include <stdio.h>

static int failures, deallocated;
static void expect(BOOL ok, const char *format, ...) __attribute__((format(printf, 2, 3)));
static void expect(BOOL ok, const char *format, ...)
{
    va_list ap;
    va_start(ap, format);
    printf("%s ", ok ? "PASS" : "FAIL");
    vprintf(format, ap);
    printf("\n");
    va_end(ap);
    if (!ok)
        failures++;
}

static void expectRect(NSRect got, NSRect want, const char *class, const char *what)
{
    expect(NSEqualRects(got, want), "%s %s: %s", class, what, [NSStringFromRect(got) UTF8String]);
}

@interface GuideView : NSView
@end
@implementation GuideView
- (void) dealloc { deallocated++; [super dealloc]; }
@end
@interface GuideFlippedView : GuideView
@end
@implementation GuideFlippedView
- (BOOL) isFlipped { return YES; }
@end

static void run(Class cls)
{
    const char *name = [NSStringFromClass(cls) UTF8String];
    BOOL flipped = cls == [GuideFlippedView class];
    NSView *v = [[cls alloc] initWithFrame: NSMakeRect(0, 0, 100, 50)];
    expect(v.layoutGuides.count == 0 && v.constraints.count == 0, "%s has no guide or constraint before the first access", name);

    NSLayoutGuide *g = v.safeAreaLayoutGuide;
    expect([g class] == [NSLayoutGuide class] && g == v.safeAreaLayoutGuide, "%s returns the same NSLayoutGuide", name);
    expect(g.owningView == v && [g.identifier isEqualToString: @"NSViewSafeAreaLayoutGuide"], "%s guide owner and identifier", name);
    expect(v.layoutGuides.count == 1 && [v.layoutGuides containsObject: g] && v.constraints.count == 4,
           "%s holds one guide and four constraints", name);
    expect(v.needsLayout && v.needsUpdateConstraints, "%s needs layout and a constraint update", name);
    expectRect(g.frame, NSZeroRect, name, "before layout");
    [v layoutSubtreeIfNeeded];
    expectRect(g.frame, NSMakeRect(0, 0, 100, 50), name, "without insets");

    v.additionalSafeAreaInsets = NSEdgeInsetsMake(5, 10, 15, 20);
    [v layoutSubtreeIfNeeded];
    expectRect(g.frame, NSMakeRect(10, flipped ? 5 : 15, 70, 30), name, "with insets");
    [v setFrameSize: NSMakeSize(200, 80)];
    [v layoutSubtreeIfNeeded];
    expectRect(g.frame, NSMakeRect(10, flipped ? 5 : 15, 170, 60), name, "resized");

    NSView *s = [[[NSView alloc] initWithFrame: NSZeroRect] autorelease];
    s.translatesAutoresizingMaskIntoConstraints = NO;
    [v addSubview: s];
    [NSLayoutConstraint activateConstraints: @[[s.topAnchor constraintEqualToAnchor: g.topAnchor],
        [s.leadingAnchor constraintEqualToAnchor: g.leadingAnchor], [s.bottomAnchor constraintEqualToAnchor: g.bottomAnchor],
        [s.trailingAnchor constraintEqualToAnchor: g.trailingAnchor]]];
    expect(v.constraints.count == 8, "%s holds the constraints pinned to its guide", name);
    [v layoutSubtreeIfNeeded];
    expectRect(s.frame, NSMakeRect(10, flipped ? 5 : 15, 170, 60), name, "pinned subview");
    v.additionalSafeAreaInsets = NSEdgeInsetsMake(1, 2, 3, 4);
    [v layoutSubtreeIfNeeded];
    expectRect(s.frame, NSMakeRect(2, flipped ? 1 : 3, 194, 76), name, "pinned subview after an insets change");

    [v setBoundsOrigin: NSMakePoint(7, 9)];
    [v layoutSubtreeIfNeeded];
    expectRect(g.frame, NSMakeRect(2, flipped ? 1 : 3, 194, 76), name, "with a bounds origin");
    [v setBoundsOrigin: NSZeroPoint];

    NSView *child = [[[cls alloc] initWithFrame: NSMakeRect(0, 0, 200, 80)] autorelease];
    [v addSubview: child];
    NSLayoutGuide *inner = child.safeAreaLayoutGuide;
    [v layoutSubtreeIfNeeded];
    expectRect(inner.frame, NSMakeRect(2, flipped ? 1 : 3, 194, 76), name, "child guide");
    v.additionalSafeAreaInsets = NSEdgeInsetsMake(11, 12, 13, 14);
    [v layoutSubtreeIfNeeded];
    expectRect(inner.frame, NSMakeRect(12, flipped ? 11 : 13, 174, 56), name, "child guide after its parent's insets change");
    child.frame = NSMakeRect(20, 20, 100, 40);
    [v layoutSubtreeIfNeeded];
    expectRect(inner.frame, NSMakeRect(0, 0, 100, 40), name, "child guide after the child moved inside");
    [v release];
}

int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
    }
    @autoreleasepool {
        run([GuideView class]);
    }
    expect(deallocated == 2, "views with a guide are deallocated (%d of 2)", deallocated);
    deallocated = 0;
    @autoreleasepool {
        run([GuideFlippedView class]);
    }
    expect(deallocated == 2, "flipped views with a guide are deallocated (%d of 2)", deallocated);
    if (failures == 0) {
        printf("ALL PASSED\n");
        return 0;
    }
    printf("FAILED %d\n", failures);
    return 1;
}
