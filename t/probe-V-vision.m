#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreMedia/CoreMedia.h>
#import <Vision/Vision.h>
#include <stdio.h>
#define T "V"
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
static const char *Err(NSError *e)
{
    if (e == nil)
        return "nil";
    return [[NSString stringWithFormat:@"%@ %ld", [e domain], (long)[e code]] UTF8String];
}

static const char *IndexList(NSIndexSet *set)
{
    if (set == nil)
        return "nil";
    NSMutableString *s = [NSMutableString stringWithFormat:@"count %lu:", (unsigned long)[set count]];
    for (NSUInteger i = [set firstIndex]; i != NSNotFound; i = [set indexGreaterThanIndex:i])
        [s appendFormat:@" %lu", (unsigned long)i];
    return [s UTF8String];
}

static void revisions(Class c, const char *name)
{
    STEP(name, printf("V: %s currentRevision = %lu\n", name, (unsigned long)[c currentRevision]));
    STEP(name, printf("V: %s defaultRevision = %lu\n", name, (unsigned long)[c defaultRevision]));
    STEP(name, printf("V: %s supportedRevisions = %s\n", name, IndexList([c supportedRevisions])));
    STEP(name, {
        VNRequest *r = [[[c alloc] init] autorelease];
        printf("V: %s instance revision = %lu\n", name, (unsigned long)[r revision]);
    });
}

static void observation(const char *q, VNObservation *o)
{
    if (o == nil) {
        printf("V: %s = nil\n", q);
        return;
    }
    STEP(q, printf("V: %s = %s\n", q, Str(o)));
    STEP(q, printf("V: %s uuid = %s\n", q, Str([o uuid])));
    STEP(q, printf("V: %s confidence = %.6f\n", q, (double)[o confidence]));
    STEP(q, printf("V: %s requestRevision = %lu\n", q, (unsigned long)[o requestRevision]));
    STEP(q, {
        CMTimeRange r = [o timeRange];
        printf("V: %s timeRange start value/scale/flags/epoch = %lld/%d/%u/%lld\n", q, (long long)r.start.value,
            (int)r.start.timescale, (unsigned)r.start.flags, (long long)r.start.epoch);
        printf("V: %s timeRange duration value/scale/flags/epoch = %lld/%d/%u/%lld\n", q,
            (long long)r.duration.value, (int)r.duration.timescale, (unsigned)r.duration.flags,
            (long long)r.duration.epoch);
    });
}

static void roundTrip(VNObservation *o, Class c, const char *name)
{
    STEP(name, {
        VNObservation *copy = [[o copy] autorelease];
        printf("V: %s copy is same pointer = %d, same uuid = %d\n", name, copy == o, [[copy uuid] isEqual:[o uuid]]);
        char label[96];
        snprintf(label, sizeof label, "copy of %s", name);
        observation(label, copy);
    });
    STEP(name, {
        NSError *error = nil;
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:&error];
        printf("V: %s archive length / error = %lu / %s\n", name, (unsigned long)[data length], Err(error));
        if (data != nil) {
            error = nil;
            VNObservation *d = [NSKeyedUnarchiver unarchivedObjectOfClass:c fromData:data error:&error];
            printf("V: %s decode error = %s\n", name, Err(error));
            if (error != nil)
                printf("V: %s decode error reason = %s\n", name,
                    Str([[error userInfo] objectForKey:NSDebugDescriptionErrorKey]));
            char label[96];
            snprintf(label, sizeof label, "decoded %s", name);
            observation(label, d);
        }
    });
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    revisions([VNImageBasedRequest class], "VNImageBasedRequest");
    revisions([VNDetectRectanglesRequest class], "VNDetectRectanglesRequest");
    STEP("bare", {
        VNObservation *o = [[[VNObservation alloc] init] autorelease];
        observation("bare", o);
        roundTrip(o, [VNObservation class], "bare");
    });
    STEP("detected", {
        VNDetectedObjectObservation *o =
            [VNDetectedObjectObservation observationWithBoundingBox:CGRectMake(0.25, 0.25, 0.5, 0.5)];
        observation("boundingBox observation", o);
        roundTrip(o, [VNDetectedObjectObservation class], "boundingBox observation");
    });
    [pool drain];
    return 0;
}
