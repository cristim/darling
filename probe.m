// On which thread UNUserNotificationCenter calls its handlers, and whether the main thread may wait for them. Numbers only.
#import <Cocoa/Cocoa.h>
#import <UserNotifications/UserNotifications.h>
#include <stdio.h>
static void run(const char *name, void (^call)(void (^done)(void))) {
    dispatch_semaphore_t s = dispatch_semaphore_create(0); __block int mainThread = -1, qos = -1, inside = 1; __block NSThread *t = nil;
    call(^{ mainThread = [NSThread isMainThread]; qos = (int)qos_class_self(); t = [NSThread currentThread]; dispatch_semaphore_signal(s); });
    inside = mainThread != -1; long r = dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC));
    if (r) [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]];
    printf("%-26s waited ok %d, before return %d, main thread %d, qos 0x%x\n", name, r == 0, inside, mainThread, qos); }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool { [NSApplication sharedApplication]; UNUserNotificationCenter *c = [UNUserNotificationCenter currentNotificationCenter]; printf("center %d bundle %d\n", c != nil, [NSBundle mainBundle].bundleIdentifier != nil);
    run("settings", ^(void (^d)(void)) { [c getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *s) { d(); }]; });
    run("categories", ^(void (^d)(void)) { [c getNotificationCategoriesWithCompletionHandler:^(NSSet *s) { d(); }]; });
    run("pending", ^(void (^d)(void)) { [c getPendingNotificationRequestsWithCompletionHandler:^(NSArray *s) { d(); }]; });
    run("delivered", ^(void (^d)(void)) { [c getDeliveredNotificationsWithCompletionHandler:^(NSArray *s) { d(); }]; });
    UNMutableNotificationContent *n = [UNMutableNotificationContent new]; n.title = @"t"; n.body = @"b";
    run("add", ^(void (^d)(void)) { [c addNotificationRequest:[UNNotificationRequest requestWithIdentifier:@"i" content:n trigger:[UNTimeIntervalNotificationTrigger triggerWithTimeInterval:600 repeats:NO]] withCompletionHandler:^(NSError *e) { printf("add error %d code %ld\n", e != nil, (long)e.code); d(); }]; });
    run("add without content", ^(void (^d)(void)) { [c addNotificationRequest:[UNNotificationRequest requestWithIdentifier:@"j" content:[UNNotificationContent new] trigger:nil] withCompletionHandler:^(NSError *e) { d(); }]; });
    run("badge", ^(void (^d)(void)) { if (@available(macOS 13, *)) [c setBadgeCount:0 withCompletionHandler:^(NSError *e) { d(); }]; });
    run("authorization none", ^(void (^d)(void)) { [c requestAuthorizationWithOptions:0 completionHandler:^(BOOL g, NSError *e) { d(); }]; });
    run("authorization provisional", ^(void (^d)(void)) { [c requestAuthorizationWithOptions:UNAuthorizationOptionProvisional | UNAuthorizationOptionAlert completionHandler:^(BOOL g, NSError *e) { d(); }]; });
    } return 0; }
