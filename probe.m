// Public API only: what a compiled nib's safe area guide is on a view whose class used its guide in initWithFrame:.
#import <AppKit/AppKit.h>
@interface Early : NSView @property (strong) NSLayoutGuide *early; @property (strong) NSView *mine; @property (copy) NSString *ran; @end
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
static void report(NSView *v)
{
    Early *e = [v isKindOfClass: [Early class]] ? (Early *) v : nil;
    const char *tag = v.className.UTF8String;
    printf("%s ran=%s guides=%lu", tag, [v isKindOfClass: [NSView class]] && [v respondsToSelector: @selector(ran)] ? [[(id) v ran] UTF8String] : "-", v.layoutGuides.count);
    for (NSLayoutGuide *g in v.layoutGuides) printf(" [%s early=%d]", g.identifier.UTF8String, g == e.early);
    printf("\n");
    NSView *nibsub = nil;
    for (NSView *s in v.subviews) if (s != e.mine) nibsub = s;
    for (NSLayoutConstraint *c in v.constraints)
        if (c.firstItem == nibsub)
            printf("%s nibconstraint %ld item=%s safe=%d early=%d\n", tag, c.firstAttribute, [c.secondItem className].UTF8String,
                c.secondItem == v.safeAreaLayoutGuide, e && c.secondItem == e.early);
    NSLayoutGuide *safe = v.safeAreaLayoutGuide;
    printf("%s safe in guides=%d early=%d guides=%lu constraints=%lu\n", tag, [v.layoutGuides containsObject: safe], safe == e.early, v.layoutGuides.count, v.constraints.count);
    v.additionalSafeAreaInsets = NSEdgeInsetsMake(5, 10, 15, 20);
    [v layoutSubtreeIfNeeded];
    printf("%s safe=%s nibsub=%s mine=%s\n", tag, NSStringFromRect(safe.frame).UTF8String, NSStringFromRect(nibsub.frame).UTF8String,
        e ? NSStringFromRect(e.mine.frame).UTF8String : "-");
    for (NSLayoutGuide *g in v.layoutGuides) printf("%s guide frame=%s\n", tag, NSStringFromRect(g.frame).UTF8String);
}
int main(void)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        [NSApplication sharedApplication];
        NSArray *top = nil;
        NSNib *nib = [[NSNib alloc] initWithNibNamed: @"t" bundle: [NSBundle bundleWithPath: NSFileManager.defaultManager.currentDirectoryPath]];
        printf("loaded=%d\n", [nib instantiateWithOwner: nil topLevelObjects: &top]);
        for (id o in top) if ([o isKindOfClass: [NSView class]]) report(o);
    }
    return 0;
}
