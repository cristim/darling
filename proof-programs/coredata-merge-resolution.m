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

// macOS 26.7.3 leaves some of these to disagree; Darling keeps the two sides of a relationship consistent.
static BOOL onDarling(void) {
    return [[NSFileManager defaultManager] fileExistsAtPath:@"/Volumes/SystemRoot"];
}

static NSString *text(id value) {
    return value ? [value description] : @"(nil)";
}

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
    NSRelationshipDescription *links = [[[NSRelationshipDescription alloc] init] autorelease];
    NSRelationshipDescription *linked = [[[NSRelationshipDescription alloc] init] autorelease];
    [links setName:@"links"];
    [links setDestinationEntity:note];
    [links setInverseRelationship:linked];
    [links setDeleteRule:NSNullifyDeleteRule];
    [links setOptional:YES];
    [linked setName:@"linked"];
    [linked setDestinationEntity:folder];
    [linked setInverseRelationship:links];
    [linked setDeleteRule:NSNullifyDeleteRule];
    [linked setOptional:YES];
    [folder setProperties:[NSArray arrayWithObjects:string(@"name"), items, links, nil]];
    [note setProperties:[NSArray arrayWithObjects:string(@"name"), string(@"note"), owner, linked, nil]];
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
    printf("OPEN after the undo: note %s\n", [text([note valueForKey:@"note"]) UTF8String]);
    if (onDarling())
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
            NSUInteger inStore = storedCount(folder), here = [[seenBy(mine, folder) valueForKey:@"items"] count];
            printf("OPEN moved on both sides, policy %d, folder %s: stored %lu, here %lu\n", (int)types[i],
                   [[folder valueForKey:@"name"] UTF8String], (unsigned long)inStore, (unsigned long)here);
            if (onDarling())
                CHECK(inStore == expected && here == expected);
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
    printf("OPEN deletion rolled back: child's folder stored %s, here %s\n", [text(stored(child, @"owner.name")) UTF8String],
           [text([myChild valueForKeyPath:@"owner.name"]) UTF8String]);
    if (onDarling()) {
        CHECK([stored(child, @"owner.name") isEqual:@"renamed"]);
        CHECK([[myChild valueForKeyPath:@"owner.name"] isEqual:@"renamed"]);
    }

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
    printf("OPEN folder deleted elsewhere: child's folder stored %s, here %s\n", stored(child, @"owner") ? "kept" : "none",
           [myChild valueForKey:@"owner"] ? "kept" : "none");
    if (onDarling()) {
        CHECK(stored(child, @"owner") == nil);
        CHECK([myChild valueForKey:@"owner"] == nil);
    }
    [myChild setValue:@"again" forKey:@"name"];
    CHECK([mine save:NULL]);
}

// Folders x, z, w and notes 1, 2, 3; a note not made yet is nil.
static NSManagedObject *folders[3], *notes[3];

static NSString *namesIn(NSManagedObjectContext *context, id related) {
    NSMutableArray *names = [NSMutableArray array];
    if ([related isKindOfClass:[NSManagedObject class]])
        [names addObject:text([related valueForKey:@"name"])];
    else
        for (NSManagedObject *object in related)
            [names addObject:text([object valueForKey:@"name"])];
    return [[names sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@","];
}

// Both sides of the relationship as a context has them, of the objects the store has.
static NSString *state(NSManagedObjectContext *context, BOOL many, NSSet *present) {
    NSMutableString *result = [NSMutableString string];
    for (int i = 0; i < 6; i++) {
        NSManagedObject *object = i < 3 ? folders[i] : notes[i - 3];
        if (object == nil || ![present containsObject:[object objectID]])
            continue;
        NSManagedObject *here = [context objectWithID:[object objectID]];
        NSString *key = i < 3 ? (many ? @"links" : @"items") : (many ? @"linked" : @"owner");
        [result appendFormat:@"%@:%@ ", [here valueForKey:@"name"], namesIn(context, [here valueForKey:key])];
    }
    return result;
}

static void checkSides(const char *label, BOOL many, int policy, NSManagedObjectContext *s, NSManagedObjectContext *m,
                       NSString *expected) {
    NSPersistentStoreCoordinator *again = [[[NSPersistentStoreCoordinator alloc]
            initWithManagedObjectModel:[coordinator managedObjectModel]] autorelease];
    CHECK([again addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:storeURL options:nil error:NULL] != nil);
    NSManagedObjectContext *reader = [[[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType] autorelease];
    [reader setPersistentStoreCoordinator:again];
    NSMutableSet *present = [NSMutableSet set];
    NSMutableArray *found = [NSMutableArray array];
    for (NSString *entity in [NSArray arrayWithObjects:@"Folder", @"Note", nil])
        [found addObjectsFromArray:[reader executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:entity] error:NULL]];
    // the objects of this run by name, as the new coordinator's IDs are not equal to the old ones
    NSMutableDictionary *byURI = [NSMutableDictionary dictionary];
    for (NSManagedObject *object in found)
        [byURI setObject:object forKey:[[object objectID] URIRepresentation]];
    NSMutableString *inStore = [NSMutableString string];
    for (int i = 0; i < 6; i++) {
        NSManagedObject *object = i < 3 ? folders[i] : notes[i - 3];
        NSManagedObject *there = object ? [byURI objectForKey:[[object objectID] URIRepresentation]] : nil;
        if (there == nil)
            continue;
        [present addObject:[object objectID]];
        NSString *key = i < 3 ? (many ? @"links" : @"items") : (many ? @"linked" : @"owner");
        [inStore appendFormat:@"%@:%@ ", [there valueForKey:@"name"], namesIn(reader, [there valueForKey:key])];
    }
    NSString *here = state(s, many, present), *merged = state(m, many, present);
    printf("OPEN %s, %s, policy %d: store [%s] here [%s] other [%s]\n", label, many ? "many-to-many" : "one-to-many", policy,
           [inStore UTF8String], [here UTF8String], [merged UTF8String]);
    if (![inStore isEqual:expected] || ![here isEqual:expected] || ![merged isEqual:expected]) {
        printf("FAIL %s, %s, policy %d: expected [%s]\n", label, many ? "many-to-many" : "one-to-many", policy, [expected UTF8String]);
        failures++;
    }
}

static void add(NSManagedObject *folder, NSManagedObject *note, BOOL many) {
    [[folder mutableSetValueForKey:many ? @"links" : @"items"] addObject:note];
}

static void take(NSManagedObject *folder, NSManagedObject *note, BOOL many) {
    [[folder mutableSetValueForKey:many ? @"links" : @"items"] removeObject:note];
}

// Changes lost in a merge would show on macOS as well, so these run on both.
static void toManyMemberByMember(void) {
    NSMergePolicyType types[] = {NSMergeByPropertyStoreTrumpMergePolicyType, NSMergeByPropertyObjectTrumpMergePolicyType,
                                 NSOverwriteMergePolicyType, NSRollbackMergePolicyType};
    const char *labels[] = {"both add", "moved away there", "both remove", "both move", "deleted there", "deleted here"};
    for (int sequence = 0; sequence < 6; sequence++)
    for (int many = 0; many < 2; many++)
    for (int i = 0; i < 4; i++) {
        @autoreleasepool {
            openStore(100 + sequence * 8 + many * 4 + i);
            NSManagedObjectContext *seed = contextWith(NSErrorMergePolicyType);
            NSString *names[] = {@"x", @"z", @"w"};
            for (int f = 0; f < 3; f++)
                folders[f] = insert(seed, @"Folder", names[f]);
            notes[0] = insert(seed, @"Note", @"1");
            notes[1] = sequence == 2 ? insert(seed, @"Note", @"2") : nil;
            notes[2] = nil;
            add(folders[0], notes[0], many);
            if (notes[1])
                add(folders[0], notes[1], many);
            CHECK([seed save:NULL]);
            NSManagedObjectContext *s = contextWith(types[i]), *m = contextWith(NSErrorMergePolicyType);
            // both contexts have read everything before either changes it
            NSManagedObject *mine[6], *theirs[6];
            for (int o = 0; o < 6; o++) {
                NSManagedObject *object = o < 3 ? folders[o] : notes[o - 3];
                mine[o] = object ? seenBy(s, object) : nil;
                theirs[o] = object ? seenBy(m, object) : nil;
                if (object) {
                    NSString *key = o < 3 ? (many ? @"links" : @"items") : (many ? @"linked" : @"owner");
                    namesIn(s, [mine[o] valueForKey:key]);
                    namesIn(m, [theirs[o] valueForKey:key]);
                }
            }
            NSString *expected = nil;
            BOOL objectWins = types[i] == NSMergeByPropertyObjectTrumpMergePolicyType || types[i] == NSOverwriteMergePolicyType;
            switch (sequence) {
            case 0:
                add(theirs[0], notes[2] = insert(m, @"Note", @"3"), many);
                add(mine[0], notes[1] = insert(s, @"Note", @"2"), many);
                expected = @"x:1,2,3 z: w: 1:x 2:x 3:x ";
                break;
            case 1:
                take(theirs[0], theirs[3], many);
                add(theirs[2], theirs[3], many);
                [mine[0] setValue:@"X" forKey:@"name"];
                break;
            case 2:
                take(theirs[0], theirs[3], many);
                take(mine[0], mine[4], many);
                expected = @"x: z: w: 1: 2: ";
                break;
            case 3:
                take(theirs[0], theirs[3], many);
                add(theirs[2], theirs[3], many);
                take(mine[0], mine[3], many);
                add(mine[1], mine[3], many);
                expected = many ? @"x: z:1 w:1 1:w,z " : objectWins ? @"x: z:1 w: 1:z " : @"x: z: w:1 1:w ";
                break;
            case 4:
                [m deleteObject:theirs[3]];
                add(mine[0], notes[1] = insert(s, @"Note", @"2"), many);
                expected = @"x:2 z: w: 2:x ";
                break;
            case 5:
                add(theirs[0], notes[2] = insert(m, @"Note", @"3"), many);
                [s deleteObject:mine[3]];
                expected = @"x:3 z: w: 3:x ";
                break;
            }
            CHECK([m save:NULL]);
            id observer = [[NSNotificationCenter defaultCenter] addObserverForName:NSManagedObjectContextDidSaveNotification
                    object:s queue:nil usingBlock:^(NSNotification *note) { [m mergeChangesFromContextDidSaveNotification:note]; }];
            NSError *error = nil;
            CHECK([s save:&error]);
            [[NSNotificationCenter defaultCenter] removeObserver:observer];
            if (sequence == 1) {
                // x has the name of whichever side the policy keeps
                NSString *x = [seenBy(s, folders[0]) valueForKey:@"name"];
                expected = [NSString stringWithFormat:@"%@: z: w:1 1:w ", x];
            }
            checkSides(labels[sequence], many, (int)types[i], s, m, expected);
            CHECK([s save:NULL]);
        }
    }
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
        void (*parts[])(void) = {undoAfterResolution, movedOnBothSides, deletedAgainstChange, referenceToDeleted, toManyMemberByMember,
                               unreadableStore};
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
