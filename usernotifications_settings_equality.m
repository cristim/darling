// CFLAGS: -framework Foundation -framework UserNotifications
// UNNotificationSettings: -isEqual: and -hash follow the values, except showPreviewsSetting. Observed on macOS 26.7.3.
#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>
#include <stdio.h>

static int failures;

static void expect(BOOL ok, const char *what)
{
	printf("%s %s\n", ok ? "ok  " : "FAIL", what);
	failures += !ok;
}

int main(void)
{
	@autoreleasepool {
		Class settings = [UNNotificationSettings class];
		id a = [[settings alloc] init], b = [[settings alloc] init];
		expect(a && [a isEqual:b] && [a hash] == [b hash], "two new objects");
		expect([a isEqual:[a copy]] && [a hash] == [[a copy] hash], "a copy");
		expect(![a isEqual:nil] && ![a isEqual:@"x"], "nil and another class");
		NSArray *keys = @[ @"authorizationStatus", @"soundSetting", @"badgeSetting", @"alertSetting",
			@"notificationCenterSetting", @"lockScreenSetting", @"carPlaySetting", @"alertStyle",
			@"showPreviewsSetting", @"criticalAlertSetting", @"providesAppNotificationSettings",
			@"announcementSetting", @"timeSensitiveSetting", @"scheduledDeliverySetting",
			@"directMessagesSetting" ];
		for (NSString *key in keys) {
			id x = [[settings alloc] init], y = [[settings alloc] init];
			NSNumber *other = @([[x valueForKey:key] integerValue] == 1 ? 0 : 1);
			BOOL ignored = [key isEqualToString:@"showPreviewsSetting"];
			[x setValue:other forKey:key];
			expect([[x valueForKey:key] isEqual:other] && [x isEqual:y] == ignored && [y isEqual:x] == ignored,
				[[key stringByAppendingString:@" changed in one"] UTF8String]);
			[y setValue:other forKey:key];
			expect([x isEqual:y] && [x hash] == [y hash],
				[[key stringByAppendingString:@" changed in both"] UTF8String]);
		}
	}
	printf("%s, %d failures\n", failures ? "FAIL" : "PASS", failures);
	return failures != 0;
}
