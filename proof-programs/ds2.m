#import <CoreData/CoreData.h>
#include <stdio.h>
#define P(l, ...) printf("VAL %s => %s\n", l, [[NSString stringWithFormat: __VA_ARGS__] UTF8String])
static NSString *mode; static NSManagedObjectContext *other; static int calls;
@interface Item : NSManagedObject
@property (copy) NSString *t;
@end
@implementation Item
@dynamic t;
- (void) didSave {
    [super didSave];
    NSManagedObjectContext *c = [self managedObjectContext];
    P("didSave", @"%@ ins=%d upd=%d del=%d has=%d fault=%d changed=%lu temp=%d ctx=%@ ctxIns=%lu ctxUpd=%lu ctxDel=%lu ctxHas=%d", [self isFault] ? @"-" : self.t,
      [self isInserted], [self isUpdated], [self isDeleted], [self hasChanges], [self isFault], [[self changedValues] count], [[self objectID] isTemporaryID],
      c ? @"yes" : @"nil", [[c insertedObjects] count], [[c updatedObjects] count], [[c deletedObjects] count], [c hasChanges]);
    if (calls++ > 6) return;
    if ([mode isEqual: @"change"] && calls == 1) self.t = @"later";
    if ([mode isEqual: @"insert"] && calls == 1) [[[NSManagedObject alloc] initWithEntity: [self entity] insertIntoManagedObjectContext: c] setValue: @"new" forKey: @"t"];
    if ([mode isEqual: @"other"] && calls == 1) {
        [[[NSManagedObject alloc] initWithEntity: [self entity] insertIntoManagedObjectContext: other] setValue: @"second" forKey: @"t"];
        NSError *e = nil; BOOL ok = [other save: &e]; P("other save", @"%d %@", ok, e);
    }
    if ([mode isEqual: @"again"] && calls == 1) { NSError *e = nil; BOOL ok = NO; self.t = @"nested"; @try { ok = [c save: &e]; } @catch (NSException *x) { P("nested exc", @"%@ %@", [x name], [x reason]); } P("nested save", @"%d %@", ok, e); }
    if ([mode isEqual: @"raise"] && calls == 1) [NSException raise: @"Mine" format: @"x"];
}
@end
static NSManagedObjectModel *model(void) {
    NSAttributeDescription *a = [NSAttributeDescription new]; a.name = @"t"; a.attributeType = NSStringAttributeType; a.optional = YES;
    NSEntityDescription *e = [NSEntityDescription new]; e.name = @"Item"; e.managedObjectClassName = @"Item"; e.properties = @[a];
    NSManagedObjectModel *m = [NSManagedObjectModel new]; m.entities = @[e]; return m;
}
static NSManagedObjectContext *ctx(NSPersistentStoreCoordinator *p, NSManagedObjectContext *parent) {
    NSManagedObjectContext *c = [[NSManagedObjectContext alloc] initWithConcurrencyType: NSMainQueueConcurrencyType];
    if (parent) c.parentContext = parent; else c.persistentStoreCoordinator = p; return c;
}
static Item *add(NSManagedObjectContext *c, NSString *t) { Item *i = [NSEntityDescription insertNewObjectForEntityForName: @"Item" inManagedObjectContext: c]; i.t = t; return i; }
static NSUInteger rows(NSPersistentStoreCoordinator *p) { return [[ctx(p, nil) executeFetchRequest: [NSFetchRequest fetchRequestWithEntityName: @"Item"] error: NULL] count]; }
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0); mode = @(argv[1]); BOOL child = argc > 2;
    NSPersistentStoreCoordinator *p = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: model()];
    NSString *f = [NSTemporaryDirectory() stringByAppendingPathComponent: [[NSUUID UUID] UUIDString]]; NSError *e = nil;
    if (![p addPersistentStoreWithType: NSSQLiteStoreType configuration: nil URL: [NSURL fileURLWithPath: f] options: nil error: &e]) { P("store", @"%@", e); return 1; }
    NSManagedObjectContext *root = ctx(p, nil), *c = child ? ctx(nil, root) : root; other = ctx(p, nil);
    [[NSNotificationCenter defaultCenter] addObserverForName: NSManagedObjectContextDidSaveNotification object: nil queue: nil usingBlock: ^(NSNotification *n) {
        NSManagedObjectContext *o = [n object];
        P("note", @"%@ ins=%lu upd=%lu del=%lu has=%d", o == c ? @"mine" : @"other", [[[n userInfo] objectForKey: NSInsertedObjectsKey] count], [[[n userInfo] objectForKey: NSUpdatedObjectsKey] count], [[[n userInfo] objectForKey: NSDeletedObjectsKey] count], [o hasChanges]); }];
    NSString *m = mode; mode = @"none"; Item *a = add(c, @"a"), *b = add(c, @"b"), *d = add(c, @"d");
    if ([m isEqual: @"none"]) P("first save", @"%d", [c save: &e]); else { [c save: &e]; }
    puts("-- second"); mode = m; calls = 0; if ([m isEqual: @"never"]) { Item *x = add(c, @"never"), *y = add(c, @"processed"); [c deleteObject: x]; [c processPendingChanges]; [c deleteObject: y]; } a.t = @"a2"; [c deleteObject: b]; if ([m isEqual: @"none"]) add(c, @"n");
    BOOL ok = NO; @try { ok = [c save: &e]; } @catch (NSException *x) { P("save exc", @"%@", [x name]); }
    P("save", @"%d %@ has=%d a.t=%@ a.upd=%d changed=%lu ctxIns=%lu ctxUpd=%lu", ok, e, [c hasChanges], a.t, [a isUpdated], [[a changedValues] count], [[c insertedObjects] count], [[c updatedObjects] count]);
    mode = @"none"; ok = [c save: &e]; P("third save", @"%d has=%d", ok, [c hasChanges]); if (child) [root save: &e];
    P("rows", @"%lu", rows(p)); (void) d;
} return 0; }
