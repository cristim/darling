// CFLAGS: -framework Foundation -framework CoreData
// Prints what CoreData does where Darling's tests and macOS disagreed; asserts nothing. Public API only.
// Build (CoreData first): clang -framework CoreData -framework Foundation diff-probe.m -o diff-probe
// Run: ./diff-probe [a|b|c|d|e|f|g|h]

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
                        [NSString stringWithFormat:@"diff-probe-%d-%d", (int)getpid(), count++]];
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:NULL];
    return dir;
}

// ---- a: fetched results controller ----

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

static void caseA(void) {
    printf("types: insert=%lu delete=%lu move=%lu update=%lu\n", (unsigned long)NSFetchedResultsChangeInsert,
           (unsigned long)NSFetchedResultsChangeDelete, (unsigned long)NSFetchedResultsChangeMove,
           (unsigned long)NSFetchedResultsChangeUpdate);
    for (int saving = 1; saving >= 0; saving--) {
        guard(saving ? "a: each step ends in save" : "a: each step ends in processPendingChanges", ^{
            NSManagedObjectContext *context = memoryContext(modelOf(@[ entity(@"Item", nil,
                @[ attribute(@"name", NSStringAttributeType, NO), attribute(@"group", NSStringAttributeType, NO) ]) ]));
            NSArray *rows = @[ @[ @"b1", @"B" ], @[ @"a1", @"A" ], @[ @"a2", @"A" ], @[ @"c1", @"C" ] ];
            NSMutableDictionary *items = [NSMutableDictionary dictionary];
            for (NSArray *row in rows) {
                NSManagedObject *o = insert(context, @"Item");
                [o setValue:row[0] forKey:@"name"];
                [o setValue:row[1] forKey:@"group"];
                items[row[0]] = o;
            }
            saveAndPrint(context);
            NSMutableArray *keep = [NSMutableArray array];
            for (int grouped = 1; grouped >= 0; grouped--) {
                NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:@"Item"];
                NSSortDescriptor *byName = [NSSortDescriptor sortDescriptorWithKey:@"name" ascending:YES];
                NSSortDescriptor *byGroup = [NSSortDescriptor sortDescriptorWithKey:@"group" ascending:YES];
                [request setSortDescriptors:grouped ? @[ byGroup, byName ] : @[ byName ]];
                NSFetchedResultsController *frc = [[NSFetchedResultsController alloc] initWithFetchRequest:request
                    managedObjectContext:context sectionNameKeyPath:grouped ? @"group" : nil cacheName:nil];
                Watcher *watcher = [[Watcher alloc] init];
                watcher->label = grouped ? "grouped" : "flat";
                [frc setDelegate:watcher];
                NSError *error = nil;
                BOOL ok = [frc performFetch:&error];
                if (!ok) printError("performFetch", ok, error, 0);
                [keep addObject:frc];
                [keep addObject:watcher];
            }
            void (^step)(const char *) = ^(const char *what) {
                printf(" step: %s\n", what);
                if (saving) saveAndPrint(context);
                else [context processPendingChanges];
                fflush(stdout);
            };
            NSManagedObject *added = insert(context, @"Item");
            [added setValue:@"d1" forKey:@"name"];
            [added setValue:@"D" forKey:@"group"];
            step("insert d1 into new section D");
            [added setValue:@"d0" forKey:@"name"];
            step("update d1 to d0 in place");
            [context deleteObject:added];
            step("delete d0, emptying section D");
            [items[@"a1"] setValue:@"z" forKey:@"name"];
            step("rename a1 to z");
            [items[@"a2"] setValue:@"C" forKey:@"group"];
            step("move a2 from section A to C");
            [items[@"b1"] setValue:@"E" forKey:@"group"];
            step("move b1, only member of B, to new section E");
            for (id frc in keep)
                if ([frc isKindOfClass:[NSFetchedResultsController class]]) [frc setDelegate:nil];
        });
    }
}

// ---- b: delete rules ----

static void state(const char *when, NSManagedObject *owner, NSArray *items) {
    @try {
        printf("  %s: owner isDeleted=%d items=%lu", when, [owner isDeleted],
               (unsigned long)[[owner valueForKey:@"items"] count]);
        for (NSManagedObject *item in items)
            printf(" | item isDeleted=%d owner=%s", [item isDeleted], [item valueForKey:@"owner"] ? "set" : "nil");
        printf("\n");
    } @catch (NSException *e) {
        printf("EXCEPTION %s: %s\n", S([e name]), S([e reason]));
    }
    fflush(stdout);
}

static void caseB(void) {
    NSDeleteRule rules[] = { NSCascadeDeleteRule, NSNullifyDeleteRule };
    for (int r = 0; r < 2; r++) {
        NSDeleteRule rule = rules[r];
        guard(r ? "b: nullify" : "b: cascade", ^{
            NSEntityDescription *owner = entity(@"Owner", nil, @[]), *item = entity(@"Item", nil, @[]);
            NSRelationshipDescription *items = [[NSRelationshipDescription alloc] init];
            NSRelationshipDescription *back = [[NSRelationshipDescription alloc] init];
            [items setName:@"items"];
            [items setDestinationEntity:item];
            [items setMaxCount:0];
            [items setDeleteRule:rule];
            [back setName:@"owner"];
            [back setDestinationEntity:owner];
            [back setMaxCount:1];
            [back setDeleteRule:NSNullifyDeleteRule];
            [items setInverseRelationship:back];
            [back setInverseRelationship:items];
            [owner setProperties:@[ items ]];
            [item setProperties:@[ back ]];
            NSManagedObjectContext *context = memoryContext(modelOf(@[ owner, item ]));
            NSManagedObject *o = insert(context, @"Owner");
            NSArray *made = @[ insert(context, @"Item"), insert(context, @"Item") ];
            for (NSManagedObject *i in made) [i setValue:o forKey:@"owner"];
            saveAndPrint(context);
            [context deleteObject:o];
            state("after deleteObject:", o, made);
            [context processPendingChanges];
            state("after processPendingChanges", o, made);
            saveAndPrint(context);
            state("after save", o, made);
        });
    }
}

// ---- c: callbacks ----

static int awakes;
static BOOL veto;

@interface Logged : NSManagedObject
@end
@implementation Logged
- (void)note:(const char *)what {
    printf("  %s inserted=%d updated=%d deleted=%d\n", what, [self isInserted], [self isUpdated], [self isDeleted]);
}
- (void)awakeFromInsert { [super awakeFromInsert]; awakes++; [self note:"awakeFromInsert"]; }
- (void)willSave { [super willSave]; [self note:"willSave"]; }
- (void)didSave { [super didSave]; [self note:"didSave"]; }
- (BOOL)validateForInsert:(NSError **)e { [self note:"validateForInsert:"]; return [super validateForInsert:e]; }
- (BOOL)validateForUpdate:(NSError **)e { [self note:"validateForUpdate:"]; return [super validateForUpdate:e]; }
- (BOOL)validateForDelete:(NSError **)e {
    [self note:"validateForDelete:"];
    return veto ? NO : [super validateForDelete:e];
}
@end

@interface Late : Logged
@end
@implementation Late
- (void)willSave {
    [super willSave];
    if (![self isDeleted] && ![self primitiveValueForKey:@"required"]) [self setValue:@"late" forKey:@"required"];
}
@end

static NSManagedObjectModel *loggedModel(void) {
    return modelOf(@[ entity(@"Logged", @"Logged", @[ attribute(@"name", NSStringAttributeType, YES) ]),
                      entity(@"Late", @"Late", @[ attribute(@"required", NSStringAttributeType, NO) ]) ]);
}

static void caseC(void) {
    guard("c: order for insert, update, delete", ^{
        NSManagedObjectContext *context = memoryContext(loggedModel());
        NSManagedObject *o = insert(context, @"Logged");
        printf(" save insert\n");
        saveAndPrint(context);
        [o setValue:@"x" forKey:@"name"];
        printf(" save update\n");
        saveAndPrint(context);
        [context deleteObject:o];
        printf(" save delete\n");
        saveAndPrint(context);
    });
    guard("c: required attribute set only in willSave", ^{
        NSManagedObjectContext *context = memoryContext(loggedModel());
        NSManagedObject *o = insert(context, @"Late");
        saveAndPrint(context);
        printf("  required=%s hasChanges=%d\n", S([o valueForKey:@"required"]), [context hasChanges]);
    });
    guard("c: validateForDelete: returns NO without an error", ^{
        NSManagedObjectContext *context = memoryContext(loggedModel());
        NSManagedObject *o = insert(context, @"Logged");
        saveAndPrint(context);
        [context deleteObject:o];
        veto = YES;
        saveAndPrint(context);
        printf("  isDeleted=%d hasChanges=%d\n", [o isDeleted], [context hasChanges]);
    });
    veto = NO;
    guard("c: initWithEntity: nil context, then insertObject: twice", ^{
        NSManagedObjectModel *model = loggedModel();
        NSManagedObjectContext *context = memoryContext(model);
        awakes = 0;
        Logged *o = [[Logged alloc] initWithEntity:[model entitiesByName][@"Logged"] insertIntoManagedObjectContext:nil];
        printf("  after init: awakes=%d\n", awakes);
        [context insertObject:o];
        printf("  after first insertObject: awakes=%d\n", awakes);
        [context insertObject:o];
        printf("  after second insertObject: awakes=%d\n", awakes);
        [context processPendingChanges];
        printf("  after processPendingChanges: awakes=%d\n", awakes);
    });
}

// ---- d: metadata ----

static NSManagedObjectModel *thingModel(void) {
    return modelOf(@[ entity(@"Thing", nil, @[ attribute(@"v", NSStringAttributeType, YES) ]) ]);
}

static void printMetadata(const char *what, NSDictionary *metadata) {
    printf("  %s:", what);
    if (!metadata) { printf(" (nil)\n"); return; }
    for (NSString *key in [[metadata allKeys] sortedArrayUsingSelector:@selector(compare:)]) {
        if ([key isEqual:NSStoreModelVersionHashesKey]) printf(" %s=<hashes>;", S(key));
        else printf(" %s=%.80s;", S(key), S(metadata[key]));
    }
    printf("\n");
}

static NSDictionary *readMetadata(NSString *type, NSURL *url) {
    NSError *error = nil;
    NSDictionary *m = [NSPersistentStoreCoordinator metadataForPersistentStoreOfType:type URL:url options:nil error:&error];
    if (!m) printError("metadataForPersistentStoreOfType:", NO, error, 1);
    return m;
}

static NSURL *makeStore(NSString *path) {
    NSURL *url = [NSURL fileURLWithPath:path];
    @autoreleasepool {
        NSPersistentStoreCoordinator *psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:thingModel()];
        NSError *error = nil;
        NSPersistentStore *store = [psc addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:url options:nil error:&error];
        if (!store) { printError("add store", NO, error, 1); return url; }
        NSManagedObjectContext *context = contextOn(psc);
        insert(context, @"Thing");
        saveAndPrint(context);
        [psc removePersistentStore:store error:NULL];
    }
    return url;
}

static void caseD(void) {
    NSArray *dicts = @[ @{ @"AppKey" : @"own-uuid", NSStoreUUIDKey : @"bogus" },
                        @{ @"AppKey" : @"other-type", NSStoreTypeKey : NSXMLStoreType },
                        @{ @"AppKey" : @"no-uuid" } ];
    for (NSDictionary *mine in dicts) {
        guard([[NSString stringWithFormat:@"d: +setMetadata: %@", mine[@"AppKey"]] UTF8String], ^{
            NSURL *url = makeStore([tempDir() stringByAppendingPathComponent:@"s.sqlite"]);
            printMetadata("before", readMetadata(NSSQLiteStoreType, url));
            NSError *error = nil;
            BOOL ok = [NSPersistentStoreCoordinator setMetadata:mine forPersistentStoreOfType:NSSQLiteStoreType
                                                           URL:url options:nil error:&error];
            printError("set", ok, ok ? nil : error, 1);
            printMetadata("after", readMetadata(NSSQLiteStoreType, url));
        });
        guard([[NSString stringWithFormat:@"d: -setMetadata:forPersistentStore: %@", mine[@"AppKey"]] UTF8String], ^{
            NSURL *url = makeStore([tempDir() stringByAppendingPathComponent:@"s.sqlite"]);
            NSPersistentStoreCoordinator *psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:thingModel()];
            NSError *error = nil;
            NSPersistentStore *store = [psc addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:url options:nil error:&error];
            if (!store) { printError("add store", NO, error, 1); return; }
            printMetadata("before", [psc metadataForPersistentStore:store]);
            [psc setMetadata:mine forPersistentStore:store];
            printMetadata("set, not saved", [psc metadataForPersistentStore:store]);
            NSManagedObjectContext *context = contextOn(psc);
            insert(context, @"Thing");
            saveAndPrint(context);
            printMetadata("saved", [psc metadataForPersistentStore:store]);
            printf("  identifier=%s type=%s\n", S([store identifier]), S([store type]));
            [psc removePersistentStore:store error:NULL];
            printMetadata("from disk", readMetadata(NSSQLiteStoreType, url));
        });
    }
    guard("d: +setMetadata: with type XML on a SQLite file", ^{
        NSURL *url = makeStore([tempDir() stringByAppendingPathComponent:@"s.sqlite"]);
        NSError *error = nil;
        BOOL ok = [NSPersistentStoreCoordinator setMetadata:@{ @"AppKey" : @"xml-call" } forPersistentStoreOfType:NSXMLStoreType
                                                       URL:url options:nil error:&error];
        printError("set", ok, ok ? nil : error, 1);
        printMetadata("read as SQLite", readMetadata(NSSQLiteStoreType, url));
    });
}

// ---- e: destroy ----

static void listFiles(const char *when, NSString *dir) {
    printf("  %s:", when);
    for (NSString *name in [[[NSFileManager defaultManager] contentsOfDirectoryAtPath:dir error:NULL]
                              sortedArrayUsingSelector:@selector(compare:)]) {
        struct stat st;
        if (lstat([[dir stringByAppendingPathComponent:name] fileSystemRepresentation], &st)) continue;
        printf(" %s(%s%lld)", S(name), S_ISLNK(st.st_mode) ? "link," : "", (long long)st.st_size);
    }
    printf("\n");
    fflush(stdout);
}

static void caseE(void) {
    for (int n = 0; n < 4; n++) {
        BOOL attached = n < 2, linked = n & 1;
        char name[64];
        snprintf(name, sizeof name, "e: %s, %s", attached ? "attached" : "not attached", linked ? "through symlink" : "direct");
        guard(name, ^{
            NSString *dir = tempDir(), *real = [dir stringByAppendingPathComponent:@"real.sqlite"];
            NSString *link = [dir stringByAppendingPathComponent:@"link.sqlite"];
            NSURL *url = makeStore(real);
            NSPersistentStoreCoordinator *psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:thingModel()];
            NSError *error = nil;
            if (attached && ![psc addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:url options:nil error:&error])
                printError("add store", NO, error, 1);
            for (NSString *suffix in @[ @"-journal", @"-wal", @"-shm" ]) {
                NSString *side = [real stringByAppendingString:suffix];
                if (![[NSFileManager defaultManager] fileExistsAtPath:side])
                    [@"x" writeToFile:side atomically:NO encoding:NSUTF8StringEncoding error:NULL];
            }
            if (linked && symlink([real fileSystemRepresentation], [link fileSystemRepresentation])) perror("symlink");
            listFiles("before", dir);
            printf("  stores before=%lu\n", (unsigned long)[[psc persistentStores] count]);
            NSURL *target = [NSURL fileURLWithPath:linked ? link : real];
            error = nil;
            BOOL ok = [psc destroyPersistentStoreAtURL:target withType:NSSQLiteStoreType options:nil error:&error];
            printError("destroy", ok, ok ? nil : error, 1);
            printf("  stores after=%lu\n", (unsigned long)[[psc persistentStores] count]);
            listFiles("after", dir);
            NSPersistentStoreCoordinator *again = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:thingModel()];
            error = nil;
            NSPersistentStore *store = [again addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:target options:nil error:&error];
            printError("open again", store != nil, store ? nil : error, 1);
            if (store) {
                error = nil;
                NSUInteger count = [contextOn(again) countForFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Thing"] error:&error];
                if (count == NSNotFound) printError("count", NO, error, 1);
                else printf("  objects=%lu\n", (unsigned long)count);
            }
            listFiles("after reopen", dir);
        });
    }
}

// ---- f: @dynamic accessors ----

@interface Named : NSManagedObject
@property(nonatomic, retain, getter=fetchG) NSString *onlyGetter;
@property(nonatomic, retain, setter=assignS:) NSString *onlySetter;
@property(nonatomic, retain, getter=fetchB, setter=assignB:) NSString *both;
@property(nonatomic, getter=isFlag) BOOL flag;
@end
@implementation Named
@dynamic onlyGetter, onlySetter, both, flag;
@end

static void caseF(void) {
    // key, default setter, declared getter, declared setter
    NSArray *specs = @[ @[ @"onlyGetter", @"setOnlyGetter:", @"fetchG", @"setOnlyGetter:" ],
                        @[ @"onlySetter", @"setOnlySetter:", @"onlySetter", @"assignS:" ],
                        @[ @"both", @"setBoth:", @"fetchB", @"assignB:" ],
                        @[ @"flag", @"setFlag:", @"isFlag", @"setFlag:" ] ];
    for (NSArray *spec in specs) {
        NSString *key = spec[0];
        BOOL boolean = [key isEqual:@"flag"];
        guard([[NSString stringWithFormat:@"f: %@", key] UTF8String], ^{
            NSManagedObjectContext *context = memoryContext(modelOf(@[ entity(@"Named", @"Named",
                @[ attribute(@"onlyGetter", NSStringAttributeType, YES), attribute(@"onlySetter", NSStringAttributeType, YES),
                   attribute(@"both", NSStringAttributeType, YES), attribute(@"flag", NSBooleanAttributeType, YES) ]) ]));
            Named *o = (Named *)insert(context, @"Named");
            NSArray *getters = [spec[2] isEqual:key] ? @[ key ] : @[ key, spec[2] ];
            NSArray *setters = [spec[3] isEqual:spec[1]] ? @[ spec[1] ] : @[ spec[1], spec[3] ];
            for (NSString *s in [getters arrayByAddingObjectsFromArray:setters])
                printf("  respondsToSelector:%s = %d\n", S(s), [o respondsToSelector:NSSelectorFromString(s)]);
            for (NSString *s in setters) {
                @try {
                    [o setPrimitiveValue:nil forKey:key];
                    SEL sel = NSSelectorFromString(s);
                    if (boolean) ((void (*)(id, SEL, BOOL))objc_msgSend)(o, sel, YES);
                    else ((void (*)(id, SEL, id))objc_msgSend)(o, sel, s);
                    printf("  call %s -> primitive=%s\n", S(s), S([o primitiveValueForKey:key]));
                } @catch (NSException *e) { printf("  call %s EXCEPTION %s: %s\n", S(s), S([e name]), S([e reason])); }
            }
            for (NSString *s in getters) {
                @try {
                    [o setPrimitiveValue:boolean ? (id)@YES : (id)@"stored" forKey:key];
                    SEL sel = NSSelectorFromString(s);
                    if (boolean) printf("  call %s = %d\n", S(s), ((BOOL (*)(id, SEL))objc_msgSend)(o, sel));
                    else printf("  call %s = %s\n", S(s), S(((id (*)(id, SEL))objc_msgSend)(o, sel)));
                } @catch (NSException *e) { printf("  call %s EXCEPTION %s: %s\n", S(s), S([e name]), S([e reason])); }
            }
            for (NSString *k in getters) {
                @try {
                    [o setPrimitiveValue:boolean ? (id)@YES : (id)@"stored" forKey:key];
                    printf("  valueForKey:%s = %s\n", S(k), S([o valueForKey:k]));
                } @catch (NSException *e) { printf("  valueForKey:%s EXCEPTION %s: %s\n", S(k), S([e name]), S([e reason])); }
                @try {
                    [o setPrimitiveValue:nil forKey:key];
                    [o setValue:boolean ? (id)@YES : (id)@"kvc" forKey:k];
                    printf("  setValue:forKey:%s -> primitive=%s\n", S(k), S([o primitiveValueForKey:key]));
                } @catch (NSException *e) { printf("  setValue:forKey:%s EXCEPTION %s: %s\n", S(k), S([e name]), S([e reason])); }
            }
        });
    }
}

// ---- g: detailed errors ----

static void caseG(void) {
    guard("g: two missing required attributes in one object, then two objects", ^{
        for (int objects = 1; objects <= 2; objects++) {
            NSManagedObjectContext *context = memoryContext(modelOf(@[ entity(@"Strict", nil,
                @[ attribute(@"p", NSStringAttributeType, NO), attribute(@"q", NSStringAttributeType, NO) ]) ]));
            for (int i = 0; i < objects; i++) insert(context, @"Strict");
            printf(" objects=%d\n", objects);
            saveAndPrint(context);
        }
    });
    guard("g: exported NSDetailedErrorsKey", ^{
        const char *images[] = { "/System/Library/Frameworks/CoreData.framework/CoreData",
                                 "/System/Library/Frameworks/Foundation.framework/Foundation" };
        for (int i = 0; i < 2; i++) {
            void *handle = dlopen(images[i], RTLD_NOW);
            void *symbol = handle ? dlsym(handle, "NSDetailedErrorsKey") : NULL;
            Dl_info info;
            const char *owner = symbol && dladdr(symbol, &info) ? info.dli_fname : "-";
            printf("  dlsym(%s) = %s defined in %s\n", images[i], symbol ? S(*(NSString *__unsafe_unretained *)symbol) : "(none)", owner);
        }
        printf("  linked NSDetailedErrorsKey = %s\n", S(NSDetailedErrorsKey));
    });
}

// ---- h: compatibility ----

static NSManagedObjectModel *variant(NSAttributeType type, BOOL optional, int entities) {
    NSMutableArray *all = [NSMutableArray arrayWithObject:entity(@"Thing", nil, @[ attribute(@"v", type, optional) ])];
    if (entities > 1) [all addObject:entity(@"Other", nil, @[ attribute(@"w", NSStringAttributeType, YES) ])];
    if (entities > 2) [all addObject:entity(@"Third", nil, @[ attribute(@"x", NSStringAttributeType, YES) ])];
    return modelOf(all);
}

static void caseH(void) {
    guard("h: store made with Thing(v optional string) + Other", ^{
        NSURL *url = [NSURL fileURLWithPath:[tempDir() stringByAppendingPathComponent:@"h.sqlite"]];
        NSPersistentStoreCoordinator *psc = [[NSPersistentStoreCoordinator alloc]
            initWithManagedObjectModel:variant(NSStringAttributeType, YES, 2)];
        NSError *error = nil;
        NSPersistentStore *store = [psc addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:url options:nil error:&error];
        if (!store) { printError("add store", NO, error, 1); return; }
        [psc removePersistentStore:store error:NULL];
        NSDictionary *metadata = readMetadata(NSSQLiteStoreType, url);
        printMetadata("metadata", metadata);
        NSMutableDictionary *without = [metadata mutableCopy];
        // Not every build exports the symbol, so it is looked up.
        NSString *__unsafe_unretained *symbol = (NSString *__unsafe_unretained *)dlsym(RTLD_DEFAULT, "NSStoreModelVersionHashesVersionKey");
        NSString *versionKey = symbol ? *symbol : @"NSStoreModelVersionHashesVersion";
        printf("  version key symbol=%s name=%s present=%d\n", symbol ? "yes" : "no", S(versionKey), metadata[versionKey] != nil);
        [without removeObjectForKey:versionKey];
        const char *names[] = { "same model", "v is integer", "v is required", "entity added", "entity removed" };
        NSArray *models = @[ variant(NSStringAttributeType, YES, 2), variant(NSInteger64AttributeType, YES, 2),
                             variant(NSStringAttributeType, NO, 2), variant(NSStringAttributeType, YES, 3),
                             variant(NSStringAttributeType, YES, 1) ];
        for (int i = 0; i < 5; i++)
            printf("  %s: with version key=%d without=%d\n", names[i],
                   [models[i] isConfiguration:nil compatibleWithStoreMetadata:metadata],
                   [models[i] isConfiguration:nil compatibleWithStoreMetadata:without]);
    });
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    void (*cases[])(void) = { caseA, caseB, caseC, caseD, caseE, caseF, caseG, caseH };
    for (int i = 0; i < 8; i++) {
        if (argc > 1 && argv[1][0] != 'a' + i) continue;
        printf("== %c\n", 'a' + i);
        @autoreleasepool {
            @try { cases[i](); }
            @catch (NSException *e) { printf("EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
        }
    }
    printf("DONE\n");
    return 0;
}
