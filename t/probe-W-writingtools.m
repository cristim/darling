#import <AppKit/AppKit.h>
#include <stdio.h>
#define T "W"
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

static int deallocated;

@interface PRIndicator : NSTextInsertionIndicator
@end
@implementation PRIndicator
- (void)dealloc
{
    deallocated++;
    [super dealloc];
}
@end

static void context(NSString *text, NSUInteger location, NSUInteger length)
{
    STEP("context", {
        NSAttributedString *a = [[[NSAttributedString alloc] initWithString:text] autorelease];
        NSWritingToolsCoordinatorContext *c = [[[NSWritingToolsCoordinatorContext alloc] initWithAttributedString:a
            range:NSMakeRange(location, length)] autorelease];
        NSRange r = [c range];
        NSRange s = [c resolvedRange];
        printf("W: text length %lu given %lu,%lu: range = %lu,%lu\n", (unsigned long)[text length],
            (unsigned long)location, (unsigned long)length, (unsigned long)r.location, (unsigned long)r.length);
        printf("W: text length %lu given %lu,%lu: resolvedRange = %lu,%lu (location is NSNotFound %d)\n",
            (unsigned long)[text length], (unsigned long)location, (unsigned long)length,
            (unsigned long)s.location, (unsigned long)s.length, s.location == NSNotFound);
    });
}

static void show(const char *q, NSTextInsertionIndicator *i)
{
    STEP(q, printf("W: indicator %s: displayMode = %ld\n", q, (long)[i displayMode]));
    STEP(q, printf("W: indicator %s: automaticModeOptions = %ld\n", q, (long)[i automaticModeOptions]));
    STEP(q, printf("W: indicator %s: color = %s\n", q, Str([i color])));
}

static void spin(void)
{
    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.5]];
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    context(@"one two three", 4, 3);
    context(@"one two three", 5, 1);
    context(@"one two three", 4, 0);
    context(@"First sentence here. Second one follows.\nNext paragraph.", 6, 4);

    STEP("application", [NSApplication sharedApplication]);
    STEP("unattached dealloc", {
        NSAutoreleasePool *inner = [[NSAutoreleasePool alloc] init];
        PRIndicator *i = [[PRIndicator alloc] initWithFrame:NSMakeRect(0, 0, 2, 20)];
        show("fresh", i);
        [i release];
        [inner drain];
        spin();
        printf("W: indicator never in a window, deallocated after release = %d\n", deallocated);
    });
    STEP("window", {
        deallocated = 0;
        NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 300, 200)
            styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
        NSAutoreleasePool *inner = [[NSAutoreleasePool alloc] init];
        PRIndicator *i = [[PRIndicator alloc] initWithFrame:NSMakeRect(10, 10, 2, 20)];
        [[window contentView] addSubview:i];
        show("in window", i);
        [window makeKeyAndOrderFront:nil];
        spin();
        show("in ordered window", i);
        STEP("nil color", [i setColor:nil]);
        show("after nil color", i);
        printf("W: before removeFromSuperview = now\n");
        [i removeFromSuperview];
        [i release];
        [inner drain];
        printf("W: deallocated right after pool drain = %d\n", deallocated);
        for (int k = 0; k < 6 && deallocated == 0; k++) {
            NSAutoreleasePool *turn = [[NSAutoreleasePool alloc] init];
            spin();
            [turn drain];
        }
        printf("W: deallocated after up to 3 s of run loop = %d\n", deallocated);
        [window orderOut:nil];
    });
    [pool drain];
    return 0;
}
