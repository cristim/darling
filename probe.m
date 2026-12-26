#import <AppKit/AppKit.h>
#import <objc/runtime.h>
// What a binding writes into a client object's property when it is made and when the controller changes.
@interface Holder : NSObject { id _value; int _sets; }
@property (nonatomic, copy) id value;
@end
@implementation Holder
- (id) value { return _value; }
- (void) setValue: (id) v {
    _sets++;
    printf("    set #%d class=%s count=%ld nil=%d\n", _sets, v ? object_getClassName(v) : "-",
           [v respondsToSelector: @selector(count)] ? (long) [v count] : -1L, v == nil);
    _value = [v copy];
}
@end
@interface Node : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic, retain) NSMutableArray *children;
@end
@implementation Node
@end
static Node *node(NSString *name) { Node *n = [Node new]; n.name = name; n.children = [NSMutableArray array]; return n; }

static void run(const char *title, id controller, NSString *path, id initial, void (^change)(void)) {
    printf("== %s %s initial=%s\n", title, [path UTF8String], initial ? object_getClassName(initial) : "nil");
    Holder *h = [Holder new];
    if (initial) [h setValue: initial];
    @try {
        printf("  bind\n");
        [h bind: @"value" toObject: controller withKeyPath: path options: nil];
        id v = [h value];
        printf("  after bind: class=%s\n", v ? object_getClassName(v) : "nil");
        printf("  change\n");
        change();
        v = [h value];
        printf("  after change: class=%s\n", v ? object_getClassName(v) : "nil");
        [h unbind: @"value"];
    } @catch (NSException *e) { printf("  EXCEPTION %s\n", [[e name] UTF8String]); }
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        SEL s = @selector(allObjects);
        NSArray *values = @[ @[], @[ @1 ], @[ @1, @2 ], [NSMutableArray array], [@[] mutableCopy],
            (id) CFBridgingRelease(CFArrayCreate(NULL, NULL, 0, &kCFTypeArrayCallBacks)),
            [NSSet set], [NSOrderedSet orderedSet], [NSDictionary dictionary], [NSIndexSet indexSet] ];
        for (id v in values) printf("allObjects %s responds=%d\n", object_getClassName(v), [v respondsToSelector: s]);
        printf("allObjects NSArray instances=%d NSObject instances=%d\n", [NSArray instancesRespondToSelector: s], [NSObject instancesRespondToSelector: s]);

        for (NSString *path in @[ @"selectedObjects", @"arrangedObjects", @"content", @"selectionIndexes", @"selection" ])
            for (id initial in @[ [NSNull null], @[], [NSSet set] ]) {
                NSArrayController *c = [NSArrayController new];
                run("NSArrayController", c, path, initial == [NSNull null] ? nil : initial, ^{
                    [c setContent: [NSMutableArray arrayWithObjects: node(@"a"), node(@"b"), nil]];
                    [c setSelectionIndex: 1];
                });
            }
        for (NSString *path in @[ @"selectedObjects", @"selectedNodes", @"selectionIndexPaths", @"content" ])
            for (id initial in @[ [NSNull null], @[], [NSSet set] ]) {
                NSTreeController *c = [NSTreeController new];
                [c setChildrenKeyPath: @"children"];
                run("NSTreeController", c, path, initial == [NSNull null] ? nil : initial, ^{
                    [c setContent: [NSMutableArray arrayWithObjects: node(@"a"), node(@"b"), nil]];
                    [c setSelectionIndexPath: [NSIndexPath indexPathWithIndex: 1]];
                    [c setSelectionIndexPaths: @[]];
                });
            }
        for (id v in @[ @[], @[ @1 ], [NSSet set], [NSSet setWithObject: @1] ]) {
            Holder *src = [Holder new];
            [src setValue: v];
            run("plain object", src, @"value", nil, ^{ [src setValue: [NSSet setWithObject: @2]]; [src setValue: nil]; });
        }
    }
    printf("DONE\n");
    return 0;
}
