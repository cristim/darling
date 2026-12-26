#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdio.h>

@interface PFolder : NSManagedObject
@end
@implementation PFolder
- (NSMutableSet *)notes {
    [self willAccessValueForKey:@"notes"];
    NSMutableSet *s = [self primitiveValueForKey:@"notes"];
    [self didAccessValueForKey:@"notes"];
    return s;
}
@end

static NSManagedObjectModel *model;
static NSURL *url;
static NSRelationshipDescription *rel(NSString *name, NSEntityDescription *d, BOOL many) {
    NSRelationshipDescription *r = [[NSRelationshipDescription alloc] init];
    r.name = name; r.destinationEntity = d; r.maxCount = many ? 0 : 1; r.optional = YES; r.deleteRule = NSNullifyDeleteRule;
    return r;
}
static NSAttributeDescription *str(NSString *name) {
    NSAttributeDescription *a = [[NSAttributeDescription alloc] init];
    a.name = name; a.attributeType = NSStringAttributeType; a.optional = YES;
    return a;
}
static NSManagedObjectContext *ctx(void) {
    NSPersistentStoreCoordinator *c = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:model];
    if (![c addPersistentStoreWithType:NSSQLiteStoreType configuration:nil URL:url options:nil error:NULL]) exit(1);
    NSManagedObjectContext *m = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
    m.persistentStoreCoordinator = c;
    return m;
}
static NSManagedObject *get(NSManagedObjectContext *c, NSString *e, NSString *k, NSString *v) {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:e];
    r.predicate = [NSPredicate predicateWithFormat:@"%K == %@", k, v];
    return [[c executeFetchRequest:r error:NULL] firstObject];
}
#define SHOW(label, o, k) printf("%-48s %d\n", [label UTF8String], [o hasFaultForRelationshipNamed:k])

int main(void) {
    @autoreleasepool {
        url = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"rf2-%d.sqlite", getpid()]]];
        NSEntityDescription *f = [[NSEntityDescription alloc] init], *n = [[NSEntityDescription alloc] init];
        f.name = @"Folder"; n.name = @"Note"; f.managedObjectClassName = @"PFolder";
        NSRelationshipDescription *notes = rel(@"notes", n, YES), *folder = rel(@"folder", f, NO);
        notes.inverseRelationship = folder; folder.inverseRelationship = notes;
        f.properties = @[str(@"name"), notes, rel(@"pin", n, NO)];
        n.properties = @[str(@"title"), folder];
        model = [[NSManagedObjectModel alloc] init];
        model.entities = @[f, n];
        NSManagedObjectContext *c = ctx();
        NSManagedObject *full = [NSEntityDescription insertNewObjectForEntityForName:@"Folder" inManagedObjectContext:c];
        NSManagedObject *a = [NSEntityDescription insertNewObjectForEntityForName:@"Note" inManagedObjectContext:c];
        [full setValue:@"full" forKey:@"name"]; [a setValue:@"a" forKey:@"title"];
        [a setValue:full forKey:@"folder"]; [full setValue:a forKey:@"pin"];
        [c save:NULL];
        NSManagedObjectID *aid = a.objectID;
        NSArray *getters = @[@"primitive", @"custom getter", @"mutableSetValueForKey"];
        NSArray *uses = @[@"nothing", @"count", @"member:", @"objectEnumerator", @"for-in", @"addObject:"];
        for (NSString *g in getters)
            for (NSString *u in uses) {
                c = ctx(); PFolder *o = (PFolder *)get(c, @"Folder", @"name", @"full");
                NSMutableSet *s;
                if ([g isEqual:@"primitive"]) { [o willAccessValueForKey:@"notes"]; s = [o primitiveValueForKey:@"notes"]; [o didAccessValueForKey:@"notes"]; }
                else if ([g isEqual:@"custom getter"]) s = [o notes];
                else s = [o mutableSetValueForKey:@"notes"];
                if ([u isEqual:@"count"]) (void)s.count;
                else if ([u isEqual:@"member:"]) (void)[s member:[c objectWithID:aid]];
                else if ([u isEqual:@"objectEnumerator"]) (void)[s objectEnumerator];
                else if ([u isEqual:@"for-in"]) for (id x in s) (void)x;
                else if ([u isEqual:@"addObject:"]) [s addObject:[NSEntityDescription insertNewObjectForEntityForName:@"Note" inManagedObjectContext:c]];
                SHOW(([NSString stringWithFormat:@"%@ then %@", g, u]), o, @"notes");
            }
        NSManagedObject *loose = [[NSManagedObject alloc] initWithEntity:model.entitiesByName[@"Folder"] insertIntoManagedObjectContext:nil];
        NSManagedObject *ln = [[NSManagedObject alloc] initWithEntity:model.entitiesByName[@"Note"] insertIntoManagedObjectContext:nil];
        [loose setValue:ln forKey:@"pin"];
        SHOW(@"contextless assigned to-one", loose, @"pin");
    }
    return 0;
}
