// NSMeasurementFormatter's natural scale: the values at which the shown unit changes. Public API only.
#import <Foundation/Foundation.h>
#include <math.h>
#include <objc/runtime.h>

static NSMeasurementFormatter *formatter;

static NSString *shownUnit(double value, NSUnit *unit)
{
    NSString *text = [formatter stringFromMeasurement:[[NSMeasurement alloc] initWithDoubleValue:value unit:unit]];
    // the unit's own digits are superscripts, so ASCII digits are the number's
    NSCharacterSet *number = [NSCharacterSet characterSetWithCharactersInString:@"0123456789.,-+\u221e \u00a0\u202f"];
    return [text stringByTrimmingCharactersInSet:number] ?: @"nil";
}

static void ladder(NSString *locale, NSUInteger options, NSString *name, NSUnit *unit)
{
    formatter = [NSMeasurementFormatter new];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:locale];
    formatter.unitOptions = options;
    NSMutableString *out = [NSMutableString string];
    double previous = 1e-15;
    NSString *last = shownUnit(previous, unit);
    [out appendString:last];
    for (int e = -59; e <= 60; e++)
    {
        double value = pow(10, e / 4.0);
        NSString *now = shownUnit(value, unit);
        if (![now isEqual:last])
        {
            double lo = previous, hi = value;
            for (int i = 0; i < 60; i++)
            {
                double mid = (lo + hi) / 2;
                if ([shownUnit(mid, unit) isEqual:last]) lo = mid; else hi = mid;
            }
            [out appendFormat:@" <%.12g %@> %@", hi, unit.symbol, @"", shownUnit(hi, unit)];
            if (![shownUnit(hi, unit) isEqual:now]) [out appendFormat:@" (..%@ at %g)", now, value];
        }
        last = now;
        previous = value;
    }
    printf("ladder %s options=%lu %s: %s | zero=%s negative=%s\n", locale.UTF8String, (unsigned long)options, name.UTF8String,
           out.UTF8String, shownUnit(0, unit).UTF8String, shownUnit(-5, unit).UTF8String);
}

int main(void)
{
    @autoreleasepool
    {
        for (NSString *name in @[ @"NSUnitAcceleration", @"NSUnitAngle", @"NSUnitArea", @"NSUnitConcentrationMass", @"NSUnitDispersion",
            @"NSUnitDuration", @"NSUnitElectricCharge", @"NSUnitElectricCurrent", @"NSUnitElectricPotentialDifference",
            @"NSUnitElectricResistance", @"NSUnitEnergy", @"NSUnitFrequency", @"NSUnitFuelEfficiency", @"NSUnitIlluminance",
            @"NSUnitInformationStorage", @"NSUnitLength", @"NSUnitMass", @"NSUnitPower", @"NSUnitPressure", @"NSUnitSpeed",
            @"NSUnitTemperature", @"NSUnitVolume" ])
        {
            NSDimension *base = [NSClassFromString(name) performSelector:@selector(baseUnit)];
            for (NSString *locale in @[ @"en_US", @"en_GB", @"de_DE", @"en_CA" ])
                ladder(locale, 2, [name stringByAppendingString:@" base unit"], base);
            unsigned count = 0;
            objc_property_t *list = class_copyPropertyList(object_getClass(NSClassFromString(name)), &count);
            for (unsigned i = 0; i < count; i++)
            {
                NSString *property = @(property_getName(list[i]));
                id unit = [NSClassFromString(name) valueForKey:property];
                if ([unit isKindOfClass:NSUnit.class])
                    ladder(@"en_US", 3, [NSString stringWithFormat:@"%@.%@", name, property], unit);
            }
            free(list);
        }
        printf("DONE\n");
    }
    return 0;
}
