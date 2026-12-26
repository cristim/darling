// Public API and runtime only: a centre whose bundle identifier is nil, and adding a request without permission.
#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>
#import <objc/runtime.h>
@interface UNUserNotificationCenter (S) - (id)initWithBundleIdentifier:(NSString *)b; @property (copy) NSString *bundleIdentifier; @end
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool { unsigned k; objc_property_t *p = class_copyPropertyList([UNUserNotificationCenter class], &k); for (unsigned i = 0; i < k; i++) printf("policy: @property %s %s\n", property_getName(p[i]), property_getAttributes(p[i]));
	UNUserNotificationCenter *c = [[UNUserNotificationCenter alloc] initWithBundleIdentifier:@"org.example.one"]; dispatch_semaphore_t s = dispatch_semaphore_create(0);
	UNMutableNotificationContent *n = [UNMutableNotificationContent new]; n.title = @"t"; UNNotificationRequest *r = [UNNotificationRequest requestWithIdentifier:@"r" content:n trigger:[UNTimeIntervalNotificationTrigger triggerWithTimeInterval:3600 repeats:NO]];
	for (int i = 0; i < 2; i++) { @try { [c addNotificationRequest:r withCompletionHandler:^(NSError *e) { printf("policy: add %d error %s\n", i, e.description.UTF8String); dispatch_semaphore_signal(s); }]; printf("policy: answered %d\n", !dispatch_semaphore_wait(s, dispatch_time(0, 5e9)));
		[c getPendingNotificationRequestsWithCompletionHandler:^(NSArray *a) { printf("policy: pending %d %lu\n", i, (unsigned long)a.count); dispatch_semaphore_signal(s); }]; printf("policy: answered %d\n", !dispatch_semaphore_wait(s, dispatch_time(0, 5e9)));
		c.bundleIdentifier = nil; printf("policy: set nil, now %s\n", c.bundleIdentifier.UTF8String); } @catch (NSException *e) { printf("policy: raised %s %s\n", e.name.UTF8String, e.reason.UTF8String); } }
} }
