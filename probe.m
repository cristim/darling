#import <CoreData/CoreData.h>
#include <stdio.h>
#define P(...) do { printf("P " __VA_ARGS__); printf("\n"); fflush(stdout); } while (0)

static NSAttributeDescription *str(NSString *n) {
    NSAttributeDescription *a = [NSAttributeDescription new];
    a.name = n; a.attributeType = NSStringAttributeType; a.optional = YES; return a;
}
static NSManagedObjectModel *model(void) {
    NSEntityDescription *p = [NSEntityDescription new], *k = [NSEntityDescription new];
    p.name = @"Par"; k.name = @"Kid";
    NSRelationshipDescription *kids = [NSRelationshipDescription new], *owner = [NSRelationshipDescription new];
    kids.name = @"kids"; kids.destinationEntity = k; kids.optional = YES; kids.maxCount = 0;
    owner.name = @"owner"; owner.destinationEntity = p; owner.optional = YES; owner.maxCount = 1;
    kids.inverseRelationship = owner; owner.inverseRelationship = kids;
    p.properties = @[ str(@"name"), kids ]; k.properties = @[ str(@"name"), owner ];
    NSManagedObjectModel *m = [NSManagedObjectModel new]; m.entities = @[ p, k ]; return m;
}
static NSString *storeType;
static int serial;
static NSPersistentStoreCoordinator *store(void) {
    NSPersistentStoreCoordinator *c = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model()];
    NSURL *u = [storeType isEqual:NSInMemoryStoreType] ? nil : [NSURL fileURLWithPath:[NSTemporaryDirectory()
        stringByAppendingPathComponent:[NSString stringWithFormat:@"g%d-%d", getpid(), serial++]]];
    NSError *e = nil;
    if (![c addPersistentStoreWithType:storeType configuration:nil URL:u options:nil error:&e]) { P("nostore %ld", (long)e.code); exit(1); }
    @autoreleasepool {
        NSManagedObjectContext *x = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
        x.persistentStoreCoordinator = c;
        NSManagedObject *par = [NSEntityDescription insertNewObjectForEntityForName:@"Par" inManagedObjectContext:x];
        [par setValue:@"par" forKey:@"name"];
        NSManagedObject *kid = [NSEntityDescription insertNewObjectForEntityForName:@"Kid" inManagedObjectContext:x];
        [kid setValue:@"kid" forKey:@"name"]; [kid setValue:par forKey:@"owner"];
        if (![x save:&e]) { P("nosave %ld", (long)e.code); exit(1); }
    }
    return c;
}
static NSManagedObjectContext *context(NSPersistentStoreCoordinator *c) {
    NSManagedObjectContext *x = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
    x.persistentStoreCoordinator = c; return x;
}
static NSManagedObject *one(NSManagedObjectContext *x, NSString *entity, BOOL faults) {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:entity];
    r.returnsObjectsAsFaults = faults;
    return [x executeFetchRequest:r error:NULL].firstObject;
}
static const char *describe(id v) {
    if (v == nil) return "nil";
    if ([v isKindOfClass:[NSString class]]) {
        if ([v isEqual:@"par"]) return "eq-par";
        if ([v isEqual:@"kid"]) return "eq-kid";
        if ([v isEqual:@"new"]) return "eq-new";
        if ([v isEqual:@"set"]) return "eq-set";
        return "other-string";
    }
    if ([v isKindOfClass:[NSManagedObject class]]) return "object";
    if ([v isKindOfClass:[NSSet class]]) { static char b[32]; snprintf(b, sizeof b, "set%lu", (unsigned long)[v count]); return b; }
    return "other";
}
static void attempt(const char *tag, const char *what, id (^block)(void)) {
    @try { @autoreleasepool { id v = block(); P("%s %s -> %s", tag, what, describe(v)); } }
    @catch (NSException *e) {
        P("%s %s -> raise inaccessible=%d invalidArg=%d", tag, what,
          [e.name isEqual:NSObjectInaccessibleException], [e.name isEqual:NSInvalidArgumentException]);
    }
}
static void state(const char *tag, NSManagedObject *o) {
    P("%s moc=%s fault=%d changes=%d ins=%d upd=%d del=%d tmpID=%d", tag, o.managedObjectContext ? "set" : "nil",
      o.isFault, o.hasChanges, o.isInserted, o.isUpdated, o.isDeleted, o.objectID.isTemporaryID);
}
static void after(const char *tag, NSManagedObject *o, NSString *rel) {
    state(tag, o);
    attempt(tag, "valueForKey", ^id { return [o valueForKey:@"name"]; });
    attempt(tag, "property", ^id { return [o performSelector:NSSelectorFromString(@"name")]; });
    attempt(tag, "primitive", ^id { return [o primitiveValueForKey:@"name"]; });
    attempt(tag, "rel", ^id { return [o valueForKey:rel]; });
    attempt(tag, "relName", ^id { id v = [o valueForKey:rel]; if ([v isKindOfClass:[NSSet class]]) v = [v anyObject]; return [v valueForKey:@"name"]; });
    attempt(tag, "committed", ^id { return [o committedValuesForKeys:@[ @"name" ]][@"name"]; });
    attempt(tag, "changed", ^id { return [o changedValues][@"name"]; });
    attempt(tag, "set", ^id { [o setValue:@"set" forKey:@"name"]; return [o valueForKey:@"name"]; });
    state(tag, o);
}
static void spin(void) { @autoreleasepool { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.2]]; } }

static void prim(const char *tag, NSManagedObject *o) {
    state(tag, o);
    attempt(tag, "primitiveMany", ^id { return [o primitiveValueForKey:@"kids"]; });
    attempt(tag, "kvcMany", ^id { return [o valueForKey:@"kids"]; });
    attempt(tag, "mutableMany", ^id { return [o mutableSetValueForKey:@"kids"].count ? @"par" : nil; });
    attempt(tag, "name", ^id { return [o valueForKey:@"name"]; });
}
int main(void) {
    for (NSString *type in @[ NSSQLiteStoreType, NSInMemoryStoreType ]) { @autoreleasepool {
        storeType = type;
        const char *cases[] = { "realized", "fault", "unsaved", "setFired" };
        for (int i = 0; i < 4; i++) { @autoreleasepool {
            NSPersistentStoreCoordinator *c = store();
            NSManagedObject *o = nil;
            __weak NSManagedObjectContext *weak = nil;
            @autoreleasepool {
                NSManagedObjectContext *x = context(c); weak = x;
                if (i == 2) o = [NSEntityDescription insertNewObjectForEntityForName:@"Par" inManagedObjectContext:x];
                else o = one(x, @"Par", i == 1);
                if (i == 3) [[o primitiveValueForKey:@"kids"] count];
            }
            spin();
            P("%s.%s alive=%d", type.length > 6 ? "s" : "m", cases[i], weak != nil);
            prim(cases[i], o);
        } }
        /* departed while the context lives */
        for (int i = 0; i < 3; i++) { @autoreleasepool {
            NSPersistentStoreCoordinator *c = store();
            NSManagedObjectContext *x = context(c);
            x.undoManager = nil;
            NSManagedObject *o = nil;
            __weak NSManagedObject *w = nil;
            const char *tag = i == 0 ? "savedDelete" : i == 1 ? "rolledBack" : "dirtySavedDelete";
            @autoreleasepool {
                o = i == 1 ? [NSEntityDescription insertNewObjectForEntityForName:@"Par" inManagedObjectContext:x] : one(x, @"Par", NO);
                if (i == 2) [o setValue:@"set" forKey:@"name"];
                if (i == 1) [x rollback]; else { [x deleteObject:o]; [x save:NULL]; }
            }
            spin();
            prim(tag, o);
            @autoreleasepool { w = o; o = nil; }
            spin();
            P("%s goneWhileContextLives=%d registered=%lu", tag, w == nil, (unsigned long)x.registeredObjects.count);
        } }
        /* made without a context, inserted, dropped, inserted elsewhere */
        for (int i = 0; i < 2; i++) { @autoreleasepool {
            NSPersistentStoreCoordinator *c = store();
            NSManagedObjectContext *b = context(c);
            NSManagedObject *o = [[NSManagedObject alloc] initWithEntity:c.managedObjectModel.entitiesByName[@"Kid"] insertIntoManagedObjectContext:nil];
            __weak NSManagedObjectContext *weak = nil;
            @autoreleasepool {
                NSManagedObjectContext *a = context(c); weak = a;
                [a insertObject:o];
                if (i == 0) [a rollback]; else { [a save:NULL]; [a deleteObject:o]; [a save:NULL]; }
                P("re%d afterDrop moc=%s", i, o.managedObjectContext == nil ? "nil" : o.managedObjectContext == a ? "a" : "other");
                @try { [b insertObject:o]; P("re%d inserted", i); } @catch (NSException *e) { P("re%d insertRaised", i); }
                P("re%d afterInsert moc=%s", i, o.managedObjectContext == b ? "b" : o.managedObjectContext == nil ? "nil" : "other");
            }
            spin();
            P("re%d aAlive=%d moc=%s", i, weak != nil, o.managedObjectContext == b ? "b" : o.managedObjectContext == nil ? "nil" : "other");
            attempt("re", "set", ^id { [o setValue:@"set" forKey:@"name"]; return [o valueForKey:@"name"]; });
            P("re%d save=%d", i, [b save:NULL]);
            attempt("re", "read", ^id { return [o valueForKey:@"name"]; });
            P("re%d registeredInB=%d", i, [b.registeredObjects containsObject:o]);
        } }
    } }
    P("END");
    return 0;
}
