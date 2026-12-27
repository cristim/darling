#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>
#include <stdio.h>
int main(void) { @autoreleasepool { UNUserNotificationCenter *c = [UNUserNotificationCenter currentNotificationCenter];
    for (int k = 0; k < 2; k++) { __block int calls = 0, onMain = -1, has = -1, domain = -1; __block long code = 0;
        [c setBadgeCount:3 withCompletionHandler:^(NSError *e) { onMain = [NSThread isMainThread]; has = e != nil; code = e.code; domain = [e.domain isEqualToString:UNErrorDomain]; calls++; }];
        [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:2]]; printf("badge calls %d main %d error %d code %ld in UNErrorDomain %d\n", calls, onMain, has, code, domain);
        if (!k) { dispatch_semaphore_t s = dispatch_semaphore_create(0); [c requestAuthorizationWithOptions:UNAuthorizationOptionProvisional | UNAuthorizationOptionBadge completionHandler:^(BOOL g, NSError *e) { printf("granted %d\n", g); dispatch_semaphore_signal(s); }]; dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)); } }
    } return 0; }
