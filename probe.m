// When two notifications are equal and which repeat intervals are taken. No strings printed.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#define S(n, v) printf("NOTE %-46s %d\n", n, (int) (v))
static NSUserNotification *N(NSString *i, NSString *t) { NSUserNotification *n = [[NSUserNotification alloc] init]; n.identifier = i; n.title = t; return n; }
static NSImage *I(NSColor *c) { NSImage *i = [[NSImage alloc] initWithSize: NSMakeSize(4, 4)]; [i lockFocus]; [c set]; NSRectFill(NSMakeRect(0, 0, 4, 4)); [i unlockFocus]; return i; }
#define PAIR(name, code) do { NSUserNotification *a = N(nil, @"t"), *b = N(nil, @"t"); code; S(name, [a isEqual: b]); } while (0)
#define PAIRI(name, code) do { NSUserNotification *a = N(@"i", @"t"), *b = N(@"i", @"t"); code; S(name, [a isEqual: b]); } while (0)
#define REP(label, code) do { NSDateComponents *c = [[NSDateComponents alloc] init]; code; NSUserNotification *n = N(@"i", @"t"); @try { n.deliveryRepeatInterval = c; S("taken: " label, 1); } @catch (NSException *e) { printf("NOTE raises %s: %s\n", [[e name] UTF8String], label); } } while (0)
int main(void) { @autoreleasepool {
    S("same id, other title", [N(@"i", @"t") isEqual: N(@"i", @"u")]); S("other id, same title", [N(@"i", @"t") isEqual: N(@"j", @"t")]); S("id and no id", [N(@"i", @"t") isEqual: N(nil, @"t")]);
    S("no id, other title", [N(nil, @"t") isEqual: N(nil, @"u")]); S("no id, same title", [N(nil, @"t") isEqual: N(nil, @"t")]); S("nil", [N(nil, @"t") isEqual: nil]); S("string", [N(nil, @"t") isEqual: @"t"]);
    PAIR("subtitle", a.subtitle = @"x"); PAIR("text", a.informativeText = @"x"); PAIR("action title", a.actionButtonTitle = @"x"); PAIR("other title", a.otherButtonTitle = @"x"); PAIR("sound", a.soundName = @"x"); PAIR("userInfo", a.userInfo = @{@"a": @1});
    PAIR("date", a.deliveryDate = [NSDate date]); PAIR("has action", a.hasActionButton = NO); PAIR("reply", a.hasReplyButton = YES); PAIR("zone", a.deliveryTimeZone = [NSTimeZone timeZoneWithName: @"UTC"]); PAIR("placeholder", a.responsePlaceholder = @"x"); PAIR("image", a.contentImage = I([NSColor redColor]));
    PAIR("repeat", ({ NSDateComponents *c = [[NSDateComponents alloc] init]; c.minute = 5; a.deliveryRepeatInterval = c; })); PAIR("additional", a.additionalActions = @[[NSUserNotificationAction actionWithIdentifier: @"q" title: @"w"]]);
    PAIRI("same id, subtitle", a.subtitle = @"x"); PAIRI("same id, userInfo", a.userInfo = @{@"a": @1}); PAIRI("same id, date", a.deliveryDate = [NSDate date]); PAIRI("same id, image", a.contentImage = I([NSColor redColor]));
    S("same id, other title: hash", [N(@"i", @"t") hash] == [N(@"i", @"u") hash]);
    REP("empty", ); REP("59 s", c.second = 59); REP("60 s", c.second = 60); REP("61 s", c.second = 61); REP("1 min", c.minute = 1); REP("0 min 60 s", c.minute = 0; c.second = 60); REP("-1 min", c.minute = -1); REP("1 h -59 min", c.hour = 1; c.minute = -59); REP("1 h -60 min", c.hour = 1; c.minute = -60); REP("1 h", c.hour = 1); REP("1 d", c.day = 1); REP("1 month", c.month = 1); REP("weekday 2", c.weekday = 2); REP("week 1", c.weekOfYear = 1); REP("1 min 5 s", c.minute = 1; c.second = 5);
    { NSUserNotification *n = N(@"i", @"t"); n.deliveryRepeatInterval = nil; S("taken: nil", n.deliveryRepeatInterval == nil); }
    NSUserNotificationAction *x = [NSUserNotificationAction actionWithIdentifier: @"q" title: @"w"]; S("actions equal", [x isEqual: [NSUserNotificationAction actionWithIdentifier: @"q" title: @"w"]]); S("actions, other title", [x isEqual: [NSUserNotificationAction actionWithIdentifier: @"q" title: @"v"]]); S("actions, other id", [x isEqual: [NSUserNotificationAction actionWithIdentifier: @"r" title: @"w"]]);
    NSUserNotification *full = N(@"i", @"t"); full.userInfo = @{@"a": @1}; full.contentImage = I([NSColor redColor]); full.responsePlaceholder = @"p"; NSDateComponents *c = [[NSDateComponents alloc] init]; c.minute = 5; full.deliveryRepeatInterval = c;
    @try { NSUserNotification *d = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: full]]; S("coded: title", [d.title isEqualToString: @"t"]); S("coded: userInfo", [d.userInfo isEqual: full.userInfo]); S("coded: image", d.contentImage != nil); S("coded: placeholder", [d.responsePlaceholder isEqualToString: @"p"]); S("coded: repeat", d.deliveryRepeatInterval.minute); S("coded: equal", [d isEqual: full]); } @catch (NSException *e) { printf("NOTE coding raises %s\n", [[e name] UTF8String]); }
    printf("END\n");
} return 0; }
