#import <AppKit/AppKit.h>
#import <objc/runtime.h>
// What NSArrayController puts into the set for the key paths of a predicate, and whether it rearranges on their change.
@interface NSObject (Probe)
- (void) _addKeyPathsFromPredicate: (id) predicate toSet: (id) set;
@end
static void show(id controller, NSString *title, id predicate) {
    NSMutableSet *set = [NSMutableSet setWithObject: @"before"];
    @try {
        [controller _addKeyPathsFromPredicate: predicate toSet: set];
        printf("%s: {%s}\n", [title UTF8String], [[[[set allObjects] sortedArrayUsingSelector: @selector(compare:)] componentsJoinedByString: @", "] UTF8String]);
    } @catch (NSException *e) { printf("%s: EXCEPTION %s\n", [title UTF8String], [[e name] UTF8String]); }
}
int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        SEL s = @selector(_addKeyPathsFromPredicate:toSet:);
        Class classes[] = { [NSArrayController class], [NSTreeController class], [NSObjectController class], [NSController class], [NSObject class] };
        for (int i = 0; i < 5; i++) printf("%s instances=%d class=%d\n", class_getName(classes[i]), [classes[i] instancesRespondToSelector: s], [classes[i] respondsToSelector: s]);
        id c = [NSArrayController new];
        if (![c respondsToSelector: s]) return 0;
        NSArray *formats = @[ @"name == 'a'", @"'a' == name", @"a.b.c == 1", @"name == other", @"NOT (x == 1)", @"x == 1 AND (y == 2 OR z.w == 3)",
            @"SELF == 'a'", @"SELF.name == 'a'", @"ANY children.name == 'a'", @"ALL children.age > 3", @"children.@count == 2", @"children.@avg.age > 1",
            @"age BETWEEN {1, 2}", @"name IN {'a', 'b'}", @"name IN {first, second}", @"name CONTAINS[cd] 'x'", @"age + weight > 3", @"uppercase(name) == 'A'",
            @"SUBQUERY(children, $x, $x.age > 3).@count > 0", @"age > $limit", @"FUNCTION(name, 'length') == 3", @"children[0] == 'a'", @"children[FIRST].name == 'a'",
            @"TERNARY(flag == 1, one, two) == 3", @"deleted == nil", @"TRUEPREDICATE", @"FALSEPREDICATE" ];
        for (NSString *f in formats) {
            NSPredicate *p = nil;
            @try { p = [NSPredicate predicateWithFormat: f]; } @catch (NSException *e) { printf("%s: format not accepted\n", [f UTF8String]); continue; }
            show(c, f, p);
        }
        show(c, @"block predicate", [NSPredicate predicateWithBlock: ^BOOL(id o, NSDictionary *b) { return YES; }]);
        show(c, @"nil predicate", nil);
        show(c, @"not a predicate", @"text");
        @try { [c _addKeyPathsFromPredicate: [NSPredicate predicateWithFormat: @"a == 1"] toSet: nil]; printf("nil set: fine\n"); }
        @catch (NSException *e) { printf("nil set: EXCEPTION %s\n", [[e name] UTF8String]); }
    }
    printf("DONE\n");
    return 0;
}
