#import <CoreData/CoreData.h>
#include <stdio.h>
#include <unistd.h>
#define R(...) do { printf("R " __VA_ARGS__); printf("\n"); fflush(stdout); } while (0)

static NSManagedObjectID *perm, *temp;
static NSURL *permURI, *tempURI;
static NSUInteger permHash, tempHash;
static __weak id wCoordinator, wStore, wContext, wObject;
static NSPersistentStore *kept;

static void report(const char *stage, NSString *type) {
    for (int t = 0; t < 2; t++) {
        NSManagedObjectID *oid = t ? temp : perm;
        NSPersistentStore *s = oid.persistentStore;
        R("%s %s %s: store=%s class=%s uriEqual=%d temp=%d entity=%d isEqual=%d hash=%d", type.UTF8String, stage, t ? "temp" : "perm",
          s ? "set" : "nil", s ? NSStringFromClass([s class]).UTF8String : "-",
          [oid.URIRepresentation isEqual:t ? tempURI : permURI], oid.isTemporaryID, [oid.entity.name isEqual:@"Item"],
          [oid isEqual:[oid copy]], oid.hash == (t ? tempHash : permHash));
    }
}

// mode 0: all goes. 1: store kept. 2: removed, coordinator alive. 3: removed and store kept.
static void run(NSString *type, int mode) {
    NSPersistentStoreCoordinator *held = nil;
    perm = temp = nil; kept = nil;
    @autoreleasepool {
        NSEntityDescription *e = [NSEntityDescription new];
        e.name = @"Item"; e.managedObjectClassName = @"NSManagedObject";
        NSManagedObjectModel *m = [NSManagedObjectModel new];
        m.entities = @[e];
        NSPersistentStoreCoordinator *c = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:m];
        NSURL *url = [type isEqual:NSInMemoryStoreType] ? nil : [NSURL fileURLWithPath:[NSString stringWithFormat:@"%@/s%d%@", NSTemporaryDirectory(), arc4random(), type]];
        NSPersistentStore *s = [c addPersistentStoreWithType:type configuration:nil URL:url options:nil error:NULL];
        NSManagedObjectContext *x = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
        x.persistentStoreCoordinator = c;
        NSManagedObject *o = [NSEntityDescription insertNewObjectForEntityForName:@"Item" inManagedObjectContext:x];
        BOOL saved = [x save:NULL];
        perm = o.objectID; permURI = perm.URIRepresentation; permHash = perm.hash;
        NSManagedObject *u = [NSEntityDescription insertNewObjectForEntityForName:@"Item" inManagedObjectContext:x];
        temp = u.objectID; tempURI = temp.URIRepresentation; tempHash = temp.hash;
        R("%s mode %d setup: store=%d saved=%d permStore=%d tempStore=%d", type.UTF8String, mode, s != nil, saved, perm.persistentStore == s, temp.persistentStore == s ? 1 : (temp.persistentStore ? 2 : 0));
        wCoordinator = c; wStore = s; wContext = x; wObject = o;
        if (mode == 1 || mode == 3) kept = s;
        if (mode >= 2) { [x reset]; R("remove=%d", [c removePersistentStore:s error:NULL]); held = c; }
    }
    for (int i = 0; i < 40 && (wContext || (mode < 2 && wCoordinator)); i++) @autoreleasepool { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.05]]; }
    @autoreleasepool {
        R("%s mode %d gone: context=%d object=%d coordinator=%d store=%d", type.UTF8String, mode, !wContext, !wObject, !wCoordinator, !wStore);
        report(mode == 0 ? "allgone" : mode == 1 ? "storekept" : mode == 2 ? "removed" : "removedkept", type);
        if (kept) R("%s mode %d keptStoreCoordinator=%s", type.UTF8String, mode, kept.persistentStoreCoordinator ? "set" : "nil");
    }
    (void) held;
}

int main(void) {
    @autoreleasepool {
        for (NSString *type in @[NSSQLiteStoreType, NSInMemoryStoreType, NSXMLStoreType])
            for (int mode = 0; mode < 4; mode++) run(type, mode);
        R("done");
    }
    return 0;
}
