// NSMeasurementFormatter: which unit each predefined unit is shown in, and the natural scale. Public API only.
//   clang -fobjc-arc -framework Foundation -o probe probe-measurement-matrix.m && ./probe
#import <Foundation/Foundation.h>
#include <objc/runtime.h>

static NSString *text(NSString *locale, NSUInteger options, NSFormattingUnitStyle style, double value, NSUnit *unit)
{
    NSMeasurementFormatter *f = [NSMeasurementFormatter new];
    f.locale = [NSLocale localeWithLocaleIdentifier:locale];
    f.unitOptions = options;
    f.unitStyle = style;
    f.numberFormatter.maximumFractionDigits = 9;
    @try { return [f stringFromMeasurement:[[NSMeasurement alloc] initWithDoubleValue:value unit:unit]]; }
    @catch (NSException *e) { return [@"EXCEPTION " stringByAppendingString:e.name]; }
}

int main(void)
{
    @autoreleasepool
    {
        NSArray *classes = @[ @"NSUnitAcceleration", @"NSUnitAngle", @"NSUnitArea", @"NSUnitConcentrationMass", @"NSUnitDispersion",
            @"NSUnitDuration", @"NSUnitElectricCharge", @"NSUnitElectricCurrent", @"NSUnitElectricPotentialDifference",
            @"NSUnitElectricResistance", @"NSUnitEnergy", @"NSUnitFrequency", @"NSUnitFuelEfficiency", @"NSUnitIlluminance",
            @"NSUnitInformationStorage", @"NSUnitLength", @"NSUnitMass", @"NSUnitPower", @"NSUnitPressure", @"NSUnitSpeed",
            @"NSUnitTemperature", @"NSUnitVolume" ];
        NSArray *locales = @[ @"en_US", @"en_GB", @"de_DE", @"ja_JP" ];
        for (NSString *name in classes)
        {
            unsigned count = 0;
            objc_property_t *list = class_copyPropertyList(object_getClass(NSClassFromString(name)), &count);
            for (unsigned i = 0; i < count; i++)
            {
                NSString *property = @(property_getName(list[i]));
                id unit = nil;
                @try { unit = [NSClassFromString(name) valueForKey:property]; } @catch (NSException *e) { }
                if (![unit isKindOfClass:NSUnit.class]) continue;
                printf("unit %s.%s P=[%s]", name.UTF8String, property.UTF8String, text(@"en_US", 1, 2, 7, unit).UTF8String);
                for (NSString *locale in locales)
                    printf(" %s=[%s]", locale.UTF8String, text(locale, 0, 2, 7, unit).UTF8String);
                printf("\n");
            }
            free(list);
        }
        NSArray *units = @[ NSUnitLength.millimeters, NSUnitLength.centimeters, NSUnitLength.meters, NSUnitLength.kilometers,
            NSUnitLength.inches, NSUnitLength.feet, NSUnitLength.yards, NSUnitLength.miles, NSUnitMass.milligrams, NSUnitMass.grams,
            NSUnitMass.kilograms, NSUnitMass.ounces, NSUnitMass.poundsMass, NSUnitVolume.milliliters, NSUnitVolume.liters,
            NSUnitVolume.cups, NSUnitVolume.gallons, NSUnitArea.squareMeters, NSUnitPower.watts, NSUnitDuration.seconds,
            NSUnitEnergy.joules, NSUnitInformationStorage.bytes, NSUnitFrequency.hertz ];
        for (NSUnit *unit in units)
            for (NSNumber *value in @[ @0.0005, @0.05, @0.5, @1, @20, @999, @1000, @12000, @3000000, @-12000 ])
                for (NSString *locale in @[ @"en_US", @"de_DE" ])
                    printf("natural %s %s %s N=[%s] NP=[%s] default=[%s]\n", locale.UTF8String, value.stringValue.UTF8String,
                           unit.symbol.UTF8String, text(locale, 2, 2, value.doubleValue, unit).UTF8String,
                           text(locale, 3, 2, value.doubleValue, unit).UTF8String,
                           text(locale, 0, 2, value.doubleValue, unit).UTF8String);
        NSMeasurementFormatter *f = [NSMeasurementFormatter new];
        NSMeasurementFormatter *c = [f copy];
        printf("copy shares number formatter: %d\n", c.numberFormatter == f.numberFormatter);
        NSNumberFormatter *n = [NSNumberFormatter new];
        f.numberFormatter = n;
        printf("setter copies number formatter: %d\n", f.numberFormatter != n);
        for (NSString *locale in @[ @"az_AZ", @"de_DE", @"en_US" ])
            for (NSNumber *style in @[ @1, @2, @3 ])
            {
                NSMeasurementFormatter *m = [NSMeasurementFormatter new];
                m.locale = [NSLocale localeWithLocaleIdentifier:locale];
                m.unitOptions = 1;
                m.unitStyle = style.integerValue;
                NSNumberFormatter *marked = [NSNumberFormatter new];
                marked.numberStyle = NSNumberFormatterDecimalStyle;
                marked.positivePrefix = @"~";
                m.numberFormatter = marked;
                printf("marked %s style %s [%s]\n", locale.UTF8String, style.stringValue.UTF8String,
                       [m stringFromMeasurement:[[NSMeasurement alloc] initWithDoubleValue:100 unit:NSUnitFuelEfficiency.litersPer100Kilometers]].UTF8String);
            }
        NSUnit *custom = [[NSUnit alloc] initWithSymbol:@"smoot"];
        NSDimension *length = [[NSUnitLength alloc] initWithSymbol:@"x" converter:[[NSUnitConverterLinear alloc] initWithCoefficient:2]];
        for (NSNumber *options in @[ @0, @1, @2, @3 ])
            printf("custom options %s unit [%s] length [%s]\n", options.stringValue.UTF8String,
                   text(@"en_US", options.unsignedIntegerValue, 2, 3, custom).UTF8String,
                   text(@"en_US", options.unsignedIntegerValue, 2, 3, length).UTF8String);
        printf("DONE\n");
    }
    return 0;
}
