#import <Foundation/Foundation.h>
static void show(const char *what, NSNumberFormatter *f) { printf("  %-22s zeroSymbol=%s | format=%s | 0 -> %s\n", what, f.zeroSymbol.UTF8String, f.format.UTF8String, [f stringFromNumber:@0].UTF8String); }
int main(void) { @autoreleasepool {
    for (int b = 0; b < 3; b++) {
        NSNumberFormatterBehavior bs[] = {NSNumberFormatterBehaviorDefault, NSNumberFormatterBehavior10_0, NSNumberFormatterBehavior10_4};
        NSNumberFormatterBehavior bv = bs[b]; printf("== behavior %d\n", (int) bv);
        NSNumberFormatter *(^make)(void) = ^{ NSNumberFormatter *f = [NSNumberFormatter new]; f.formatterBehavior = bv; f.locale = [NSLocale localeWithLocaleIdentifier:@"en_US"]; return f; };
        NSNumberFormatter *f = make(); f.format = @"0.00;none;(0.00)"; show("three", f);
        printf("  behavior now %d\n", (int) f.formatterBehavior);
        f.numberStyle = NSNumberFormatterDecimalStyle; show("then style", f);
        f = make(); f.format = @"0.00;none;(0.00)"; f.format = @"0.00;-0.00"; show("then two", f);
        f = make(); f.format = @"0.00;none;(0.00)"; f.format = @"0.00"; show("then one", f);
        f = make(); f.zeroSymbol = @"zip"; f.format = @"0.00;-0.00"; show("symbol then two", f);
        f = make(); f.zeroSymbol = @"zip"; f.format = @"0.00;none;-0.00"; show("symbol then three", f);
        f = make(); f.zeroSymbol = @"zip"; f.numberStyle = NSNumberFormatterDecimalStyle; show("symbol then style", f);
        f = make(); f.format = @"0.00;none;(0.00)"; f.zeroSymbol = nil; show("three then nil", f);
        f = make(); f.format = @"0.00;;(0.00)"; show("empty zero", f);
        f = make(); f.format = @"0.00;'a;b';(0.00)"; show("quoted semicolon", f);
        f = make(); f.format = @"0.00;none;(0.00)"; f.positiveFormat = @"0.0"; show("then positiveFormat", f);
    }
} return 0; }
