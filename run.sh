#!/bin/bash
sw_vers
cat > p.m <<'M'
#import <CoreData/CoreData.h>
#include <stdio.h>
#include <unistd.h>
static int posted;
static NSPersistentStoreCoordinator *mk(NSManagedObjectModel *m) { return [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:m]; }
static const char *save(NSPersistentStoreCoordinator *a) {
    NSManagedObjectContext *c = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
    c.persistentStoreCoordinator = a;
    @try {
        [NSEntityDescription insertNewObjectForEntityForName:@"Item" inManagedObjectContext:c];
        return [c save:NULL] ? "YES" : "NO";
    } @catch (NSException *x) { return "raised"; }
}
int main(void) {
    int n = 0;
    for (NSString *type in @[NSSQLiteStoreType, NSXMLStoreType, NSInMemoryStoreType])
    for (int removed = 0; removed < 2; removed++)
    for (int nul = 0; nul < 2; nul++) @autoreleasepool {
        NSEntityDescription *ent = [NSEntityDescription new];
        ent.name = @"Item"; ent.managedObjectClassName = @"NSManagedObject";
        NSManagedObjectModel *m = [NSManagedObjectModel new]; m.entities = @[ent];
        NSPersistentStoreCoordinator *a = mk(m), *b = mk(m);
        NSURL *url = [type isEqual:NSInMemoryStoreType] ? nil : [NSURL fileURLWithPath:[NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"p%d-%d", getpid(), n++]]];
        NSPersistentStore *s = [a addPersistentStoreWithType:type configuration:nil URL:url options:nil error:NULL];
        const char *before = save(a);
        NSPersistentStoreCoordinator *target = removed ? a : b;
        if (removed) [a removePersistentStore:s error:NULL];
        posted = 0;
        id obs = [NSNotificationCenter.defaultCenter addObserverForName:NSPersistentStoreCoordinatorStoresDidChangeNotification object:nil queue:nil usingBlock:^(NSNotification *x) { posted++; }];
        printf("R %s %s null=%d before=%s ", type.UTF8String, removed ? "again" : "foreign", nul, before);
        @try {
            NSError *e = nil;
            BOOL ok = nul ? [target removePersistentStore:s error:NULL] : [target removePersistentStore:s error:&e];
            printf("ret=%s domain=%s code=%ld ", ok ? "YES" : "NO", e ? e.domain.UTF8String : "-", (long) e.code);
        } @catch (NSException *x) { printf("raised "); }
        [NSNotificationCenter.defaultCenter removeObserver:obs];
        printf("posted=%d attachedA=%d attached=%d inA=%lu inB=%lu ", posted, s.persistentStoreCoordinator == a, s.persistentStoreCoordinator != nil, (unsigned long) a.persistentStores.count, (unsigned long) b.persistentStores.count);
        printf("save=%s\n", save(a));
        fflush(stdout);
    }
    return 0;
}
M
clang -fobjc-arc -framework Foundation -framework CoreData p.m -o p 2>/dev/null || { echo NOCOMPILE; exit 0; }
./p > out 2>/dev/null; echo "RC $?"; grep '^R ' out
