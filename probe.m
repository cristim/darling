// Defaults, copies and coding of NSUserNotification's properties. Prints no strings: nil or not, same object or not, equal or not to ours, numbers.
#import <Cocoa/Cocoa.h>
#include <stdio.h>
#define S(n, v) printf("NOTE %-46s %d\n", n, (int) (v))
int main(void) { @autoreleasepool {
    NSUserNotification *n = [[NSUserNotification alloc] init];
    S("contentImage nil", n.contentImage == nil); S("placeholder nil", n.responsePlaceholder == nil); S("response nil", n.response == nil);
    S("timeZone nil", n.deliveryTimeZone == nil); S("repeat nil", n.deliveryRepeatInterval == nil); S("identifier nil", n.identifier == nil);
    NSImage *image = [[NSImage alloc] initWithSize: NSMakeSize(4, 4)]; [image lockFocus]; [[NSColor redColor] set]; NSRectFill(NSMakeRect(0, 0, 4, 4)); [image unlockFocus];
    n.contentImage = image; S("image same object", n.contentImage == image); S("image not nil", n.contentImage != nil); S("image width", n.contentImage.size.width);
    n.contentImage = nil; S("image nil again", n.contentImage == nil); n.contentImage = image;
    NSMutableString *m = [NSMutableString stringWithString: @"abc"]; n.responsePlaceholder = m; [m appendString: @"d"]; S("placeholder copied", [n.responsePlaceholder isEqualToString: @"abc"]);
    NSDateComponents *c = [[NSDateComponents alloc] init]; c.minute = 5; n.deliveryRepeatInterval = c; S("repeat same object", n.deliveryRepeatInterval == c); c.minute = 7; S("repeat minute after change", n.deliveryRepeatInterval.minute);
    n.deliveryTimeZone = [NSTimeZone timeZoneWithName: @"UTC"]; S("timeZone kept", [n.deliveryTimeZone isEqual: [NSTimeZone timeZoneWithName: @"UTC"]]);
    for (int i = 1; i <= 2; i++) { NSDateComponents *s = [[NSDateComponents alloc] init]; if (i == 1) s.second = 5; else s.minute = 1;
        @try { n.deliveryRepeatInterval = s; printf("NOTE repeat %d set, second %ld minute %ld\n", i, (long) n.deliveryRepeatInterval.second, (long) n.deliveryRepeatInterval.minute); } @catch (NSException *e) { printf("NOTE repeat %d raises %s\n", i, [[e name] UTF8String]); } }
    n.title = @"t"; n.userInfo = @{@"k": @1}; NSUserNotification *o = [[n copy] autorelease];
    S("copy: image not nil", o.contentImage != nil); S("copy: placeholder", [o.responsePlaceholder isEqualToString: @"abc"]); S("copy: repeat minute", o.deliveryRepeatInterval.minute); S("copy: timeZone", o.deliveryTimeZone != nil); S("copy equal", [o isEqual: n]); S("copy same hash", [o hash] == [n hash]);
    S("two new ones equal", [[[NSUserNotification alloc] init] isEqual: [[NSUserNotification alloc] init]]);
    S("conforms NSCoding", [NSUserNotification conformsToProtocol: @protocol(NSCoding)]); S("responds encodeWithCoder", [n respondsToSelector: @selector(encodeWithCoder:)]);
    @try { n.contentImage = (id) @"no image"; S("string as image taken", n.contentImage != nil); } @catch (NSException *e) { printf("NOTE string as image raises %s\n", [[e name] UTF8String]); }
    printf("END\n");
} return 0; }
