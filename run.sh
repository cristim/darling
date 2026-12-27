#!/bin/bash
sw_vers
cat > t.m <<'END_T'
#import <Foundation/Foundation.h>
// Records which key reaches the accessor: who (0 root, 1 child) and how long the key is.
@interface Node : NSObject { @public int who; Node *child; }
@end
static int gWho = -1; static long gLen = -1;
@implementation Node
- (id)valueForKey:(NSString *)k { return [k isEqualToString:@"a"] ? child : [super valueForKey:k]; }
- (NSMutableArray *)mutableArrayValueForKey:(NSString *)k { gWho = who; gLen = [k length]; return [NSMutableArray array]; }
- (NSMutableSet *)mutableSetValueForKey:(NSString *)k { gWho = who; gLen = [k length]; return [NSMutableSet set]; }
- (NSMutableOrderedSet *)mutableOrderedSetValueForKey:(NSString *)k { gWho = who; gLen = [k length]; return [NSMutableOrderedSet orderedSet]; }
@end
@interface Primitive : NSMutableString { NSMutableString *_storage; }
- (id)initWithText:(NSString *)t;
@end
@implementation Primitive
- (id)initWithText:(NSString *)t { if ((self = [super init])) _storage = [t mutableCopy]; return self; }
- (NSUInteger)length { return [_storage length]; }
- (unichar)characterAtIndex:(NSUInteger)i { return [_storage characterAtIndex:i]; }
- (void)replaceCharactersInRange:(NSRange)r withString:(NSString *)s { [_storage replaceCharactersInRange:r withString:s]; }
@end
int main(void) { @autoreleasepool {
    Node *root = [Node new]; root->child = [Node new]; root->child->who = 1;
    const unichar plain[] = {'a','.','b'}, marked[] = {'a','.',0x301,'b'};
    for (int m = 0; m < 2; m++) {
        NSString *path = [NSString stringWithCharacters:m ? marked : plain length:m ? 4 : 3];
        for (int kind = 0; kind < 3; kind++) {
            gWho = -1; gLen = -1; int threw = 0;
            @try {
                if (kind == 0) [root mutableArrayValueForKeyPath:path];
                else if (kind == 1) [root mutableSetValueForKeyPath:path];
                else [root mutableOrderedSetValueForKeyPath:path];
            } @catch (id e) { threw = 1; }
            printf("PASS kvc marked=%d kind=%d who=%d len=%ld threw=%d\n", m, kind, gWho, gLen, threw);
        }
    }
    struct { const char *text, *target, *with; NSUInteger opt; } c[] = {
        {"a-a-a", "a", "XX", NSBackwardsSearch}, {"aa-aa-", "aa", "b", NSBackwardsSearch},
        {"a-a-a", "a", "XX", 0}, {"aaa", "aa", "xyz", NSBackwardsSearch}, {"a-a-a", "a", "", NSBackwardsSearch}};
    for (int i = 0; i < 5; i++) {
        NSMutableString *p = [[Primitive alloc] initWithText:@(c[i].text)];
        NSMutableString *s = [NSMutableString stringWithUTF8String:c[i].text];
        NSUInteger n[2] = {0, 0}; int threw[2] = {0, 0}; NSMutableString *t[2] = {p, s};
        for (int k = 0; k < 2; k++) @try { n[k] = [t[k] replaceOccurrencesOfString:@(c[i].target) withString:@(c[i].with) options:c[i].opt range:NSMakeRange(0, strlen(c[i].text))]; } @catch (id e) { threw[k] = 1; }
        // only our own test text is printed
        printf("PASS repl %d primitive n=%lu threw=%d [%s] plain n=%lu [%s]\n", i, (unsigned long)n[0], threw[0],
               [[NSString stringWithString:p] UTF8String], (unsigned long)n[1], [s UTF8String]);
    }
} return 0; }
END_T
clang -framework Foundation -o t t.m 2>cc.txt || { grep -E '^t.m:[0-9]+:[0-9]+: error:' cc.txt | head; exit 1; }
./t 2>/dev/null | grep -E '^PASS'; echo "== end"
