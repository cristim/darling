// CFLAGS: -framework Foundation -framework CoreData
// Prints what CoreData does with primitive values of relationships; asserts nothing. Public API only.
// Build (CoreData first): clang -framework CoreData -framework Foundation primitive-probe.m -o primitive-probe
// Run: ./primitive-probe [a|b|c|d|e]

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
                        [NSString stringWithFormat:@"primitive-probe-%d-%d", (int)getpid(), count++]];
    [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:NULL];
    return dir;
}


// ---- Owner.items <-> Item.owner, Owner.list (ordered) <-> Item.listOwner ----

static NSString *nameOf(id o) {
    if (!o) return @"nil";
    if ([o isKindOfClass:[NSManagedObjectID class]]) return @"(objectID)";
    if (![o isKindOfClass:[NSManagedObject class]]) return [o description];
    @try { return [o valueForKey:@"name"] ?: @"(unnamed)"; }
    @catch (NSException *e) { return [e name]; }
}

// class and contents of what was returned
static NSString *show(id value) {
    if (!value) return @"nil";
    if ([value isKindOfClass:[NSSet class]] || [value isKindOfClass:[NSOrderedSet class]] || [value isKindOfClass:[NSArray class]]) {
        NSMutableArray *all = [NSMutableArray array];
        for (id o in value) [all addObject:nameOf(o)];
        if (![value isKindOfClass:[NSOrderedSet class]]) [all sortUsingSelector:@selector(compare:)];
        return [NSString stringWithFormat:@"%@{%@}", NSStringFromClass([value class]), [all componentsJoinedByString:@","]];
    }
    return [NSString stringWithFormat:@"%@(%@)", NSStringFromClass([value class]), nameOf(value)];
}

static NSRelationshipDescription *relationship(NSString *name, NSEntityDescription *destination, BOOL toMany, BOOL ordered) {
    NSRelationshipDescription *r = [[NSRelationshipDescription alloc] init];
    [r setName:name];
    [r setDestinationEntity:destination];
    [r setMaxCount:toMany ? 0 : 1];
    [r setOptional:YES];
    [r setOrdered:ordered];
    [r setDeleteRule:NSNullifyDeleteRule];
    return r;
}

// the generated primitive accessors, declared as a model's class would
@interface Item : NSManagedObject
@property (nonatomic, strong) id owner;
@property (nonatomic, strong) id primitiveOwner;
@property (nonatomic, strong) id primitiveName;
@end
@implementation Item
@dynamic owner, primitiveOwner, primitiveName;
@end

@interface Owner : NSManagedObject
@property (nonatomic, strong) NSSet *items;
@property (nonatomic, strong) NSMutableSet *primitiveItems;
@end
@implementation Owner
@dynamic items, primitiveItems;
@end

static NSManagedObjectModel *model(void) {
    NSEntityDescription *owner = entity(@"Owner", @"Owner", @[]), *item = entity(@"Item", @"Item", @[]);
    NSRelationshipDescription *items = relationship(@"items", item, YES, NO), *back = relationship(@"owner", owner, NO, NO);
    NSRelationshipDescription *list = relationship(@"list", item, YES, YES), *listBack = relationship(@"listOwner", owner, NO, NO);
    [items setInverseRelationship:back]; [back setInverseRelationship:items];
    [list setInverseRelationship:listBack]; [listBack setInverseRelationship:list];
    [owner setProperties:@[ attribute(@"name", NSStringAttributeType, YES), items, list ]];
    [item setProperties:@[ attribute(@"name", NSStringAttributeType, YES), back, listBack ]];
    return modelOf(@[ owner, item ]);
}

@interface Observer : NSObject
@end
@implementation Observer
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    printf("    KVO %s.%s kind=%s\n", S(nameOf(object)), S(keyPath), S([change objectForKey:NSKeyValueChangeKindKey]));
}
@end

static NSPersistentStoreCoordinator *psc;
static NSManagedObjectContext *context;
static NSManagedObject *a, *b, *x, *y;
static Observer *observer;

static NSManagedObject *named(NSManagedObjectContext *in, NSString *entityName, NSString *name) {
    NSManagedObject *o = insert(in, entityName);
    [o setValue:name forKey:@"name"];
    return o;
}

static void observe(NSManagedObject *o) {
    for (NSString *key in [[[o entity] relationshipsByName] allKeys])
        [o addObserver:observer forKeyPath:key options:0 context:NULL];
}

// owners a (items x, list x) and b, items x and y, saved and observed
static void fresh(void) {
    psc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model()];
    NSError *error = nil;
    NSURL *url = [NSURL fileURLWithPath:[tempDir() stringByAppendingPathComponent:@"store"]];
    if (![psc addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:url options:nil error:&error])
        printError("add store", NO, error, 0);
    context = contextOn(psc);
    a = named(context, @"Owner", @"a"); b = named(context, @"Owner", @"b");
    x = named(context, @"Item", @"x"); y = named(context, @"Item", @"y");
    [x setValue:a forKey:@"owner"];
    [x setValue:a forKey:@"listOwner"];
    saveAndPrint(context);
    observer = [[Observer alloc] init];
    observe(a); observe(b); observe(x); observe(y);
}

static void one(const char *label, NSManagedObject *o, NSString *key) {
    @try {
        id primitive = [o primitiveValueForKey:key];
        printf("    %s.%s primitive=%s", label, S(key), S(show(primitive)));
        printf(" value=%s\n", S(show([o valueForKey:key])));
    } @catch (NSException *e) { printf(" EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
}

static void state(const char *when) {
    printf("  %s\n", when);
    one("a", a, @"items"); one("b", b, @"items"); one("a", a, @"list"); one("b", b, @"list");
    one("x", x, @"owner"); one("y", y, @"owner"); one("x", x, @"listOwner"); one("y", y, @"listOwner");
    NSMutableArray *updated = [NSMutableArray array];
    for (NSManagedObject *o in [context updatedObjects]) [updated addObject:nameOf(o)];
    [updated sortUsingSelector:@selector(compare:)];
    printf("    updated={%s} hasChanges=%d changed keys of a=%s x=%s\n", S([updated componentsJoinedByString:@","]),
           [context hasChanges], S([[[a changedValues] allKeys] componentsJoinedByString:@","]),
           S([[[x changedValues] allKeys] componentsJoinedByString:@","]));
}

static void finish(void) {
    @try {
        [context processPendingChanges];
        state("after processPendingChanges");
        saveAndPrint(context);
        NSManagedObjectContext *other = contextOn(psc);
        NSError *error = nil;
        for (NSString *entityName in @[ @"Owner", @"Item" ])
            for (NSManagedObject *o in [other executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:entityName] error:&error])
                for (NSString *key in [[[[o entity] relationshipsByName] allKeys] sortedArrayUsingSelector:@selector(compare:)])
                    one([[NSString stringWithFormat:@"stored %@", nameOf(o)] UTF8String], o, key);
    } @catch (NSException *e) { printf("EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
}

// one setPrimitiveValue: with willChange/didChange around it or without
static void primitiveSet(const char *what, NSString *who, NSString *key, id (^value)(void), BOOL notify) {
    guard(what, ^{
        fresh();
        NSManagedObject *o = [who isEqual:@"a"] ? a : [who isEqual:@"b"] ? b : [who isEqual:@"x"] ? x : y;
        id v = value();
        printf("  setting %s on %s.%s%s\n", S(show(v)), S(who), S(key), notify ? " between willChange and didChange" : "");
        if (notify) [o willChangeValueForKey:key];
        @try {
            [o setPrimitiveValue:v forKey:key];
            id got = [o primitiveValueForKey:key];
            printf("    same instance as passed=%d\n", got == v);
        } @catch (NSException *e) { printf("    EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
        if (notify) [o didChangeValueForKey:key];
        state("after set");
        finish();
    });
}

static void caseA(void) {
    for (int notify = 0; notify < 2; notify++) {
        primitiveSet("a: to-one object", @"y", @"owner", ^id { return b; }, notify);
        primitiveSet("a: to-one nil", @"x", @"owner", ^id { return nil; }, notify);
        primitiveSet("a: to-many NSSet", @"b", @"items", ^id { return [NSSet setWithObjects:x, y, nil]; }, notify);
        primitiveSet("a: to-many NSMutableSet", @"b", @"items", ^id { return [NSMutableSet setWithObject:y]; }, notify);
        primitiveSet("a: to-many nil", @"a", @"items", ^id { return nil; }, notify);
        primitiveSet("a: ordered NSOrderedSet", @"b", @"list", ^id { return [NSOrderedSet orderedSetWithObjects:y, x, nil]; }, notify);
        primitiveSet("a: ordered NSMutableOrderedSet", @"b", @"list", ^id { return [NSMutableOrderedSet orderedSetWithObject:y]; }, notify);
    }
}

static void caseB(void) {
    for (NSString *key in @[ @"items", @"list" ]) {
        printf("%s\n", S(key));
        guard("b: mutating what primitiveValueForKey: returned", ^{
            fresh();
            id set = [a primitiveValueForKey:key];
            printf("  got %s again same instance=%d\n", S(show(set)), set == [a primitiveValueForKey:key]);
            @try { [set addObject:y]; }
            @catch (NSException *e) { printf("  EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
            printf("  the returned one now %s\n", S(show(set)));
            state("after addObject:");
            finish();
        });
        guard("b: the set that was passed, mutated afterwards", ^{
            fresh();
            id set = [key isEqual:@"list"] ? (id)[NSMutableOrderedSet orderedSetWithObject:x] : (id)[NSMutableSet setWithObject:x];
            [b setPrimitiveValue:set forKey:key];
            [set addObject:y];
            state("after addObject: to the passed set");
        });
        guard("b: an untouched to-many, of a new and of a fetched object", ^{
            fresh();
            NSManagedObject *fresher = named(context, @"Owner", @"n");
            one("new n", fresher, key);
            NSManagedObjectContext *other = contextOn(psc);
            for (NSManagedObject *o in [other executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Owner"] error:NULL]) {
                printf("    fetched fault=%d ", [o isFault]);
                printf("primitive=%s\n", S(show([o primitiveValueForKey:key])));
                printf("    fault after=%d value=%s\n", [o isFault], S(show([o valueForKey:key])));
            }
        });
    }
}

static void caseC(void) {
    for (int many = 0; many < 2; many++) {
        NSString *who = many ? @"b" : @"y", *key = many ? @"items" : @"owner";
        id (^wrap)(id) = ^id (id o) { return many ? (id)[NSSet setWithObject:o] : o; };
        primitiveSet("c: saved object of another context", who, key, ^id {
            NSManagedObjectContext *other = contextOn(psc);
            NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:many ? @"Item" : @"Owner"];
            [request setPredicate:[NSPredicate predicateWithFormat:@"name == %@", many ? @"y" : @"b"]];
            return wrap([[other executeFetchRequest:request error:NULL] firstObject]);
        }, YES);
        primitiveSet("c: unsaved object of another context", who, key, ^id {
            return wrap(named(contextOn(psc), many ? @"Item" : @"Owner", @"elsewhere"));
        }, YES);
        primitiveSet("c: object without a context", who, key, ^id {
            NSEntityDescription *e = [[[psc managedObjectModel] entitiesByName] objectForKey:many ? @"Item" : @"Owner"];
            NSManagedObject *o = [[NSClassFromString([e managedObjectClassName]) alloc] initWithEntity:e insertIntoManagedObjectContext:nil];
            [o setValue:@"nowhere" forKey:@"name"];
            return wrap(o);
        }, YES);
        primitiveSet("c: NSManagedObjectID", who, key, ^id { return wrap([(many ? y : b) objectID]); }, YES);
        primitiveSet("c: a string", who, key, ^id { return wrap(@"text"); }, YES);
        primitiveSet("c: object of the wrong entity", who, key, ^id { return wrap(many ? a : x); }, YES);
    }
}

static void caseD(void) {
    for (NSString *selector in @[ @"primitiveOwner", @"setPrimitiveOwner:", @"primitiveName", @"setPrimitiveName:" ])
        printf("  Item responds to %s: %d\n", S(selector), [Item instancesRespondToSelector:NSSelectorFromString(selector)]);
    guard("d: generated primitive accessors", ^{
        fresh();
        Item *item = (Item *)y;
        printf("  Item responds now: get=%d set=%d\n", [item respondsToSelector:@selector(primitiveOwner)],
               [item respondsToSelector:@selector(setPrimitiveOwner:)]);
        [item willChangeValueForKey:@"owner"];
        item.primitiveOwner = b;
        [item didChangeValueForKey:@"owner"];
        printf("  primitiveOwner=%s\n", S(show(item.primitiveOwner)));
        NSMutableSet *items = [(Owner *)a primitiveItems];
        printf("  primitiveItems=%s\n", S(show(items)));
        [items addObject:y];
        state("after set");
        finish();
    });
}

static void caseE(void) {
    guard("e: awakeFromInsert-time values: setPrimitiveValue on a new object, then save", ^{
        fresh();
        NSManagedObject *n = named(context, @"Item", @"n");
        [n setPrimitiveValue:a forKey:@"owner"];
        printf("  n.owner=%s a.items=%s\n", S(show([n valueForKey:@"owner"])), S(show([a valueForKey:@"items"])));
        saveAndPrint(context);
        NSManagedObjectContext *other = contextOn(psc);
        for (NSManagedObject *o in [other executeFetchRequest:[NSFetchRequest fetchRequestWithEntityName:@"Item"] error:NULL])
            one([nameOf(o) UTF8String], o, @"owner");
    });
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        void (*cases[])(void) = { caseA, caseB, caseC, caseD, caseE };
        for (int i = 0; i < 5; i++) {
            if (argc > 1 && argv[1][0] != 'a' + i) continue;
            printf("== %c\n", 'a' + i);
            @try { cases[i](); }
            @catch (NSException *e) { printf("EXCEPTION %s: %s\n", S([e name]), S([e reason])); }
        }
        printf("DONE\n");
    }
    return 0;
}
