// CFLAGS: -framework Foundation -framework CoreData -lsqlite3
// What a resolved merge conflict leaves behind, in the store and in the saving context.
#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdio.h>
#include <unistd.h>

// to lock the store's file from outside
extern int sqlite3_open(const char *path, void **database);
extern int sqlite3_exec(void *database, const char *sql, void *callback, void *context, char **message);
extern int sqlite3_close(void *database);

static int failures;
#define CHECK(condition) do { \
    if (!(condition)) { \
        printf("FAIL line %d: %s\n", __LINE__, #condition); \
        failures++; \
    } \
} while (0)

static NSPersistentStoreCoordinator *coordinator;
static NSURL *storeURL;

static NSAttributeDescription *string(NSString *name) {
    NSAttributeDescription *attribute = [[[NSAttributeDescription alloc] init] autorelease];
    [attribute setName:name];
    [attribute setAttributeType:NSStringAttributeType];
    [attribute setOptional:YES];
    return attribute;
}

static void openStore(int number) {
    NSEntityDescription *folder = [[[NSEntityDescription alloc] init] autorelease];
    [folder setName:@"Folder"];
    [folder setManagedObjectClassName:@"NSManagedObject"];
    NSEntityDescription *note = [[[NSEntityDescription alloc] init] autorelease];
    [note setName:@"Note"];
    [note setManagedObjectClassName:@"NSManagedObject"];
    NSRelationshipDescription *items = [[[NSRelationshipDescription alloc] init] autorelease];
    NSRelationshipDescription *owner = [[[NSRelationshipDescription alloc] init] autorelease];
    [items setName:@"items"];
    [items setDestinationEntity:note];
    [items setInverseRelationship:owner];
    [items setDeleteRule:NSNullifyDeleteRule];
    [items setOptional:YES];
    [owner setName:@"owner"];
    [owner setDestinationEntity:folder];
    [owner setInverseRelationship:items];
    [owner setMaxCount:1];
    [owner setOptional:YES];
    [folder setProperties:[NSArray arrayWithObjects:string(@"name"), items, nil]];
    [note setProperties:[NSArray arrayWithObjects:string(@"name"), string(@"note"), owner, nil]];
    NSManagedObjectModel *model = [[[NSManagedObjectModel alloc] init] autorelease];
    [model setEntities:[NSArray arrayWithObjects:folder, note, nil]];
    storeURL = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:
            [NSString stringWithFormat:@"coredata-mr-%d-%d.sqlite", (int)getpid(), number]]];
    [[NSFileManager defaultManager] removeItemAtURL:storeURL error:NULL];
    coordinator = [[[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model] autorelease];
    CHECK([coordinator addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:storeURL options:nil error:NULL] != nil);
}

static NSManagedObjectContext *contextWith(NSMergePolicyType type) {
    NSManagedObjectContext *context = [[[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType] autorelease];
    [context setPersistentStoreCoordinator:coordinator];
    [context setMergePolicy:[[[NSMergePolicy alloc] initWithMergeType:type] autorelease]];
    return context;
}

static NSManagedObject *insert(NSManagedObjectContext *context, NSString *entity, NSString *name) {
    NSManagedObject *object = [NSEntityDescription insertNewObjectForEntityForName:entity inManagedObjectContext:context];
    [object setValue:name forKey:@"name"];
    return object;
}

static NSManagedObject *seenBy(NSManagedObjectContext *context, NSManagedObject *object) {
    NSManagedObject *found = [context objectWithID:[object objectID]];
    [found valueForKey:@"name"];
    return found;
}

// The saving context's undo manager does not get what the other context changed.
static void undoAfterResolution(void) {
    openStore(1);
    NSManagedObjectContext *mine = contextWith(NSMergeByPropertyObjectTrumpMergePolicyType), *theirs = contextWith(NSErrorMergePolicyType);
    NSManagedObject *made = insert(theirs, @"Note", @"name0");
    CHECK([theirs save:NULL]);
    NSManagedObject *note = seenBy(mine, made);
    [mine setUndoManager:[[[NSUndoManager alloc] init] autorelease]];
    [note setValue:@"mine" forKey:@"name"];
    [mine processPendingChanges];
    [made setValue:@"theirs" forKey:@"note"];
    CHECK([theirs save:NULL]);
    CHECK([mine save:NULL]);
    [mine undo];
    [mine processPendingChanges];
    CHECK([[note valueForKey:@"name"] isEqual:@"name0"]);
    CHECK([[note valueForKey:@"note"] isEqual:@"theirs"]);
}

// A property of the object as a new context reads it, @"gone" without a row.
static id stored(NSManagedObject *object, NSString *key) {
    NSManagedObjectContext *reader = contextWith(NSErrorMergePolicyType);
    NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:[[object entity] name]];
    for (NSManagedObject *found in [reader executeFetchRequest:request error:NULL])
        if ([[found objectID] isEqual:[object objectID]])
            return [found valueForKeyPath:key];
    return @"gone";
}

static NSUInteger storedCount(NSManagedObject *folder) {
    id items = stored(folder, @"items");
    return [items isKindOfClass:[NSSet class]] ? [items count] : 0;
}

static NSManagedObject *x, *z, *w, *child;

static void makeFamily(int number) {
    openStore(number);
    NSManagedObjectContext *context = contextWith(NSErrorMergePolicyType);
    x = insert(context, @"Folder", @"x");
    z = insert(context, @"Folder", @"z");
    w = insert(context, @"Folder", @"w");
    child = insert(context, @"Note", @"child");
    [child setValue:x forKey:@"owner"];
    CHECK([context save:NULL]);
}

// Both contexts move the child; both sides of the relationship agree afterwards, in the store and here.
static void movedOnBothSides(void) {
    NSMergePolicyType types[] = {NSMergeByPropertyStoreTrumpMergePolicyType, NSMergeByPropertyObjectTrumpMergePolicyType,
                                 NSOverwriteMergePolicyType, NSRollbackMergePolicyType};
    for (int i = 0; i < 4; i++) {
        makeFamily(10 + i);
        NSManagedObjectContext *mine = contextWith(types[i]), *theirs = contextWith(NSErrorMergePolicyType);
        NSManagedObject *myChild = seenBy(mine, child), *myZ = seenBy(mine, z);
        [myChild setValue:myZ forKey:@"owner"];
        [seenBy(theirs, child) setValue:seenBy(theirs, w) forKey:@"owner"];
        CHECK([theirs save:NULL]);
        CHECK([mine save:NULL]);
        BOOL kept = types[i] == NSMergeByPropertyObjectTrumpMergePolicyType || types[i] == NSOverwriteMergePolicyType;
        NSManagedObject *owner = kept ? z : w;
        CHECK([stored(child, @"owner.name") isEqual:[owner valueForKey:@"name"]]);
        CHECK([[myChild valueForKeyPath:@"owner.name"] isEqual:[owner valueForKey:@"name"]]);
        for (NSManagedObject *folder in [NSArray arrayWithObjects:x, z, w, nil]) {
            NSUInteger expected = folder == owner ? 1 : 0;
            if (storedCount(folder) != expected || [[seenBy(mine, folder) valueForKey:@"items"] count] != expected) {
                printf("FAIL line %d: policy %d, folder %s: stored %lu, here %lu\n", __LINE__, (int)types[i],
                       [[folder valueForKey:@"name"] UTF8String], (unsigned long)storedCount(folder),
                       (unsigned long)[[seenBy(mine, folder) valueForKey:@"items"] count]);
                failures++;
            }
        }
        CHECK([mine save:NULL]);
    }
}

// A deletion meets a change: rollback gives the child its folder back, another policy takes it from a newer child.
static void deletedAgainstChange(void) {
    makeFamily(20);
    NSManagedObjectContext *mine = contextWith(NSRollbackMergePolicyType), *theirs = contextWith(NSErrorMergePolicyType);
    NSManagedObject *myChild = seenBy(mine, child);
    [mine deleteObject:seenBy(mine, x)];
    [seenBy(theirs, x) setValue:@"renamed" forKey:@"name"];
    CHECK([theirs save:NULL]);
    CHECK([mine save:NULL]);
    CHECK([stored(child, @"owner.name") isEqual:@"renamed"]);
    CHECK([[myChild valueForKeyPath:@"owner.name"] isEqual:@"renamed"]);

    makeFamily(21);
    mine = contextWith(NSMergeByPropertyObjectTrumpMergePolicyType), theirs = contextWith(NSErrorMergePolicyType);
    [mine deleteObject:seenBy(mine, x)];
    NSManagedObject *second = insert(theirs, @"Note", @"second");
    [second setValue:seenBy(theirs, x) forKey:@"owner"];
    CHECK([theirs save:NULL]);
    CHECK([mine save:NULL]);
    CHECK([stored(x, @"name") isEqual:@"gone"]);
    CHECK(stored(second, @"owner") == nil);
}

// The overwrite policy writes the child's values back, but not its folder, which was deleted elsewhere.
static void referenceToDeleted(void) {
    makeFamily(30);
    NSManagedObjectContext *mine = contextWith(NSOverwriteMergePolicyType), *theirs = contextWith(NSErrorMergePolicyType);
    NSManagedObject *myChild = seenBy(mine, child);
    [myChild setValue:@"renamed" forKey:@"name"];
    [theirs deleteObject:seenBy(theirs, x)];
    CHECK([theirs save:NULL]);
    CHECK([mine save:NULL]);
    CHECK([stored(child, @"name") isEqual:@"renamed"]);
    CHECK(stored(child, @"owner") == nil);
    CHECK([myChild valueForKey:@"owner"] == nil);
    [myChild setValue:@"again" forKey:@"name"];
    CHECK([mine save:NULL]);
}

// A store that cannot be read is no deleted row: the save fails and the change stays. Darling only.
static void unreadableStore(void) {
    if (![[NSFileManager defaultManager] fileExistsAtPath:@"/Volumes/SystemRoot"])
        return;
    makeFamily(40);
    NSManagedObjectContext *mine = contextWith(NSMergeByPropertyStoreTrumpMergePolicyType);
    NSManagedObject *myChild = seenBy(mine, child);
    [myChild setValue:@"renamed" forKey:@"name"];
    void *other = NULL;
    CHECK(sqlite3_open([[storeURL path] fileSystemRepresentation], &other) == 0);
    CHECK(sqlite3_exec(other, "BEGIN EXCLUSIVE", NULL, NULL, NULL) == 0);
    NSError *error = nil;
    CHECK(![mine save:&error]);
    CHECK([error code] == NSPersistentStoreSaveError);
    CHECK(sqlite3_exec(other, "COMMIT", NULL, NULL, NULL) == 0);
    sqlite3_close(other);
    CHECK([mine hasChanges] && [[myChild valueForKey:@"name"] isEqual:@"renamed"]);
    CHECK([mine save:NULL]);
    CHECK([stored(child, @"name") isEqual:@"renamed"]);
}

int main(void) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        void (*parts[])(void) = {undoAfterResolution, movedOnBothSides, deletedAgainstChange, referenceToDeleted, unreadableStore};
        for (size_t i = 0; i < sizeof(parts) / sizeof(*parts); i++) {
            @try {
                parts[i]();
            } @catch (NSException *exception) {
                printf("FAIL part %zu: raised %s, %s\n", i, [[exception name] UTF8String], [[exception reason] UTF8String]);
                failures++;
            }
        }
        puts(failures == 0 ? "PASS_COREDATA_MERGE_RESOLUTION" : "FAIL");
    }
    return failures != 0;
}
