/*
 Copyright (C) 2026 Lubos Dolezel

 Licensed under the MIT license, the same as the rest of this project.
*/
// CFLAGS: -fno-objc-arc -framework AppKit -framework QuartzCore
//
// A layer whose class says YES to +needsDisplayForKey: is redrawn in every frame while that key is
// animated. The presentation copy draws, with the animated value; when the animation is gone the
// layer itself draws once more. The presentation copy has the animated values of @dynamic properties.
// macOS 26.7.3 redraws a layer for the members of a group only when the group has ended.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include <stdio.h>

static int failures;

#define EXPECT(condition)                                                                                              \
    do {                                                                                                               \
        if (!(condition)) {                                                                                            \
            failures++;                                                                                                \
            printf("FAIL line %d: %s\n", __LINE__, #condition);                                                        \
        }                                                                                                              \
    } while (0)

static int draws, copyDraws, between;
static double lastDrawn;
static BOOL lastIsModel;
static double lastScale;

@interface Ring : CALayer
@property (nonatomic) CGFloat progress;
@property (nonatomic) CGFloat quiet;
@property (nonatomic) CGPoint point;
@property (nonatomic) CGRect rect;
@property (nonatomic) CATransform3D turn;
@property (nonatomic) CGColorRef color;
@end

@implementation Ring
@dynamic progress, quiet, point, rect, turn, color;

+ (BOOL) needsDisplayForKey: (NSString *) key {
    return [key isEqualToString: @"progress"] || [super needsDisplayForKey: key];
}

- (void) drawInContext: (CGContextRef) context {
    draws++;
    lastIsModel = self == self.modelLayer;
    copyDraws += !lastIsModel;
    lastDrawn = self.progress;
    lastScale = self.contentsScale;
    between += lastDrawn > 0.01 && lastDrawn < 0.99 && !lastIsModel;
}
@end

// Its string is not in the presentation copy, so this must not go blank.
@interface Counter : CATextLayer
@property (nonatomic) CGFloat progress;
@end

static int counterDraws, counterStrings;

@implementation Counter
@dynamic progress;

+ (BOOL) needsDisplayForKey: (NSString *) key {
    return [key isEqualToString: @"progress"] || [super needsDisplayForKey: key];
}

- (void) drawInContext: (CGContextRef) context {
    counterDraws++;
    counterStrings += [self.string isEqual: @"text"];
    [super drawInContext: context];
}
@end

static void run(double seconds) {
    draws = copyDraws = between = counterDraws = counterStrings = 0;
    [CATransaction flush];
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: seconds]];
}

static CABasicAnimation *animation(NSString *path, id from, id to, double duration) {
    CABasicAnimation *result = [CABasicAnimation animationWithKeyPath: path];
    result.fromValue = from;
    result.toValue = to;
    result.duration = duration;
    return result;
}

// Stands still at a quarter of the way.
static void hold(CALayer *layer, NSString *path, id from, id to) {
    CABasicAnimation *held = animation(path, from, to, 1);
    held.speed = 0;
    held.timeOffset = 0.25;
    [layer addAnimation: held forKey: path];
}

static BOOL near(double a, double b) {
    return fabs(a - b) < 1e-4;
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp finishLaunching];
        NSWindow *window = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 200, 200)
                                                       styleMask: NSWindowStyleMaskBorderless
                                                         backing: NSBackingStoreBuffered
                                                           defer: NO];
        NSView *view = [[[NSView alloc] initWithFrame: NSMakeRect(0, 0, 200, 200)] autorelease];
        CALayer *root = [CALayer layer];
        view.layer = root;
        view.wantsLayer = YES;
        window.contentView = view;
        [window orderFront: nil];

        [CATransaction setDisableActions: YES];
        Ring *ring = [Ring layer];
        ring.frame = CGRectMake(0, 0, 64, 64);
        [root addSublayer: ring];
        ring.progress = 0.5;
        ring.contentsScale = 2;
        run(0.3);
        EXPECT(draws >= 1 && copyDraws == 0 && lastDrawn == 0.5);
        run(0.2);
        EXPECT(draws == 0);


#define SHOW(name) printf("%s: draws %d copy %d between %d last %.3f model %d\n", name, draws, copyDraws, between, lastDrawn, lastIsModel)
        run(1); SHOW("idle");
        for (int k = 0; k < 2; k++) {
            CAAnimationGroup *g = [CAAnimationGroup animation];
            g.animations = @[animation(@"progress", @0, @1, 0.6)];
            g.duration = 0.6;
            [ring addAnimation: g forKey: @"g"]; run(1.5); SHOW("group same length"); run(1); SHOW("after");
            g.duration = 2;
            [ring addAnimation: g forKey: @"g"]; run(0.3); SHOW("group longer, member runs"); run(1); SHOW("group longer, member over"); run(1.5); SHOW("group over"); run(1); SHOW("after");
            CABasicAnimation *late = animation(@"progress", @0, @1, 0.6);
            late.beginTime = CACurrentMediaTime() + 0.6;
            [ring addAnimation: late forKey: @"p"]; run(0.5); SHOW("late, before"); run(1.5); SHOW("late, runs and over"); run(1); SHOW("after");
        }
        ring.rect = CGRectMake(1, 2, 3, 4);
        NSArray *paths = @[@"rect.size.width", @"rect.origin.x", @"rect.size", @"point.x"];
        for (NSString *path in paths) {
            id a = @0, b = @8;
            if ([path isEqual: @"rect.size"]) { a = [NSValue valueWithSize: NSMakeSize(0, 0)]; b = [NSValue valueWithSize: NSMakeSize(8, 8)]; }
            hold(ring, path, a, b); run(0.3);
            Ring *shown = (Ring *) ring.presentationLayer;
            printf("%s: rect %g %g %g %g point %g %g path %g\n", path.UTF8String, shown.rect.origin.x, shown.rect.origin.y, shown.rect.size.width, shown.rect.size.height, shown.point.x, shown.point.y, [path isEqual: @"rect.size"] ? 0 : [[shown valueForKeyPath: path] doubleValue]);
            [ring removeAllAnimations]; run(0.2);
        }
        hold(ring, @"rect", [NSValue valueWithRect: NSMakeRect(0, 0, 0, 0)], [NSValue valueWithRect: NSMakeRect(4, 8, 12, 16)]); run(0.3);
        Ring *shown = (Ring *) ring.presentationLayer;
        printf("whole: rect %g %g %g %g\n", shown.rect.origin.x, shown.rect.origin.y, shown.rect.size.width, shown.rect.size.height);
        [window close];
    }
    printf(failures ? "%d failures\n" : "OK\n", failures);
    return failures != 0;
}
