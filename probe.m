#import <CoreData/CoreData.h>
#include <stdio.h>
static NSAttributeDescription *attr(NSString *n, NSAttributeType t) {
    NSAttributeDescription *a = [NSAttributeDescription new]; a.name = n; a.attributeType = t; a.optional = YES; return a;
}
static NSString *run(NSManagedObjectContext *c, NSString *f) {
    NSFetchRequest *r = [NSFetchRequest fetchRequestWithEntityName:@"I"];
    r.predicate = [NSPredicate predicateWithFormat:f];
    r.sortDescriptors = @[ [NSSortDescriptor sortDescriptorWithKey:@"name" ascending:YES] ];
    NSArray *x = [c executeFetchRequest:r error:NULL];
    return x ? [[x valueForKey:@"name"] componentsJoinedByString:@""] : @"ERR";
}
int main(void) { @autoreleasepool {
    NSEntityDescription *e = [NSEntityDescription new]; e.name = @"I";
    e.properties = @[ attr(@"name", NSStringAttributeType), attr(@"n", NSInteger64AttributeType), attr(@"other", NSStringAttributeType), attr(@"s", NSStringAttributeType) ];
    NSManagedObjectModel *m = [NSManagedObjectModel new]; m.entities = @[ e ];
    for (NSString *type in @[ NSSQLiteStoreType, NSXMLStoreType ]) {
        NSPersistentStoreCoordinator *pc = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:m];
        NSURL *u = [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"p%d%d", getpid(), type == NSXMLStoreType]]];
        [pc addPersistentStoreWithType:type configuration:nil URL:u options:nil error:NULL];
        NSManagedObjectContext *c = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
        c.persistentStoreCoordinator = pc;
        NSMutableDictionary *o = [NSMutableDictionary dictionary];
        /* a..e saved: a n=1, b n=nil, c n=2, d n=nil, e n=nil */
        for (NSString *k in @[ @"a", @"b", @"c", @"d", @"e" ]) {
            NSManagedObject *x = [NSEntityDescription insertNewObjectForEntityForName:@"I" inManagedObjectContext:c];
            [x setValue:k forKey:@"name"]; o[k] = x;
            if ([k isEqual:@"a"]) { [x setValue:@1 forKey:@"n"]; [x setValue:@"1" forKey:@"s"]; }
            if ([k isEqual:@"c"]) { [x setValue:@2 forKey:@"n"]; [x setValue:@"2" forKey:@"s"]; }
        }
        [c save:NULL];
        NSArray *formats = @[ @"n == 1", @"n != 1", @"NOT (n == 1)", @"n < 2", @"NOT (n < 2)", @"n IN {1}", @"NOT (n IN {1})", @"s != '1'", @"NOT (s BEGINSWITH '1')", @"n == nil", @"n != nil", @"n != 1 OR name == 'zz'", @"n != 1 AND name != 'zz'" ];
        const char *kind = type == NSSQLiteStoreType ? "sqlite" : "xml";
        for (NSString *f in formats) printf("P %s saved [%d] %s\n", kind, (int)[formats indexOfObject:f], run(c, f).UTF8String);
        /* c -> nil (updated), d -> 7 (updated), e: other attribute changed, f new nil, g new n=1 */
        [o[@"c"] setValue:nil forKey:@"n"]; [o[@"c"] setValue:nil forKey:@"s"];
        [o[@"d"] setValue:@7 forKey:@"n"]; [o[@"d"] setValue:@"7" forKey:@"s"];
        [o[@"e"] setValue:@"changed" forKey:@"other"];
        for (NSString *k in @[ @"f", @"g" ]) {
            NSManagedObject *x = [NSEntityDescription insertNewObjectForEntityForName:@"I" inManagedObjectContext:c];
            [x setValue:k forKey:@"name"];
            if ([k isEqual:@"g"]) { [x setValue:@1 forKey:@"n"]; [x setValue:@"1" forKey:@"s"]; }
        }
        for (NSString *f in formats) printf("P %s pending [%d] %s\n", kind, (int)[formats indexOfObject:f], run(c, f).UTF8String);
        NSManagedObjectContext *k = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
        k.parentContext = c;
        for (NSString *f in formats) printf("P %s child [%d] %s\n", kind, (int)[formats indexOfObject:f], run(k, f).UTF8String);
    }
    printf("P END\n");
} return 0; }
