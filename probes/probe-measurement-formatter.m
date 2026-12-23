// Mac probe for NSMeasurementFormatter (VibeDarling/darling#986). Public API only. Prints one line per value.
// Build and run on macOS (note the macOS version with the output):
//   clang -fobjc-arc -framework Foundation -o probe-measurement-formatter probe-measurement-formatter.m && ./probe-measurement-formatter
#import <Foundation/Foundation.h>

static NSMeasurementFormatter *formatterFor(NSString *locale)
{
    NSMeasurementFormatter *f = [[NSMeasurementFormatter alloc] init];
    f.locale = [NSLocale localeWithLocaleIdentifier:locale];
    return f;
}

static void show(NSString *label, NSMeasurementFormatter *f, double value, NSUnit *unit)
{
    NSMeasurement *m = [[NSMeasurement alloc] initWithDoubleValue:value unit:unit];
    printf("%s [%s]\n", label.UTF8String, [f stringFromMeasurement:m].UTF8String);
}

static void line(NSString *locale, NSMeasurementFormatterUnitOptions options, NSFormattingUnitStyle style,
                 double value, NSUnit *unit, NSString *what)
{
    NSMeasurementFormatter *f = formatterFor(locale);
    f.unitOptions = options;
    f.unitStyle = style;
    show([NSString stringWithFormat:@"%@ options=%lu style=%ld %g %@ (%@)", locale, (unsigned long)options,
                                    (long)style, value, unit.symbol, what], f, value, unit);
}

int main(void)
{
    @autoreleasepool
    {
        const NSFormattingUnitStyle M = NSFormattingUnitStyleMedium, L = NSFormattingUnitStyleLong;
        const NSMeasurementFormatterUnitOptions P = NSMeasurementFormatterUnitOptionsProvidedUnit;
        const NSMeasurementFormatterUnitOptions N = NSMeasurementFormatterUnitOptionsNaturalScale;
        const NSMeasurementFormatterUnitOptions T = NSMeasurementFormatterUnitOptionsTemperatureWithoutUnit;

        line(@"de_DE", 0, M, 12000, NSUnitLength.meters, @"default");
        line(@"de_DE", 0, M, 0.5, NSUnitLength.meters, @"default");
        line(@"en_US", 0, M, 1, NSUnitMass.poundsMass, @"default");
        line(@"en_US", 0, M, 1, NSUnitLength.feet, @"default");
        line(@"en_US", 0, M, 1, NSUnitLength.yards, @"default");
        line(@"en_US", 0, M, 1, NSUnitLength.kilometers, @"default");
        line(@"en_US", 0, M, 100, NSUnitLength.meters, @"default");
        line(@"en_US", 0, M, 1, NSUnitArea.acres, @"default");
        for (NSString *locale in @[ @"en_US", @"de_DE", @"en_AU" ])
        {
            line(locale, 0, M, 100, NSUnitEnergy.kilocalories, @"energy");
            line(locale, 0, M, 100, NSUnitEnergy.kilojoules, @"energy");
            line(locale, 0, M, 1, NSUnitEnergy.kilowattHours, @"energy");
        }
        for (NSNumber *options in @[ @(N), @(N | P) ])
        {
            line(@"en_US", options.unsignedIntegerValue, M, 12000, NSUnitLength.meters, @"natural");
            line(@"en_US", options.unsignedIntegerValue, M, 5280, NSUnitLength.feet, @"natural");
            line(@"de_DE", options.unsignedIntegerValue, M, 0.5, NSUnitLength.meters, @"natural");
            line(@"de_DE", options.unsignedIntegerValue, M, 1500, NSUnitMass.grams, @"natural");
        }
        line(@"en_US", 0, M, 24, NSUnitMass.ounces, @"lb/oz");
        line(@"en_US", P, M, 1.5, NSUnitMass.poundsMass, @"lb/oz");
        line(@"de_DE", 0, M, 0, NSUnitLength.meters, @"zero");
        line(@"en_US", N | P, M, 0, NSUnitLength.meters, @"zero natural");
        line(@"en_US", N | P, M, NAN, NSUnitLength.meters, @"NaN natural");
        line(@"ja_JP", 0, M, 30, NSUnitFuelEfficiency.milesPerGallon, @"mpg");
        line(@"en_GB", 0, M, 30, NSUnitFuelEfficiency.milesPerGallon, @"mpg");
        for (NSUnit *unit in @[ NSUnitVolume.imperialTeaspoons, NSUnitVolume.imperialTablespoons,
                                NSUnitVolume.imperialFluidOunces, NSUnitVolume.imperialPints,
                                NSUnitVolume.imperialQuarts, NSUnitVolume.imperialGallons, NSUnitVolume.fluidOunces ])
        {
            line(@"en_GB", P, L, 2, unit, NSStringFromClass([unit class]));
            line(@"en_US", P, L, 2, unit, @"US locale");
            line(@"en_US", 0, L, 2, unit, @"preferred");
        }
        line(@"en_US", P | T, M, 300, NSUnitTemperature.kelvin, @"without unit");
        line(@"en_US", P | T, M, 72, NSUnitTemperature.fahrenheit, @"without unit");
        line(@"de_DE", T, M, 72, NSUnitTemperature.fahrenheit, @"without unit, preferred");

        line(@"en_US", 0, M, 20, NSUnitTemperature.celsius, @"default");
        line(@"en_GB", 0, M, 1, NSUnitLength.kilometers, @"default");
        line(@"en_US", 0, M, INFINITY, NSUnitLength.meters, @"infinity");
        line(@"en_US", N | P, M, INFINITY, NSUnitLength.meters, @"infinity natural");
        for (NSNumber *style in @[ @(NSFormattingUnitStyleShort), @(M), @(L) ])
        {
            NSMeasurementFormatter *u = formatterFor(@"en_US");
            u.unitStyle = style.integerValue;
            printf("stringFromUnit: style=%ld km [%s]\n", (long)u.unitStyle,
                   [u stringFromUnit:NSUnitLength.kilometers].UTF8String);
        }

        NSMeasurementFormatter *original = formatterFor(@"de_DE");
        original.unitOptions = P;
        original.numberFormatter.maximumFractionDigits = 0;
        NSError *error = nil;
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:original requiringSecureCoding:YES error:&error];
        printf("secure archive error [%s]\n", error.description.UTF8String);
        if (data != nil)
        {
            NSMeasurementFormatter *decoded = [NSKeyedUnarchiver unarchivedObjectOfClass:NSMeasurementFormatter.class
                                                                                fromData:data error:&error];
            show(@"secure archive round trip, 1.5 km", decoded, 1.5, NSUnitLength.kilometers);
            printf("decoded maximumFractionDigits [%lu]\n", (unsigned long)decoded.numberFormatter.maximumFractionDigits);
            NSDictionary *plist = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:NULL];
            for (id object in plist[@"$objects"])
            {
                if ([object isKindOfClass:NSDictionary.class])
                {
                    printf("archived keys [%s]\n", [[[object allKeys] sortedArrayUsingSelector:@selector(compare:)]
                                                        componentsJoinedByString:@" "].UTF8String);
                }
            }
        }

        NSMeasurementFormatter *f = formatterFor(@"en_US");
        printf("stringForObjectValue: NSUnit [%s]\n", [f stringForObjectValue:NSUnitLength.meters].UTF8String);

        NSNumberFormatter *percent = [[NSNumberFormatter alloc] init];
        percent.numberStyle = NSNumberFormatterPercentStyle;
        percent.locale = [NSLocale localeWithLocaleIdentifier:@"en_US"];
        f.numberFormatter = percent;
        f.unitOptions = P;
        show(@"caller's percent formatter, 0.5 km", f, 0.5, NSUnitLength.kilometers);
        f.locale = [NSLocale localeWithLocaleIdentifier:@"de_DE"];
        show(@"then locale=de_DE, 0.5 km", f, 0.5, NSUnitLength.kilometers);
        printf("then numberFormatter.locale [%s]\n", f.numberFormatter.locale.localeIdentifier.UTF8String);

        NSMeasurementFormatter *d = formatterFor(@"de_DE");
        d.unitOptions = P;
        show(@"default number formatter, locale=de_DE, 1.5 km", d, 1.5, NSUnitLength.kilometers);
        printf("its numberFormatter.locale [%s]\n", d.numberFormatter.locale.localeIdentifier.UTF8String);
    }
    return 0;
}
