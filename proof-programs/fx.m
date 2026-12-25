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
    if ([m isEqual: @"expr"]) {
        NSFetchRequest *f = [NSFetchRequest fetchRequestWithEntityName: @"Item"]; f.predicate = [NSPredicate predicateWithFormat: @"n > 1"]; f.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey: @"n" ascending: YES]];
        NSExpression *fe = [NSExpression expressionForConstantValue: f], *ce = [NSExpression expressionForConstantValue: c];
        for (int k = 0; k < 2; k++) {
            NSFetchRequestExpression *x = (id) [NSFetchRequestExpression expressionForFetch: fe context: ce countOnly: k];
            P("class", @"%d type=%lu countOnly=%d", [x isKindOfClass: [NSFetchRequestExpression class]], (unsigned long) [x expressionType], [x isCountOnlyRequest]);
            P("parts", @"%d %d", [x requestExpression] == fe, [x contextExpression] == ce); TRY("description", [x description]);
            TRY("value nil", cls([x expressionValueWithObject: nil context: nil])); TRY("value object", cls([x expressionValueWithObject: a context: [NSMutableDictionary dictionary]]));
            TRY("copy equal", ([NSString stringWithFormat: @"%d %d", [x isEqual: [[x copy] autorelease]], [x isEqual: [NSFetchRequestExpression expressionForFetch: fe context: ce countOnly: k]]]));
            TRY("archive", ([NSString stringWithFormat: @"%lu", [[NSKeyedArchiver archivedDataWithRootObject: x requiringSecureCoding: NO error: NULL] length]]));
            TRY("function", @"-"); TRY("operand", [x operand]); TRY("keyPath", [x keyPath]);
            NSFetchRequest *q = [NSFetchRequest fetchRequestWithEntityName: @"Item"]; q.sortDescriptors = f.sortDescriptors;
            q.predicate = k ? [NSComparisonPredicate predicateWithLeftExpression: [NSExpression expressionForKeyPath: @"n"] rightExpression: x modifier: 0 type: NSEqualToPredicateOperatorType options: 0] : [NSComparisonPredicate predicateWithLeftExpression: [NSExpression expressionForEvaluatedObject] rightExpression: x modifier: 0 type: NSInPredicateOperatorType options: 0];
            TRY("predicate", [q.predicate predicateFormat]); TRY("in memory", ([[[@[a, b, d] filteredArrayUsingPredicate: q.predicate] valueForKey: @"t"] componentsJoinedByString: @","]));
            TRY("fetch", [[[c executeFetchRequest: q error: &err] valueForKey: @"t"] componentsJoinedByString: @","]);
        }
        TRY("not a request", cls([[NSFetchRequestExpression expressionForFetch: [NSExpression expressionForConstantValue: @"x"] context: ce countOnly: NO] expressionValueWithObject: nil context: nil]));
        TRY("nil context", cls([[NSFetchRequestExpression expressionForFetch: fe context: [NSExpression expressionForConstantValue: nil] countOnly: NO] expressionValueWithObject: nil context: nil]));
        f.predicate = [NSPredicate predicateWithFormat: @"nosuch = 1"];
        TRY("bad request", cls([[NSFetchRequestExpression expressionForFetch: fe context: ce countOnly: NO] expressionValueWithObject: nil context: nil]));
        return 0;
    }
    // the row of b goes away under another context
    P("default flag", @"%d", [c shouldDeleteInaccessibleFaults]); if ([m isEqual: @"off"]) c.shouldDeleteInaccessibleFaults = NO; if ([m isEqual: @"no"]) answer = 0; if ([m isEqual: @"offyes"]) { c.shouldDeleteInaccessibleFaults = NO; answer = 1; }
    [c refreshObject: b mergeChanges: NO]; [c refreshObject: a mergeChanges: NO];
    Ctx *o = ctx(); [o deleteObject: [o objectWithID: [b objectID]]]; [o save: &err];
    [c setStalenessInterval: 0]; if ([m isEqual: @"rel"]) { TRY("a.one", [[a valueForKey: @"one"] isFault] ? @"fault" : @"nil or object"); }
    if ([m isEqual: @"set"]) TRY("set b.t", ([b setValue: @"x" forKey: @"t"], @"set"));
    TRY("b.many", ([NSString stringWithFormat: @"%lu", [[b valueForKey: @"many"] count]])); TRY("b.t", [b valueForKey: @"t"]); TRY("b.n", [b valueForKey: @"n"]);
    P("b", @"fault=%d deleted=%d ctx=%d has=%d changes=%d asked=%d ctxDeleted=%lu", [b isFault], [b isDeleted], [b managedObjectContext] != nil, [b hasChanges], [c hasChanges], asked, [[c deletedObjects] count]);
    TRY("willAccess", ([b willAccessValueForKey: nil], @"returned")); TRY("existing", ([c existingObjectWithID: [b objectID] error: &err] ? @"object" : [NSString stringWithFormat: @"nil %ld", (long) [err code]]));
    BOOL ok = NO; err = nil; @try { ok = [c save: &err]; } @catch (NSException *q) { P("save exc", @"%@", [q name]); }
    P("save", @"%d %@ %ld registered=%d ctx=%d asked=%d", ok, [err domain], (long) [err code], [c objectRegisteredForID: [b objectID]] != nil, [b managedObjectContext] != nil, asked);
} return 0; }
