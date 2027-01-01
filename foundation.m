// When is an unused NSUndoManager deallocated, and how does NSMeasurementFormatter write a temperature in its own
// unit? Public Foundation only. The formatted texts are locale data: a number with a unit.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <unistd.h>

#define COUNT 10

@interface Holder : NSObject
@property (strong) NSUndoManager *manager;
@end
@implementation Holder
@end

static __weak id control[COUNT], plain[COUNT], notByEvent[COUNT], held[COUNT];

static void report(const char *name, __weak id *refs, const char *when) {
    int gone = 0;
    for (int i = 0; i < COUNT; i++)
        @autoreleasepool { if (refs[i] == nil) gone++; }
    printf("CASE undo-%s-%s = nil=%d of %d\n", name, when, gone, COUNT);
}

static void reportAll(const char *when) {
    report("control-object", control, when);
    report("created", plain, when);
    report("groupsbyevent-off", notByEvent, when);
    report("held-then-released", held, when);
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(60);
    for (int i = 0; i < COUNT; i++) {
        @autoreleasepool {
            NSObject *o = [[NSObject alloc] init];
            control[i] = o;
        }
        @autoreleasepool {
            NSUndoManager *u = [[NSUndoManager alloc] init];
            plain[i] = u;
        }
        @autoreleasepool {
            NSUndoManager *u = [[NSUndoManager alloc] init];
            u.groupsByEvent = NO;
            notByEvent[i] = u;
        }
        Holder *holder = [Holder new];
        @autoreleasepool {
            holder.manager = [[NSUndoManager alloc] init];
            held[i] = holder.manager;
        }
        @autoreleasepool { holder = nil; }
    }
    reportAll("before-runloop");
    @autoreleasepool {
        // The timer keeps the run loop from returning at once for lack of sources.
        [NSTimer scheduledTimerWithTimeInterval:0.2 repeats:NO block:^(NSTimer *t) {}];
        [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.5]];
    }
    reportAll("after-runloop");

    @autoreleasepool {
        NSArray *locales = @[@"en_US", @"en_BS", @"en_GB", @"de_DE", @"de_DE@mu=fahrenhe"];
        NSArray *temperatures = @[
            [[NSMeasurement alloc] initWithDoubleValue:72 unit:NSUnitTemperature.fahrenheit],
            [[NSMeasurement alloc] initWithDoubleValue:22 unit:NSUnitTemperature.celsius]];
        const NSFormattingUnitStyle styles[] = {
            NSFormattingUnitStyleShort, NSFormattingUnitStyleMedium, NSFormattingUnitStyleLong };
        const char *styleNames[] = { "short", "medium", "long" };
        for (NSString *identifier in locales)
            for (NSMeasurement *temperature in temperatures)
                for (int s = 0; s < 3; s++) {
                    NSMeasurementFormatter *formatter = [NSMeasurementFormatter new];
                    formatter.locale = [NSLocale localeWithLocaleIdentifier:identifier];
                    formatter.unitOptions = NSMeasurementFormatterUnitOptionsProvidedUnit;
                    formatter.unitStyle = styles[s];
                    formatter.numberFormatter.maximumFractionDigits = 0;
                    NSString *text = [formatter stringFromMeasurement:temperature];
                    printf("CASE format-%s-%d-%s = \"%s\" codepoints=", identifier.UTF8String,
                           (int)temperature.doubleValue, styleNames[s], text ? text.UTF8String : "(nil)");
                    // Tells the kinds of space and degree sign apart.
                    for (NSUInteger i = 0; i < text.length; i++)
                        printf("%s%04X", i ? "," : "", [text characterAtIndex:i]);
                    printf("\n");
                }
    }
    printf("DONE\n");
    return 0;
}
