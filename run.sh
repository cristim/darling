#!/bin/bash
sw_vers
cat > other.m <<'M'
#import <CoreData/CoreData.h>
#include <stdio.h>
int main(void) {
    for (NSString *type in @[NSInMemoryStoreType]) @autoreleasepool {
        NSManagedObjectModel *m = [NSManagedObjectModel new];
        NSPersistentStoreCoordinator *a = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:m], *b = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:m];
        NSPersistentStore *s = [a addPersistentStoreWithType:type configuration:nil URL:nil options:nil error:NULL];
        @try {
            NSError *e = nil;
            BOOL ok = [b removePersistentStore:s error:&e];
            printf("R other returned=%d error=%d\n", ok, e != nil);
        } @catch (NSException *x) { printf("R other raised\n"); }
        printf("R other stillA=%d inA=%lu\n", s.persistentStoreCoordinator == a, (unsigned long) a.persistentStores.count);
    }
    return 0;
}
M
clang -fobjc-arc -framework Foundation -framework CoreData other.m -o o 2>/dev/null && ./o 2>/dev/null | grep '^R '
clang -fobjc-arc -framework Foundation -framework CoreData probe.m -o p 2> err.txt || { grep -E 'error:' err.txt | head; exit 0; }
./p > out.txt 2>/dev/null; echo "rc $?"; grep -E '^(PASS|FAIL)' out.txt | head -60 | sed 's/^/R /'
