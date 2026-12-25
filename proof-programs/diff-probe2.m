// CFLAGS: -framework Foundation -framework CoreData
// Prints what CoreData does about undo, child contexts, merges and willSave; asserts nothing. Public API only.
// Build (CoreData first): clang -framework CoreData -framework Foundation diff-probe2.m -o diff-probe2
// Run: ./diff-probe2 [a|b|c|d|e|f|g|h|i]

#import <CoreData/CoreData.h>
#import <Foundation/Foundation.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <stdio.h>
#include <sys/stat.h>
#include <unistd.h>

#define S(o) ((o) ? [[[(o) description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String] : "(nil)")

static void guard(const char *name, void (^body)(void)) {
    printf("-- %s\n", name);
    @autoreleasepool {
        @try { body(); }
        @catch (NSException *e) { printf("EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
    }
    fflush(stdout);
}

static void printError(const char *what, BOOL ok, NSError *error, int depth) {
    printf("%*s%s: %s", depth * 2, "", what, ok ? "YES" : "NO");
    if (!error) { printf(" error=(nil)\n"); return; }
    printf(" domain=%s code=%ld keys=[", S([error domain]), (long)[error code]);
    NSArray *keys = [[[error userInfo] allKeys] sortedArrayUsingSelector:@selector(compare:)];
    for (NSString *key in keys) printf("%s,", S(key));
    printf("]\n");
    for (NSString *key in keys) {
        id value = [[error userInfo] objectForKey:key];
        if ([value isKindOfClass:[NSArray class]]) {
            for (id sub in value)
                if ([sub isKindOfClass:[NSError class]]) printError(S(key), NO, sub, depth + 1);
        } else if (![value isKindOfClass:[NSManagedObject class]]) {
            printf("%*s  %s=%.200s\n", depth * 2, "", S(key), S(value));
        }
    }
}

static void saveAndPrint(NSManagedObjectContext *context) {
    NSError *error = nil;
    BOOL ok = [context save:&error];
    printError("save", ok, ok ? nil : error, 0);
}

static NSAttributeDescription *attribute(NSString *name, NSAttributeType type, BOOL optional) {
    NSAttributeDescription *a = [[NSAttributeDescription alloc] init];
    [a setName:name];
    [a setAttributeType:type];
    [a setOptional:optional];
    return a;
}

static NSEntityDescription *entity(NSString *name, NSString *className, NSArray *properties) {
    NSEntityDescription *e = [[NSEntityDescription alloc] init];
    [e setName:name];
    if (className) [e setManagedObjectClassName:className];
    [e setProperties:properties];
    return e;
}

static NSManagedObjectModel *modelOf(NSArray *entities) {
    NSManagedObjectModel *m = [[NSManagedObjectModel alloc] init];
    [m setEntities:entities];
    return m;
}

static NSManagedObjectContext *contextOn(NSPersistentStoreCoordinator *psc) {
    NSManagedObjectContext *context = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
    [context setPersistentStoreCoordinator:psc];
    return context;
}

static NSManagedObjectContext *memoryContext(NSManagedObjectModel *model) {
    NSPersistentStoreCoordinator *psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
    NSError *error = nil;
    if (![psc addPersistentStoreWithType:NSInMemoryStoreType configuration:nil URL:nil options:nil error:&error])
        printError("add store", NO, error, 0);
    return contextOn(psc);
}

static NSManagedObject *insert(NSManagedObjectContext *context, NSString *name) {
    return [NSEntityDescription insertNewObjectForEntityForName:name inManagedObjectContext:context];
}

static NSString *tempDir(void) {
    static int count;
    NSString *dir = [NSTemporaryDirectory() stringByAppendingPathComponent:
                        [NSString stringWithFormat:@"diff-probe2-%d-%d", (int)getpid(), count++]];
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:NULL];
    return dir;
}

static NSString *pathString(NSIndexPath *p) {
    if (!p) return @"-";
    return [NSString stringWithFormat:@"%lu.%lu", (unsigned long)[p indexAtPosition:0], (unsigned long)[p indexAtPosition:1]];
}

@interface Watcher : NSObject <NSFetchedResultsControllerDelegate> {
@public
    const char *label;
}
@end
@implementation Watcher
- (void)controllerWillChangeContent:(NSFetchedResultsController *)c { printf("  %s will\n", label); }
- (void)controllerDidChangeContent:(NSFetchedResultsController *)c { printf("  %s did\n", label); }
- (void)controller:(NSFetchedResultsController *)c didChangeObject:(id)o atIndexPath:(NSIndexPath *)from
     forChangeType:(NSFetchedResultsChangeType)type newIndexPath:(NSIndexPath *)to {
    printf("  %s object %s type=%lu old=%s new=%s\n", label, S([o valueForKey:@"name"]), (unsigned long)type,
           S(pathString(from)), S(pathString(to)));
}
- (void)controller:(NSFetchedResultsController *)c didChangeSection:(id<NSFetchedResultsSectionInfo>)info
           atIndex:(NSUInteger)index forChangeType:(NSFetchedResultsChangeType)type {
    printf("  %s section %s type=%lu index=%lu\n", label, S([info name]), (unsigned long)type, (unsigned long)index);
}
@end


// ---- shared: Owner.items <-> Item.owner, logging what the objects are sent ----

static BOOL makeChild, logAwake;

static NSString *nameOf(id o) {
    if (!o) return @"nil";
    @try { return [o valueForKey:@"name"] ?: @"(unnamed)"; }
    @catch (NSException *e) { return [e name]; }
}

static NSString *names(id set) {
    NSMutableArray *all = [NSMutableArray array];
    for (id o in set) [all addObject:nameOf(o)];
    return [NSString stringWithFormat:@"{%@}", [[all sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@","]];
}

@interface Woke : NSManagedObject
@end
@implementation Woke
- (void)awakeFromInsert {
    [super awakeFromInsert];
    if (logAwake) printf("    awakeFromInsert %s\n", S([[self entity] name]));
    [self setValue:@"awake" forKey:@"born"];
    if (makeChild && [[[self entity] name] isEqual:@"Owner"]) {
        NSManagedObject *child = insert([self managedObjectContext], @"Item");
        [child setValue:@"child" forKey:@"name"];
        [child setValue:self forKey:@"owner"];
    }
}
- (void)awakeFromSnapshotEvents:(NSUInteger)flags {   // NSSnapshotEventType
    if (logAwake) printf("    awakeFromSnapshotEvents:%lu %s\n", (unsigned long)flags, S([[self entity] name]));
}
- (void)awakeFromFetch {
    [super awakeFromFetch];
    if (logAwake) printf("    awakeFromFetch %s\n", S([[self entity] name]));
}
@end

static NSManagedObjectModel *ownerModel(void) {
    NSEntityDescription *owner = entity(@"Owner", @"Woke", @[]), *item = entity(@"Item", @"Woke", @[]);
    NSRelationshipDescription *items = [[NSRelationshipDescription alloc] init];
    [items setName:@"items"]; [items setDestinationEntity:item]; [items setMaxCount:0]; [items setOptional:YES];
    NSRelationshipDescription *back = [[NSRelationshipDescription alloc] init];
    [back setName:@"owner"]; [back setDestinationEntity:owner]; [back setMaxCount:1]; [back setOptional:YES];
    [items setInverseRelationship:back]; [back setInverseRelationship:items];
    [items setDeleteRule:NSNullifyDeleteRule]; [back setDeleteRule:NSNullifyDeleteRule];
    [owner setProperties:@[ attribute(@"name", NSStringAttributeType, YES), attribute(@"born", NSStringAttributeType, YES), items ]];
    [item setProperties:@[ attribute(@"name", NSStringAttributeType, YES), attribute(@"born", NSStringAttributeType, YES), back ]];
    return modelOf(@[ owner, item ]);
}

static NSPersistentStoreCoordinator *storeOn(NSManagedObjectModel *model, NSString *type) {
    NSPersistentStoreCoordinator *psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
    NSURL *url = [NSURL fileURLWithPath:[tempDir() stringByAppendingPathComponent:@"store"]];
    NSError *error = nil;
    if (![psc addPersistentStoreWithType:type configuration:nil URL:url options:nil error:&error])
        printError("add store", NO, error, 0);
    return psc;
}

static NSManagedObject *named(NSManagedObjectContext *context, NSString *entityName, NSString *name) {
    NSManagedObject *o = insert(context, entityName);
    [o setValue:name forKey:@"name"];
    return o;
}

static NSUndoManager *undoOn(NSManagedObjectContext *context) {
    [context processPendingChanges];
    NSUndoManager *undo = [[NSUndoManager alloc] init];
    [undo setGroupsByEvent:NO];
    [context setUndoManager:undo];
    return undo;
}

static void step(NSManagedObjectContext *context, void (^change)(void)) {
    [[context undoManager] beginUndoGrouping];
    change();
    [context processPendingChanges];
    [[context undoManager] endUndoGrouping];
}

static NSArray *fetchAll(NSManagedObjectContext *context, NSString *entityName) {
    NSError *error = nil;
    NSArray *found = [context executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:entityName] error:&error];
    if (!found) printError("fetch", NO, error, 0);
    return found;
}

static void printSets(const char *label, NSManagedObjectContext *context) {
    printf("  %s: inserted=%s deleted=%s updated=%s hasChanges=%d\n", label, S(names([context insertedObjects])),
           S(names([context deletedObjects])), S(names([context updatedObjects])), [context hasChanges]);
}

static void printObject(const char *label, NSManagedObject *o) {
    if (!o) { printf("  %s: not registered\n", label); return; }
    @try {
        printf("  %s: name=%s isInserted=%d isUpdated=%d isDeleted=%d context=%d temporaryID=%d", label, S(nameOf(o)),
               [o isInserted], [o isUpdated], [o isDeleted], [o managedObjectContext] != nil, [[o objectID] isTemporaryID]);
        if ([[[o entity] name] isEqual:@"Owner"]) printf(" items=%s", S(names([o valueForKey:@"items"])));
        else printf(" owner=%s", S(nameOf([o valueForKey:@"owner"])));
        printf(" born=%s\n", S([o valueForKey:@"born"]));
    } @catch (NSException *e) {
        printf("EXCEPTION %s: %s\n", S([e name]), S([e reason]));
    }
}

// What a new coordinator-independent context reads.
static void readBack(NSPersistentStoreCoordinator *psc) {
    NSManagedObjectContext *context = contextOn(psc);
    BOOL was = logAwake;
    logAwake = NO;
    for (NSManagedObject *o in fetchAll(context, @"Owner"))
        printf("  stored Owner %s items=%s\n", S(nameOf(o)), S(names([o valueForKey:@"items"])));
    for (NSManagedObject *o in fetchAll(context, @"Item"))
        printf("  stored Item %s owner=%s born=%s\n", S(nameOf(o)), S(nameOf([o valueForKey:@"owner"])), S([o valueForKey:@"born"]));
    logAwake = was;
}

static void caseA(void) {
    for (int child = 0; child < 2; child++) {
        guard(child ? "a: awakeFromInsert inserts a child" : "a: plain", ^{
            NSManagedObjectContext *context = memoryContext(ownerModel());
            undoOn(context);
            makeChild = child;
            logAwake = YES;
            __block NSManagedObject *a = nil;
            printf("  insert\n");
            step(context, ^{ a = named(context, @"Owner", @"a"); });
            printf("  items=%lu\n", (unsigned long)[fetchAll(context, @"Item") count]);
            printf("  undo\n");
            [context undo];
            printSets("after undo", context);
            printf("  redo\n");
            [context redo];
            printSets("after redo", context);
            printObject("a", a);
            printf("  items=%lu\n", (unsigned long)[fetchAll(context, @"Item") count]);
            makeChild = logAwake = NO;
        });
    }
}

static void caseB(void) {
    for (int sectioned = 0; sectioned < 2; sectioned++) {
        for (int saving = 1; saving >= 0; saving--) {
            printf("sectioned=%d saving=%d\n", sectioned, saving);
            guard("b: x y z renamed to sort before c", ^{
                NSManagedObjectContext *context = memoryContext(modelOf(@[ entity(@"Item", nil,
                    @[ attribute(@"name", NSStringAttributeType, NO), attribute(@"group", NSStringAttributeType, NO) ]) ]));
                NSMutableArray *rows = [NSMutableArray array];
                for (NSString *name in @[ @"c", @"x", @"y", @"z" ]) {
                    NSManagedObject *o = named(context, @"Item", name);
                    [o setValue:@"G" forKey:@"group"];
                    [rows addObject:o];
                }
                saveAndPrint(context);
                NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:@"Item"];
                [request setSortDescriptors:@[ [NSSortDescriptor sortDescriptorWithKey:@"name" ascending:YES] ]];
                NSFetchedResultsController *frc = [[NSFetchedResultsController alloc] initWithFetchRequest:request
                    managedObjectContext:context sectionNameKeyPath:sectioned ? @"group" : nil cacheName:nil];
                Watcher *watcher = [[Watcher alloc] init];
                watcher->label = sectioned ? "sectioned" : "flat";
                [frc setDelegate:watcher];
                NSError *error = nil;
                if (![frc performFetch:&error]) printError("performFetch", NO, error, 0);
                for (int i = 1; i < 4; i++)
                    [rows[i] setValue:[NSString stringWithFormat:@"a%d", i] forKey:@"name"];
                if (saving) saveAndPrint(context);
                else [context processPendingChanges];
                printf("  order=");
                for (id o in [frc fetchedObjects]) printf("%s ", S(nameOf(o)));
                printf("\n");
                [frc setDelegate:nil];
            });
        }
    }
}

static void caseC(void) {
    for (NSString *type in @[ NSSQLiteStoreType, NSInMemoryStoreType ]) {
        printf("%s\n", S(type));
        guard("c: child inserts e, saves; parent saves; parent undo", ^{
            NSPersistentStoreCoordinator *psc = storeOn(ownerModel(), type);
            NSManagedObjectContext *parent = contextOn(psc);
            named(parent, @"Owner", @"a");
            saveAndPrint(parent);
            undoOn(parent);
            NSManagedObjectContext *child = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
            [child setParentContext:parent];
            NSManagedObject *a = [fetchAll(child, @"Owner") firstObject];
            NSManagedObject *e = named(child, @"Item", @"e");
            [e setValue:a forKey:@"owner"];
            logAwake = YES;
            step(parent, ^{ saveAndPrint(child); });
            NSManagedObjectID *eID = [e objectID];
            saveAndPrint(parent);
            printf("  child e temporaryID=%d parent registered by it=%d\n", [eID isTemporaryID], [parent objectRegisteredForID:eID] != nil);
            NSManagedObject *pe = nil;
            for (NSManagedObject *o in [parent registeredObjects])
                if ([nameOf(o) isEqual:@"e"]) pe = o;
            printf("  parent canUndo=%d\n", [[parent undoManager] canUndo]);
            [parent undo];
            [parent processPendingChanges];
            printSets("parent", parent);
            printObject("parent e", pe);
            printObject("parent a", [[fetchAll(parent, @"Owner") firstObject] self]);
            printSets("child", child);
            printObject("child e", e);
            printObject("child a", a);
            printf("  parent fetch Item=%s\n", S(names(fetchAll(parent, @"Item"))));
            printf("  child fetch Item=%s\n", S(names(fetchAll(child, @"Item"))));
            saveAndPrint(parent);
            readBack(psc);
            logAwake = NO;
        });
    }
}

static void caseD(void) {
    guard("d: made without a context, inserted, saved, deleted, saved, undo", ^{
        NSPersistentStoreCoordinator *psc = storeOn(ownerModel(), NSSQLiteStoreType);
        NSManagedObjectContext *context = contextOn(psc);
        undoOn(context);
        logAwake = YES;
        NSEntityDescription *item = [[[psc managedObjectModel] entitiesByName] objectForKey:@"Item"];
        NSManagedObject *o = [[NSClassFromString(@"Woke") alloc] initWithEntity:item insertIntoManagedObjectContext:nil];
        printf("  insert\n");
        step(context, ^{ [context insertObject:o]; [o setValue:@"o" forKey:@"name"]; });
        printObject("o", o);
        step(context, ^{ [o setValue:@"later" forKey:@"born"]; });
        saveAndPrint(context);
        printf("  delete\n");
        step(context, ^{ [context deleteObject:o]; });
        saveAndPrint(context);
        printf("  undo\n");
        [context undo];
        [context processPendingChanges];
        printSets("after undo", context);
        printObject("o", o);
        saveAndPrint(context);
        readBack(psc);
        logAwake = NO;
    });
}

static void mergeSaveOf(NSManagedObjectContext *into, NSManagedObjectContext *other) {
    id token = [[NSNotificationCenter defaultCenter] addObserverForName:NSManagedObjectContextDidSaveNotification
        object:other queue:nil usingBlock:^(NSNotification *note) { [into mergeChangesFromContextDidSaveNotification:note]; }];
    saveAndPrint(other);
    [[NSNotificationCenter defaultCenter] removeObserver:token];
    [into processPendingChanges];
}

static NSManagedObject *byName(NSManagedObjectContext *context, NSString *entityName, NSString *name) {
    for (NSManagedObject *o in fetchAll(context, entityName))
        if ([nameOf(o) isEqual:name]) return o;
    return nil;
}

static void caseE(void) {
    for (NSString *type in @[ NSSQLiteStoreType, NSXMLStoreType ]) {
        printf("%s\n", S(type));
        guard("e: c.owner a->b, save; other context sets x; merge; undo", ^{
            NSPersistentStoreCoordinator *psc = storeOn(ownerModel(), type);
            NSManagedObjectContext *context = contextOn(psc);
            NSManagedObject *a = named(context, @"Owner", @"a"), *b = named(context, @"Owner", @"b"),
                            *x = named(context, @"Owner", @"x"), *c = named(context, @"Item", @"c");
            [c setValue:a forKey:@"owner"];
            saveAndPrint(context);
            undoOn(context);
            step(context, ^{ [c setValue:b forKey:@"owner"]; });
            saveAndPrint(context);
            NSManagedObjectContext *other = contextOn(psc);
            [byName(other, @"Item", @"c") setValue:byName(other, @"Owner", @"x") forKey:@"owner"];
            mergeSaveOf(context, other);
            printObject("c after merge", c);
            printf("  canUndo=%d\n", [[context undoManager] canUndo]);
            [context undo];
            [context processPendingChanges];
            printObject("a", a); printObject("b", b); printObject("x", x); printObject("c", c);
            printSets("after undo", context);
            saveAndPrint(context);
            readBack(psc);
        });
    }
}

static void caseF(void) {
    for (NSString *type in @[ NSSQLiteStoreType, NSXMLStoreType ]) {
        for (NSString *victim in @[ @"a", @"b" ]) {
            for (int saved = 0; saved < 2; saved++) {
                printf("%s deleted=%s change saved first=%d\n", S(type), S(victim), saved);
                guard("f: c.owner b->a; merge a deletion; undo", ^{
                    NSPersistentStoreCoordinator *psc = storeOn(ownerModel(), type);
                    NSManagedObjectContext *context = contextOn(psc);
                    NSManagedObject *a = named(context, @"Owner", @"a"), *b = named(context, @"Owner", @"b"),
                                    *c = named(context, @"Item", @"c");
                    [c setValue:b forKey:@"owner"];
                    saveAndPrint(context);
                    undoOn(context);
                    step(context, ^{ [c setValue:a forKey:@"owner"]; });
                    if (saved) saveAndPrint(context);
                    NSManagedObjectContext *other = contextOn(psc);
                    [other deleteObject:byName(other, @"Owner", victim)];
                    mergeSaveOf(context, other);
                    printObject("c after merge", c);
                    printf("  canUndo=%d\n", [[context undoManager] canUndo]);
                    [context undo];
                    [context processPendingChanges];
                    printObject("a", a); printObject("b", b); printObject("c", c);
                    printSets("after undo", context);
                    saveAndPrint(context);
                    readBack(psc);
                });
            }
        }
    }
}

static void caseG(void) {
    for (NSString *type in @[ NSSQLiteStoreType, NSInMemoryStoreType ]) {
        printf("%s\n", S(type));
        guard("g: child deletes a, saves, undoes, saves again", ^{
            NSPersistentStoreCoordinator *psc = storeOn(ownerModel(), type);
            NSManagedObjectContext *parent = contextOn(psc);
            named(parent, @"Owner", @"a");
            saveAndPrint(parent);
            NSManagedObjectContext *child = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
            [child setParentContext:parent];
            NSManagedObject *a = [fetchAll(child, @"Owner") firstObject];
            NSManagedObject *pa = [fetchAll(parent, @"Owner") firstObject];
            undoOn(child);
            step(child, ^{ [child deleteObject:a]; });
            saveAndPrint(child);
            printSets("parent after delete", parent);
            [child undo];
            [child processPendingChanges];
            printSets("child after undo", child);
            printObject("child a", a);
            saveAndPrint(child);
            printSets("parent after second save", parent);
            printObject("parent a", pa);
            printf("  parent fetch Owner=%s\n", S(names(fetchAll(parent, @"Owner"))));
            @try { [a setValue:@"edited" forKey:@"name"]; }
            @catch (NSException *e) { printf("EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
            saveAndPrint(child);
            printSets("parent after edit", parent);
            printObject("parent a", pa);
            saveAndPrint(parent);
            readBack(psc);
        });
    }
}

static int willMode, validations;

@interface Willing : NSManagedObject
@end
@implementation Willing
- (void)willSave {
    static BOOL inserted;
    if (willMode == 1 && [self valueForKey:@"must"] && [[self valueForKey:@"name"] isEqual:@"w"])
        [self setValue:nil forKey:@"must"];
    if (willMode == 2 && !inserted && [[self valueForKey:@"name"] isEqual:@"w"]) {
        inserted = YES;
        NSManagedObject *bad = insert([self managedObjectContext], @"Thing");
        [bad setValue:@"bad" forKey:@"name"];
    }
}
- (BOOL)validateForInsert:(NSError **)error {
    validations++;
    BOOL ok = [super validateForInsert:error];
    printf("    validateForInsert %s: %d\n", S(nameOf(self)), ok);
    return ok;
}
- (BOOL)validateForUpdate:(NSError **)error {
    validations++;
    BOOL ok = [super validateForUpdate:error];
    printf("    validateForUpdate %s: %d\n", S(nameOf(self)), ok);
    return ok;
}
@end

static void caseH(void) {
    for (int mode = 1; mode <= 2; mode++) {
        guard(mode == 1 ? "h: willSave makes a value invalid" : "h: willSave inserts an invalid object", ^{
            NSManagedObjectContext *context = memoryContext(modelOf(@[ entity(@"Thing", @"Willing",
                @[ attribute(@"name", NSStringAttributeType, YES), attribute(@"must", NSStringAttributeType, NO) ]) ]));
            NSManagedObject *w = named(context, @"Thing", @"w");
            [w setValue:@"set" forKey:@"must"];
            willMode = mode;
            validations = 0;
            saveAndPrint(context);
            printf("  validations=%d must=%s\n", validations, S([w valueForKey:@"must"]));
            printSets("after save", context);
            willMode = 0;
        });
    }
}

static void caseI(void) {
    for (int fetched = 0; fetched < 2; fetched++) {
        guard(fetched ? "i: merge a model with a fetched property" : "i: model with a fetched property, not merged", ^{
            NSEntityDescription *item = entity(@"Item", nil, @[ attribute(@"name", NSStringAttributeType, YES) ]);
            NSEntityDescription *owner = entity(@"Owner", nil, @[]);
            NSFetchedPropertyDescription *property = [[NSFetchedPropertyDescription alloc] init];
            [property setName:@"recent"];
            NSFetchRequest *request = [[NSFetchRequest alloc] init];
            [request setEntity:item];
            [property setFetchRequest:request];
            [owner setProperties:@[ property ]];
            NSManagedObjectModel *model = modelOf(@[ owner, item ]);
            printf("  built\n");
            if (fetched) {
                NSManagedObjectModel *merged = [NSManagedObjectModel modelByMergingModels:@[ model ]];
                printf("  merged=%d\n", merged != nil);
            } else {
                memoryContext(model);
                printf("  store added\n");
            }
        });
    }
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        void (*cases[])(void) = { caseA, caseB, caseC, caseD, caseE, caseF, caseG, caseH, caseI };
        for (int i = 0; i < 9; i++) {
            if (argc > 1 && argv[1][0] != 'a' + i) continue;
            printf("== %c\n", 'a' + i);
            @try { cases[i](); }
            @catch (NSException *e) { printf("EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
        }
        printf("DONE\n");
    }
    return 0;
}
