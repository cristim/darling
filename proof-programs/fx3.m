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
    BOOL off = [m hasSuffix: @"off"]; Ctx *q = c; NSManagedObjectID *bid = [b objectID]; Ctx *o = ctx();
    #define GONE do { [o deleteObject: [o objectWithID: bid]]; P("other save", @"%d", [o save: &err]); } while (0)
    #define STATE P("b", @"fault=%d deleted=%d ctx=%d has=%d asked=%d ctxDeleted=%lu upd=%lu reg=%d", [b isFault], [b isDeleted], [b managedObjectContext] != nil, [q hasChanges], asked, [[q deletedObjects] count], [[q updatedObjects] count], [q objectRegisteredForID: bid] != nil)
    #define SAVE(x) do { BOOL ok = NO; err = nil; @try { ok = [x save: &err]; } @catch (NSException *y) { P("save exc", @"%@", [y name]); } P("save", @"%d %@ %ld", ok, [err domain], (long) [err code]); } while (0)
    c.shouldDeleteInaccessibleFaults = !off; [c refreshObject: b mergeChanges: NO];
    if ([m hasPrefix: @"store"]) { NSPersistentStore *st = [[psc persistentStores] lastObject]; P("remove store", @"%d", [psc removePersistentStore: st error: &err]); STATE; TRY("b.t", [b valueForKey: @"t"]); STATE; SAVE(q); return 0; }
    if ([m hasPrefix: @"reset"]) { [b retain]; [c reset]; STATE; GONE; TRY("b.t", [b valueForKey: @"t"]); STATE; SAVE(q); SAVE(q); return 0; }
    if ([m hasPrefix: @"resetrow"]) return 0;
    if ([m hasPrefix: @"parent"]) {
        [b setValue: @"x" forKey: @"t"]; q = [[Ctx alloc] initWithConcurrencyType: NSMainQueueConcurrencyType]; [q setParentContext: c]; q.shouldDeleteInaccessibleFaults = !off;
        NSManagedObject *pb = b; b = [q objectWithID: bid]; GONE; TRY("child b.t", [b valueForKey: @"t"]); TRY("child b.n", [b valueForKey: @"n"]); STATE; SAVE(q); P("parent", @"t=%@ deleted=%d upd=%lu", [pb valueForKey: @"t"], [pb isDeleted], [[c updatedObjects] count]); SAVE(c); return 0; }
    if ([m hasPrefix: @"observer"]) {
        [[NSNotificationCenter defaultCenter] addObserverForName: [m hasPrefix: @"observermerge"] ? NSManagedObjectContextObjectsDidChangeNotification : NSManagedObjectContextDidSaveNotification object: c queue: nil usingBlock: ^(NSNotification *z) { TRY("in observer", [b valueForKey: @"t"]); P("observer", @"fault=%d", [b isFault]); }];
        if ([m hasPrefix: @"observermerge"]) { [[NSNotificationCenter defaultCenter] addObserverForName: NSManagedObjectContextDidSaveNotification object: o queue: nil usingBlock: ^(NSNotification *z) { [c mergeChangesFromContextDidSaveNotification: z]; }]; [[o objectWithID: [d objectID]] setValue: @"d2" forKey: @"t"]; P("other", @"%d", [o save: &err]); [[NSNotificationCenter defaultCenter] removeObserver: o]; o = ctx(); }
        else { [d setValue: @"d3" forKey: @"t"]; SAVE(c); }
        STATE; GONE; TRY("b.t", [b valueForKey: @"t"]); STATE; SAVE(q); return 0; }
    if ([m hasPrefix: @"rollback"] || [m hasPrefix: @"undo"] || [m hasPrefix: @"refr"]) {
        c.undoManager = [[NSUndoManager alloc] init]; c.undoManager.groupsByEvent = NO; [c processPendingChanges]; GONE; [c.undoManager beginUndoGrouping];
        if ([m hasPrefix: @"undodel"]) [c deleteObject: b]; else TRY("b.t", [b valueForKey: @"t"]); [c processPendingChanges]; [c.undoManager endUndoGrouping]; STATE; P("canUndo", @"%d", [c.undoManager canUndo]);
        if ([m hasPrefix: @"rollback"]) [c rollback]; else if ([m hasPrefix: @"refr"]) [c refreshObject: b mergeChanges: NO]; else TRY("undo", ([c undo], @"done")); STATE;
        TRY("existing", ([c existingObjectWithID: bid error: &err] ? @"object" : [NSString stringWithFormat: @"nil %ld", (long) [err code]]));
        TRY("fetch", ([NSString stringWithFormat: @"%lu", [[c executeFetchRequest: [NSFetchRequest fetchRequestWithEntityName: @"Item"] error: &err] count]])); STATE;
        TRY("b.t", [b valueForKey: @"t"]); STATE; SAVE(c); STATE; TRY("rows", ([NSString stringWithFormat: @"%lu", [[ctx() executeFetchRequest: [NSFetchRequest fetchRequestWithEntityName: @"Item"] error: &err] count]])); return 0; }
    if ([m hasPrefix: @"both"]) { [c refreshAllObjects]; NSManagedObject *x = add(c, @"x", 9); [x setValue: b forKey: @"one"]; [c save: &err]; [c refreshAllObjects]; GONE; TRY("a.one=d", ([a setValue: d forKey: @"one"], @"done")); STATE; TRY("b.many", ([NSString stringWithFormat: @"%lu", [[b valueForKey: @"many"] count]])); TRY("x.one", [x valueForKey: @"one"] ? @"object" : @"nil"); SAVE(c); return 0; }
} return 0; }
