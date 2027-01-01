// Do two map or hash tables with strong members and equal content compare equal? Public Foundation only; yes/no only.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>

static id makeTable(int hash, NSString *value) {
    if (hash) {
        NSHashTable *table = [NSHashTable hashTableWithOptions:NSPointerFunctionsStrongMemory];
        if (value != nil)
            [table addObject:value];
        return table;
    }
    NSMapTable *table = [NSMapTable strongToStrongObjectsMapTable];
    if (value != nil)
        [table setObject:value forKey:@"k"];
    return table;
}

int main(void) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    for (int hash = 0; hash < 2; hash++) {
        for (int filled = 0; filled < 2; filled++) {
            id a = makeTable(hash, filled ? @"v" : nil), b = makeTable(hash, filled ? @"v" : nil);
            id c = makeTable(hash, @"other"), copy = [[a copy] autorelease];
            printf("CASE %s:%d = equal=%d sameHash=%d copyEqual=%d", hash ? "hash" : "s2s", filled, [a isEqual:b],
                   [a hash] == [b hash], [a isEqual:copy]);
            if (hash)
                printf(" cCompare=%d cCompareSelf=%d cCompareCopy=%d cCompareOther=%d isEqualTo=%d\n",
                       NSCompareHashTables(a, b), NSCompareHashTables(a, a), NSCompareHashTables(a, copy),
                       NSCompareHashTables(a, c), [a isEqualToHashTable:b]);
            else
                printf(" cCompare=%d cCompareSelf=%d cCompareCopy=%d cCompareOther=%d\n", NSCompareMapTables(a, b),
                       NSCompareMapTables(a, a), NSCompareMapTables(a, copy), NSCompareMapTables(a, c));
            fflush(stdout);
        }
    }
    [pool drain];
    return 0;
}
