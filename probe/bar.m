#import <AppKit/AppKit.h>
static const char *ids(NSArray *a) { static char b[8][200]; static int i; char *p = b[i++ & 7];
    if (!a) return "nil"; snprintf(p, 200, "[%s] n=%lu", [[a componentsJoinedByString: @","] UTF8String], (unsigned long) a.count); return p; }
static void show(const char *t, NSTouchBar *b) {
    printf("%s: cid %s allowed %s required %s default %s items %s\n", t, b.customizationIdentifier ? "set" : "nil",
        ids(b.customizationAllowedItemIdentifiers), ids(b.customizationRequiredItemIdentifiers), ids(b.defaultItemIdentifiers), ids(b.itemIdentifiers));
}
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication];
    NSTouchBar *b = [NSTouchBar new];
    show("fresh", b);
    printf("copying %d copyZone %d coding %d secure %d\n", [b conformsToProtocol: @protocol(NSCopying)], [b respondsToSelector: @selector(copyWithZone:)],
        [b conformsToProtocol: @protocol(NSCoding)], [b conformsToProtocol: @protocol(NSSecureCoding)]);
    b.customizationAllowedItemIdentifiers = @[@"a", @"b", @"c"]; show("allowed only", b);
    b.customizationRequiredItemIdentifiers = @[@"r"]; show("plus required", b);
    b.defaultItemIdentifiers = @[@"a", @"b"]; show("plus default", b);
    b.customizationIdentifier = @"my.bar"; show("plus cid", b);
    printf("cid equal %d\n", [b.customizationIdentifier isEqual: @"my.bar"]);
    NSMutableArray *m = [NSMutableArray arrayWithObject: @"m"]; NSMutableString *s = [NSMutableString stringWithString: @"s"];
    NSTouchBar *c = [NSTouchBar new];
    c.customizationAllowedItemIdentifiers = m; c.customizationRequiredItemIdentifiers = m; c.customizationIdentifier = s; c.defaultItemIdentifiers = m;
    [m addObject: @"n"]; [s appendString: @"t"]; show("mutated sources", c); printf("cid copied %d\n", [c.customizationIdentifier isEqual: @"s"]);
#define TRY(n, stmt) @try { stmt; printf("%s ok\n", n); } @catch (NSException *e) { printf("%s raised inconsistency %d invalid %d\n", n, [e.name isEqual: NSInternalInconsistencyException], [e.name isEqual: NSInvalidArgumentException]); }
    TRY("nil allowed", c.customizationAllowedItemIdentifiers = nil); show("after", c);
    TRY("nil required", c.customizationRequiredItemIdentifiers = nil); show("after", c);
    TRY("nil cid", c.customizationIdentifier = nil); show("after", c);
    TRY("nil default", c.defaultItemIdentifiers = nil); show("after", c);
    TRY("empty default", c.defaultItemIdentifiers = @[]); show("after", c);
    @try {
        NSData *d = [NSKeyedArchiver archivedDataWithRootObject: b requiringSecureCoding: NO error: NULL];
        printf("archived %d\n", d != nil);
        NSDictionary *p = [NSPropertyListSerialization propertyListWithData: d options: 0 format: NULL error: NULL];
        NSDictionary *top = p[@"$objects"][1];
        printf("root keys %lu (including $class)\n", (unsigned long) top.count);
        for (NSString *g in @[@"NSTouchBarCustomizationIdentifier", @"NSTouchBarCustomizationAllowedItemIdentifiers", @"NSTouchBarCustomizationRequiredItemIdentifiers",
                 @"NSTouchBarDefaultItemIdentifiers", @"NSCustomizationIdentifier", @"NSCustomizationAllowedItemIdentifiers", @"NSCustomizationRequiredItemIdentifiers",
                 @"NSDefaultItemIdentifiers", @"customizationIdentifier", @"defaultItemIdentifiers", @"NSTouchBarItemIdentifiers", @"NSTouchBarPrincipalItemIdentifier", @"NSTouchBarTemplateItems", @"NSTouchBarItems"])
            printf("key %s %d\n", g.UTF8String, top[g] != nil);
        NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData: d error: NULL]; u.requiresSecureCoding = NO;
        NSTouchBar *x = [u decodeObjectForKey: NSKeyedArchiveRootObjectKey];
        printf("decoded %d\n", x != nil); if (x) show("decoded", x);
        NSTouchBar *e = [NSKeyedUnarchiver unarchivedObjectOfClass: [NSTouchBar class] fromData: [NSKeyedArchiver archivedDataWithRootObject: [NSTouchBar new] requiringSecureCoding: NO error: NULL] error: NULL];
        printf("empty decoded %d\n", e != nil); if (e) show("empty decoded", e);
    } @catch (NSException *e) { printf("archive raised\n"); }
} return 0; }
