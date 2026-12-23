#import <Foundation/Foundation.h>
static void show(const char *what, NSNumberFormatter *f) {
    printf("  %s: format=%s | zeroSymbol=%s | attributedStringForZero=%s | 0 -> %s | attr 0 -> %s\n", what, f.format.UTF8String, f.zeroSymbol.UTF8String,
        f.attributedStringForZero.description.UTF8String, [f stringFromNumber:@0].UTF8String, [[f attributedStringForObjectValue:@0 withDefaultAttributes:@{}] description].UTF8String);
}
static void run(const char *name, NSNumberFormatterBehavior b, void (^set)(NSNumberFormatter *)) {
    printf("== %s behavior %d\n", name, (int) b);
    @try {
        NSNumberFormatter *f = [[NSNumberFormatter alloc] init]; f.formatterBehavior = b; set(f); show("before", f);
        NSData *d = [NSKeyedArchiver archivedDataWithRootObject:f];
        NSDictionary *p = [NSPropertyListSerialization propertyListWithData:d options:0 format:NULL error:NULL]; NSArray *o = p[@"$objects"];
        for (NSUInteger i = 0; i < o.count; i++) {
            NSString *s = [[o[i] description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "];
            if ([s rangeOfString:@"#1"].length || [s rangeOfString:@"none"].length || [s rangeOfString:@"NSString"].length || [s rangeOfString:@"ero"].length || [s rangeOfString:@"0.0"].length) printf("  obj %d: %s\n", (int) i, s.UTF8String);
        }
        show("after", [NSKeyedUnarchiver unarchiveObjectWithData:d]);
    } @catch (NSException *e) { printf("  raised %s\n", e.reason.UTF8String); }
}
int main(void) { @autoreleasepool {
    NSNumberFormatterBehavior bs[] = {NSNumberFormatterBehavior10_0, NSNumberFormatterBehavior10_4};
    for (int i = 0; i < 2; i++) {
        run("quoted", bs[i], ^(NSNumberFormatter *f) { f.format = @"#,##0.00;'none';(#,##0.00)"; });
        run("plain", bs[i], ^(NSNumberFormatter *f) { f.format = @"#,##0.00;none;(#,##0.00)"; });
        run("digits", bs[i], ^(NSNumberFormatter *f) { f.format = @"#,##0.00;0.0;(#,##0.00)"; });
        run("attributed", bs[i], ^(NSNumberFormatter *f) { f.attributedStringForZero = [[NSAttributedString alloc] initWithString:@"don't #1" attributes:@{@"Mark": @"x"}]; });
        run("symbol", bs[i], ^(NSNumberFormatter *f) { f.zeroSymbol = @"don't #1"; });
        run("both", bs[i], ^(NSNumberFormatter *f) { f.format = @"#,##0.00;none;(#,##0.00)"; f.zeroSymbol = @"sym"; });
    }
} return 0; }
