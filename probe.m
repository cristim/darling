// Equality of UNNotificationSettings, one changed value at a time. Numbers only.
#import <Cocoa/Cocoa.h>
#import <UserNotifications/UserNotifications.h>
#include <stdio.h>
@interface Sub : UNNotificationSettings @end
@implementation Sub @end
static id fresh(Class c) { return [[c alloc] init]; }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool { Class k = [UNNotificationSettings class];
    id a = fresh(k), b = fresh(k); printf("A two new: made %d %d equal %d hash equal %d\n", a != nil, b != nil, [a isEqual:b], [a hash] == [b hash]);
    id c = [a copy]; printf("A copy: same object %d equal %d hash equal %d\n", c == a, [a isEqual:c], [a hash] == [c hash]);
    printf("A nil %d string %d plain object %d\n", [a isEqual:nil], [a isEqual:@"x"], [a isEqual:[NSObject new]]);
    id s = fresh([Sub class]); printf("A subclass: base to sub %d sub to base %d hash equal %d\n", [a isEqual:s], [s isEqual:a], [a hash] == [s hash]);
    @try { NSData *d = [NSKeyedArchiver archivedDataWithRootObject:a requiringSecureCoding:YES error:NULL]; id u = [NSKeyedUnarchiver unarchivedObjectOfClass:k fromData:d error:NULL]; printf("A archived: made %d equal %d hash equal %d\n", u != nil, [a isEqual:u], [a hash] == [u hash]); } @catch (NSException *e) { printf("A archive raised\n"); }
    for (NSString *key in @[ @"authorizationStatus", @"soundSetting", @"badgeSetting", @"alertSetting", @"notificationCenterSetting", @"lockScreenSetting", @"carPlaySetting", @"alertStyle", @"showPreviewsSetting", @"criticalAlertSetting", @"providesAppNotificationSettings", @"announcementSetting", @"timeSensitiveSetting", @"scheduledDeliverySetting", @"directMessagesSetting" ]) {
        id x = fresh(k), y = fresh(k); @try { long old = [[x valueForKey:key] longValue], next = old == 1 ? 0 : 1; [x setValue:@(next) forKey:key]; long now = [[x valueForKey:key] longValue]; int e = [x isEqual:y], e2 = [y isEqual:x], h = [x hash] == [y hash]; [y setValue:@(next) forKey:key]; printf("B %-34s %ld -> %ld equal %d %d hash equal %d, both changed: equal %d hash equal %d\n", key.UTF8String, old, now, e, e2, h, [x isEqual:y], [x hash] == [y hash]); }
        @catch (NSException *e) { printf("B %-34s raised\n", key.UTF8String); } }
    } return 0; }
