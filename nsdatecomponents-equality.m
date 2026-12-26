/*
 * This file is part of Darling.
 *
 * Copyright (C) 2026 Darling developers
 *
 * Darling is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * Darling is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with Darling.  If not, see <http://www.gnu.org/licenses/>.
 */

/*
 * NSDateComponents isEqual: and hash. Expected values were observed on macOS 26.7.3.
 */
#import <Foundation/Foundation.h>

// declared here so the test also builds against headers that predate these properties
@interface NSDateComponents (EqualityTest)
@property NSInteger dayOfYear;
@property (getter=isRepeatedDay) BOOL repeatedDay;
@end

static int failures;
#define CHECK(cond, ...) do { if (cond) printf("PASS "); else { printf("FAIL "); failures++; } printf(__VA_ARGS__); printf("\n"); } while (0)

static NSDateComponents *today(void)
{
	NSDateComponents *c = [[[NSDateComponents alloc] init] autorelease];
	c.year = 2026; c.month = 12; c.day = 26;
	return c;
}

static BOOL same(id a, id b)
{
	return [a isEqual:b] && [b isEqual:a] && [a hash] == [b hash];
}

static BOOL differ(id a, id b)
{
	return ![a isEqual:b] && ![b isEqual:a];
}

int main(void)
{
	@autoreleasepool {
		NSDateComponents *base = today(), *c;
		CHECK(same([[[NSDateComponents alloc] init] autorelease], [[[NSDateComponents alloc] init] autorelease]), "empty components");
		CHECK(same(base, today()), "the same components");
		CHECK(same(base, [[base copy] autorelease]), "a copy");
		CHECK(![base isEqual:@"2026"] && ![base isEqual:nil], "another class and nil");

		NSArray *keys = @[@"era", @"year", @"month", @"day", @"hour", @"minute", @"second", @"nanosecond", @"weekday", @"weekdayOrdinal",
			@"quarter", @"weekOfMonth", @"weekOfYear", @"yearForWeekOfYear", @"dayOfYear", @"leapMonth", @"repeatedDay"];
		for (NSString *key in keys) {
			c = today();
			[c setValue:@1 forKey:key];
			CHECK(differ(base, c) && same(c, [[c copy] autorelease]), "%s", [key UTF8String]);
		}
		c = today();
		c.hour = 0;
		CHECK(differ(base, c), "0 is not unset");
		c.hour = NSDateComponentUndefined;
		CHECK(same(base, c), "set and unset again");

		NSCalendar *gregorian = [[[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian] autorelease];
		NSDateComponents *dated = today();
		dated.calendar = gregorian;
		dated.timeZone = [NSTimeZone timeZoneWithName:@"Europe/Berlin"];
		CHECK(differ(base, dated), "with and without calendar and time zone");
		c = today();
		c.calendar = [[[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian] autorelease];
		CHECK(differ(dated, c), "with and without time zone");
		c.timeZone = [NSTimeZone timeZoneWithName:@"Europe/Berlin"];
		CHECK(same(dated, c), "equal calendars and time zones");
		c.timeZone = [NSTimeZone timeZoneWithName:@"UTC"];
		CHECK(differ(dated, c), "other time zones");
		c.timeZone = dated.timeZone;
		c.calendar = [[[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierBuddhist] autorelease];
		CHECK(differ(dated, c), "other calendars");

		NSData *data = [NSKeyedArchiver archivedDataWithRootObject:dated];
		CHECK(same(dated, [NSKeyedUnarchiver unarchiveObjectWithData:data]), "an archive");
	}
	printf(failures ? "%d FAILED\n" : "ALL PASS\n", failures);
	return failures != 0;
}
