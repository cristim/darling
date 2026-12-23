// What -setValue:forKey: does with an NSValue whose size differs from the struct the key takes.
// Public API only. Build: clang -fno-objc-arc -framework Foundation probe-kvc-struct-size.m -o probe && ./probe
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

typedef struct { double a, b, c; } Triple;
typedef struct { double v[8]; } Big;

@interface Box : NSObject {
@public
    Triple triple, bareTriple;
    CGPoint point, barePoint;
    unsigned char guard[64];
}
@property (nonatomic) Triple triple;
@property (nonatomic) CGPoint point;
@end
@implementation Box
@synthesize triple, point;
@end

static void dump(const char *label, const void *bytes, size_t length)
{
    printf("  %s:", label);
    for (size_t i = 0; i < length; i++) printf(" %02x", ((const unsigned char *)bytes)[i]);
    printf("\n");
}

int main(void)
{
    static unsigned char pattern[sizeof(Big)];
    for (size_t i = 0; i < sizeof(pattern); i++) pattern[i] = (unsigned char)(i + 1);
    int one = 7;
    NSDictionary *values = @{
        @"longer": [NSValue valueWithBytes:pattern objCType:@encode(Big)],
        @"shorter": [NSValue valueWithBytes:&one objCType:@encode(int)],
        @"number": [NSNumber numberWithDouble:1.5],
    };
    for (NSString *key in @[@"triple", @"bareTriple", @"point", @"barePoint"])
        for (NSString *name in values) {
            fflush(stdout);
            pid_t child = fork();
            if (child == 0) {
                Box *box = [[Box alloc] init];
                memset(&box->triple, 0xaa, (char *)(box->guard + sizeof(box->guard)) - (char *)&box->triple);
                printf("%s %s\n", key.UTF8String, name.UTF8String);
                @try {
                    [box setValue:values[name] forKey:key];
                    printf("  no exception\n");
                } @catch (NSException *e) {
                    printf("  %s: %s\n", e.name.UTF8String, e.reason.UTF8String);
                }
                dump("object", &box->triple, (char *)(box->guard + sizeof(box->guard)) - (char *)&box->triple);
                fflush(stdout);
                _exit(0);
            }
            int status = 0;
            waitpid(child, &status, 0);
            if (!WIFEXITED(status)) printf("  %s %s: child died, status %d\n", key.UTF8String, name.UTF8String, status);
        }
    NSValue *longer = values[@"longer"];
    for (NSString *getter in @[@"rangeValue", @"rectValue", @"sizeValue", @"pointValue",
                              @"edgeInsetsValue", @"pointerValue", @"nonretainedObjectValue"]) {
        fflush(stdout);
        pid_t child = fork();
        if (child == 0) {
            printf("-%s of a longer value\n", getter.UTF8String);
            @try {
                if ([getter isEqual:@"rangeValue"]) { NSRange r = longer.rangeValue; dump("got", &r, sizeof(r)); }
                if ([getter isEqual:@"rectValue"]) { NSRect r = longer.rectValue; dump("got", &r, sizeof(r)); }
                if ([getter isEqual:@"sizeValue"]) { NSSize r = longer.sizeValue; dump("got", &r, sizeof(r)); }
                if ([getter isEqual:@"pointValue"]) { NSPoint r = longer.pointValue; dump("got", &r, sizeof(r)); }
                if ([getter isEqual:@"edgeInsetsValue"]) { NSEdgeInsets r = longer.edgeInsetsValue; dump("got", &r, sizeof(r)); }
                if ([getter isEqual:@"pointerValue"]) { void *r = longer.pointerValue; dump("got", &r, sizeof(r)); }
                if ([getter isEqual:@"nonretainedObjectValue"]) { void *r = longer.nonretainedObjectValue; dump("got", &r, sizeof(r)); }
            } @catch (NSException *e) {
                printf("  %s: %s\n", e.name.UTF8String, e.reason.UTF8String);
            }
            fflush(stdout);
            _exit(0);
        }
        int status = 0;
        waitpid(child, &status, 0);
        if (!WIFEXITED(status)) printf("  -%s: child died, status %d\n", getter.UTF8String, status);
    }
    printf("done\n");
    return 0;
}
