// Behaviour of entity inheritance, public Core Data API only. One argument: the section to run.
#import <CoreData/CoreData.h>
#import <Foundation/Foundation.h>
#import <objc/runtime.h>

@interface POther : NSManagedObject
@property(nonatomic, retain) NSString *label;
@property(nonatomic, retain) NSSet *items;
@end
@implementation POther
@dynamic label, items;
@end
@interface PParent : NSManagedObject
@property(nonatomic, retain) NSString *title;
@property(nonatomic) int32_t tally;
@property(nonatomic, retain) POther *owner;
@end
@implementation PParent
@dynamic title, tally, owner;
@end
@interface PChild : PParent
@property(nonatomic, retain) NSString *extra;
@end
@implementation PChild
@dynamic extra;
@end
@interface PLoose : NSManagedObject
@end
@implementation PLoose
@end

static void out(NSString *key, id value) {
    NSString *text = value ? [[value description] stringByReplacingOccurrencesOfString: @"\n" withString: @" "] : @"(nil)";
    printf("%s = %s\n", [key UTF8String], [text UTF8String]);
    fflush(stdout);
}
static void outBool(NSString *key, BOOL value) { out(key, value ? @"YES" : @"NO"); }

#define TRY(label, ...) \
    @try { __VA_ARGS__; } \
    @catch (NSException *e) { out([NSString stringWithFormat: @"%@.exception", label], [NSString stringWithFormat: @"%@: %@", [e name], [e reason]]); }

static NSAttributeDescription *attribute(NSString *name, NSAttributeType type, id value, BOOL optional) {
    NSAttributeDescription *a = [[[NSAttributeDescription alloc] init] autorelease];
    [a setName: name];
    [a setAttributeType: type];
    [a setDefaultValue: value];
    [a setOptional: optional];
    return a;
}
static NSEntityDescription *entity(NSString *name, NSString *className) {
    NSEntityDescription *e = [[[NSEntityDescription alloc] init] autorelease];
    [e setName: name];
    [e setManagedObjectClassName: className];
    return e;
}

static NSEntityDescription *Parent, *Child, *Grand, *Loose, *Other;

static NSManagedObjectModel *model(void) {
    Parent = entity(@"Parent", @"PParent");
    Child = entity(@"Child", @"PChild");
    Grand = entity(@"Grand", @"PChild");
    Loose = entity(@"Loose", @"PLoose");
    Other = entity(@"Other", @"POther");
    NSRelationshipDescription *owner = [[[NSRelationshipDescription alloc] init] autorelease];
    NSRelationshipDescription *items = [[[NSRelationshipDescription alloc] init] autorelease];
    [owner setName: @"owner"];
    [owner setDestinationEntity: Other];
    [owner setMaxCount: 1];
    [owner setOptional: YES];
    [owner setDeleteRule: NSNullifyDeleteRule];
    [items setName: @"items"];
    [items setDestinationEntity: Parent];
    [items setMaxCount: 0];
    [items setOptional: YES];
    [items setDeleteRule: NSNullifyDeleteRule];
    [owner setInverseRelationship: items];
    [items setInverseRelationship: owner];
    [Parent setProperties: @[attribute(@"title", NSStringAttributeType, @"parent-title", NO),
                             attribute(@"tally", NSInteger32AttributeType, @7, YES), owner]];
    [Child setProperties: @[attribute(@"extra", NSStringAttributeType, @"child-extra", YES)]];
    [Other setProperties: @[attribute(@"label", NSStringAttributeType, nil, YES), items]];
    [Child setSubentities: @[Grand]];
    [Parent setSubentities: @[Child, Loose]];
    NSManagedObjectModel *m = [[[NSManagedObjectModel alloc] init] autorelease];
    [m setEntities: @[Parent, Child, Grand, Loose, Other]];
    return m;
}

static id sorted(NSArray *names) { return [[names sortedArrayUsingSelector: @selector(compare:)] componentsJoinedByString: @","]; }

static void describe(NSString *when, NSArray *entities) {
    NSEntityDescription *parent = entities[0];
    for (NSEntityDescription *e in entities) {
        NSString *k = [NSString stringWithFormat: @"%@.%@", when, [e name]];
        TRY(k, {
            out([k stringByAppendingString: @".properties"], sorted([[e properties] valueForKey: @"name"]));
            out([k stringByAppendingString: @".propertiesByName"], sorted([[e propertiesByName] allKeys]));
            out([k stringByAppendingString: @".attributesByName"], sorted([[e attributesByName] allKeys]));
            out([k stringByAppendingString: @".relationshipsByName"], sorted([[e relationshipsByName] allKeys]));
            out([k stringByAppendingString: @".superentity"], [[e superentity] name]);
            for (NSString *name in @[@"title", @"tally", @"owner"]) {
                NSPropertyDescription *mine = [e propertiesByName][name];
                NSPropertyDescription *theirs = [parent propertiesByName][name];
                out([NSString stringWithFormat: @"%@.%@", k, name],
                    mine ? [NSString stringWithFormat: @"sameAsParent=%d equalToParent=%d entity=%@",
                                     mine == theirs, [mine isEqual: theirs], [[mine entity] name]] : nil);
            }
        });
    }
}

static NSPersistentStoreCoordinator *openStore(NSManagedObjectModel *m, NSString *type, NSURL *url) {
    NSPersistentStoreCoordinator *c = [[[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: m] autorelease];
    NSError *error = nil;
    if (![c addPersistentStoreWithType: type configuration: nil URL: url options: nil error: &error])
        out(@"store.error", error);
    return c;
}
static NSManagedObjectContext *contextFor(NSPersistentStoreCoordinator *c) {
    NSManagedObjectContext *context = [[[NSManagedObjectContext alloc] initWithConcurrencyType: NSMainQueueConcurrencyType] autorelease];
    [context setPersistentStoreCoordinator: c];
    return context;
}
static id insert(NSString *name, NSManagedObjectContext *context) {
    return [NSEntityDescription insertNewObjectForEntityForName: name inManagedObjectContext: context];
}

static void section1(void) {
    NSManagedObjectModel *m = model();
    NSArray *entities = @[Parent, Child, Grand, Loose];
    describe(@"1.before", entities);
    openStore(m, NSInMemoryStoreType, nil);
    describe(@"1.after", entities);
}

static void section2(void) {
    for (int subFirst = 0; subFirst < 2; subFirst++) {
        NSEntityDescription *p = entity(@"Parent", @"PParent"), *c = entity(@"Child", @"PChild");
        NSString *k = subFirst ? @"2.subentitiesThenProperties" : @"2.propertiesThenSubentities";
        TRY(k, {
            if (subFirst) [p setSubentities: @[c]];
            [p setProperties: @[attribute(@"title", NSStringAttributeType, nil, YES)]];
            if (!subFirst) [p setSubentities: @[c]];
            out([k stringByAppendingString: @".child"], sorted([[c propertiesByName] allKeys]));
            [p setProperties: @[attribute(@"title", NSStringAttributeType, nil, YES), attribute(@"later", NSStringAttributeType, nil, YES)]];
            out([k stringByAppendingString: @".childAfterSecondSet"], sorted([[c propertiesByName] allKeys]));
            [p setSubentities: @[]];
            out([k stringByAppendingString: @".childAfterRemoval"], sorted([[c propertiesByName] allKeys]));
        });
    }
    // the same name in parent and child, in each order; the last stage printed is the one that raised
    for (int subFirst = 0; subFirst < 2; subFirst++) {
        NSEntityDescription *p = entity(@"Parent", @"PParent"), *c = entity(@"Child", @"PChild");
        NSString *k = subFirst ? @"2.duplicate.subentitiesFirst" : @"2.duplicate.propertiesFirst";
        TRY(k, {
            if (subFirst) { out([k stringByAppendingString: @".stage"], @"setSubentities"); [p setSubentities: @[c]]; }
            out([k stringByAppendingString: @".stage"], @"parent setProperties");
            [p setProperties: @[attribute(@"title", NSStringAttributeType, nil, YES)]];
            out([k stringByAppendingString: @".stage"], @"child setProperties");
            [c setProperties: @[attribute(@"title", NSStringAttributeType, nil, YES)]];
            if (!subFirst) { out([k stringByAppendingString: @".stage"], @"setSubentities"); [p setSubentities: @[c]]; }
            out([k stringByAppendingString: @".stage"], @"model setEntities");
            NSManagedObjectModel *m = [[[NSManagedObjectModel alloc] init] autorelease];
            [m setEntities: @[p, c]];
            out([k stringByAppendingString: @".stage"], @"coordinator");
            openStore(m, NSInMemoryStoreType, nil);
            out([k stringByAppendingString: @".stage"], @"no exception");
            out([k stringByAppendingString: @".child.properties"], sorted([[c properties] valueForKey: @"name"]));
        });
    }
}

static NSArray *selectors(void) {
    return @[@"title", @"setTitle:", @"tally", @"setTally:", @"owner", @"setOwner:", @"extra", @"setExtra:"];
}
// Which of the accessor selectors each class lists itself.
static void methods(NSString *when) {
    for (NSString *className in @[@"NSManagedObject", @"PParent", @"PChild", @"PLoose"]) {
        unsigned count = 0;
        Method *list = class_copyMethodList(NSClassFromString(className), &count);
        NSMutableArray *names = [NSMutableArray array];
        for (unsigned i = 0; i < count; i++) {
            NSString *name = NSStringFromSelector(method_getName(list[i]));
            if ([selectors() containsObject: name])
                [names addObject: name];
        }
        free(list);
        out([NSString stringWithFormat: @"%@.%@.methods", when, className], sorted(names));
    }
}
// The class NSManagedObjectModel gave the object may be a runtime subclass: walk up from it.
static void chain(NSString *when, id object) {
    NSMutableArray *classes = [NSMutableArray array];
    for (Class c = object_getClass(object); c && c != [NSObject class]; c = class_getSuperclass(c))
        [classes addObject: NSStringFromClass(c)];
    out([when stringByAppendingString: @".classChain"], [classes componentsJoinedByString: @"<"]);
    for (NSString *selector in selectors()) {
        NSString *owner = nil;
        for (Class c = object_getClass(object); c && !owner; c = class_getSuperclass(c)) {
            unsigned count = 0;
            Method *list = class_copyMethodList(c, &count);
            for (unsigned i = 0; i < count; i++)
                if (sel_isEqual(method_getName(list[i]), NSSelectorFromString(selector)))
                    owner = NSStringFromClass(c);
            free(list);
        }
        out([NSString stringWithFormat: @"%@.definedIn.%@", when, selector], owner);
    }
}

// first: the entity whose object is inserted before any other
static void section3(NSString *first) {
    NSManagedObjectContext *context = contextFor(openStore(model(), NSInMemoryStoreType, nil));
    NSString *prefix = [@"3.first" stringByAppendingString: first];
    methods([prefix stringByAppendingString: @".beforeInsert"]);
    insert(first, context);
    methods([prefix stringByAppendingString: @".afterInsert"]);
    for (NSString *name in @[@"Child", @"Grand", @"Parent", @"Loose"]) {
        NSString *k = [NSString stringWithFormat: @"%@.%@", prefix, name];
        TRY(k, {
            NSManagedObject *object = insert(name, context);
            NSManagedObject *other = insert(@"Other", context);
            out([k stringByAppendingString: @".class"], NSStringFromClass([object class]));
            for (NSString *key in @[@"title", @"tally", @"extra", @"owner"]) {
                NSString *kk = [NSString stringWithFormat: @"%@.%@", k, key];
                TRY(kk, out([kk stringByAppendingString: @".default"], [object valueForKey: key]));
            }
            for (NSString *selector in selectors())
                outBool([NSString stringWithFormat: @"%@.responds.%@", k, selector], [object respondsToSelector: NSSelectorFromString(selector)]);
            PParent *typed = (PParent *) object;
            TRY([k stringByAppendingString: @".getTitle"], out([k stringByAppendingString: @".title()"], [typed title]));
            TRY([k stringByAppendingString: @".setTitle"], { [typed setTitle: @"set"]; out([k stringByAppendingString: @".afterSetTitle"], [object valueForKey: @"title"]); });
            TRY([k stringByAppendingString: @".getTally"], out([k stringByAppendingString: @".tally()"], @([typed tally])));
            TRY([k stringByAppendingString: @".setTally"], { [typed setTally: 9]; out([k stringByAppendingString: @".afterSetTally"], [object valueForKey: @"tally"]); });
            TRY([k stringByAppendingString: @".setOwner"], { [typed setOwner: (POther *) other]; outBool([k stringByAppendingString: @".ownerIsSet"], [typed owner] == (id) other); });
            chain(k, object);
        });
    }
    methods([prefix stringByAppendingString: @".afterAccess"]);
}

static void section4(void) {
    NSManagedObjectContext *context = contextFor(openStore(model(), NSInMemoryStoreType, nil));
    NSRelationshipDescription *owner = [Child relationshipsByName][@"owner"];
    out(@"4.inverse.name", [[owner inverseRelationship] name]);
    out(@"4.inverse.destinationEntity", [[[owner inverseRelationship] destinationEntity] name]);
    out(@"4.inverse.entity", [[[owner inverseRelationship] entity] name]);
    out(@"4.owner.entity", [[owner entity] name]);
    out(@"4.inverseOfInverseIsSame", [[owner inverseRelationship] inverseRelationship] == owner ? @"YES" : @"NO");
    PChild *child = insert(@"Child", context);
    POther *a = insert(@"Other", context), *b = insert(@"Other", context);
    TRY(@"4.set", {
        [child setValue: a forKey: @"owner"];
        outBool(@"4.a.itemsHasChild", [[a valueForKey: @"items"] containsObject: child]);
    });
    TRY(@"4.fromInverse", {
        id grand = insert(@"Grand", context);
        [[b mutableSetValueForKey: @"items"] addObject: grand];
        outBool(@"4.grand.ownerIsB", [grand valueForKey: @"owner"] == b);
    });
    TRY(@"4.undo", {
        NSError *error = nil;
        outBool(@"4.undo.firstSave", [context save: &error]);
        NSUndoManager *undo = [[[NSUndoManager alloc] init] autorelease];
        [undo setGroupsByEvent: NO];
        [context setUndoManager: undo];
        [undo beginUndoGrouping];
        [child setValue: b forKey: @"owner"];
        [child setValue: @"changed" forKey: @"title"];
        [context processPendingChanges];
        [undo endUndoGrouping];
        [context undo];
        out(@"4.undo.title", [child valueForKey: @"title"]);
        outBool(@"4.undo.ownerIsA", [child valueForKey: @"owner"] == a);
        outBool(@"4.undo.a.itemsHasChild", [[a valueForKey: @"items"] containsObject: child]);
        outBool(@"4.undo.b.itemsHasChild", [[b valueForKey: @"items"] containsObject: child]);
    });
    TRY(@"4.validation", {
        NSError *error = nil;
        [child setValue: nil forKey: @"title"];
        outBool(@"4.validation.saved", [context save: &error]);
        out(@"4.validation.domain", [error domain]);
        out(@"4.validation.code", @([error code]));
        out(@"4.validation.key", [error userInfo][NSValidationKeyErrorKey]);
        out(@"4.validation.objectEntity", [[[error userInfo][NSValidationObjectErrorKey] entity] name]);
    });
}

static void section5(NSString *type) {
    NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent: [[NSUUID UUID] UUIDString]];
    NSURL *url = [NSURL fileURLWithPath: path];
    NSString *prefix = [@"5." stringByAppendingString: type];
    NSPersistentStoreCoordinator *first = openStore(model(), type, url);
    NSManagedObjectContext *context = contextFor(first);
    NSManagedObject *other = insert(@"Other", context);
    [other setValue: @"the-other" forKey: @"label"];
    int tally = 1;
    for (NSString *name in @[@"Parent", @"Child", @"Grand"]) {
        NSString *k = [NSString stringWithFormat: @"%@.save.%@", prefix, name];
        TRY(k, {
            NSManagedObject *object = insert(name, context);
            [object setValue: [name stringByAppendingString: @"-title"] forKey: @"title"];
            [object setValue: @(tally) forKey: @"tally"];
            [object setValue: other forKey: @"owner"];
        });
        tally++;
    }
    NSError *error = nil;
    outBool([prefix stringByAppendingString: @".saved"], [context save: &error]);
    if (error)
        out([prefix stringByAppendingString: @".saveError"], error);
    context = contextFor(openStore(model(), type, url));
    for (NSString *name in @[@"Parent", @"Child"]) {
        for (int subentities = 1; subentities >= 0; subentities--) {
            NSString *k = [NSString stringWithFormat: @"%@.fetch%@.includesSubentities%d", prefix, name, subentities];
            TRY(k, {
                NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName: name];
                [request setIncludesSubentities: subentities];
                [request setSortDescriptors: @[[NSSortDescriptor sortDescriptorWithKey: @"tally" ascending: YES]]];
                NSArray *results = [context executeFetchRequest: request error: NULL];
                out([k stringByAppendingString: @".count"], @([results count]));
                for (NSManagedObject *object in results) {
                    BOOL child = [[[object entity] propertiesByName] objectForKey: @"extra"] != nil;
                    out([NSString stringWithFormat: @"%@.%@", k, [[object entity] name]],
                        [NSString stringWithFormat: @"title=%@ tally=%@ extra=%@ owner=%@", [object valueForKey: @"title"],
                                  [object valueForKey: @"tally"], child ? [object valueForKey: @"extra"] : @"-",
                                  [object valueForKeyPath: @"owner.label"]]);
                }
            });
        }
    }
    TRY([prefix stringByAppendingString: @".inverse"], {
        NSArray *others = [context executeFetchRequest: [NSFetchRequest fetchRequestWithEntityName: @"Other"] error: NULL];
        NSArray *items = [[[others firstObject] valueForKey: @"items"] allObjects];
        out([prefix stringByAppendingString: @".other.items"], sorted([items valueForKeyPath: @"entity.name"]));
    });
    TRY([prefix stringByAppendingString: @".predicate"], {
        NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName: @"Parent"];
        [request setPredicate: [NSPredicate predicateWithFormat: @"tally > 1 AND owner.label == %@", @"the-other"]];
        out([prefix stringByAppendingString: @".predicate.count"], @([context countForFetchRequest: request error: NULL]));
    });
}

static void section6(void) {
    NSManagedObjectModel *m = model();
    NSError *error = nil;
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject: m requiringSecureCoding: NO error: &error];
    out(@"6.archiveError", error);
    NSKeyedUnarchiver *unarchiver = [[[NSKeyedUnarchiver alloc] initForReadingFromData: data error: &error] autorelease];
    [unarchiver setRequiresSecureCoding: NO];
    NSManagedObjectModel *copy = [unarchiver decodeObjectForKey: NSKeyedArchiveRootObjectKey];
    out(@"6.unarchiveError", error);
    NSDictionary *entities = [copy entitiesByName];
    NSArray *list = @[entities[@"Parent"], entities[@"Child"], entities[@"Grand"], entities[@"Loose"]];
    describe(@"6.before", list);
    openStore(copy, NSInMemoryStoreType, nil);
    describe(@"6.after", list);
}

int main(int argc, char **argv) {
    @autoreleasepool {
        NSString *section = argc > 1 ? @(argv[1]) : @"1";
        TRY(section, {
            if ([section isEqual: @"1"]) section1();
            else if ([section isEqual: @"2"]) section2();
            else if ([section hasPrefix: @"3"]) section3([section substringFromIndex: 1]);
            else if ([section isEqual: @"4"]) section4();
            else if ([section isEqual: @"5s"]) section5(NSSQLiteStoreType);
            else if ([section isEqual: @"5x"]) section5(NSXMLStoreType);
            else if ([section isEqual: @"6"]) section6();
        });
    }
    return 0;
}
