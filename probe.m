// CFLAGS: -fno-objc-arc -framework Foundation -framework AppKit
//
// The content image, the response placeholder, the time zone and the repeat interval of NSUserNotification,
// and which notifications are equal. All but testDarlingFiles passes on macOS 26.
#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define CHECK(cond) do { if (!(cond)) { failures++; printf("FAIL line %d: %s\n", __LINE__, #cond); } } while (0)

static NSUserNotification *notification(NSString *identifier, NSString *title) {
    NSUserNotification *n = [[[NSUserNotification alloc] init] autorelease];
    n.identifier = identifier;
    n.title = title;
    return n;
}

static NSImage *image(void) {
    NSBitmapImageRep *bitmap = [[[NSBitmapImageRep alloc] initWithBitmapDataPlanes: NULL pixelsWide: 4 pixelsHigh: 6
            bitsPerSample: 8 samplesPerPixel: 4 hasAlpha: YES isPlanar: NO colorSpaceName: NSCalibratedRGBColorSpace
            bytesPerRow: 16 bitsPerPixel: 32] autorelease];
    memset([bitmap bitmapData], 0xff, 16 * 6);
    NSImage *image = [[[NSImage alloc] initWithSize: NSMakeSize(4, 6)] autorelease];
    [image addRepresentation: bitmap];
    return image;
}

static NSDateComponents *interval(NSInteger hours, NSInteger minutes, NSInteger seconds) {
    NSDateComponents *components = [[[NSDateComponents alloc] init] autorelease];
    components.hour = hours;
    components.minute = minutes;
    components.second = seconds;
    return components;
}

static BOOL raisesFor(NSDateComponents *components) {
    @try {
        [notification(nil, nil) setDeliveryRepeatInterval: components];
    } @catch (NSException *exception) {
        return [exception.name isEqualToString: NSInvalidArgumentException];
    }
    return NO;
}

static void testProperties(void) {
    NSUserNotification *n = notification(nil, nil);

    CHECK(n.contentImage == nil && n.responsePlaceholder == nil && n.response == nil);
    CHECK(n.deliveryTimeZone == nil && n.deliveryRepeatInterval == nil);

    NSImage *picture = image();
    n.contentImage = picture;
    CHECK(n.contentImage != nil && n.contentImage != picture);
    CHECK(NSEqualSizes(n.contentImage.size, NSMakeSize(4, 6)));
    BOOL raised = NO;
    @try {
        n.contentImage = (NSImage *) @"not an image";
    } @catch (NSException *exception) {
        raised = [exception.name isEqualToString: NSInvalidArgumentException];
    }
    CHECK(raised && n.contentImage != nil);
    n.contentImage = nil;
    CHECK(n.contentImage == nil);

    NSMutableString *placeholder = [NSMutableString stringWithString: @"abc"];
    n.responsePlaceholder = placeholder;
    [placeholder appendString: @"d"];
    CHECK([n.responsePlaceholder isEqualToString: @"abc"]);
    n.deliveryTimeZone = [NSTimeZone timeZoneWithName: @"UTC"];
    CHECK([n.deliveryTimeZone isEqual: [NSTimeZone timeZoneWithName: @"UTC"]]);

    NSDateComponents *repeat = interval(0, 5, 0);
    n.deliveryRepeatInterval = repeat;
    repeat.minute = 7;
    CHECK(n.deliveryRepeatInterval.minute == 5);
    n.deliveryRepeatInterval = nil;
    CHECK(n.deliveryRepeatInterval == nil);
}

static void testRepeatIntervals(void) {
    NSDateComponents *components = [[[NSDateComponents alloc] init] autorelease];

    CHECK(raisesFor(components));
    components.second = 59;
    CHECK(raisesFor(components));
    components.second = 60;
    CHECK(!raisesFor(components));
    CHECK(raisesFor(interval(0, -1, 0)));
    CHECK(raisesFor(interval(1, -60, 0)));
    CHECK(!raisesFor(interval(1, -59, 0)));
    components = [[[NSDateComponents alloc] init] autorelease];
    components.month = 1;
    CHECK(!raisesFor(components));
    components = [[[NSDateComponents alloc] init] autorelease];
    components.weekday = 2;
    CHECK(!raisesFor(components));
}

static void testEquality(void) {
    CHECK([notification(nil, @"t") isEqual: notification(nil, @"t")]);
    CHECK([notification(nil, @"t") hash] == [notification(nil, @"t") hash]);
    CHECK(![notification(@"i", @"t") isEqual: notification(@"i", @"u")]);
    CHECK(![notification(@"i", @"t") isEqual: notification(@"j", @"t")]);
    CHECK(![notification(@"i", @"t") isEqual: notification(nil, @"t")]);
    CHECK(![notification(@"i", @"t") isEqual: @"t"]);

    NSUserNotification *a = notification(@"i", @"t");
    a.userInfo = [NSDictionary dictionaryWithObject: @"v" forKey: @"k"];
    CHECK(![a isEqual: notification(@"i", @"t")]);
    a.contentImage = image();
    a.responsePlaceholder = @"p";
    a.deliveryTimeZone = [NSTimeZone timeZoneWithName: @"UTC"];
    a.deliveryRepeatInterval = interval(0, 5, 0);
    a.additionalActions = [NSArray arrayWithObject: [NSUserNotificationAction actionWithIdentifier: @"q" title: @"w"]];
    NSUserNotification *b = [[a copy] autorelease];
    CHECK([a isEqual: b] && [a hash] == [b hash]);
    CHECK(b.contentImage != nil && [b.responsePlaceholder isEqualToString: @"p"]);
    CHECK(b.deliveryTimeZone != nil && b.deliveryRepeatInterval.minute == 5);
    b.contentImage = nil; // does not count
    CHECK([a isEqual: b]);
    b.responsePlaceholder = @"other";
    CHECK(![a isEqual: b]);

    NSUserNotification *c = [NSKeyedUnarchiver unarchiveObjectWithData: [NSKeyedArchiver archivedDataWithRootObject: a]];
    CHECK([a isEqual: c]);
    CHECK(c.contentImage != nil && [c.userInfo isEqual: a.userInfo]);
}

// Darling's own part: the image goes to the desktop as a file that lives as long as the notification does.
static NSUInteger imageFiles(void) {
    NSUInteger count = 0;
    for (NSString *name in [[NSFileManager defaultManager] contentsOfDirectoryAtPath: NSTemporaryDirectory() error: NULL])
        if ([name hasPrefix: @"notification-"] && [name hasSuffix: @".png"])
            count++;
    return count;
}

static void testDarlingFiles(void) {
    NSUserNotificationCenter *center = [NSUserNotificationCenter defaultUserNotificationCenter];
    NSUInteger before = imageFiles();

    @autoreleasepool {
        NSUserNotification *n = notification(@"with-image", @"t");
        n.contentImage = image();
        [center deliverNotification: n];
        CHECK(imageFiles() == before + 1);
        CHECK([center.deliveredNotifications count] == 1);
        [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1]];
        // Programs get a copy when the user clicks one, and remove that
        [center removeDeliveredNotification: [[n copy] autorelease]];
        CHECK([center.deliveredNotifications count] == 0);
    }
    CHECK(imageFiles() == before);
}

int main(void) {
    @autoreleasepool {
        testProperties();
        testRepeatIntervals();
        testEquality();
        if (access("/Volumes/SystemRoot", F_OK) == 0 && access("/usr/libexec/usernoted", F_OK) == 0)
            testDarlingFiles();
    }
    puts(failures == 0 ? "PASSED" : "FAILED");
    return failures != 0;
}
