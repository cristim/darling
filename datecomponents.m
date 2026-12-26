#import <Foundation/Foundation.h>
#include <stdio.h>
#define SAY(what, a, b) printf("MEASURED %s: equal %d %d, same hash %d\n", what, (int)[a isEqual:b], (int)[b isEqual:a], [a hash] == [b hash])
static NSDateComponents *make(void (^change)(NSDateComponents *c))
{
	NSDateComponents *c = [NSDateComponents new];
	c.year = 2026; c.month = 12; c.day = 26;
	if (change) change(c);
	return c;
}
int main(void)
{
	@autoreleasepool {
		NSDateComponents *base = make(nil);
		SAY("empty", [NSDateComponents new], [NSDateComponents new]); SAY("twin", base, make(nil)); SAY("copy", base, [base copy]);
		SAY("coded", base, [NSKeyedUnarchiver unarchivedObjectOfClass:[NSDateComponents class] fromData:[NSKeyedArchiver archivedDataWithRootObject:base requiringSecureCoding:YES error:NULL] error:NULL]);
		for (NSString *key in @[@"era", @"year", @"month", @"day", @"hour", @"minute", @"second", @"nanosecond", @"weekday", @"weekdayOrdinal", @"quarter", @"weekOfMonth", @"weekOfYear", @"yearForWeekOfYear", @"dayOfYear", @"leapMonth"]) {
			@try { SAY(key.UTF8String, base, make(^(NSDateComponents *c) { [c setValue:@1 forKey:key]; })); } @catch (NSException *e) { printf("MEASURED %s raised %s\n", key.UTF8String, e.name.UTF8String); }
		}
		SAY("hour 0", base, make(^(NSDateComponents *c) { c.hour = 0; }));
		SAY("undefined set", base, make(^(NSDateComponents *c) { c.hour = 3; c.hour = NSDateComponentUndefined; }));
		SAY("leap month set to NO", base, make(^(NSDateComponents *c) { c.leapMonth = NO; }));
		NSCalendar *g = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian], *g2 = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian], *b = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierBuddhist];
		NSTimeZone *utc = [NSTimeZone timeZoneWithName:@"UTC"], *berlin = [NSTimeZone timeZoneWithName:@"Europe/Berlin"];
		SAY("calendar or none", base, make(^(NSDateComponents *c) { c.calendar = g; }));
		SAY("equal calendars", make(^(NSDateComponents *c) { c.calendar = g; }), make(^(NSDateComponents *c) { c.calendar = g2; }));
		SAY("other calendars", make(^(NSDateComponents *c) { c.calendar = g; }), make(^(NSDateComponents *c) { c.calendar = b; }));
		SAY("time zone or none", base, make(^(NSDateComponents *c) { c.timeZone = utc; }));
		SAY("equal time zones", make(^(NSDateComponents *c) { c.timeZone = berlin; }), make(^(NSDateComponents *c) { c.timeZone = [NSTimeZone timeZoneWithName:@"Europe/Berlin"]; }));
		SAY("other time zones", make(^(NSDateComponents *c) { c.timeZone = utc; }), make(^(NSDateComponents *c) { c.timeZone = berlin; }));
		printf("MEASURED other class %d, nil %d\n", (int)[base isEqual:@"x"], (int)[base isEqual:nil]);
	}
	return 0;
}
