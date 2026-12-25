// CFLAGS: -framework Foundation -framework CoreData
// Prints what undo and redo do with relationship changes. Public API only; asserts nothing. Builds with or without ARC.
// usage: undo-probe [case name]   (default: all cases, each in the modes "group", "nogroup" and "byevent")
#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdio.h>
#include <unistd.h>

@interface Node : NSManagedObject
@end
@implementation Node
@end

static int registrations, invocations, handlers, opened, closed;

@interface CountingUndoManager : NSUndoManager
@end
@implementation CountingUndoManager
- (void) registerUndoWithTarget: (id) target selector: (SEL) selector object: (id) object {
    registrations++;
    [super registerUndoWithTarget: target selector: selector object: object];
}
- (void) registerUndoWithTarget: (id) target handler: (void (^)(id)) handler {
    handlers++;
    [super registerUndoWithTarget: target handler: handler];
}
- (id) prepareWithInvocationTarget: (id) target {
    invocations++;
    return [super prepareWithInvocationTarget: target];
}
@end

static int mode; // 0: explicit groups, 1: no group, 2: groupsByEvent
static NSManagedObjectContext *context;
static NSPersistentStoreCoordinator *coordinator;
static NSUndoManager *manager;
static NSMutableArray *objects, *names;
static Node *a, *b, *c, *d;

static NSString *nameOf(id object) {
    NSUInteger i = [objects indexOfObjectIdenticalTo: object];
    return i == NSNotFound ? @"?" : [names objectAtIndex: i];
}

static void know(id object, NSString *name) {
    [objects addObject: object];
    [names addObject: name];
}

static NSString *list(id set) {
    NSMutableArray *all = [NSMutableArray array];
    for (id object in set)
        [all addObject: nameOf(object)];
    return [[all sortedArrayUsingSelector: @selector(compare:)] componentsJoinedByString: @","];
}

static NSString *stateOf(NSArray *some) {
    NSMutableString *text = [NSMutableString string];
    for (NSManagedObject *object in some) {
        @try {
            if ([object managedObjectContext] == nil) {
                [text appendFormat: @"%@(no context); ", nameOf(object)];
                continue;
            }
            if ([object isDeleted]) {
                [text appendFormat: @"%@(deleted); ", nameOf(object)];
                continue;
            }
            for (NSString *key in @[@"owner", @"items", @"spouse", @"tags", @"tagged", @"pin", @"stars"]) {
                id value = [object valueForKey: key];
                NSString *related = [value isKindOfClass: [NSSet class]] ? list(value) : value != nil ? nameOf(value) : @"";
                if ([related length] > 0)
                    [text appendFormat: @"%@.%@=%@; ", nameOf(object), key, related];
            }
        } @catch (NSException *e) {
            [text appendFormat: @"%@(exception %@); ", nameOf(object), [e name]];
        }
    }
    return text;
}

static void dump(NSString *label) {
    printf("  [%s] state: %s\n", [label UTF8String], [stateOf(objects) UTF8String]);
    printf("  [%s] canUndo=%d canRedo=%d level=%ld hasChanges=%d inserted={%s} updated={%s} deleted={%s} "
           "registrations=%d/%d/%d groups=%d/%d\n",
           [label UTF8String], [manager canUndo], [manager canRedo], (long) [manager groupingLevel], [context hasChanges],
           [list([context insertedObjects]) UTF8String], [list([context updatedObjects]) UTF8String],
           [list([context deletedObjects]) UTF8String], registrations, invocations, handlers, opened, closed);
}

static void grouped(void (^block)(void)) {
    if (mode == 0)
        [manager beginUndoGrouping];
    block();
    [context processPendingChanges];
    if (mode == 0)
        [manager endUndoGrouping];
}

static void change(NSString *label, void (^block)(void)) {
    grouped(block);
    dump(label);
}

static void undo(void) {
    [context undo];
    [context processPendingChanges];
    dump(@"undo");
}

static void redo(void) {
    [context redo];
    [context processPendingChanges];
    dump(@"redo");
}

static void save(NSManagedObjectContext *saved) {
    NSError *error = nil;
    if (![saved save: &error])
        printf("  save failed: %s\n", [[error description] UTF8String]);
}

// Undoes all that is left and counts the steps.
static void steps(void) {
    int count = 0;
    while ([manager canUndo] && count < 10) {
        [context undo];
        [context processPendingChanges];
        count++;
        printf("  step %d: %s\n", count, [stateOf(objects) UTF8String]);
    }
    printf("  undo steps left: %d\n", count);
}

static NSRelationshipDescription *relationship(NSString *name, NSEntityDescription *destination, BOOL toMany, NSDeleteRule rule) {
    NSRelationshipDescription *r = [[NSRelationshipDescription alloc] init];
    [r setName: name];
    [r setDestinationEntity: destination];
    [r setMaxCount: toMany ? 0 : 1];
    [r setOptional: YES];
    [r setDeleteRule: rule];
    return r;
}

static NSManagedObjectModel *model(NSDeleteRule itemsRule) {
    NSEntityDescription *node = [[NSEntityDescription alloc] init];
    [node setName: @"Node"];
    [node setManagedObjectClassName: @"Node"];
    NSAttributeDescription *name = [[NSAttributeDescription alloc] init];
    [name setName: @"name"];
    [name setAttributeType: NSStringAttributeType];
    NSRelationshipDescription *owner = relationship(@"owner", node, NO, NSNullifyDeleteRule),
        *items = relationship(@"items", node, YES, itemsRule), *spouse = relationship(@"spouse", node, NO, NSNullifyDeleteRule),
        *tags = relationship(@"tags", node, YES, NSNullifyDeleteRule), *tagged = relationship(@"tagged", node, YES, NSNullifyDeleteRule),
        *pin = relationship(@"pin", node, NO, NSNullifyDeleteRule), *stars = relationship(@"stars", node, YES, NSNullifyDeleteRule);
    [owner setInverseRelationship: items];
    [items setInverseRelationship: owner];
    [spouse setInverseRelationship: spouse];
    [tags setInverseRelationship: tagged];
    [tagged setInverseRelationship: tags];
    [node setProperties: @[name, owner, items, spouse, tags, tagged, pin, stars]];
    NSManagedObjectModel *m = [[NSManagedObjectModel alloc] init];
    [m setEntities: @[node]];
    return m;
}

static Node *insert(NSString *name, NSManagedObjectContext *into) {
    Node *node = [NSEntityDescription insertNewObjectForEntityForName: @"Node" inManagedObjectContext: into];
    [node setValue: name forKey: @"name"];
    know(node, name);
    return node;
}

static NSManagedObjectContext *newContext(NSManagedObjectContext *made) {
    [made setPersistentStoreCoordinator: coordinator];
    return made;
}

// A fresh store with c.owner=a c.spouse=d c.tags={a} c.pin=a a.stars={c} (and c.owner=b instead, on request), saved;
// then the undo manager is attached.
static void setUp(NSDeleteRule itemsRule, BOOL ownerIsB, BOOL mainQueue) {
    NSURL *url = [NSURL fileURLWithPath: [NSTemporaryDirectory() stringByAppendingPathComponent:
        [[NSProcessInfo processInfo] globallyUniqueString]]];
    NSError *error = nil;
    coordinator = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: model(itemsRule)];
    if (![coordinator addPersistentStoreWithType: NSSQLiteStoreType configuration: nil URL: url options: nil error: &error])
        printf("  no store: %s\n", [[error description] UTF8String]);
    context = newContext(mainQueue ? [[NSManagedObjectContext alloc] initWithConcurrencyType: NSMainQueueConcurrencyType]
                                   : [[NSManagedObjectContext alloc] init]);
    [context setUndoManager: nil];
    objects = [[NSMutableArray alloc] init];
    names = [[NSMutableArray alloc] init];
    a = insert(@"a", context);
    b = insert(@"b", context);
    c = insert(@"c", context);
    d = insert(@"d", context);
    [c setValue: ownerIsB ? b : a forKey: @"owner"];
    [c setValue: d forKey: @"spouse"];
    [c setValue: [NSSet setWithObject: a] forKey: @"tags"];
    [c setValue: a forKey: @"pin"];
    [a setValue: [NSSet setWithObject: c] forKey: @"stars"];
    save(context);
    manager = [[CountingUndoManager alloc] init];
    [manager setGroupsByEvent: mode == 2];
    [context setUndoManager: manager];
    registrations = invocations = handlers = opened = closed = 0;
    dump(@"start");
}

static void changeUndoRedo(NSString *label, void (^block)(void)) {
    change(label, block);
    undo();
    redo();
    steps();
}

static void run(NSString *name) {
    BOOL ownerIsB = [name isEqual: @"e2"] || [name hasPrefix: @"f"];
    NSDeleteRule rule = [name isEqual: @"f-deny"] ? NSDenyDeleteRule
        : [name isEqual: @"f-noaction"] ? NSNoActionDeleteRule : NSNullifyDeleteRule;
    setUp(rule, ownerIsB, [name hasPrefix: @"e"]);

    if ([name isEqual: @"a-same"]) {
        changeUndoRedo(@"c.owner=a again", ^{ [c setValue: a forKey: @"owner"]; });
    } else if ([name isEqual: @"a-disabled"] || [name isEqual: @"a-disabled-late"]) {
        BOOL before = [name isEqual: @"a-disabled"];
        grouped(^{
            [manager disableUndoRegistration];
            [c setValue: b forKey: @"owner"];
            if (before)
                [context processPendingChanges];
            [manager enableUndoRegistration];
        });
        dump(@"c.owner=b disabled");
        steps();
    } else if ([name isEqual: @"b-187"]) {
        changeUndoRedo(@"c.owner=b, delete b", ^{ [c setValue: b forKey: @"owner"]; [context deleteObject: b]; });
    } else if ([name isEqual: @"b-188"]) {
        changeUndoRedo(@"delete b, c.owner=d", ^{ [context deleteObject: b]; [c setValue: d forKey: @"owner"]; });
    } else if ([name isEqual: @"b-189"]) {
        changeUndoRedo(@"delete c, a.items={d}", ^{ [context deleteObject: c]; [a setValue: [NSSet setWithObject: d] forKey: @"items"]; });
    } else if ([name isEqual: @"b-190"]) {
        changeUndoRedo(@"insert e, c.owner=e, e.pin=d", ^{
            Node *e = insert(@"e", context);
            [c setValue: e forKey: @"owner"];
            [e setValue: d forKey: @"pin"];
        });
    } else if ([name isEqual: @"c"]) {
        change(@"c.owner=b", ^{ [c setValue: b forKey: @"owner"]; });
        save(context);
        NSManagedObjectContext *other = newContext([[NSManagedObjectContext alloc] init]);
        NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName: @"Node"];
        [request setPredicate: [NSPredicate predicateWithFormat: @"name == 'a'"]];
        Node *otherA = [[other executeFetchRequest: request error: NULL] firstObject];
        Node *f = [NSEntityDescription insertNewObjectForEntityForName: @"Node" inManagedObjectContext: other];
        [f setValue: @"f" forKey: @"name"];
        [f setValue: otherA forKey: @"owner"];
        id token = [[NSNotificationCenter defaultCenter] addObserverForName: NSManagedObjectContextDidSaveNotification
            object: other queue: nil usingBlock: ^(NSNotification *note) { [context mergeChangesFromContextDidSaveNotification: note]; }];
        save(other);
        [[NSNotificationCenter defaultCenter] removeObserver: token];
        [request setPredicate: [NSPredicate predicateWithFormat: @"name == 'f'"]];
        Node *merged = [[context executeFetchRequest: request error: NULL] firstObject];
        if (merged != nil)
            know(merged, @"f");
        dump(@"merged f");
        undo();
        printf("  a.items={%s} f.owner=%s\n", [list([a valueForKey: @"items"]) UTF8String],
               [nameOf([merged valueForKey: @"owner"]) UTF8String]);
        save(context);
        dump(@"saved");
    } else if ([name isEqual: @"d"]) {
        change(@"a.items+=b", ^{ [[a mutableSetValueForKey: @"items"] addObject: b]; });
        grouped(^{
            [manager disableUndoRegistration];
            [d setValue: a forKey: @"owner"];
            [context processPendingChanges];
            [manager enableUndoRegistration];
        });
        dump(@"d.owner=a disabled");
        undo();
        redo();
    } else if ([name isEqual: @"e1"] || [name isEqual: @"e2"]) {
        NSManagedObjectContext *child = [[NSManagedObjectContext alloc] initWithConcurrencyType: NSMainQueueConcurrencyType];
        [child setParentContext: context];
        if ([name isEqual: @"e1"]) {
            Node *childA = (Node *) [child objectWithID: [a objectID]];
            Node *e = [NSEntityDescription insertNewObjectForEntityForName: @"Node" inManagedObjectContext: child];
            [e setValue: @"e" forKey: @"name"];
            [e setValue: childA forKey: @"owner"];
            change(@"child inserts e, owner a, saves", ^{ save(child); });
            for (NSManagedObject *object in [context insertedObjects])
                know(object, @"e");
            dump(@"parent");
        } else {
            [child deleteObject: [child objectWithID: [b objectID]]];
            change(@"child deletes b, saves", ^{ save(child); });
        }
        undo();
        redo();
        undo();
        save(context);
        dump(@"saved");
    } else if ([name hasPrefix: @"f"]) {
        change(@"delete b", ^{ [context deleteObject: b]; });
        change(@"c.owner=nil", ^{ [c setValue: nil forKey: @"owner"]; });
        undo();
        undo();
        redo();
        redo();
    } else if ([name isEqual: @"g-saved"]) {
        change(@"c.owner=b", ^{ [c setValue: b forKey: @"owner"]; });
        save(context);
        change(@"delete a", ^{ [context deleteObject: a]; });
        save(context);
        dump(@"saved");
        undo();
        undo();
        save(context);
        dump(@"saved");
    } else if ([name isEqual: @"g-refresh"]) {
        change(@"c.owner=d", ^{ [c setValue: d forKey: @"owner"]; });
        [context refreshObject: c mergeChanges: NO];
        [context refreshObject: d mergeChanges: NO];
        dump(@"refreshed");
        undo();
        save(context);
        dump(@"saved");
    } else if ([name isEqual: @"g-notification"]) {
        change(@"c.owner=b", ^{ [c setValue: b forKey: @"owner"]; });
        undo();
        redo();
    }
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        [[NSNotificationCenter defaultCenter] addObserverForName: NSUndoManagerDidOpenUndoGroupNotification
            object: nil queue: nil usingBlock: ^(NSNotification *note) { opened++; }];
        [[NSNotificationCenter defaultCenter] addObserverForName: NSUndoManagerDidCloseUndoGroupNotification
            object: nil queue: nil usingBlock: ^(NSNotification *note) { closed++; }];
        [[NSNotificationCenter defaultCenter] addObserverForName: NSManagedObjectContextObjectsDidChangeNotification
            object: nil queue: nil usingBlock: ^(NSNotification *note) {
                if ([note object] != context)
                    return;
                NSDictionary *info = [note userInfo];
                printf("  notification: inserted={%s} updated={%s} deleted={%s} refreshed={%s}\n",
                       [list([info objectForKey: NSInsertedObjectsKey]) UTF8String],
                       [list([info objectForKey: NSUpdatedObjectsKey]) UTF8String],
                       [list([info objectForKey: NSDeletedObjectsKey]) UTF8String],
                       [list([info objectForKey: NSRefreshedObjectsKey]) UTF8String]);
            }];
        NSArray *cases = @[@"a-same", @"a-disabled", @"a-disabled-late", @"b-187", @"b-188", @"b-189", @"b-190", @"c", @"d",
                           @"e1", @"e2", @"f-deny", @"f-noaction", @"g-saved", @"g-refresh", @"g-notification"];
        NSArray *modes = @[@"group", @"nogroup", @"byevent"];
        for (NSString *name in cases) {
            if (argc > 1 && ![name isEqual: [NSString stringWithUTF8String: argv[1]]])
                continue;
            for (mode = 0; mode < 3; mode++) {
                printf("CASE %s %s\n", [name UTF8String], [[modes objectAtIndex: mode] UTF8String]);
                @autoreleasepool {
                    @try {
                        run(name);
                    } @catch (NSException *e) {
                        printf("  EXCEPTION %s: %s\n", [[e name] UTF8String], [[e reason] UTF8String]);
                    }
                }
                fflush(stdout);
            }
        }
        printf("DONE\n");
    }
    return 0;
}
