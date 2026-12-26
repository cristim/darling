// Which of -setNeedsDisplay and -setNeedsDisplayInRect: calls the other, seen from a subclass. Public API only.
#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
static int plain, inrect; static CGRect last;
#define RECT_ONLY(N, S) @interface N : S @end @implementation N \
- (void)setNeedsDisplayInRect:(CGRect)r { inrect++; last = r; [super setNeedsDisplayInRect:r]; } @end
#define PLAIN_ONLY(N, S) @interface N : S @end @implementation N \
- (void)setNeedsDisplay { plain++; [super setNeedsDisplay]; } @end
#define SWALLOW(N, S) @interface N : S @end @implementation N \
- (void)setNeedsDisplayInRect:(CGRect)r { inrect++; last = r; } @end
RECT_ONLY(RectLayer, CALayer) RECT_ONLY(RectMetal, CAMetalLayer) RECT_ONLY(RectShape, CAShapeLayer)
PLAIN_ONLY(PlainLayer, CALayer) PLAIN_ONLY(PlainMetal, CAMetalLayer) PLAIN_ONLY(PlainShape, CAShapeLayer)
SWALLOW(SwallowLayer, CALayer)
@interface ForwardMetal : CAMetalLayer @end
@implementation ForwardMetal
- (void)setNeedsDisplay { plain++; [self setNeedsDisplayInRect:CGRectInfinite]; }
- (void)setNeedsDisplayInRect:(CGRect)r { inrect++; last = r; [super setNeedsDisplayInRect:r]; }
@end
static void show(const char *what, CALayer *l) {
    printf("%-46s plain=%d inrect=%d last={%g,%g,%g,%g} inf=%d needsDisplay=%d\n", what, plain, inrect,
           last.origin.x, last.origin.y, last.size.width, last.size.height, CGRectIsInfinite(last), [l needsDisplay]);
    fflush(stdout); plain = inrect = 0; last = CGRectMake(-1, -1, -1, -1);
}
int main(void) { @autoreleasepool {
    last = CGRectMake(-1, -1, -1, -1);
    CGRect part = CGRectMake(1, 2, 3, 4);
    for (NSString *n in @[@"CALayer", @"RectLayer", @"PlainLayer", @"SwallowLayer", @"RectMetal", @"PlainMetal", @"RectShape", @"PlainShape", @"ForwardMetal"]) {
        for (int sized = 0; sized < 2; sized++) for (int call = 0; call < 5; call++) {
            CALayer *l = [NSClassFromString(n) layer];
            if (sized) l.bounds = CGRectMake(0, 0, 10, 20);
            plain = inrect = 0; last = CGRectMake(-1, -1, -1, -1);
            if (call == 0) [l setNeedsDisplay];
            else [l setNeedsDisplayInRect: call == 1 ? part : call == 2 ? CGRectZero : call == 3 ? CGRectNull : CGRectMake(100, 100, 5, 5)];
            const char *c[] = {"setNeedsDisplay", "InRect part", "InRect zero", "InRect null", "InRect outside"};
            char b[96]; snprintf(b, sizeof b, "%s %s %s", n.UTF8String, sized ? "10x20" : "empty", c[call]); show(b, l);
        }
    }
} return 0; }
