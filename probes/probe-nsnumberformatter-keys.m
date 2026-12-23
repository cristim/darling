// Guest probe for VibeDarling/darling#876: run against the cache-loaded Foundation. Archives number
// formatters through the public API and prints the archive as a property list, which shows the
// keys and values that -[NSNumberFormatter encodeWithCoder:] writes.
#import <Foundation/Foundation.h>

static void dump(const char *label, NSNumberFormatter *f)
{
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:f requiringSecureCoding:NO error:NULL];
    id plist = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL];
    printf("== %s\n%s\n", label, [[plist description] UTF8String]);
}

int main(void)
{
    @autoreleasepool
    {
        dump("default", [[[NSNumberFormatter alloc] init] autorelease]);

        NSNumberFormatter *f = [[[NSNumberFormatter alloc] init] autorelease];
        [f setLocale:[[[NSLocale alloc] initWithLocaleIdentifier:@"de_DE"] autorelease]];
        [f setNumberStyle:NSNumberFormatterCurrencyStyle];
        [f setGeneratesDecimalNumbers:YES];
        [f setMinimum:@1];
        [f setMaximum:@1000];
        [f setMinimumIntegerDigits:2];
        [f setMaximumIntegerDigits:9];
        [f setMinimumFractionDigits:1];
        [f setMaximumFractionDigits:5];
        [f setUsesSignificantDigits:YES];
        [f setMinimumSignificantDigits:2];
        [f setMaximumSignificantDigits:7];
        [f setUsesGroupingSeparator:NO];
        [f setGroupingSeparator:@"g"];
        [f setGroupingSize:4];
        [f setSecondaryGroupingSize:2];
        [f setDecimalSeparator:@"d"];
        [f setAlwaysShowsDecimalSeparator:YES];
        [f setCurrencyCode:@"CHF"];
        [f setCurrencySymbol:@"cs"];
        [f setInternationalCurrencySymbol:@"ics"];
        [f setCurrencyDecimalSeparator:@"cd"];
        [f setCurrencyGroupingSeparator:@"cg"];
        [f setPositivePrefix:@"pp"];
        [f setPositiveSuffix:@"ps"];
        [f setNegativePrefix:@"np"];
        [f setNegativeSuffix:@"ns"];
        [f setZeroSymbol:@"zero"];
        [f setNilSymbol:@"nil"];
        [f setNotANumberSymbol:@"nan"];
        [f setPercentSymbol:@"pc"];
        [f setPerMillSymbol:@"pm"];
        [f setPlusSign:@"plus"];
        [f setMinusSign:@"minus"];
        [f setExponentSymbol:@"ex"];
        [f setMultiplier:@3];
        [f setFormatWidth:20];
        [f setPaddingCharacter:@"*"];
        [f setPaddingPosition:NSNumberFormatterPadAfterPrefix];
        [f setRoundingMode:NSNumberFormatterRoundDown];
        [f setRoundingIncrement:@0.5];
        [f setLenient:YES];
        [f setPositiveFormat:@"#0.0"];
        [f setNegativeFormat:@"(#0.0)"];
        [f setTextAttributesForNil:@{@"k": @"v"}];
        [f setLocalizesFormat:NO];
        dump("configured", f);

        NSNumberFormatter *old = [[[NSNumberFormatter alloc] init] autorelease];
        [old setFormatterBehavior:(NSNumberFormatterBehavior)1000]; // 10.0
        [old setFormat:@"#,##0.00;zero;(#,##0.00)"];
        dump("10.0 behavior", old);
    }
    return 0;
}
