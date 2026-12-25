#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#include <stdio.h>
#include <unistd.h>

#define CHECK(condition) do { \
    if (!(condition)) { \
        fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); \
        return 1; \
    } \
} while (0)

static NSManagedObjectModel *makeModel(void) {
    NSEntityDescription *sale = [[[NSEntityDescription alloc] init] autorelease];
    [sale setName:@"Sale"];
    [sale setManagedObjectClassName:@"NSManagedObject"];
    NSAttributeDescription *city = [[[NSAttributeDescription alloc] init] autorelease];
    [city setName:@"city"];
    [city setAttributeType:NSStringAttributeType];
    NSAttributeDescription *amount = [[[NSAttributeDescription alloc] init] autorelease];
    [amount setName:@"amount"];
    [amount setAttributeType:NSInteger64AttributeType];
    [sale setProperties:[NSArray arrayWithObjects:city, amount, nil]];
    NSManagedObjectModel *model = [[[NSManagedObjectModel alloc] init] autorelease];
    [model setEntities:[NSArray arrayWithObject:sale]];
    return model;
}

static NSExpressionDescription *aggregate(NSString *name, NSString *function, NSString *key) {
    NSExpressionDescription *description = [[[NSExpressionDescription alloc] init] autorelease];
    [description setName:name];
    [description setExpression:[NSExpression expressionForFunction:function
            arguments:[NSArray arrayWithObject:[NSExpression expressionForKeyPath:key]]]];
    [description setExpressionResultType:NSInteger64AttributeType];
    return description;
}

static NSFetchRequest *sales(void) {
    NSFetchRequest *request = [NSFetchRequest fetchRequestWithEntityName:@"Sale"];
    [request setSortDescriptors:[NSArray arrayWithObject:[NSSortDescriptor sortDescriptorWithKey:@"city" ascending:YES]]];
    return request;
}

static NSString *raisedByExecute(NSFetchRequest *request) {
    @try {
        [request execute:NULL];
    } @catch (NSException *exception) {
        return [exception name];
    }
    return nil;
}

static int checkStore(NSString *storeType, NSString *path) {
    NSURL *url = path ? [NSURL fileURLWithPath:path] : nil;
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    NSPersistentStoreCoordinator *coordinator = [[[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:makeModel()] autorelease];
    CHECK([coordinator addPersistentStoreWithType:storeType configuration:nil URL:url options:nil error:NULL] != nil);
    NSManagedObjectContext *context = [[[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType] autorelease];
    [context setPersistentStoreCoordinator:coordinator];
    NSString *cities[] = {@"Rome", @"Oslo", @"Rome", @"Oslo", @"Rome", @"Bern"};
    int amounts[] = {1, 10, 2, 20, 3, 100};
    for (int i = 0; i < 6; i++) {
        NSManagedObject *sale = [NSEntityDescription insertNewObjectForEntityForName:@"Sale" inManagedObjectContext:context];
        [sale setValue:cities[i] forKey:@"city"];
        [sale setValue:[NSNumber numberWithInt:amounts[i]] forKey:@"amount"];
    }
    CHECK([context save:NULL]);

    NSFetchRequest *request = sales();
    [request setResultType:NSDictionaryResultType];
    [request setPropertiesToGroupBy:[NSArray arrayWithObject:@"city"]];
    [request setPropertiesToFetch:[NSArray arrayWithObjects:@"city", aggregate(@"total", @"sum:", @"amount"),
                                                            aggregate(@"n", @"count:", @"amount"),
                                                            aggregate(@"most", @"max:", @"amount"), nil]];
    NSArray *rows = [context executeFetchRequest:request error:NULL];
    CHECK([rows count] == 3);
    CHECK([[[rows objectAtIndex:1] objectForKey:@"city"] isEqual:@"Oslo"]);
    CHECK([[[rows objectAtIndex:1] objectForKey:@"total"] intValue] == 30);
    CHECK([[[rows objectAtIndex:2] objectForKey:@"total"] intValue] == 6);
    CHECK([[[rows objectAtIndex:2] objectForKey:@"n"] intValue] == 3);
    CHECK([[[rows objectAtIndex:2] objectForKey:@"most"] intValue] == 3);

    // groups are filtered, and offset and limit count them
    NSExpression *count = [NSExpression expressionForFunction:@"count:"
            arguments:[NSArray arrayWithObject:[NSExpression expressionForKeyPath:@"amount"]]];
    [request setHavingPredicate:[NSComparisonPredicate predicateWithLeftExpression:count
            rightExpression:[NSExpression expressionForConstantValue:[NSNumber numberWithInt:1]]
                   modifier:NSDirectPredicateModifier type:NSGreaterThanPredicateOperatorType options:0]];
    rows = [context executeFetchRequest:request error:NULL];
    CHECK([rows count] == 2);
    [request setFetchOffset:1];
    [request setFetchLimit:1];
    rows = [context executeFetchRequest:request error:NULL];
    CHECK([rows count] == 1 && [[[rows lastObject] objectForKey:@"city"] isEqual:@"Rome"]);
    CHECK([[[[request copy] autorelease] propertiesToGroupBy] count] == 1);
    CHECK([[[request copy] autorelease] havingPredicate] != nil);

    // an aggregate alone is one row
    request = sales();
    [request setResultType:NSDictionaryResultType];
    [request setPropertiesToFetch:[NSArray arrayWithObject:aggregate(@"mean", @"average:", @"amount")]];
    rows = [context executeFetchRequest:request error:NULL];
    CHECK([rows count] == 1 && [[[rows lastObject] objectForKey:@"mean"] doubleValue] == 136.0 / 6);
    [request setPredicate:[NSPredicate predicateWithFormat:@"city == 'nowhere'"]];
    [request setPropertiesToFetch:[NSArray arrayWithObject:aggregate(@"n", @"count:", @"amount")]];
    rows = [context executeFetchRequest:request error:NULL];
    printf("OPEN count over no rows: %s\n", [[rows description] UTF8String]);

    // a property that is neither grouped nor aggregated
    request = sales();
    [request setResultType:NSDictionaryResultType];
    [request setPropertiesToGroupBy:[NSArray arrayWithObject:@"city"]];
    [request setPropertiesToFetch:[NSArray arrayWithObject:@"amount"]];
    NSString *name = nil;
    @try {
        [context executeFetchRequest:request error:NULL];
    } @catch (NSException *exception) {
        name = [exception name];
    }
    CHECK([name isEqual:NSInvalidArgumentException]);
    [request setPropertiesToFetch:nil];
    rows = [context executeFetchRequest:request error:NULL];
    printf("OPEN grouping without propertiesToFetch: %lu rows\n", (unsigned long)[rows count]);
    NSError *error = nil;
    [request setResultType:NSManagedObjectResultType];
    rows = [context executeFetchRequest:request error:&error];
    printf("OPEN grouping managed object results: %s, code %ld\n", rows ? "fetches" : "fails", (long)[error code]);

    // refetched objects keep their values unless asked for the store's
    NSFetchRequest *bern = sales();
    [bern setPredicate:[NSPredicate predicateWithFormat:@"city == 'Bern'"]];
    CHECK(![bern shouldRefreshRefetchedObjects]);
    NSManagedObject *mine = [[context executeFetchRequest:bern error:NULL] lastObject];
    [mine valueForKey:@"amount"];
    NSManagedObjectContext *other = [[[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType] autorelease];
    [other setPersistentStoreCoordinator:coordinator];
    [[[other executeFetchRequest:bern error:NULL] lastObject] setValue:[NSNumber numberWithInt:7] forKey:@"amount"];
    CHECK([other save:NULL]);
    mine = [[context executeFetchRequest:bern error:NULL] lastObject];
    CHECK([[mine valueForKey:@"amount"] intValue] == 100);
    [bern setShouldRefreshRefetchedObjects:YES];
    mine = [[context executeFetchRequest:bern error:NULL] lastObject];
    CHECK([[mine valueForKey:@"amount"] intValue] == 7);
    [mine setValue:@"Basel" forKey:@"city"];
    [context executeFetchRequest:sales() error:NULL];
    CHECK([[mine valueForKey:@"city"] isEqual:@"Basel"]);
    [context rollback];

    // -execute: uses the context of the running block
    NSManagedObjectContext *queued = [[[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType] autorelease];
    [queued setPersistentStoreCoordinator:coordinator];
    NSFetchRequest *all = sales();
    __block BOOL fetched = NO;
    [queued performBlockAndWait:^{
        NSArray *found = [all execute:NULL];
        fetched = [found count] == 6 && [[found lastObject] managedObjectContext] == queued;
        [context performBlockAndWait:^{
            fetched = fetched && [[[all execute:NULL] lastObject] managedObjectContext] == context;
        }];
        fetched = fetched && [[[all execute:NULL] lastObject] managedObjectContext] == queued;
    }];
    CHECK(fetched);
    name = raisedByExecute(all);
    CHECK(name != nil);
    printf("OPEN execute: outside a block raises %s\n", [name UTF8String]);

    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    return 0;
}

int main(void) {
    @autoreleasepool {
        NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:
                          [NSString stringWithFormat:@"coredata-group-%d.sqlite", (int)getpid()]];
        CHECK(checkStore(NSSQLiteStoreType, path) == 0);
        CHECK(checkStore(NSInMemoryStoreType, nil) == 0);
        puts("PASS_COREDATA_FETCH_GROUPING");
    }
    return 0;
}
