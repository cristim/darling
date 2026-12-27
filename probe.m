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
    for (NSString *type in @[ NSSQLiteStoreType ]) { @autoreleasepool {
        storeType = type;
        const char *ops[] = { "setName", "setRelNil", "setRelObj", "setPrimitive", "committedNil", "committedKey", "willAccess", "setNameTwice", "kvcRelThenName", "awake" };
        for (int how = 0; how < 3; how++) for (int i = 0; i < 9; i++) for (int par = 0; par < 2; par++) { @autoreleasepool {
            NSPersistentStoreCoordinator *c = store();
            NSManagedObject *o = nil;
            NSString *rel = par ? @"kids" : @"owner";
            NSManagedObjectContext *keep = nil;
            __weak NSManagedObjectContext *weak = nil;
            @autoreleasepool {
                NSManagedObjectContext *x = context(c);
                weak = x;
                o = one(x, par ? @"Par" : @"Kid", NO);
                if (how == 1) { [x reset]; keep = x; }
                if (how == 2) { [x deleteObject:o]; [x save:NULL]; keep = x; }
            }
            spin();
            char tag[60]; snprintf(tag, sizeof tag, "%s.%s.%s", how == 0 ? "gone" : how == 1 ? "reset" : "savedDelete", ops[i], par ? "many" : "one");
            if (how == 0 && weak) P("%s STILLALIVE", tag);
            attempt(tag, "op", ^id {
                switch (i) {
                case 0: [o setValue:@"set" forKey:@"name"]; break;
                case 1: [o setValue:(par ? [NSSet set] : nil) forKey:rel]; break;
                case 2: [o setValue:(par ? [NSSet set] : nil) forKey:rel]; [o setValue:@"set" forKey:@"name"]; break;
                case 3: [o setPrimitiveValue:@"set" forKey:@"name"]; break;
                case 4: return [o committedValuesForKeys:nil][@"name"];
                case 5: return [o committedValuesForKeys:@[ @"name" ]][@"name"];
                case 6: [o willAccessValueForKey:nil]; break;
                case 7: [o willAccessValueForKey:@"name"]; [o setValue:@"set" forKey:@"name"]; break;
                case 8: [o valueForKey:rel]; [o setValue:@"set" forKey:@"name"]; break;
                }
                return [o valueForKey:@"name"];
            });
            P("%s fault=%d", tag, o.isFault);
            keep = nil;
        } }
    } }
    P("END");
    return 0;
}
