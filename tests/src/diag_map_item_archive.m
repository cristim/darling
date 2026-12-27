// CFLAGS: -framework Foundation -framework CoreLocation -framework MapKit
#import <Foundation/Foundation.h>
#import <MapKit/MapKit.h>
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    @autoreleasepool {
        NSTimeZone *paris = [NSTimeZone timeZoneWithName:@"Europe/Paris"], *fixed = [NSTimeZone timeZoneForSecondsFromGMT:3600];
        printf("Europe/Paris nil=%d, fixed nil=%d, known names %lu\n", paris == nil, fixed == nil, (unsigned long)[[NSTimeZone knownTimeZoneNames] count]);
        printf("zoneinfo dir %d, Paris file %d\n", access("/usr/share/zoneinfo", R_OK), access("/usr/share/zoneinfo/Europe/Paris", R_OK));
        NSURL *url = [NSURL URLWithString:@"https://example.com/"];
        for (id object in @[url, fixed, paris ?: fixed]) {
            NSError *error = nil;
            NSData *data = [NSKeyedArchiver archivedDataWithRootObject:object requiringSecureCoding:YES error:&error];
            id back = [NSKeyedUnarchiver unarchivedObjectOfClass:[object isKindOfClass:[NSURL class]] ? [NSURL class] : [NSTimeZone class] fromData:data error:&error];
            printf("alone %s: data %lu, back nil=%d, equal %d, error %ld\n", object_getClassName(object), (unsigned long)[data length], back == nil, [back isEqual:object], (long)[error code]);
        }
        MKMapItem *item = [[[MKMapItem alloc] init] autorelease];
        item.url = url;
        item.timeZone = fixed;
        MKMapItem *back = [NSKeyedUnarchiver unarchivedObjectOfClass:[MKMapItem class] fromData:[NSKeyedArchiver archivedDataWithRootObject:item requiringSecureCoding:YES error:NULL] error:NULL];
        printf("item: back nil=%d, url %d, zone %d\n", back == nil, [back.url isEqual:url], [back.timeZone isEqual:fixed]);
    }
    puts("PASS");
    return 0;
}
