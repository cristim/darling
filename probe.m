// Public API only: what a compiled nib's safe area guide is on a view whose class used its guide in initWithFrame:.
#import <AppKit/AppKit.h>
#include <objc/runtime.h>
@interface Early : NSView @property (retain) NSLayoutGuide *early; @property (retain) NSView *mine; @property (copy) NSString *ran; @end
@implementation Early
- (instancetype) initWithFrame: (NSRect) f
{
    if ((self = [super initWithFrame: f])) {
        self.ran = @"initWithFrame";
        self.early = self.safeAreaLayoutGuide;
        self.mine = [[NSView alloc] initWithFrame: NSZeroRect];
        self.mine.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview: self.mine];
        [NSLayoutConstraint activateConstraints: @[[self.mine.topAnchor constraintEqualToAnchor: self.early.topAnchor],
            [self.mine.leadingAnchor constraintEqualToAnchor: self.early.leadingAnchor],
            [self.mine.bottomAnchor constraintEqualToAnchor: self.early.bottomAnchor],
            [self.mine.trailingAnchor constraintEqualToAnchor: self.early.trailingAnchor]]];
    }
    return self;
}
- (instancetype) initWithCoder: (NSCoder *) c { if ((self = [super initWithCoder: c])) self.ran = @"initWithCoder"; return self; }
@end
@interface Late : NSView @property (copy) NSString *ran; @end
@implementation Late
- (instancetype) initWithFrame: (NSRect) f { if ((self = [super initWithFrame: f])) self.ran = @"initWithFrame"; return self; }
- (instancetype) initWithCoder: (NSCoder *) c { if ((self = [super initWithCoder: c])) self.ran = @"initWithCoder"; return self; }
@end
// Items are printed as pointers and runtime classes first: a nib constraint may name an object nobody keeps.
static void items(const char *tag, const char *when, NSView *v, id early)
{
    NSArray *cs = v.constraints;
    printf("%s %s guides=%lu constraints=%lu\n", tag, when, v.layoutGuides.count, cs.count);
    for (NSLayoutGuide *g in v.layoutGuides)
        printf("%s %s guide=%p id=%s early=%d frame=%s\n", tag, when, g, g.identifier.UTF8String, g == early, NSStringFromRect(g.frame).UTF8String);
    for (NSLayoutConstraint *c in cs) {
        void *a = (void *) c.firstItem, *b = (void *) c.secondItem;
        printf("%s %s c %p.%ld[%s] = %p.%ld[%s] const=%g arch=%d\n", tag, when, a, c.firstAttribute, a ? object_getClassName((id) a) : "-",
            b, c.secondAttribute, b ? object_getClassName((id) b) : "-", c.constant, c.shouldBeArchived);
    }
}
static void report(NSView *v)
{
    Early *e = [v isKindOfClass: [Early class]] ? (Early *) v : nil;
    const char *tag = v.userInterfaceItemIdentifier.UTF8String ?: v.className.UTF8String;
    tag = v.className.UTF8String;
    printf("%s ran=%s self=%p early=%p mine=%p\n", tag, [v respondsToSelector: @selector(ran)] ? [[(id) v ran] UTF8String] : "-", v, e.early, e.mine);
    for (NSView *s in v.subviews) printf("%s subview=%p\n", tag, s);
    items(tag, "loaded", v, e.early);
    NSLayoutGuide *safe = v.safeAreaLayoutGuide;
    printf("%s safe=%p early=%d\n", tag, safe, safe == e.early);
    items(tag, "accessed", v, e.early);
    v.additionalSafeAreaInsets = NSEdgeInsetsMake(5, 10, 15, 20);
    [v layoutSubtreeIfNeeded];
    for (NSView *s in v.subviews) printf("%s subview=%p frame=%s\n", tag, s, NSStringFromRect(s.frame).UTF8String);
    items(tag, "laid-out", v, e.early);
}
int main(int argc, char **argv)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        [NSApplication sharedApplication];
        NSArray *top = nil;
        NSNib *nib = [[NSNib alloc] initWithNibNamed: @"t" bundle: [NSBundle bundleWithPath: NSFileManager.defaultManager.currentDirectoryPath]];
        printf("loaded=%d\n", [nib instantiateWithOwner: nil topLevelObjects: &top]);
        for (id o in top)
            if ([o isKindOfClass: [NSView class]] && [[o className] isEqual: @(argv[1])]) report(o);
    }
    return 0;
}
