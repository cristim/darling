// What happens to the copies of inherited properties when one side is edited, public Core Data API only.
// One argument: the section to run.
#import <CoreData/CoreData.h>
#import <Foundation/Foundation.h>

static void out(NSString *key, id value) {
    NSString *text = value ? [[value description] stringByReplacingOccurrencesOfString: @"\n" withString: @" "] : @"(nil)";
    printf("%s = %s\n", [key UTF8String], [text UTF8String]);
    fflush(stdout);
}
#define TRY(label, ...) \
    @try { __VA_ARGS__; } \
    @catch (NSException *e) { out([NSString stringWithFormat: @"%@.exception", label], [NSString stringWithFormat: @"%@: %@", [e name], [e reason]]); }

static NSEntityDescription *Parent, *Child, *Grand, *Other;

static NSEntityDescription *entity(NSString *name) {
    NSEntityDescription *e = [[[NSEntityDescription alloc] init] autorelease];
    [e setName: name];
    return e;
}
static NSAttributeDescription *string(NSString *name, NSString *value) {
    NSAttributeDescription *a = [[[NSAttributeDescription alloc] init] autorelease];
    [a setName: name];
    [a setAttributeType: NSStringAttributeType];
    [a setDefaultValue: value];
    [a setOptional: YES];
    return a;
}
static NSRelationshipDescription *relationship(NSString *name, NSEntityDescription *destination, NSInteger max) {
    NSRelationshipDescription *r = [[[NSRelationshipDescription alloc] init] autorelease];
    [r setName: name];
    [r setDestinationEntity: destination];
    [r setMaxCount: max];
    [r setOptional: YES];
    return r;
}
static NSFetchRequest *request(NSString *label) {
    NSFetchRequest *f = [[[NSFetchRequest alloc] init] autorelease];
    [f setEntity: Other];
    [f setPredicate: [NSPredicate predicateWithFormat: @"label == %@", label]];
    return f;
}
static NSManagedObjectModel *modelOf(NSArray *entities) {
    NSManagedObjectModel *m = [[[NSManagedObjectModel alloc] init] autorelease];
    [m setEntities: entities];
    return m;
}
// Parent > Child > Grand; Parent has title, owner (to Other, inverse items) and the fetched property found.
static NSManagedObjectModel *model(void) {
    Parent = entity(@"Parent");
    Child = entity(@"Child");
    Grand = entity(@"Grand");
    Other = entity(@"Other");
    NSRelationshipDescription *owner = relationship(@"owner", Other, 1), *items = relationship(@"items", Parent, 0),
                              *spare = relationship(@"spare", Parent, 0);
    [owner setInverseRelationship: items];
    [items setInverseRelationship: owner];
    NSFetchedPropertyDescription *found = [[[NSFetchedPropertyDescription alloc] init] autorelease];
    [found setName: @"found"];
    [found setFetchRequest: request(@"first")];
    [Other setProperties: @[string(@"label", nil), items, spare]];
    [Parent setProperties: @[string(@"title", @"original"), owner, found]];
    [Child setSubentities: @[Grand]];
    [Parent setSubentities: @[Child]];
    return modelOf(@[Parent, Child, Grand, Other]);
}

static void show(NSString *when, NSArray *entities) {
    for (NSEntityDescription *e in entities) {
        NSString *k = [NSString stringWithFormat: @"%@.%@", when, [e name]];
        NSArray *names = [[[e propertiesByName] allKeys] sortedArrayUsingSelector: @selector(compare:)];
        out([k stringByAppendingString: @".names"], [names componentsJoinedByString: @","]);
        for (NSString *name in @[@"title", @"heading"]) {
            NSAttributeDescription *a = [e attributesByName][name];
            if (a)
                out([NSString stringWithFormat: @"%@.%@", k, name],
                    [NSString stringWithFormat: @"default=%@ optional=%d predicates=%lu userInfo=%@ entity=%@", [a defaultValue],
                        [a isOptional], (unsigned long) [[a validationPredicates] count],
                        [[a userInfo] objectForKey: @"k"], [[a entity] name]]);
        }
        NSRelationshipDescription *owner = [e relationshipsByName][@"owner"];
        if (owner)
            out([k stringByAppendingString: @".owner"], [NSString stringWithFormat: @"inverse=%@ deleteRule=%lu",
                    [[owner inverseRelationship] name], (unsigned long) [owner deleteRule]]);
        NSFetchedPropertyDescription *found = [e propertiesByName][@"found"];
        if (found)
            out([k stringByAppendingString: @".found.predicate"], [[found fetchRequest] predicate]);
    }
}
// The state, then the state once a coordinator has the model, with the default a new object of each entity gets.
static void showAround(NSString *when, NSManagedObjectModel *m) {
    NSDictionary *byName = [m entitiesByName];
    NSMutableArray *entities = [NSMutableArray array];
    for (NSString *name in @[@"Parent", @"Child", @"Grand"])
        if (byName[name])
            [entities addObject: byName[name]];
    TRY([when stringByAppendingString: @".before"], show([when stringByAppendingString: @".before"], entities));
    TRY([when stringByAppendingString: @".coordinator"], {
        NSPersistentStoreCoordinator *c = [[[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: m] autorelease];
        NSError *error = nil;
        if (![c addPersistentStoreWithType: NSInMemoryStoreType configuration: nil URL: nil options: nil error: &error])
            out([when stringByAppendingString: @".store.error"], error);
        show([when stringByAppendingString: @".after"], entities);
        NSManagedObjectContext *context = [[[NSManagedObjectContext alloc] initWithConcurrencyType: NSMainQueueConcurrencyType] autorelease];
        [context setPersistentStoreCoordinator: c];
        for (NSEntityDescription *e in entities) {
            NSManagedObject *object = [NSEntityDescription insertNewObjectForEntityForName: [e name] inManagedObjectContext: context];
            NSString *name = [e attributesByName][@"title"] ? @"title" : @"heading";
            out([NSString stringWithFormat: @"%@.newObject.%@.%@", when, [e name], name], [object valueForKey: name]);
        }
    });
}

static void edit(NSEntityDescription *e, NSString *value) {
    NSAttributeDescription *a = [e attributesByName][@"title"];
    TRY([value stringByAppendingString: @".setDefaultValue"], [a setDefaultValue: value]);
    TRY([value stringByAppendingString: @".setOptional"], [a setOptional: NO]);
    TRY([value stringByAppendingString: @".setValidationPredicates"],
        [a setValidationPredicates: @[[NSPredicate predicateWithFormat: @"SELF != ''"]] withValidationWarnings: @[@"empty"]]);
    TRY([value stringByAppendingString: @".setUserInfo"], [a setUserInfo: @{@"k": value}]);
}
// the parent's properties again, the same objects and one more
static void setPropertiesAgain(void) {
    [Parent setProperties: [[Parent properties] arrayByAddingObject: string(@"later", nil)]];
}

static void section1(void) {
    for (NSString *then in @[@"nothing", @"setProperties", @"setSubentities", @"setSubentitiesEmptyAndBack"]) {
        NSString *k = [@"1." stringByAppendingString: then];
        TRY(k, {
            NSManagedObjectModel *m = model();
            NSAttributeDescription *mine = [Child attributesByName][@"title"];
            edit(Child, @"child");
            if ([then isEqual: @"setProperties"])
                setPropertiesAgain();
            if ([then isEqual: @"setSubentities"])
                [Parent setSubentities: @[Child]];
            if ([then isEqual: @"setSubentitiesEmptyAndBack"]) {
                [Parent setSubentities: @[]];
                [Parent setSubentities: @[Child]];
            }
            out([k stringByAppendingString: @".childCopyIsSameObject"], mine == [Child attributesByName][@"title"] ? @"YES" : @"NO");
            showAround(k, m);
        });
    }
}

static void parentEdit(NSString *what) {
    if ([what isEqual: @"attribute"])
        edit(Parent, @"parent");
    if ([what isEqual: @"rename"])
        [(NSPropertyDescription *) [Parent propertiesByName][@"title"] setName: @"heading"];
    if ([what isEqual: @"fetchRequest"])
        [(NSFetchedPropertyDescription *) [Parent propertiesByName][@"found"] setFetchRequest: request(@"second")];
    if ([what isEqual: @"fetchRequestPredicate"])
        [[(NSFetchedPropertyDescription *) [Parent propertiesByName][@"found"] fetchRequest]
            setPredicate: [NSPredicate predicateWithFormat: @"label == 'mutated'"]];
    if ([what isEqual: @"inverse"]) {
        NSRelationshipDescription *owner = [Parent relationshipsByName][@"owner"], *spare = [Other relationshipsByName][@"spare"];
        [spare setInverseRelationship: owner];
        [owner setInverseRelationship: spare];
        [owner setDeleteRule: NSCascadeDeleteRule];
    }
}

static void section2(void) {
    for (NSString *what in @[@"attribute", @"rename", @"fetchRequest", @"fetchRequestPredicate", @"inverse"]) {
        NSString *k = [@"2." stringByAppendingString: what];
        TRY(k, {
            NSManagedObjectModel *m = model();
            TRY([k stringByAppendingString: @".edit"], parentEdit(what));
            showAround(k, m);
        });
    }
}

static void section3(void) {
    for (NSString *what in @[@"attribute", @"rename", @"fetchRequest", @"inverse"]) {
        NSString *k = [@"3.childThenParent." stringByAppendingString: what];
        TRY(k, {
            NSManagedObjectModel *m = model();
            edit(Child, @"child");
            TRY([k stringByAppendingString: @".childFetchRequest"],
                [(NSFetchedPropertyDescription *) [Child propertiesByName][@"found"] setFetchRequest: request(@"child")]);
            TRY([k stringByAppendingString: @".childDeleteRule"],
                [(NSRelationshipDescription *) [Child relationshipsByName][@"owner"] setDeleteRule: NSDenyDeleteRule]);
            TRY([k stringByAppendingString: @".edit"], parentEdit(what));
            showAround(k, m);
        });
    }
}

static void section4(void) {
    // all entities in one model, merged with an unrelated one
    TRY(@"4.together", {
        NSManagedObjectModel *m = model();
        edit(Child, @"child");
        NSManagedObjectModel *merged = [NSManagedObjectModel modelByMergingModels: @[m, modelOf(@[entity(@"Unrelated")])]];
        showAround(@"4.together", merged);
    });
    // the parent in one model, the children in another
    for (NSString *order in @[@"parentFirst", @"childrenFirst"]) {
        NSString *k = [@"4.split." stringByAppendingString: order];
        TRY(k, {
            model();
            NSEntityDescription *p = entity(@"Parent"), *c = entity(@"Child"), *g = entity(@"Grand");
            [p setProperties: @[string(@"title", @"original")]];
            [c setSubentities: @[g]];
            [p setSubentities: @[c]];
            edit(c, @"child");
            NSManagedObjectModel *first = modelOf(@[p]), *second = modelOf(@[c, g]);
            NSArray *models = [order isEqual: @"parentFirst"] ? @[first, second] : @[second, first];
            NSManagedObjectModel *merged = [NSManagedObjectModel modelByMergingModels: models];
            out([k stringByAppendingString: @".merged.entities"], [[[merged entitiesByName] allKeys] componentsJoinedByString: @","]);
            out([k stringByAppendingString: @".merged.childSuperentity"], [[[merged entitiesByName][@"Child"] superentity] name]);
            showAround(k, merged);
        });
    }
}

static void section5(void) {
    for (NSString *what in @[@"default", @"optional", @"userInfo", @"predicates"]) {
        NSString *k = [@"5." stringByAppendingString: what];
        TRY(k, {
            NSManagedObjectModel *plain = model();
            NSManagedObjectModel *edited = model();
            NSAttributeDescription *a = [Child attributesByName][@"title"];
            if ([what isEqual: @"default"])
                [a setDefaultValue: @"child"];
            if ([what isEqual: @"optional"])
                [a setOptional: NO];
            if ([what isEqual: @"userInfo"])
                [a setUserInfo: @{@"k": @"child"}];
            if ([what isEqual: @"predicates"])
                [a setValidationPredicates: @[[NSPredicate predicateWithFormat: @"SELF != ''"]] withValidationWarnings: @[@"empty"]];
            for (NSString *name in @[@"Parent", @"Child", @"Grand"])
                out([NSString stringWithFormat: @"%@.%@.sameVersionHash", k, name],
                    [[[plain entitiesByName][name] versionHash] isEqual: [[edited entitiesByName][name] versionHash]] ? @"YES" : @"NO");
            out([k stringByAppendingString: @".compatibleWithHashes"],
                [edited isConfiguration: nil compatibleWithStoreMetadata: @{NSStoreModelVersionHashesKey: [plain entityVersionHashesByName]}]
                    ? @"YES" : @"NO");
            NSURL *url = [NSURL fileURLWithPath: [NSTemporaryDirectory() stringByAppendingPathComponent: [[NSUUID UUID] UUIDString]]];
            NSError *error = nil;
            NSPersistentStoreCoordinator *first = [[[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: plain] autorelease];
            [first addPersistentStoreWithType: NSSQLiteStoreType configuration: nil URL: url options: nil error: &error];
            NSPersistentStoreCoordinator *second = [[[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel: edited] autorelease];
            NSPersistentStore *store = [second addPersistentStoreWithType: NSSQLiteStoreType configuration: nil URL: url options: nil error: &error];
            out([k stringByAppendingString: @".reopenWithEditedModel"], store ? @"opened" : [NSString stringWithFormat: @"error %ld", (long) [error code]]);
        });
    }
}

int main(int argc, char **argv) {
    @autoreleasepool {
        NSString *section = argc > 1 ? @(argv[1]) : @"1";
        TRY(section, {
            if ([section isEqual: @"1"]) section1();
            else if ([section isEqual: @"2"]) section2();
            else if ([section isEqual: @"3"]) section3();
            else if ([section isEqual: @"4"]) section4();
            else if ([section isEqual: @"5"]) section5();
        });
    }
    return 0;
}
