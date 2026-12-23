#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <unistd.h>
#define T "P"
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

static void preview(const char *q, NSTextPreview *p)
{
    STEP(q, {
        NSRect f = [p presentationFrame];
        printf("P: %s: presentationFrame = %g,%g,%g,%g\n", q, f.origin.x, f.origin.y, f.size.width, f.size.height);
        NSArray *rects = [p candidateRects];
        printf("P: %s: candidateRects nil, count = %d %lu\n", q, rects == nil, (unsigned long)[rects count]);
        for (NSValue *v in rects) {
            NSRect r = [v rectValue];
            printf("P: %s: candidate rect = %g,%g,%g,%g\n", q, r.origin.x, r.origin.y, r.size.width, r.size.height);
        }
    });
}

static void info(const char *q, NSPDFInfo *i)
{
    printf("P: %s: orientation = %ld\n", q, (long)[i orientation]);
    printf("P: %s: paperSize = %g x %g\n", q, [i paperSize].width, [i paperSize].height);
    printf("P: %s: shared print info orientation, paperSize = %ld, %g x %g\n", q,
        (long)[[NSPrintInfo sharedPrintInfo] orientation], [[NSPrintInfo sharedPrintInfo] paperSize].width,
        [[NSPrintInfo sharedPrintInfo] paperSize].height);
}

static NSSavePanel *shownPanel(void)
{
    if ([[NSApp modalWindow] isKindOfClass:[NSSavePanel class]])
        return (NSSavePanel *)[NSApp modalWindow];
    for (NSWindow *w in [NSApp windows])
        if ([w isKindOfClass:[NSSavePanel class]] && [w isVisible])
            return (NSSavePanel *)w;
    return nil;
}

@interface PRPresser : NSObject
{
@public
    const char *label;
    NSViewController *accessory;
    NSPDFInfo *pdf;
    BOOL pressed;
}
- (void)press;
@end
@implementation PRPresser
- (void)press
{
    STEP(label, {
        NSSavePanel *panel = shownPanel();
        printf("P: %s: a save panel is found = %d\n", label, panel != nil);
        if (panel != nil) {
            printf("P: %s: nameFieldStringValue = %s\n", label, Str([panel nameFieldStringValue]));
            printf("P: %s: panel isExtensionHidden = %d\n", label, [panel isExtensionHidden]);
            printf("P: %s: representedObject is the info, is nil = %d %d\n", label,
                [accessory representedObject] == pdf, [accessory representedObject] == nil);
            printf("P: %s: accessory view window nil, is the panel = %d %d\n", label,
                [[accessory view] window] == nil, [[accessory view] window] == panel);
            pressed = YES;
            printf("P: %s: calling cancel: = now\n", label);
            [panel cancel:nil];
        }
    });
}
@end

static void show(const char *q, BOOL hidden)
{
    STEP(q, {
        NSPDFPanel *panel = [NSPDFPanel panel];
        NSViewController *accessory = [[[NSViewController alloc] init] autorelease];
        [accessory setView:[[[NSView alloc] initWithFrame:NSMakeRect(0, 0, 200, 40)] autorelease]];
        [panel setAccessoryController:accessory];
        [panel setDefaultFileName:@"Report"];
        NSPDFInfo *pdf = [[[NSPDFInfo alloc] init] autorelease];
        [pdf setFileExtensionHidden:hidden];
        PRPresser *presser = [[PRPresser alloc] init];
        presser->label = q;
        presser->accessory = accessory;
        presser->pdf = pdf;
        [presser performSelector:@selector(press) withObject:nil afterDelay:2.0
            inModes:[NSArray arrayWithObjects:NSModalPanelRunLoopMode, NSDefaultRunLoopMode, nil]];
        __block int calls = 0;
        printf("P: %s: calling beginSheetWithPDFInfo = now\n", q);
        [panel beginSheetWithPDFInfo:pdf modalForWindow:nil completionHandler:^(NSInteger response) {
            calls++;
            printf("P: %s: handler response = %ld\n", q, (long)response);
        }];
        printf("P: %s: beginSheetWithPDFInfo returned, handler calls = %d\n", q, calls);
        NSDate *limit = [NSDate dateWithTimeIntervalSinceNow:8];
        while (calls == 0 && [limit timeIntervalSinceNow] > 0) {
            NSEvent *event = [NSApp nextEventMatchingMask:NSEventMaskAny
                untilDate:[NSDate dateWithTimeIntervalSinceNow:0.05] inMode:NSDefaultRunLoopMode dequeue:YES];
            if (event != nil)
                [NSApp sendEvent:event];
        }
        printf("P: %s: handler calls after wait, info URL = %d %s\n", q, calls, Str([pdf URL]));
    });
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    alarm(40);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    STEP("preview", {
        CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
        CGContextRef context = CGBitmapContextCreate(NULL, 4, 3, 8, 16, space,
            (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        CGImageRef image = CGBitmapContextCreateImage(context);
        CGContextRelease(context);
        CGColorSpaceRelease(space);
        NSMutableArray *rects = [NSMutableArray arrayWithObject:[NSValue valueWithRect:NSMakeRect(1, 2, 2, 3)]];
        NSTextPreview *with = [[[NSTextPreview alloc] initWithSnapshotImage:image
            presentationFrame:NSMakeRect(5, 6, 4, 3) candidateRects:rects] autorelease];
        NSTextPreview *empty = [[[NSTextPreview alloc] initWithSnapshotImage:image
            presentationFrame:NSMakeRect(5, 6, 4, 3) candidateRects:[NSArray array]] autorelease];
        NSTextPreview *without = [[[NSTextPreview alloc] initWithSnapshotImage:image
            presentationFrame:NSMakeRect(5, 6, 4, 3)] autorelease];
        preview("with rects", with);
        preview("with empty array", empty);
        preview("without argument", without);
        [rects addObject:[NSValue valueWithRect:NSMakeRect(7, 8, 9, 10)]];
        preview("with rects, after adding to caller array", with);
        [rects removeAllObjects];
        preview("with rects, after emptying caller array", with);
        CGImageRelease(image);
    });

    STEP("application", [NSApplication sharedApplication]);
    STEP("pdf info landscape", {
        [[NSPrintInfo sharedPrintInfo] setOrientation:NSPaperOrientationLandscape];
        info("made with shared info landscape", [[[NSPDFInfo alloc] init] autorelease]);
    });
    STEP("pdf info portrait", {
        [[NSPrintInfo sharedPrintInfo] setOrientation:NSPaperOrientationPortrait];
        info("made with shared info portrait", [[[NSPDFInfo alloc] init] autorelease]);
    });

    show("panel, extension hidden", YES);
    show("panel, extension shown", NO);
    [pool drain];
    return 0;
}
