#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>
#import <MapKit/MapKit.h>
#include <stdio.h>
#define T "M"
static const char *Str(id o)
{
    if (o == nil)
        return "nil";
    return [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String];
}

#define STEP(q, ...) \
    do { \
        @try { __VA_ARGS__; } \
        @catch (NSException *x_) { printf("%s: %s: exception = %s: %s\n", T, q, Str([x_ name]), Str([x_ reason])); } \
        @catch (id x_) { printf("%s: %s: exception = %s\n", T, q, Str(x_)); } \
    } while (0)

static void color(const char *q, NSColor *c)
{
    NSColor *s = [c colorUsingColorSpace:[NSColorSpace sRGBColorSpace]];
    if (s == nil) {
        printf("M: %s = %s\n", q, c == nil ? "nil" : "no sRGB form");
        return;
    }
    printf("M: %s = rgba %.4f %.4f %.4f %.4f\n", q, (double)[s redComponent], (double)[s greenComponent],
        (double)[s blueComponent], (double)[s alphaComponent]);
}

static void both(const char *q, MKPinAnnotationView *pin)
{
    printf("M: %s, pinColor = %lu\n", q, (unsigned long)[pin pinColor]);
    char label[128];
    snprintf(label, sizeof label, "%s, pinTintColor", q);
    color(label, [pin pinTintColor]);
}

static void offsets(const char *q, MKAnnotationView *v)
{
    printf("M: %s centerOffset / calloutOffset / frame size = %g,%g / %g,%g / %g,%g\n", q,
        (double)[v centerOffset].x, (double)[v centerOffset].y, (double)[v calloutOffset].x,
        (double)[v calloutOffset].y, (double)[v frame].size.width, (double)[v frame].size.height);
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    STEP("class colors", {
        color("redPinColor", [MKPinAnnotationView redPinColor]);
        color("greenPinColor", [MKPinAnnotationView greenPinColor]);
        color("purplePinColor", [MKPinAnnotationView purplePinColor]);
    });
    __block MKPinAnnotationView *pin = nil;
    STEP("pin", {
        pin = [[MKPinAnnotationView alloc] initWithAnnotation:nil reuseIdentifier:@"pin"];
        both("fresh pin", pin);
    });
    STEP("set green", { [pin setPinColor:MKPinAnnotationColorGreen]; both("after pinColor green", pin); });
    STEP("set purple", { [pin setPinColor:MKPinAnnotationColorPurple]; both("after pinColor purple", pin); });
    STEP("set red", { [pin setPinColor:MKPinAnnotationColorRed]; both("after pinColor red", pin); });
    STEP("tint green", { [pin setPinTintColor:[MKPinAnnotationView greenPinColor]];
        both("after tint greenPinColor", pin); });
    STEP("tint purple", { [pin setPinTintColor:[MKPinAnnotationView purplePinColor]];
        both("after tint purplePinColor", pin); });
    STEP("tint red", { [pin setPinTintColor:[MKPinAnnotationView redPinColor]];
        both("after tint redPinColor", pin); });
    STEP("purple then blue", { [pin setPinColor:MKPinAnnotationColorPurple]; [pin setPinTintColor:[NSColor blueColor]];
        both("after pinColor purple then tint blue", pin); });
    STEP("tint nil", { [pin setPinTintColor:nil]; both("after tint nil", pin); });
    STEP("blue then green", { [pin setPinTintColor:[NSColor blueColor]]; [pin setPinColor:MKPinAnnotationColorGreen];
        both("after tint blue then pinColor green", pin); });
    STEP("pin offsets", offsets("pin", pin));
    STEP("marker offsets", offsets("marker", [[[MKMarkerAnnotationView alloc] initWithAnnotation:nil
        reuseIdentifier:@"marker"] autorelease]));
    STEP("marker with annotation", {
        MKPointAnnotation *a = [[[MKPointAnnotation alloc] init] autorelease];
        offsets("marker with point annotation", [[[MKMarkerAnnotationView alloc] initWithAnnotation:a
            reuseIdentifier:@"marker"] autorelease]);
        offsets("pin with point annotation", [[[MKPinAnnotationView alloc] initWithAnnotation:a
            reuseIdentifier:@"pin"] autorelease]);
    });
    STEP("base offsets", offsets("plain annotation view", [[[MKAnnotationView alloc] initWithAnnotation:nil
        reuseIdentifier:@"base"] autorelease]));
    [pin release];
    [pool drain];
    return 0;
}
