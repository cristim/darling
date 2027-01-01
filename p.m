// What do the counting and comparing calls of a weak table report while it holds an entry whose weak object died?
// Public Foundation only; prints numbers and our own words. Arguments: s2w|w2s|hash, live entries (0|1), a query.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

@interface Item : NSObject <NSCopying> {
@public
    NSUInteger ident;
}
+ (Item *)newWithIdent:(NSUInteger)i;
@end

@implementation Item
+ (Item *)newWithIdent:(NSUInteger)i {
    Item *item = [Item new];
    item->ident = i;
    return item;
}
- (NSUInteger)hash {
    return ident;
}
- (BOOL)isEqual:(id)other {
    return [other isKindOfClass:[Item class]] && ((Item *)other)->ident == ident;
}
- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}
@end

static const char *kind;
static Item *liveKey, *liveValue;

// A table with the live entry (if wanted) and, if wanted, one entry whose weak object has died.
static id makeTable(int live, int dead) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    id table;
    if (!strcmp(kind, "hash"))
        table = [[NSHashTable weakObjectsHashTable] retain];
    else if (!strcmp(kind, "s2w"))
        table = [[NSMapTable strongToWeakObjectsMapTable] retain];
    else
        table = [[NSMapTable weakToStrongObjectsMapTable] retain];
    Item *weak = [Item newWithIdent:1], *strong = [Item newWithIdent:1];
    if (dead) {
        if (!strcmp(kind, "hash"))
            [table addObject:weak];
        else if (!strcmp(kind, "s2w"))
            [table setObject:weak forKey:strong];
        else
            [table setObject:strong forKey:weak];
    }
    if (live) {
        if (!strcmp(kind, "hash"))
            [table addObject:liveKey];
        else
            [table setObject:liveValue forKey:liveKey];
    }
    [strong release];
    [pool drain];
    [weak release];
    return table;
}

int main(int argc, char **argv) {
    if (argc != 4)
        return 2;
    alarm(30);
    kind = argv[1];
    int live = atoi(argv[2]), hash = !strcmp(kind, "hash");
    const char *query = argv[3];
    NSAutoreleasePool *outer = [NSAutoreleasePool new];
    liveKey = [Item newWithIdent:2];
    liveValue = [Item newWithIdent:2];
    // control: two tables with equal content and no dead entry
    id table = makeTable(live, strcmp(query, "control") != 0);
    printf("CASE %s:%s:%s =", kind, argv[2], query);
    fflush(stdout);
    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    @try {
        if (!strcmp(query, "counts")) {
            printf(" count=%ld", (long)[table count]);
            printf(" cCount=%ld", (long)(hash ? NSCountHashTable(table) : NSCountMapTable(table)));
        } else if (!strcmp(query, "enumerate")) {
            long fast = 0, cEnum = 0, objects = 0;
            for (id item in table) {
                (void)item;
                fast++;
            }
            if (hash) {
                NSHashEnumerator e = NSEnumerateHashTable(table);
                while (NSNextHashEnumeratorItem(&e) != NULL)
                    cEnum++;
                NSEndHashTableEnumeration(&e);
                objects = [[table allObjects] count];
            } else {
                NSMapEnumerator e = NSEnumerateMapTable(table);
                void *k, *v;
                while (NSNextMapEnumeratorPair(&e, &k, &v))
                    cEnum++;
                NSEndMapTableEnumeration(&e);
                objects = [[[table objectEnumerator] allObjects] count];
                printf(" keys=%ld", (long)[[[table keyEnumerator] allObjects] count]);
            }
            printf(" fast=%ld cEnum=%ld objects=%ld countAfter=%ld", fast, cEnum, objects, (long)[table count]);
        } else if (!strcmp(query, "representation")) {
            long n = hash ? (long)[[table setRepresentation] count] : (long)[[table dictionaryRepresentation] count];
            printf(" representation=%ld countAfter=%ld", n, (long)[table count]);
        } else if (!strcmp(query, "compare")) {
            id other = makeTable(live, 0);
            printf(" deadIsEqualOther=%d otherIsEqualDead=%d", [table isEqual:other], [other isEqual:table]);
            printf(" deadHash=%lu otherHash=%lu", (unsigned long)[table hash], (unsigned long)[other hash]);
        } else if (!strcmp(query, "control")) {
            id other = makeTable(live, 0), copy = [table copy];
            printf(" equal=%d sameHash=%d selfEqual=%d copyEqual=%d", [table isEqual:other], [table hash] == [other hash],
                   [table isEqual:table], [table isEqual:copy]);
            printf(" hashIsCount=%d", [table hash] == [table count]);
            if (!hash)
                printf(" cCompare=%d", NSCompareMapTables(table, other));
            else
                printf(" cCompare=%d", NSCompareHashTables(table, other));
        } else if (!strcmp(query, "twoDead")) {
            id other = makeTable(live, 1);
            printf(" equal=%d sameHash=%d", [table isEqual:other], [table hash] == [other hash]);
        } else if (!strcmp(query, "copy")) {
            id copy = [table copy];
            long fast = 0;
            for (id item in copy) {
                (void)item;
                fast++;
            }
            printf(" copyCount=%ld copyFast=%ld sourceCount=%ld", (long)[copy count], fast, (long)[table count]);
        } else if (!strcmp(query, "lookup")) {
            Item *probe = [Item newWithIdent:1];
            if (hash)
                printf(" anyNil=%d memberNil=%d contains=%d", [table anyObject] == nil, [table member:probe] == nil,
                       [table containsObject:probe]);
            else
                printf(" objectNil=%d", [table objectForKey:probe] == nil);
            printf(" countAfter=%ld", (long)[table count]);
        }
        printf(" raised=0\n");
    } @catch (NSException *exception) {
        printf(" raised=1\n");
    }
    fflush(stdout);
    [pool drain];
    [outer drain];
    return 0;
}
