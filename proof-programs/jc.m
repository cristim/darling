#import <Foundation/Foundation.h>
int main(void) { @autoreleasepool {
    const char *in[] = { "[1,]", "[1,2,]", "{\"a\":1,}", "[{\"a\":1},]", "[{\"a\":1,}]", "[[1,],]", "[1 , ]", "{\"a\":1 , }", "[,]", "[,1]", "[1,,2]", "[1,,]", "{,}", "{\"a\":1,,}", "{\"a\":1,,\"b\":2}", "[1 2]", "{\"a\":1 \"b\":2}", "[1,", "{\"a\":1,", "[1,}", "{\"a\":1,]", "[\"x\",]", "[null,]", "[1,]x", "1,", "[]", "[1],", "{\"a\":[1,],}", "[1,\n]", "[1,/**/]" };
    for (unsigned o = 0; o < 5; o++) for (unsigned i = 0; i < sizeof in / sizeof *in; i++) {
        NSUInteger opt[] = { 0, NSJSONReadingAllowFragments, NSJSONReadingMutableContainers, 1UL << 3, 1UL << 4 };
        NSError *e = nil; id r = nil; @try { r = [NSJSONSerialization JSONObjectWithData: [NSData dataWithBytes: in[i] length: strlen(in[i])] options: opt[o] error: &e]; } @catch (NSException *x) { r = [x name]; }
        NSString *d = r ? [[[r description] componentsSeparatedByCharactersInSet: [NSCharacterSet whitespaceAndNewlineCharacterSet]] componentsJoinedByString: @""] : [NSString stringWithFormat: @"error %ld %@ index %@", (long) [e code], [[e userInfo] objectForKey: @"NSDebugDescription"], [[e userInfo] objectForKey: @"NSJSONSerializationErrorIndex"]];
        NSString *s = [@(in[i]) stringByReplacingOccurrencesOfString: @"\n" withString: @"\\n"]; printf("VAL %lu %s => %s\n", (unsigned long) opt[o], [s UTF8String], [d UTF8String]); }
} return 0; }
