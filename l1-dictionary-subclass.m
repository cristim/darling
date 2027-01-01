// What do the inherited initialisers of NSDictionary, NSArray and NSSet do for a subclass that implements only the
// documented primitive reading methods? Public Foundation only; prints numbers and our own words.
#import <Foundation/Foundation.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static int inits; // calls of our own -init

#define TRY(label, ...) do { inits = 0; const char *what = "ok"; id o = nil; \
    @try { o = (__VA_ARGS__); } @catch (NSException *e) { \
        what = [e.name isEqual:NSInvalidArgumentException] ? "raised invalid-argument" : "raised other"; } \
    long n = -1; @try { if (o) n = (long)[o count]; } @catch (NSException *e) { n = -2; } \
    printf("%-46s %-24s nil=%d ownClass=%d init=%d count=%ld\n", label, what, o == nil, \
           o != nil && strncmp(object_getClassName(o), "Probe", 5) == 0, inits, n); } while (0)

// The count comes from the subclass and is always 7, so "count=7" means the subclass answers;
// -1 stands for no object, -2 for a count that raised.
@interface ProbeDict : NSDictionary @end
@implementation ProbeDict
- (NSUInteger)count { return 7; }
- (id)objectForKey:(id)key { return nil; }
- (NSEnumerator *)keyEnumerator { return [@[] objectEnumerator]; }
@end
@interface ProbeDictInit : ProbeDict @end
@implementation ProbeDictInit
- (instancetype)init { inits++; return [super init]; }
@end
// Implements nothing at all.
@interface ProbeDictBare : NSDictionary @end
@implementation ProbeDictBare
@end
@interface ProbeArray : NSArray @end
@implementation ProbeArray
- (NSUInteger)count { return 7; }
- (id)objectAtIndex:(NSUInteger)i { return @0; }
@end
@interface ProbeSet : NSSet @end
@implementation ProbeSet
- (NSUInteger)count { return 7; }
- (id)member:(id)o { return nil; }
- (NSEnumerator *)objectEnumerator { return [@[] objectEnumerator]; }
@end

static void dict(Class c, const char *name) {
    printf("== %s\n", name);
    id objects[1] = { @1 }; id<NSCopying> keys[1] = { @"a" };
    TRY("init", [[c alloc] init]);
    TRY("initWithDictionary: empty", [(NSDictionary *)[c alloc] initWithDictionary:@{}]);
    TRY("initWithDictionary: one pair", [(NSDictionary *)[c alloc] initWithDictionary:@{@"a": @1}]);
    TRY("initWithDictionary: nil", [(NSDictionary *)[c alloc] initWithDictionary:(id)nil]);
    TRY("initWithDictionary:copyItems: NO one pair", [(NSDictionary *)[c alloc] initWithDictionary:@{@"a": @1} copyItems:NO]);
    TRY("initWithObjects:forKeys: one pair", [(NSDictionary *)[c alloc] initWithObjects:@[@1] forKeys:@[@"a"]]);
    TRY("initWithObjects:forKeys:count: 0", [(NSDictionary *)[c alloc] initWithObjects:objects forKeys:keys count:0]);
    TRY("initWithObjects:forKeys:count: 1", [(NSDictionary *)[c alloc] initWithObjects:objects forKeys:keys count:1]);
    TRY("+dictionaryWithDictionary: one pair", [c dictionaryWithDictionary:@{@"a": @1}]);
}

int main(void) {
    alarm(60);
    @autoreleasepool {
        printf("macOS %s\n", NSProcessInfo.processInfo.operatingSystemVersionString.UTF8String);
        // Control: a plain dictionary must give ok, ownClass=0, count=1.
        TRY("control", [[NSDictionary alloc] initWithDictionary:@{@"a": @1}]);
        dict([ProbeDict class], "primitives only");
        dict([ProbeDictInit class], "primitives and init");
        dict([ProbeDictBare class], "nothing implemented");
        id objects[1] = { @1 };
        printf("== array and set, primitives only\n");
        TRY("array init", [[ProbeArray alloc] init]);
        TRY("array initWithArray: one", [[ProbeArray alloc] initWithArray:@[@1]]);
        TRY("array initWithObjects:count: 1", [[ProbeArray alloc] initWithObjects:objects count:1]);
        TRY("set init", [[ProbeSet alloc] init]);
        TRY("set initWithSet: one", [[ProbeSet alloc] initWithSet:[NSSet setWithObject:@1]]);
        TRY("set initWithObjects:count: 1", [[ProbeSet alloc] initWithObjects:objects count:1]);
        printf("end\n");
    }
    return 0;
}
