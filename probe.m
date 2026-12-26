#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdio.h>

static NSURL *url;
static NSManagedObjectModel *model;

static NSRelationshipDescription *rel(NSString *name, NSEntityDescription *dest, BOOL many) {
    NSRelationshipDescription *r = [[NSRelationshipDescription alloc] init];
    r.name = name; r.destinationEntity = dest; r.maxCount = many ? 0 : 1; r.optional = YES;
    r.deleteRule = NSNullifyDeleteRule;
    return r;
}
static void inv(NSRelationshipDescription *a, NSRelationshipDescription *b) { a.inverseRelationship = b; b.inverseRelationship = a; }
static NSAttributeDescription *str(NSString *name) {
    NSAttributeDescription *a = [[NSAttributeDescription alloc] init];
    a.name = name; a.attributeType = NSStringAttributeType; a.optional = YES;
    return a;
}
static void makeModel(void) {
    NSEntityDescription *f = [[NSEntityDescription alloc] init], *n = [[NSEntityDescription alloc] init], *t = [[NSEntityDescription alloc] init];
    f.name = @"Folder"; n.name = @"Note"; t.name = @"Tag";
    NSRelationshipDescription *notes = rel(@"notes", n, YES), *folder = rel(@"folder", f, NO);
    NSRelationshipDescription *cover = rel(@"cover", n, NO), *coverOf = rel(@"coverOf", f, NO);
    NSRelationshipDescription *tags = rel(@"tags", t, YES), *tagged = rel(@"notes", n, YES);
    NSRelationshipDescription *pin = rel(@"pin", n, NO), *bag = rel(@"bag", n, YES);
    inv(notes, folder); inv(cover, coverOf); inv(tags, tagged);
    f.properties = @[str(@"name"), notes, cover, pin, bag];
    n.properties = @[str(@"title"), folder, coverOf, tags];
    t.properties = @[str(@"label"), tagged];
    model = [[NSManagedObjectModel alloc] init];
    model.entities = @[f, n, t];
}
static NSManagedObjectContext *ctx(void) {
    NSPersistentStoreCoordinator *c = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
    NSError *e = nil;
    if (![c addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:url options:nil error:&e]) { printf("open %s\n", e.description.UTF8String); exit(1); }
    NSManagedObjectContext *m = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
    m.persistentStoreCoordinator = c;
    return m;
}
static NSManagedObject *ins(NSManagedObjectContext *c, NSString *e) { return [NSEntityDescription insertNewObjectForEntityForName:e inManagedObjectContext:c]; }
static NSManagedObject *get(NSManagedObjectContext *c, NSString *entity, NSString *key, NSString *value, NSArray *prefetch, BOOL faults) {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:entity];
    r.predicate = [NSPredicate predicateWithFormat:@"%K == %@", key, value];
    r.relationshipKeyPathsForPrefetching = prefetch;
    r.returnsObjectsAsFaults = faults;
    return [[c executeFetchRequest:r error:NULL] firstObject];
}
static void show(const char *label, NSManagedObject *o) {
    printf("%-44s fault=%d", label, o.isFault);
    NSArray *keys = [o.entity.name isEqual:@"Folder"] ? @[@"notes", @"cover", @"pin", @"bag"] : @[@"folder", @"coverOf", @"tags"];
    for (NSString *k in keys) {
        @try { printf(" %s=%d", k.UTF8String, [o hasFaultForRelationshipNamed:k]); }
        @catch (NSException *e) { printf(" %s=!%s", k.UTF8String, e.name.UTF8String); }
    }
    printf(" | after fault=%d\n", o.isFault);
}
static void key(NSManagedObject *o, NSString *k) {
    @try { BOOL r = [o hasFaultForRelationshipNamed:k]; printf("key %s -> %d fault=%d\n", k.UTF8String ?: "(nil)", r, o.isFault); }
    @catch (NSException *e) { printf("key %s raises %s: %s\n", k.UTF8String ?: "(nil)", e.name.UTF8String, e.reason.UTF8String); }
}
#define F(c) get(c, @"Folder", @"name", @"full", nil, YES)
#define E(c) get(c, @"Folder", @"name", @"empty", nil, YES)
#define N(c) get(c, @"Note", @"title", @"a", nil, YES)
#define B(c) get(c, @"Note", @"title", @"lone", nil, YES)

int main(void) {
    @autoreleasepool {
        url = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"rf-%d.sqlite", getpid()]]];
        makeModel();
        NSManagedObjectContext *c = ctx();
        NSManagedObject *f = ins(c, @"Folder"), *e = ins(c, @"Folder"), *a = ins(c, @"Note"), *lone = ins(c, @"Note"), *t = ins(c, @"Tag");
        [f setValue:@"full" forKey:@"name"]; [e setValue:@"empty" forKey:@"name"];
        [a setValue:@"a" forKey:@"title"]; [lone setValue:@"lone" forKey:@"title"]; [t setValue:@"t" forKey:@"label"];
        [a setValue:f forKey:@"folder"]; [a setValue:f forKey:@"coverOf"]; [f setValue:a forKey:@"pin"];
        [f setValue:[NSSet setWithObject:a] forKey:@"bag"];
        [a setValue:[NSSet setWithObject:t] forKey:@"tags"];
        show("inserted full folder", f); show("inserted empty folder", e); show("inserted note", a);
        NSError *err = nil;
        if (![c save:&err]) printf("save %s\n", err.description.UTF8String);
        show("saved full folder", f); show("saved empty folder", e); show("saved note", a); show("saved lone note", lone);
        [c refreshObject:f mergeChanges:NO]; show("saver: refresh NO", f);
        [c refreshObject:a mergeChanges:YES]; show("saver: refresh YES", a);

        c = ctx();
        show("fetched full", F(c)); show("fetched empty", E(c)); show("fetched note", N(c)); show("fetched lone", B(c));
        c = ctx(); f = F(c); [f valueForKey:@"name"]; show("after attribute", f);
        a = N(c); [a valueForKey:@"title"]; show("note after attribute", a);
        for (NSString *k in @[@"notes", @"cover", @"pin", @"bag"]) {
            c = ctx(); f = F(c); id v = [f valueForKey:k];
            show([[NSString stringWithFormat:@"full: got %@", k] UTF8String], f);
            if ([v isKindOfClass:[NSSet class]]) (void)[v count]; else (void)[v valueForKey:@"title"];
            show([[NSString stringWithFormat:@"full: used %@", k] UTF8String], f);
            c = ctx(); e = E(c); (void)[e valueForKey:k]; show([[NSString stringWithFormat:@"empty: got %@", k] UTF8String], e);
        }
        for (NSString *k in @[@"folder", @"coverOf", @"tags"]) {
            c = ctx(); a = N(c); (void)[a valueForKey:k]; show([[NSString stringWithFormat:@"note: got %@", k] UTF8String], a);
            c = ctx(); a = B(c); (void)[a valueForKey:k]; show([[NSString stringWithFormat:@"lone: got %@", k] UTF8String], a);
        }
        c = ctx(); f = F(c); a = N(c); (void)[a valueForKeyPath:@"folder.name"]; show("folder seen from note.folder", f);
        (void)[[f valueForKey:@"notes"] count]; show("note after folder.notes used", a);
        c = ctx(); f = F(c); (void)[f primitiveValueForKey:@"notes"]; (void)[f primitiveValueForKey:@"pin"]; show("primitiveValueForKey notes,pin", f);
        c = ctx(); f = F(c); (void)[f objectIDsForRelationshipNamed:@"notes"]; (void)[f objectIDsForRelationshipNamed:@"pin"]; show("objectIDsForRelationshipNamed notes,pin", f);
        c = ctx(); f = F(c); (void)[f committedValuesForKeys:@[@"notes", @"pin"]]; show("committedValuesForKeys notes,pin", f);
        c = ctx(); f = F(c); (void)[f committedValuesForKeys:nil]; show("committedValuesForKeys nil", f);
        c = ctx(); f = F(c); [f willAccessValueForKey:nil]; show("willAccessValueForKey nil", f);

        c = ctx(); f = F(c); for (NSString *k in @[@"notes", @"cover", @"pin", @"bag"]) (void)[f valueForKey:k]; show("all got", f);
        [c refreshObject:f mergeChanges:YES]; show("all got, refresh YES", f);
        [f valueForKey:@"name"]; show("  then attribute", f);
        for (NSString *k in @[@"notes", @"cover", @"pin", @"bag"]) (void)[f valueForKey:k];
        [c refreshObject:f mergeChanges:NO]; show("all got, refresh NO", f);
        [f valueForKey:@"name"]; show("  then attribute", f);
        c = ctx(); f = F(c); [c refreshObject:f mergeChanges:YES]; show("untouched refresh YES", f);
        c = ctx(); f = F(c); [f valueForKey:@"name"]; [f setValue:@"x" forKey:@"name"]; [c save:NULL]; show("attr change saved", f);
        [f setValue:@"full" forKey:@"name"]; [c save:NULL];
        c = ctx(); f = F(c); [f setValue:[f valueForKey:@"pin"] forKey:@"pin"]; show("pin set to same", f);
        c = ctx(); f = F(c); [f setValue:nil forKey:@"pin"]; [f setValue:[NSSet set] forKey:@"bag"]; show("pin,bag set unread", f);
        [c rollback]; show("  rolled back", f);
        c = ctx(); f = F(c); NSManagedObject *nn = ins(c, @"Note"); [nn setValue:f forKey:@"folder"]; show("folder after new note.folder=", f);

        c = ctx(); f = get(c, @"Folder", @"name", @"full", @[@"notes", @"cover", @"pin", @"bag"], YES); show("prefetch, faults", f);
        c = ctx(); f = get(c, @"Folder", @"name", @"full", @[@"notes", @"cover", @"pin", @"bag"], NO); show("prefetch, no faults", f);
        c = ctx(); f = get(c, @"Folder", @"name", @"full", nil, NO); show("no faults, no prefetch", f);
        c = ctx(); a = get(c, @"Note", @"title", @"a", @[@"folder", @"tags", @"coverOf"], NO); show("note prefetch, no faults", a);

        c = ctx(); NSManagedObjectID *oid = F(c).objectID; c = ctx(); f = [c objectWithID:oid]; show("objectWithID", f);
        NSManagedObjectContext *parent = ctx();
        NSManagedObjectContext *child = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
        child.parentContext = parent;
        f = F(child); show("child fetched", f); (void)[f valueForKey:@"notes"]; show("child got notes", f);
        c = ctx(); f = F(c); (void)[f valueForKey:@"notes"]; [c reset]; show("after reset", f);
        c = ctx(); f = [[NSManagedObject alloc] initWithEntity:model.entitiesByName[@"Folder"] insertIntoManagedObjectContext:nil]; show("no context", f);
        f = F(c); key(f, @"name"); key(f, @"nope"); key(f, @""); key(f, nil);
        (void)[f valueForKey:@"name"]; key(f, @"name"); key(f, @"nope");
    }
    return 0;
}
