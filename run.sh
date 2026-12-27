#!/bin/bash
sw_vers
cat > measure.m <<'END_OF_M'
// Prints only our labels and numbers.
#import <Foundation/Foundation.h>
#define U(...) ({ const unichar c_[] = {__VA_ARGS__}; [NSString stringWithCharacters:c_ length:sizeof c_ / sizeof *c_]; })
static void pair(const char *n, NSString *a, NSString *b)
{
    printf("PASS %s c=%ld o0=%ld ci=%ld num=%ld lit=%ld forced=%ld forcedci=%ld cic=%ld loc=%ld lci=%ld std=%ld rev=%ld eq=%d\n", n,
        (long)[a compare:b], (long)[a compare:b options:0], (long)[a compare:b options:NSCaseInsensitiveSearch],
        (long)[a compare:b options:NSNumericSearch], (long)[a compare:b options:NSLiteralSearch],
        (long)[a compare:b options:NSForcedOrderingSearch], (long)[a compare:b options:NSForcedOrderingSearch|NSCaseInsensitiveSearch],
        (long)[a caseInsensitiveCompare:b], (long)[a localizedCompare:b], (long)[a localizedCaseInsensitiveCompare:b],
        (long)[a localizedStandardCompare:b], (long)[b compare:a], (int)[a isEqualToString:b]);
}
int main(void)
{
    @autoreleasepool {
        NSString *pre = U(0xe9), *dec = U('e', 0x301);
        NSString *ec = U(0xe9,'c','l','a','i','r'), *ed = U('e',0x301,'c','l','a','i','r');
        pair("e-pre-dec", pre, dec);
        pair("e-const", @"\u00e9", @"e\u0301");
        pair("e-mutable", [NSMutableString stringWithString:pre], [NSMutableString stringWithString:dec]);
        for (NSString *o in @[@"zeta", @"Eclair", @"eclair", @"ecz", @"f", @"e"]) {
            pair([[@"preclair-" stringByAppendingString:o] UTF8String], ec, o);
            pair([[@"declair-" stringByAppendingString:o] UTF8String], ed, o);
        }
        pair("eclair-pre-dec", ec, ed);
        pair("marks-reorder", U('a',0x301,0x323), U('a',0x323,0x301));
        pair("marks-partial", U(0xe1,0x323), U('a',0x323,0x301));
        pair("hangul-lv", U(0xac00), U(0x1100,0x1161));
        pair("hangul-lvt", U(0xac01), U(0x1100,0x1161,0x11a8));
        pair("hangul-diff", U(0xac00), U(0xac01));
        pair("nonbmp-dec", U(0xd834,0xdd5e), U(0xd834,0xdd57,0xd834,0xdd65));
        pair("nonbmp-order", U(0xd83d,0xde00), U(0xff21));
        pair("angstrom", U(0x212b), U(0xc5));
        pair("cjk-compat", U(0xf900), U(0x8c48));
        pair("ligature", U(0xfb01), @"fi");
        pair("empty-empty", @"", @"");
        pair("empty-a", @"", @"a");
        pair("ascii", @"abc", @"abd");
        pair("ascii-case", @"ABC", @"abc");
        pair("ascii-num", @"a10", @"a9");
        NSString *dx = U('e',0x301,'x');
        printf("PASS range base=%ld baselit=%ld basepre=%ld accent=%ld both=%ld emptyrange=%ld\n",
            (long)[dx compare:@"e" options:0 range:NSMakeRange(0,1)],
            (long)[dx compare:@"e" options:NSLiteralSearch range:NSMakeRange(0,1)],
            (long)[dx compare:pre options:0 range:NSMakeRange(0,1)],
            (long)[dx compare:U(0x301) options:0 range:NSMakeRange(1,1)],
            (long)[dx compare:pre options:0 range:NSMakeRange(0,2)],
            (long)[dx compare:@"" options:0 range:NSMakeRange(1,0)]);
        printf("PASS affix prefix=%d prefixrev=%d suffix=%d\n", (int)[ed hasPrefix:pre], (int)[ec hasPrefix:dec], (int)[U('x','e',0x301) hasSuffix:pre]);
        for (NSString *f in @[@"SELF == %@", @"SELF ==[c] %@", @"SELF ==[d] %@", @"SELF ==[n] %@", @"SELF != %@", @"SELF < %@", @"SELF <= %@", @"SELF <[c] %@", @"SELF BEGINSWITH %@", @"SELF ENDSWITH %@", @"SELF CONTAINS %@", @"SELF IN {%@}"])
            printf("PASS predicate %s -> pre,dec=%d\n", [f UTF8String], (int)[[NSPredicate predicateWithFormat:f, dec] evaluateWithObject:pre]);
        printf("PASS set contains=%d hash=%d\n", (int)[[NSSet setWithObject:dec] containsObject:pre], (int)([pre hash] == [dec hash]));
    }
    return 0;
}
END_OF_M
clang -fobjc-arc -framework Foundation -o measure measure.m 2> cc.txt && ./measure | grep -E '^(PASS|FAIL)'; echo "rc $?"; grep -E ': error:' cc.txt | head; echo "== end"
