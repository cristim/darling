// Public CoreData API only: fetch request expressions, and faults whose row is gone.
#import <CoreData/CoreData.h>
#include <stdio.h>
#define P(l, ...) printf("VAL %s => %s\n", l, [[NSString stringWithFormat: __VA_ARGS__] UTF8String])
#define TRY(l, x) @try { P(l, @"%@", (x)); } @catch (NSException *q) { P(l, @"raises %@: %@ %@", [q name], [q reason], [[q userInfo] allKeys]); }
static int asked; static int answer = -1;
@interface Ctx : NSManagedObjectContext
@end
@implementation Ctx
- (BOOL) shouldHandleInaccessibleFault: (NSManagedObject *) f forObjectID: (NSManagedObjectID *) o triggeredByProperty: (NSPropertyDescription *) p {
    BOOL s = [super shouldHandleInaccessibleFault: f forObjectID: o triggeredByProperty: p]; asked++;
    P("asked", @"super=%d fault=%d sameID=%d property=%@", s, [f isFault], [[f objectID] isEqual: o], [p name]);
    return answer < 0 ? s : answer;
}
@end
static NSPersistentStoreCoordinator *psc; static NSManagedObjectModel *model;
static Ctx *ctx(void) { Ctx *c = [[Ctx alloc] initWithConcurrencyType: NSMainQueueConcurrencyType]; [c setPersistentStoreCoordinator: psc]; return c; }
static NSManagedObject *add(NSManagedObjectContext *c, NSString *t, int n) {
    NSManagedObject *o = [NSEntityDescription insertNewObjectForEntityForName: @"Item" inManagedObjectContext: c]; [o setValue: t forKey: @"t"]; [o setValue: @(n) forKey: @"n"]; return o; }
static NSString *cls(id x) { return [x isKindOfClass: [NSArray class]] ? [NSString stringWithFormat: @"array %lu of %@", [x count], [x count] ? ([[x objectAtIndex: 0] isKindOfClass: [NSManagedObject class]] ? @"object" : [[x objectAtIndex: 0] description]) : @"-"] : [NSString stringWithFormat: @"%@", x]; }
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); NSString *m = @(argv[1]);
    NSAttributeDescription *t = [NSAttributeDescription new]; t.name = @"t"; t.attributeType = NSStringAttributeType; t.optional = YES;
    NSAttributeDescription *n = [NSAttributeDescription new]; n.name = @"n"; n.attributeType = NSInteger32AttributeType; n.optional = YES;
    NSEntityDescription *e = [NSEntityDescription new]; e.name = @"Item"; e.managedObjectClassName = @"NSManagedObject";
    NSRelationshipDescription *r = [NSRelationshipDescription new], *i = [NSRelationshipDescription new];
    r.name = @"one"; i.name = @"many"; r.destinationEntity = e; i.destinationEntity = e; r.inverseRelationship = i; i.inverseRelationship = r; r.maxCount = 1; i.maxCount = 0; r.optional = i.optional = YES;
    e.properties = @[t, n, r, i]; model = [NSManagedObjectModel new]; model.entities = @[e];
    psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: model]; NSError *err = nil;
    NSURL *u = [NSURL fileURLWithPath: [NSTemporaryDirectory() stringByAppendingPathComponent: [[NSUUID UUID] UUIDString]]];
    if (![psc addPersistentStoreWithType: argc > 2 ? NSInMemoryStoreType : NSSQLiteStoreType configuration: nil URL: argc > 2 ? nil : u options: nil error: &err]) { P("store", @"%@", err); return 1; }
    Ctx *c = ctx(); NSManagedObject *a = add(c, @"a", 1), *b = add(c, @"b", 2), *d = add(c, @"d", 3); [a setValue: b forKey: @"one"]; if (![c save: &err]) { P("save", @"%@", err); return 1; }
    __block BOOL off = [m hasSuffix: @"off"]; Ctx *q = c; if ([m hasPrefix: @"child"]) { q = [[Ctx alloc] initWithConcurrencyType: NSMainQueueConcurrencyType]; [q setParentContext: c]; b = [q objectWithID: [b objectID]]; if (![m hasPrefix: @"childnew"]) [q refreshObject: b mergeChanges: NO]; [c refreshAllObjects]; }
    if ([m hasPrefix: @"fetched"]) { q = ctx(); NSFetchRequest *f = [NSFetchRequest fetchRequestWithEntityName: @"Item"]; f.predicate = [NSPredicate predicateWithFormat: @"n = 2"]; b = [[q executeFetchRequest: f error: &err] lastObject]; P("fetched", @"fault=%d", [b isFault]); }
    if ([m hasPrefix: @"withid"]) { q = ctx(); b = [q objectWithID: [b objectID]]; P("withid", @"fault=%d", [b isFault]); }
    if ([m hasPrefix: @"used"]) P("used", @"%@ fault=%d", [b valueForKey: @"t"], [b isFault]); else if (q == c) { [c refreshObject: b mergeChanges: [m hasPrefix: @"merge"]]; P("refreshed", @"fault=%d", [b isFault]); }
    q.shouldDeleteInaccessibleFaults = !off;
    Ctx *o = ctx(); [o deleteObject: [o objectWithID: [b objectID]]]; P("other save", @"%d", [o save: &err]);
    #define STATE P("b", @"fault=%d deleted=%d ctx=%d has=%d asked=%d ctxDeleted=%lu", [b isFault], [b isDeleted], [b managedObjectContext] != nil, [q hasChanges], asked, [[q deletedObjects] count])
    if ([m hasPrefix: @"delete"]) TRY("delete", ([q deleteObject: b], @"done"));
    if ([m hasPrefix: @"will"]) { TRY("willChange", ([b willChangeValueForKey: @"t"], @"done")); STATE; TRY("prim", ([b setPrimitiveValue: @"y" forKey: @"t"], [b didChangeValueForKey: @"t"], @"done")); }
    if ([m hasPrefix: @"prim"]) TRY("primitive", [b primitiveValueForKey: @"t"]);
    if ([m hasPrefix: @"refresh"]) { TRY("refresh again", ([q refreshObject: b mergeChanges: YES], @"done")); }
    if ([m hasPrefix: @"fetchagain"]) { TRY("fetch all", ([NSString stringWithFormat: @"%lu", [[q executeFetchRequest: [NSFetchRequest fetchRequestWithEntityName: @"Item"] error: &err] count]])); }
    if ([m hasPrefix: @"inverse"]) { [q setStalenessInterval: 0]; TRY("a.one=d", ([a setValue: d forKey: @"one"], @"done")); STATE; TRY("d.one=b", ([d setValue: b forKey: @"one"], @"done")); }
    if ([m hasPrefix: @"kvo"]) TRY("observe", ([b addObserver: psc forKeyPath: @"t" options: NSKeyValueObservingOptionNew context: NULL], @"done"));
    if ([m hasPrefix: @"desc"]) TRY("description", ([[b description] rangeOfString: @"fault"].length ? @"says fault" : @"no fault"));
    STATE; TRY("b.t", [b valueForKey: @"t"]); STATE;
    BOOL ok = NO; err = nil; @try { ok = [q save: &err]; } @catch (NSException *x) { P("save exc", @"%@", [x name]); }
    P("save", @"%d %@ %ld", ok, [err domain], (long) [err code]); STATE;
} return 0; }
