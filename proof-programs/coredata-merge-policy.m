#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdio.h>
#include <unistd.h>

@interface CustomMergePolicy : NSMergePolicy
- (instancetype)init; // the SDK declares NSMergePolicy's own unavailable
@end

@implementation CustomMergePolicy
- (instancetype)init {
    return [super initWithMergeType:NSMergeByPropertyObjectTrumpMergePolicyType];
}
@end

#define CHECK(condition) do { \
    if (!(condition)) { \
        fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
        return 1; \
    } \
} while (0)

static NSManagedObjectModel *makeItemModel(void) {
    NSEntityDescription *item = [[NSEntityDescription alloc] init];
    [item setName:@"Item"];
    [item setManagedObjectClassName:@"NSManagedObject"];

    NSAttributeDescription *name = [[NSAttributeDescription alloc] init];
    [name setName:@"name"];
    [name setAttributeType:NSStringAttributeType];
    [name setOptional:YES];

    NSAttributeDescription *note = [[[NSAttributeDescription alloc] init] autorelease];
    [note setName:@"note"];
    [note setAttributeType:NSStringAttributeType];
    [note setOptional:YES];

    [item setProperties:[NSArray arrayWithObjects:name, note, nil]];
    NSManagedObjectModel *model = [[NSManagedObjectModel alloc] init];
    [model setEntities:[NSArray arrayWithObject:item]];
    [name release];
    [item release];
    return [model autorelease];
}

// Logs which of the resolving methods a save calls on a subclass.
static NSMutableString *calls;

@interface LoggingPolicy : CustomMergePolicy
@end

@implementation LoggingPolicy
- (BOOL)resolveOptimisticLockingVersionConflicts:(NSArray *)list error:(NSError **)error {
    [calls appendString:@"optimistic "];
    return [super resolveOptimisticLockingVersionConflicts:list error:error];
}
- (BOOL)resolveConflicts:(NSArray *)list error:(NSError **)error {
    [calls appendString:@"conflicts "];
    return [super resolveConflicts:list error:error];
}
@end

// Claims to have resolved, and has not.
@interface EmptyPolicy : CustomMergePolicy
@end

@implementation EmptyPolicy
- (BOOL)resolveConflicts:(NSArray *)list error:(NSError **)error {
    return YES;
}
@end

static NSPersistentStoreCoordinator *coordinator;

static NSManagedObjectContext *makeContext(id policy) {
    NSManagedObjectContext *context = [[[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType] autorelease];
    [context setPersistentStoreCoordinator:coordinator];
    if (policy != nil) [context setMergePolicy:policy];
    return context;
}

static NSManagedObjectID *makeItem(void) {
    NSManagedObjectContext *context = makeContext(nil);
    NSManagedObject *item = [NSEntityDescription insertNewObjectForEntityForName:@"Item" inManagedObjectContext:context];
    [item setValue:@"name0" forKey:@"name"];
    [item setValue:@"note0" forKey:@"note"];
    return [context save:NULL] ? [item objectID] : nil;
}

// What is stored: "name,note", or "gone".
static NSString *stored(NSManagedObjectID *objectID) {
    NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:@"Item"];
    for (NSManagedObject *item in [makeContext(nil) executeFetchRequest:request error:NULL])
        if ([[item objectID] isEqual:objectID])
            return [NSString stringWithFormat:@"%@,%@", [item valueForKey:@"name"], [item valueForKey:@"note"]];
    return @"gone";
}

static BOOL isMergeError(NSError *error) {
    return [error code] == NSManagedObjectMergeError && [[error domain] isEqual:NSCocoaErrorDomain]
            && [[[error userInfo] objectForKey:NSPersistentStoreSaveConflictsErrorKey] count] == 1;
}

// Two contexts change one object, the first of them elsewhere: theirs/mine are {name, note}, nil for no change,
// and a theirs or mine of nil is a deletion. Returns the save of mine.
static BOOL conflictingSave(id policy, NSArray *theirs, NSArray *mine, NSString **result, NSError **error) {
    NSManagedObjectID *objectID = makeItem();
    NSManagedObjectContext *here = makeContext(policy), *there = makeContext(nil);
    NSManagedObject *item = [here objectWithID:objectID], *other = [there objectWithID:objectID];
    [item valueForKey:@"name"];
    [other valueForKey:@"name"];
    NSArray *keys = [NSArray arrayWithObjects:@"name", @"note", nil];
    for (int side = 0; side < 2; side++) {
        NSArray *values = side ? mine : theirs;
        NSManagedObject *object = side ? item : other;
        if (values == nil)
            [[object managedObjectContext] deleteObject:object];
        else
            for (NSUInteger i = 0; i < 2; i++)
                if (![[values objectAtIndex:i] isEqual:@""])
                    [object setValue:[values objectAtIndex:i] forKey:[keys objectAtIndex:i]];
        if (!side && ![there save:NULL]) return NO;
    }
    *error = nil;
    BOOL saved = [here save:error];
    *result = stored(objectID);
    return saved;
}

#define PAIR(name, note) [NSArray arrayWithObjects:name, note, nil]
#define POLICY(type) [[[NSMergePolicy alloc] initWithMergeType:type] autorelease]

static int checkConflicts(NSString *storeType, NSString *path) {
    BOOL versions = [storeType isEqual:NSSQLiteStoreType];
    NSManagedObjectModel *model = makeItemModel();
    NSURL *url = path ? [NSURL fileURLWithPath:path] : nil;
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    coordinator = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
    CHECK([coordinator addPersistentStoreWithType:storeType configuration:nil URL:url options:nil error:NULL] != nil);

    NSString *result = nil;
    NSError *error = nil;

    // a row deleted elsewhere
    CHECK(!conflictingSave(nil, nil, PAIR(@"mine", @""), &result, &error));
    CHECK(isMergeError(error));
    NSMergeConflict *conflict = [[[error userInfo] objectForKey:NSPersistentStoreSaveConflictsErrorKey] lastObject];
    CHECK([conflict newVersionNumber] == 0 && [conflict cachedSnapshot] == nil && [conflict persistedSnapshot] == nil);
    CHECK([result isEqual:@"gone"]);
    CHECK(conflictingSave(NSOverwriteMergePolicy, nil, PAIR(@"mine", @""), &result, &error));
    CHECK([result isEqual:@"mine,note0"]);
    CHECK(conflictingSave(NSMergeByPropertyStoreTrumpMergePolicy, nil, PAIR(@"mine", @""), &result, &error));
    CHECK([result isEqual:@"gone"]);
    CHECK(conflictingSave(NSRollbackMergePolicy, nil, PAIR(@"mine", @""), &result, &error));
    CHECK([result isEqual:@"gone"]);
    BOOL saved = conflictingSave(NSMergeByPropertyObjectTrumpMergePolicy, nil, PAIR(@"mine", @""), &result, &error);
    printf("OPEN %s object trump over a deleted row: saves %d, stored %s\n", [storeType UTF8String], saved, [result UTF8String]);

    // a deletion of a row deleted elsewhere is no conflict
    CHECK(conflictingSave(nil, nil, nil, &result, &error));

    if (versions) {
        // a row changed elsewhere
        CHECK(!conflictingSave(nil, PAIR(@"theirs", @""), PAIR(@"mine", @""), &result, &error));
        CHECK(isMergeError(error));
        conflict = [[[error userInfo] objectForKey:NSPersistentStoreSaveConflictsErrorKey] lastObject];
        CHECK([conflict newVersionNumber] > [conflict oldVersionNumber] && [conflict oldVersionNumber] > 0);
        CHECK([[[conflict cachedSnapshot] objectForKey:@"name"] isEqual:@"theirs"]);
        CHECK([conflict persistedSnapshot] == nil);
        CHECK([[[conflict sourceObject] valueForKey:@"name"] isEqual:@"mine"]);
        printf("OPEN objectSnapshot name after a local change: %s\n",
               [[[[conflict objectSnapshot] objectForKey:@"name"] description] UTF8String]);
        CHECK([result isEqual:@"theirs,note0"]);

        CHECK(conflictingSave(NSMergeByPropertyStoreTrumpMergePolicy, PAIR(@"theirs", @""), PAIR(@"mine", @"mine"), &result, &error));
        CHECK([result isEqual:@"theirs,mine"]);
        CHECK(conflictingSave(NSMergeByPropertyObjectTrumpMergePolicy, PAIR(@"theirs", @"theirs"), PAIR(@"mine", @""), &result, &error));
        CHECK([result isEqual:@"mine,theirs"]);
        CHECK(conflictingSave(NSOverwriteMergePolicy, PAIR(@"theirs", @"theirs"), PAIR(@"mine", @""), &result, &error));
        CHECK([result isEqual:@"mine,note0"]);
        CHECK(conflictingSave(NSRollbackMergePolicy, PAIR(@"theirs", @""), PAIR(@"mine", @"mine"), &result, &error));
        CHECK([result isEqual:@"theirs,note0"]);
        CHECK(!conflictingSave(POLICY((NSMergePolicyType)99), PAIR(@"theirs", @""), PAIR(@"mine", @""), &result, &error));
        CHECK(isMergeError(error));

        // a row changed elsewhere and deleted here
        CHECK(!conflictingSave(nil, PAIR(@"theirs", @""), nil, &result, &error));
        CHECK(isMergeError(error) && [result isEqual:@"theirs,note0"]);
        CHECK(conflictingSave(NSOverwriteMergePolicy, PAIR(@"theirs", @""), nil, &result, &error));
        CHECK([result isEqual:@"gone"]);
        CHECK(conflictingSave(NSRollbackMergePolicy, PAIR(@"theirs", @""), nil, &result, &error));
        CHECK([result isEqual:@"theirs,note0"]);
        saved = conflictingSave(NSMergeByPropertyStoreTrumpMergePolicy, PAIR(@"theirs", @""), nil, &result, &error);
        printf("OPEN store trump deleting a changed row: saves %d, stored %s\n", saved, [result UTF8String]);

        // a subclass is what the save calls
        calls = [NSMutableString string];
        CHECK(conflictingSave([[[LoggingPolicy alloc] init] autorelease], PAIR(@"theirs", @""), PAIR(@"mine", @""), &result, &error));
        CHECK([result isEqual:@"mine,note0"]);
        CHECK([calls isEqual:@"optimistic conflicts "]);
        printf("OPEN methods a save calls on a subclass: %s\n", [calls UTF8String]);
        CHECK(!conflictingSave([[[EmptyPolicy alloc] init] autorelease], PAIR(@"theirs", @""), PAIR(@"mine", @""), &result, &error));
        CHECK(isMergeError(error) && [result isEqual:@"theirs,note0"]);
    }

    // without a conflict no policy is asked
    NSManagedObjectContext *context = makeContext(@"not-a-policy");
    NSManagedObject *item = [context objectWithID:makeItem()];
    [item setValue:@"alone" forKey:@"name"];
    CHECK([context save:&error]);
    CHECK([NSOverwriteMergePolicy resolveConstraintConflicts:[NSArray array] error:&error]);

    [coordinator release];
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    return 0;
}

int main(void) {
    @autoreleasepool {
        CHECK(NSErrorMergePolicyType == 0x00);
        CHECK(NSMergeByPropertyStoreTrumpMergePolicyType == 0x01);
        CHECK(NSMergeByPropertyObjectTrumpMergePolicyType == 0x02);
        CHECK(NSOverwriteMergePolicyType == 0x03);
        CHECK(NSRollbackMergePolicyType == 0x04);

        [NSMergePolicy class];
        CHECK(NSErrorMergePolicy != nil);
        CHECK(NSMergeByPropertyStoreTrumpMergePolicy != nil);
        CHECK(NSMergeByPropertyObjectTrumpMergePolicy != nil);
        CHECK(NSOverwriteMergePolicy != nil);
        CHECK(NSRollbackMergePolicy != nil);

        CHECK([NSMergePolicy errorMergePolicy] == NSErrorMergePolicy);
        CHECK([NSMergePolicy mergeByPropertyStoreTrumpMergePolicy] == NSMergeByPropertyStoreTrumpMergePolicy);
        CHECK([NSMergePolicy mergeByPropertyObjectTrumpMergePolicy] == NSMergeByPropertyObjectTrumpMergePolicy);
        CHECK([NSMergePolicy overwriteMergePolicy] == NSOverwriteMergePolicy);
        CHECK([NSMergePolicy rollbackMergePolicy] == NSRollbackMergePolicy);

        NSMergePolicy *globals[5] = {
            NSErrorMergePolicy,
            NSMergeByPropertyStoreTrumpMergePolicy,
            NSMergeByPropertyObjectTrumpMergePolicy,
            NSOverwriteMergePolicy,
            NSRollbackMergePolicy
        };
        NSMergePolicyType types[5] = {
            NSErrorMergePolicyType,
            NSMergeByPropertyStoreTrumpMergePolicyType,
            NSMergeByPropertyObjectTrumpMergePolicyType,
            NSOverwriteMergePolicyType,
            NSRollbackMergePolicyType
        };
        for (int i = 0; i < 5; i++) {
            CHECK([globals[i] mergeType] == types[i]);
            for (int j = i + 1; j < 5; j++) {
                CHECK(globals[i] != globals[j]);
            }
            NSMergePolicy *created = [[NSMergePolicy alloc] initWithMergeType:types[i]];
            CHECK(created != nil);
            CHECK([created mergeType] == types[i]);
            [created release];
        }

        CustomMergePolicy *custom = [[CustomMergePolicy alloc] init];
        CHECK(custom != nil);
        CHECK([custom isKindOfClass:[NSMergePolicy class]]);
        CHECK([custom mergeType] == NSMergeByPropertyObjectTrumpMergePolicyType);

        NSManagedObjectContext *ctx = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
        CHECK([ctx mergePolicy] == NSErrorMergePolicy);
        CHECK([(NSMergePolicy *)[ctx mergePolicy] mergeType] == NSErrorMergePolicyType);
        [ctx setMergePolicy:custom];
        [custom release];
        CHECK([ctx mergePolicy] == custom);
        CHECK([(NSMergePolicy *)[ctx mergePolicy] mergeType] == NSMergeByPropertyObjectTrumpMergePolicyType);
        NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:
                          [NSString stringWithFormat:@"coredata-mp-%d.sqlite", (int)getpid()]];
        CHECK(checkConflicts(NSSQLiteStoreType, path) == 0);
        CHECK(checkConflicts(NSInMemoryStoreType, nil) == 0);
        [ctx release];

        puts("PASS_COREDATA_MERGE_POLICY");
    }
    return 0;
}
