#import <Foundation/Foundation.h>
#import <objc/runtime.h>
// What -allObjects returns for arrays, ordered sets and dictionaries, with Foundation only.
@interface NSObject (Probe)
- (NSArray *) allObjects;
@end
@interface MyArray : NSArray
@end
static int countCalls, getCalls, copyCalls;
@implementation MyArray
- (NSUInteger) count { countCalls++; return 2; }
- (id) objectAtIndex: (NSUInteger) i { getCalls++; return i ? @"y" : @"x"; }
- (id) copyWithZone: (NSZone *) z { copyCalls++; return [super copyWithZone: z]; }
@end
@interface MyMutable : NSMutableArray { NSMutableArray *_a; }
@end
@implementation MyMutable
- (id) init { if ((self = [super init])) _a = [NSMutableArray new]; return self; }
- (NSUInteger) count { return [_a count]; }
- (id) objectAtIndex: (NSUInteger) i { return [_a objectAtIndex: i]; }
- (void) insertObject: (id) o atIndex: (NSUInteger) i { [_a insertObject: o atIndex: i]; }
- (void) removeObjectAtIndex: (NSUInteger) i { [_a removeObjectAtIndex: i]; }
@end
static void show(const char *name, id v) {
    if (![v respondsToSelector: @selector(allObjects)]) { printf("%s: no allObjects\n", name); return; }
    @try {
        id r = [v allObjects];
        BOOL grows = NO;
        printf("%s: %s -> %s same=%d equal=%d count=%lu", name, object_getClassName(v), r ? object_getClassName(r) : "nil",
               r == v, [r isEqual: v], (unsigned long) [r count]);
        if ([v isKindOfClass: [NSMutableArray class]] || [v isKindOfClass: [NSMutableOrderedSet class]]) {
            NSUInteger before = [r count];
            [v addObject: @"added"];
            grows = [r count] != before;
            printf(" follows later changes=%d", grows);
        }
        if (r && r != v) {
            @try { [(NSMutableArray *) r addObject: @"z"]; printf(" result mutable=1"); }
            @catch (NSException *e) { printf(" result mutable=0"); }
        }
        printf("\n");
    } @catch (NSException *e) { printf("%s: EXCEPTION %s\n", name, [[e name] UTF8String]); }
}
int main(void) {
    @autoreleasepool {
        show("empty literal", @[]);
        show("literal", @[ @1, @2 ]);
        show("arrayWithObjects 3", [NSArray arrayWithObjects: @1, @2, @3, nil]);
        show("mutable empty", [NSMutableArray array]);
        show("mutable", [NSMutableArray arrayWithObjects: @"a", @"b", nil]);
        const void *two[] = { @"a", @"b" };
        show("CFArray", (id) CFArrayCreate(NULL, two, 2, &kCFTypeArrayCallBacks));
        show("CFArray without callbacks", (id) CFArrayCreate(NULL, two, 2, NULL));
        CFMutableArrayRef m = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks); CFArrayAppendValue(m, @"a");
        show("CFMutableArray", (id) m);
        show("subclass", [MyArray new]);
        printf("  subclass count calls=%d objectAtIndex calls=%d copyCalls=%d\n", countCalls, getCalls, copyCalls);
        MyMutable *mm = [MyMutable new]; [mm addObject: @"a"];
        show("mutable subclass", mm);
        show("ordered set", [NSOrderedSet orderedSetWithObjects: @1, @2, nil]);
        show("mutable ordered set", [NSMutableOrderedSet orderedSetWithObjects: @"a", nil]);
        show("dictionary", @{ @"k" : @"v" });
        show("[array arrayByAddingObject]", [@[ @1 ] arrayByAddingObject: @2]);
        id keys[] = { [NSMutableArray array], [@{ @"k" : @"v" } objectEnumerator], [NSHashTable weakObjectsHashTable], [NSMapTable strongToStrongObjectsMapTable], [NSNull null] };
        for (int i = 0; i < 5; i++) printf("responds %s=%d\n", object_getClassName(keys[i]), [keys[i] respondsToSelector: @selector(allObjects)]);
    }
    printf("DONE\n");
    return 0;
}
