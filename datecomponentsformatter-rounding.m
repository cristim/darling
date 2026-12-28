// maximumUnitCount rounds: the next allowed unit rounds the last shown one up, zero units take no place, and
// dropped units are not shown as zeros. The expected texts are the results of macOS 26 for these inputs.
#import <Foundation/Foundation.h>
#include <stdio.h>

static int failures;
static NSCalendar *calendar;

enum
{
    HMS = NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitSecond,
    DHMS = NSCalendarUnitDay | HMS,
    WDH = NSCalendarUnitWeekOfMonth | NSCalendarUnitDay | NSCalendarUnitHour,
    YMD = NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay,
};

static NSDateComponentsFormatter *formatter(NSUInteger units, NSInteger count)
{
    NSDateComponentsFormatter *f = [[[NSDateComponentsFormatter alloc] init] autorelease];
    f.calendar = calendar;
    f.referenceDate = [NSDate dateWithTimeIntervalSinceReferenceDate:0]; // 1 January 2001
    f.unitsStyle = NSDateComponentsFormatterUnitsStyleAbbreviated;
    f.allowedUnits = units;
    f.maximumUnitCount = count;
    return f;
}

static void check(const char *what, NSDateComponentsFormatter *f, NSTimeInterval interval, NSString *expected)
{
    NSString *text = [f stringFromTimeInterval:interval];
    if (![text isEqualToString:expected])
    {
        printf("FAIL: %s: expected %s, got a different text of %lu characters\n", what, [expected UTF8String],
               (unsigned long)[text length]);
        failures++;
    }
}

int main(void)
{
    @autoreleasepool
    {
        // The CF identifier, as in datecomponentsformatter.m.
        calendar = [[NSCalendar alloc] initWithCalendarIdentifier:(NSString *)kCFGregorianCalendar];
        [calendar setTimeZone:[NSTimeZone timeZoneForSecondsFromGMT:0]];
        [calendar setLocale:[NSLocale localeWithLocaleIdentifier:@"en_US"]];
        const double minute = 60, hour = 3600, day = 86400;

        check("under half", formatter(HMS, 1), 3 * hour + 29 * minute + 59, @"3h");
        check("half", formatter(HMS, 1), 2 * hour + 30 * minute, @"3h");
        check("half of a minute", formatter(HMS, 2), hour + 10 * minute + 30, @"1h 11m");
        check("negative", formatter(HMS, 1), -(3 * hour + 40 * minute), @"-4h");
        check("minutes carry", formatter(HMS, 2), hour + 59 * minute + 40, @"2h");
        check("minutes carry into a new unit", formatter(HMS, 1), 59 * minute + 40, @"1h");
        check("minutes and hours carry", formatter(DHMS, 2), day - 20, @"1d");
        check("no unit to carry into", formatter(HMS, 2), day - 20, @"24h");
        check("days do not carry", formatter(WDH, 1), 6 * day + 13 * hour, @"7d");
        check("a zero unit takes no place", formatter(HMS, 2), hour + 50, @"1h 50s");
        check("a zero unit does not round", formatter(HMS, 1), hour + 50, @"1h");
        check("skips units that are not allowed", formatter(NSCalendarUnitDay | NSCalendarUnitMinute, 1), day + 800 * minute, @"2d");
        check("three days of a week", formatter(WDH, 1), 10 * day + 13 * hour, @"1w");
        check("four days of a week", formatter(WDH, 1), 11 * day, @"2w");
        check("half of February", formatter(YMD, 1), (31 + 14) * day, @"1mo");
        check("more than half of February", formatter(YMD, 1), (31 + 15) * day, @"2mo");
        check("half of April", formatter(YMD, 1), (90 + 15) * day, @"3mo");
        check("half a year", formatter(YMD, 1), (365 + 181) * day, @"1y");
        check("seven months", formatter(YMD, 1), (365 + 212) * day, @"2y");
        check("months do not carry", formatter(YMD, 1), 354 * day, @"12mo");
        check("smaller units that are not allowed", formatter(NSCalendarUnitMinute, 1), 2 * minute + 40, @"2m");
        check("no limit", formatter(HMS, 0), 59.6, @"59s");

        NSDateComponentsFormatter *f = formatter(HMS, 1);
        f.zeroFormattingBehavior = NSDateComponentsFormatterZeroFormattingBehaviorNone;
        check("dropped units are no zeros", f, 5 * minute + 40, @"0h 6m");
        check("nothing to round", f, 2 * hour, @"2h");
        f = formatter(HMS, 2);
        f.unitsStyle = NSDateComponentsFormatterUnitsStylePositional;
        check("positional", f, hour + 10 * minute + 40, @"1:11");
        check("positional without rounding", f, hour + 10 * minute, @"1:10");

        f = formatter(HMS, 1);
        f.collapsesLargestUnit = YES;
        check("rounds instead of collapsing", f, hour + 40 * minute, @"2h");
        check("collapses", f, hour + 5 * minute + 20, @"65m");
        f = formatter(DHMS, 2);
        f.collapsesLargestUnit = YES;
        check("collapses and rounds", f, day + hour + 5 * minute + 40, @"25h 6m");
    }
    printf("%s\n", failures ? "FAILED" : "PASS");
    return failures != 0;
}
