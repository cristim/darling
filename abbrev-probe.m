#import <Foundation/Foundation.h>
static void show(NSString *what, NSString *(^b)(void)) { @try { NSString *s = b(); printf("P %s -> %s\n", what.UTF8String, s.length > 90 ? [NSString stringWithFormat: @"%@... length %lu", [s substringToIndex: 40], (unsigned long)s.length].UTF8String : s.UTF8String); } @catch (NSException *e) { printf("P %s raises %s: %s\n", what.UTF8String, e.name.UTF8String, e.reason.UTF8String); } }
static void ab(NSString *p) { show([@"abbreviate " stringByAppendingString: p.length > 90 ? [NSString stringWithFormat: @"%@... %lu", [p substringToIndex: 30], (unsigned long)p.length] : p], ^{ return [p stringByAbbreviatingWithTildeInPath]; }); }
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IOLBF, 0); NSString *h = NSHomeDirectory();
    for (NSString *home in @[@"", @"/tmp/h", @"/tmp/h/", @"/", @"/tmp/missing", @"/private/tmp/h"]) { if (home.length) setenv("CFFIXED_USER_HOME", home.UTF8String, 1); h = NSHomeDirectory(); printf("P == home %s\n", h.UTF8String);
        NSString *b = [h hasSuffix: @"/"] ? [h substringToIndex: h.length - 1] : h;
        for (NSString *s in @[@"", @"/", @"/x", @"//x", @"x", @"2/x", @"/./x", @"/x/", @"/x/../y", @"/.."]) ab([b stringByAppendingString: s]); }
    ab(@""); ab(@"~"); ab(@"~/x"); ab(@"/"); ab(@"/tmp/h/x"); ab(@"relative/x"); ab(@"/private/tmp/h/x"); ab(@"/a//b/"); ab(@"/TMP/H/x");
    NSString *deep = [@"/x/" stringByPaddingToLength: 3000 withString: @"abcdefghi/" startingAtIndex: 0]; ab(deep); ab([@"/private/tmp/h" stringByAppendingString: deep]);
    show(@"components 300x9", ^{ NSMutableArray *a = [NSMutableArray arrayWithObject: @"/"]; for (int i = 0; i < 300; i++) [a addObject: @"abcdefghi"]; return [NSString pathWithComponents: a]; });
    show(@"components one 1023", ^{ return [NSString pathWithComponents: @[@"/", [@"" stringByPaddingToLength: 1022 withString: @"a" startingAtIndex: 0]]]; });
    show(@"components one 1500", ^{ return [NSString pathWithComponents: @[@"/", [@"" stringByPaddingToLength: 1500 withString: @"a" startingAtIndex: 0]]]; });
    show(@"components unicode 1500", ^{ return [NSString pathWithComponents: @[@"/", [@"" stringByPaddingToLength: 1500 withString: @"é" startingAtIndex: 0]]]; });
    show(@"append component", ^{ return [deep stringByAppendingPathComponent: @"end"]; }); show(@"append extension", ^{ return [deep stringByAppendingPathExtension: @"txt"]; }); show(@"delete last", ^{ return [deep stringByDeletingLastPathComponent]; }); show(@"standardize", ^{ return [deep stringByStandardizingPath]; });
    printf("P path components %lu\n", (unsigned long)deep.pathComponents.count);
} return 0; }
