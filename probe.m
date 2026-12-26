// Public API only: what a keyed archive of a view with a safe area layout guide holds, and what decoding gives back.
#import <AppKit/AppKit.h>
#define R(r) [NSStringFromRect(r) UTF8String]
@interface Sub : NSView @end
@implementation Sub @end

static NSData *archive(id root) { return [NSKeyedArchiver archivedDataWithRootObject: root requiringSecureCoding: NO error: NULL]; }
static id unarchive(NSData *d)
{
    NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData: d error: NULL];
    u.requiresSecureCoding = NO;
    return [u decodeObjectForKey: NSKeyedArchiveRootObjectKey];
}
static void dumpPlist(const char *tag, NSData *d)
{
    NSArray *objs = [NSPropertyListSerialization propertyListWithData: d options: 0 format: NULL error: NULL][@"$objects"];
    for (NSUInteger i = 0; i < objs.count; i++) {
        NSString *s = [[objs[i] description] stringByReplacingOccurrencesOfString: @"\n" withString: @" "];
        while ([s containsString: @"  "]) s = [s stringByReplacingOccurrencesOfString: @"  " withString: @" "];
        printf("%s #%lu %s\n", tag, i, s.UTF8String);
    }
}
static void report(const char *tag, NSView *v)
{
    printf("%s class=%s guides=%lu constraints=%lu\n", tag, v.className.UTF8String, v.layoutGuides.count, v.constraints.count);
    for (NSLayoutGuide *g in v.layoutGuides)
        printf("%s guide %p id=%s owner=%d frame=%s\n", tag, g, g.identifier.UTF8String, g.owningView == v, R(g.frame));
    for (NSLayoutConstraint *c in v.constraints)
        printf("%s c %s.%ld%s.%ld const=%g prio=%g active=%d arch=%d %s\n", tag, [[c.firstItem className] UTF8String], c.firstAttribute,
            c.secondItem ? [[NSString stringWithFormat: @" = %@", [c.secondItem className]] UTF8String] : "", c.secondAttribute,
            c.constant, c.priority, c.active, c.shouldBeArchived, c.description.UTF8String);
}
static void decode(const char *tag, NSData *d)
{
    NSView *b = unarchive(d);
    report(tag, b);
    NSLayoutGuide *first = b.layoutGuides.firstObject;
    NSLayoutGuide *safe = b.safeAreaLayoutGuide;
    printf("%s adopted=%d same=%d\n", tag, safe == first, safe == b.safeAreaLayoutGuide);
    report(tag, b);
    b.additionalSafeAreaInsets = NSEdgeInsetsMake(1, 2, 3, 4);
    [b layoutSubtreeIfNeeded];
    printf("%s after insets safe=%s sub=%s\n", tag, R(safe.frame), R(b.subviews.firstObject.frame));
    report(tag, b);
}
static NSView *make(Class cls, BOOL constrain, BOOL flag)
{
    NSView *v = [[cls alloc] initWithFrame: NSMakeRect(0, 0, 100, 50)];
    NSLayoutGuide *g = v.safeAreaLayoutGuide;
    if (constrain) {
        NSView *s = [[NSView alloc] initWithFrame: NSZeroRect];
        s.translatesAutoresizingMaskIntoConstraints = NO;
        [v addSubview: s];
        NSArray *cs = @[[s.topAnchor constraintEqualToAnchor: g.topAnchor], [s.leftAnchor constraintEqualToAnchor: g.leftAnchor],
            [s.bottomAnchor constraintEqualToAnchor: g.bottomAnchor], [s.rightAnchor constraintEqualToAnchor: g.rightAnchor]];
        for (NSLayoutConstraint *c in cs) c.shouldBeArchived = flag;
        [NSLayoutConstraint activateConstraints: cs];
    }
    return v;
}
int main(void)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        [NSApplication sharedApplication];
        NSView *a = make([NSView class], YES, YES);
        report("A-src", a);
        NSData *d = archive(a);
        dumpPlist("A", d);
        decode("A", d);
        NSView *u = make([NSView class], NO, NO);
        a.additionalSafeAreaInsets = NSEdgeInsetsMake(5, 6, 7, 8);
        u.additionalSafeAreaInsets = NSEdgeInsetsMake(5, 6, 7, 8);
        [u layoutSubtreeIfNeeded];
        NSData *ud = archive(u);
        dumpPlist("B", ud);
        report("B-decoded", unarchive(ud));
        // An ordinary guide that only shares the identifier.
        NSView *o = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 50)];
        NSLayoutGuide *own = [NSLayoutGuide new];
        own.identifier = @"NSViewSafeAreaLayoutGuide";
        [o addLayoutGuide: own];
        NSData *od = archive(o);
        dumpPlist("C", od);
        decode("C", od);
        decode("D", archive(make([Sub class], YES, YES)));
    }
    return 0;
}
