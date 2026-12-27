// CFLAGS: -framework Foundation -framework UserNotifications
// UNUserNotificationCenter calls its completion handlers on a background thread, and the main thread may wait for them.
// Observed on macOS 26.7.3, where the program must be in an application bundle.
#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>
#include <stdio.h>

static int failures;

static void waitFor(const char *what, void (^start)(void (^done)(void)))
{
	dispatch_semaphore_t finished = dispatch_semaphore_create(0);
	__block BOOL onMain = YES;
	start(^{
		onMain = [NSThread isMainThread];
		dispatch_semaphore_signal(finished);
	});
	BOOL came = dispatch_semaphore_wait(finished, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)) == 0;
	BOOL ok = came && !onMain;
	printf("%s %s: %s\n", ok ? "ok  " : "FAIL", what, !came ? "no call within 5 s" : onMain ? "main thread" : "background");
	failures += !ok;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		UNUserNotificationCenter *center = [UNUserNotificationCenter currentNotificationCenter];
		waitFor("settings", ^(void (^done)(void)) {
			[center getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *settings) { done(); }];
		});
		waitFor("categories", ^(void (^done)(void)) {
			[center getNotificationCategoriesWithCompletionHandler:^(NSSet *categories) { done(); }];
		});
		waitFor("authorization", ^(void (^done)(void)) {
			[center requestAuthorizationWithOptions:UNAuthorizationOptionProvisional
				completionHandler:^(BOOL granted, NSError *error) { done(); }];
		});
		waitFor("add", ^(void (^done)(void)) {
			UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
			content.title = @"title";
			UNNotificationTrigger *later = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:600 repeats:NO];
			[center addNotificationRequest:[UNNotificationRequest requestWithIdentifier:@"one" content:content trigger:later]
				withCompletionHandler:^(NSError *error) { done(); }];
		});
		waitFor("pending", ^(void (^done)(void)) {
			[center getPendingNotificationRequestsWithCompletionHandler:^(NSArray *requests) { done(); }];
		});
		waitFor("delivered", ^(void (^done)(void)) {
			[center getDeliveredNotificationsWithCompletionHandler:^(NSArray *notifications) { done(); }];
		});
		waitFor("badge", ^(void (^done)(void)) {
			[center setBadgeCount:0 withCompletionHandler:^(NSError *error) { done(); }];
		});
		[center removeAllPendingNotificationRequests];
	}
	printf("%s, %d failures\n", failures ? "FAIL" : "PASS", failures);
	return failures != 0;
}
