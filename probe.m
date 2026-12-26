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
// The same archive with one value of the guide changed, to see what makes it the safe area guide.
static NSData *patched(NSData *d, NSString *identifier, NSString *dropKey)
{
    NSMutableDictionary *p = [NSPropertyListSerialization propertyListWithData: d options: NSPropertyListMutableContainersAndLeaves format: NULL error: NULL];
    NSMutableArray *objs = p[@"$objects"];
    for (NSUInteger i = 0; i < objs.count; i++) {
        if (identifier && [objs[i] isEqual: @"NSViewSafeAreaLayoutGuide"]) objs[i] = identifier;
        if (dropKey && [objs[i] isKindOfClass: [NSDictionary class]]) [objs[i] removeObjectForKey: dropKey];
    }
    return [NSPropertyListSerialization dataWithPropertyList: p format: NSPropertyListBinaryFormat_v1_0 options: 0 error: NULL];
}
static void variant(const char *tag, NSData *d)
{
    @try {
        NSView *b = unarchive(d);
        NSUInteger before = b.constraints.count;
        NSLayoutGuide *first = b.layoutGuides.firstObject, *safe = b.safeAreaLayoutGuide;
        NSString *removed = @"removed";
        @try { [b removeLayoutGuide: first]; } @catch (NSException *e) { removed = e.name; }
        printf("%s class=%s adopted=%d guides=%lu constraints=%lu/%lu id=%s remove=%s\n", tag, b.className.UTF8String, safe == first,
            b.layoutGuides.count, before, b.constraints.count, first.identifier.UTF8String, removed.UTF8String);
    } @catch (NSException *e) { printf("%s raised %s: %s\n", tag, e.name.UTF8String, e.reason.UTF8String); }
}
int main(void)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        [NSApplication sharedApplication];
        NSData *safe = archive(make([NSView class], NO, NO));
        variant("E-renamed-id", patched(safe, @"Other", nil));
        variant("F-no-system-key", patched(safe, nil, @"NSLayoutGuideSystemConstraints"));
        variant("G-subclass", archive(make([Sub class], NO, NO)));
        variant("H-no-locked-key", patched(safe, nil, @"NSLayoutGuideLockedToOwningView"));
    }
    return 0;
}
