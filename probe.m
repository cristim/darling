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

int main(void) {
    for (NSString *type in @[ NSSQLiteStoreType, NSInMemoryStoreType ]) { @autoreleasepool {
        storeType = type;
        P("== %s", [type isEqual:NSSQLiteStoreType] ? "sqlite" : "memory");
        const char *cases[] = { "realized", "fault", "new", "dirty", "deleted", "relFired", "savedNew", "heldBoth" };
        for (int i = 0; i < 8; i++) for (int par = 0; par < 2; par++) { @autoreleasepool {
            NSPersistentStoreCoordinator *c = store();
            NSManagedObject *o = nil, *other = nil;
            __weak NSManagedObjectContext *weak = nil;
            NSString *entity = par ? @"Par" : @"Kid", *rel = par ? @"kids" : @"owner";
            @autoreleasepool {
                NSManagedObjectContext *x = context(c);
                weak = x;
                if (i == 2 || i == 6) {
                    o = [NSEntityDescription insertNewObjectForEntityForName:entity inManagedObjectContext:x];
                    [o setValue:@"new" forKey:@"name"];
                    if (i == 6) [x save:NULL];
                } else {
                    o = one(x, entity, i == 1 || i == 3 || i == 4);
                    if (i == 3) [o setValue:@"new" forKey:@"name"];
                    if (i == 4) [x deleteObject:o];
                    if (i == 0 || i == 5 || i == 7) [o valueForKey:@"name"];
                    if (i == 5 || i == 7) { id v = [o valueForKey:rel]; if (par) v = [v anyObject]; [v valueForKey:@"name"]; if (i == 7) other = v; }
                }
            }
            char tag[40]; snprintf(tag, sizeof tag, "%s.%s", cases[i], par ? "many" : "one");
            P("%s ctxAlive=%d", tag, weak != nil);
            spin();
            P("%s ctxAliveAfterRunLoop=%d", tag, weak != nil);
            after(tag, o, rel);
            if (other) { state("heldBoth.other", other); attempt("heldBoth.other", "valueForKey", ^id { return [other valueForKey:@"name"]; }); }
            o = nil; other = nil;
            P("%s released", tag);
        } }
        /* does the context hold its objects */
        const char *held[] = { "clean", "dirty", "new", "deleted", "retainsRegistered", "savedChange" };
        for (int i = 0; i < 6; i++) { @autoreleasepool {
            NSPersistentStoreCoordinator *c = store();
            NSManagedObjectContext *x = context(c);
            x.retainsRegisteredObjects = i == 4;
            __weak NSManagedObject *w = nil;
            @autoreleasepool {
                NSManagedObject *o = i == 2 ? [NSEntityDescription insertNewObjectForEntityForName:@"Kid" inManagedObjectContext:x] : one(x, @"Kid", NO);
                [o valueForKey:@"name"];
                if (i == 1 || i == 5) [o setValue:@"new" forKey:@"name"];
                if (i == 3) [x deleteObject:o];
                if (i == 5) [x save:NULL];
                w = o;
            }
            spin();
            P("held.%s objectAlive=%d registered=%lu", held[i], w != nil, (unsigned long)x.registeredObjects.count);
        } }
        /* child context goes before its parent */
        for (int i = 0; i < 3; i++) { @autoreleasepool {
            NSPersistentStoreCoordinator *c = store();
            NSManagedObjectContext *parent = context(c);
            NSManagedObject *o = nil;
            __weak NSManagedObjectContext *weak = nil;
            @autoreleasepool {
                NSManagedObjectContext *child = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
                child.parentContext = parent; weak = child;
                if (i == 2) { o = [NSEntityDescription insertNewObjectForEntityForName:@"Kid" inManagedObjectContext:child]; [o setValue:@"new" forKey:@"name"]; }
                else { o = one(child, @"Kid", i == 1); if (i == 0) [o valueForKey:@"name"]; }
            }
            spin();
            const char *tag = i == 0 ? "child.realized" : i == 1 ? "child.fault" : "child.new";
            P("%s ctxAlive=%d parentRegistered=%lu", tag, weak != nil, (unsigned long)parent.registeredObjects.count);
            after(tag, o, @"owner");
        } }
        /* context freed on another thread */
        for (int i = 0; i < 2; i++) { @autoreleasepool {
            NSPersistentStoreCoordinator *c = store();
            NSManagedObject *o = nil;
            __weak NSManagedObjectContext *weak = nil;
            __block NSManagedObjectContext *x = nil;
            @autoreleasepool {
                x = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
                x.persistentStoreCoordinator = c; weak = x;
                __block NSManagedObject *got = nil;
                [x performBlockAndWait:^{ got = one(x, @"Kid", i == 1); if (i == 0) [got valueForKey:@"name"]; }];
                o = got; got = nil;
            }
            dispatch_semaphore_t done = dispatch_semaphore_create(0);
            dispatch_async(dispatch_get_global_queue(0, 0), ^{ @autoreleasepool { x = nil; } dispatch_semaphore_signal(done); });
            dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER);
            spin();
            const char *tag = i == 0 ? "thread.realized" : "thread.fault";
            P("%s ctxAlive=%d", tag, weak != nil);
            after(tag, o, @"owner");
        } }
    } }
    P("END");
    return 0;
}
