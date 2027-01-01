// When does a map table with one weak side let go of the strong side of an entry whose weak object died?
// Public Foundation only; prints numbers and our own words. Arguments: s2w|w2s and a step name.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static int strongAlive, weakDied;

@interface Item : NSObject <NSCopying> {
@public
    NSUInteger ident;
    int role; // 1 strong side of the dead entry, 2 weak side of it, 0 any other
}
+ (Item *)newWithIdent:(NSUInteger)i role:(int)r;
@end

@implementation Item
+ (Item *)newWithIdent:(NSUInteger)i role:(int)r {
    Item *item = [Item new];
    item->ident = i;
    item->role = r;
    if (r == 1)
        strongAlive++;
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
- (void)dealloc {
    if (role == 1)
        strongAlive--;
    if (role == 2)
        weakDied++;
    [super dealloc];
}
@end

int main(int argc, char **argv) {
    if (argc != 3)
        return 2;
    alarm(30);
    int s2w = !strcmp(argv[1], "s2w");
    const char *step = argv[2];
    NSAutoreleasePool *outer = [NSAutoreleasePool new];
    NSMapTable *table;
    Item *weak, *liveKey, *liveValue;
    NSMutableArray *keep = [NSMutableArray new];

    NSAutoreleasePool *setup = [NSAutoreleasePool new];
    table = [(s2w ? [NSMapTable strongToWeakObjectsMapTable] : [NSMapTable weakToStrongObjectsMapTable]) retain];
    weak = [Item newWithIdent:1 role:2];
    Item *strong = [Item newWithIdent:1 role:1];
    liveKey = [Item newWithIdent:2 role:0];
    liveValue = [Item newWithIdent:2 role:0];
    if (s2w)
        [table setObject:weak forKey:strong];
    else
        [table setObject:strong forKey:weak];
    [table setObject:liveValue forKey:liveKey];
    [strong release];
    [setup drain];

    if (strcmp(step, "control-live") != 0)
        [weak release];
    int diedBefore = weakDied, aliveBefore = strongAlive, raised = 0;
    long countInStep = -1;

    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    @try {
        if (!strcmp(step, "lookup")) {
            [table objectForKey:liveKey];
        } else if (!strcmp(step, "enumerate")) {
            NSEnumerator *e = [table keyEnumerator];
            while ([e nextObject] != nil) {
            }
            e = [table objectEnumerator];
            while ([e nextObject] != nil) {
            }
        } else if (!strcmp(step, "count")) {
            countInStep = (long)[table count];
        } else if (!strcmp(step, "dictionary")) {
            [table dictionaryRepresentation];
        } else if (!strcmp(step, "insert1") || !strcmp(step, "insert100")) {
            int n = !strcmp(step, "insert1") ? 1 : 100;
            for (int i = 0; i < n; i++) {
                Item *k = [Item newWithIdent:1000 + i role:0];
                Item *v = [Item newWithIdent:1000 + i role:0];
                [table setObject:v forKey:k];
                [keep addObject:k];
                [keep addObject:v];
                [k release];
                [v release];
            }
        } else if (!strcmp(step, "remove")) {
            // s2w: by a key equal to the dead entry's; w2s: that key is gone, so the other one
            Item *k = s2w ? [Item newWithIdent:1 role:0] : [liveKey retain];
            [table removeObjectForKey:k];
            [k release];
        } else if (!strcmp(step, "removeAll")) {
            [table removeAllObjects];
        } else if (!strcmp(step, "release")) {
            [table release];
            table = nil;
        }
    } @catch (NSException *exception) {
        raised = 1;
    }
    [pool drain];

    printf("CASE %s:%s = weakDied=%d strongBefore=%d strongAfter=%d raised=%d countInStep=%ld", argv[1], step,
           diedBefore, aliveBefore, strongAlive, raised, countInStep);
    fflush(stdout);
    if (table != nil) {
        NSAutoreleasePool *last = [NSAutoreleasePool new];
        printf(" countAfter=%ld", (long)[table count]);
        [last drain];
    }
    printf("\n");
    fflush(stdout);
    [outer drain];
    return 0;
}
