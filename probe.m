// CFLAGS: -fno-objc-arc -framework AppKit -framework QuartzCore
//
// strokeStart and strokeEnd of a CAShapeLayer cut its stroke. The expected areas (in pixels) and
// edges were observed on macOS 26.7.3.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include <stdio.h>
#include <string.h>

#define W 240
#define H 120

static int failures;
static unsigned char pixels[W * H * 4];

static unsigned char alphaAt(int x, int y) {
    return pixels[((H - 1 - y) * W + x) * 4 + 3];
}

static CAShapeLayer *shape(CGPathRef path, double start, double end) {
    CAShapeLayer *layer = [CAShapeLayer layer];

    layer.bounds = CGRectMake(0, 0, W, H);
    layer.anchorPoint = CGPointZero;
    layer.path = path;
    layer.fillColor = NULL;
    layer.strokeColor = CGColorGetConstantColor(kCGColorBlack);
    layer.lineWidth = 4;
    layer.strokeStart = start;
    layer.strokeEnd = end;
    return layer;
}

// Draws the layer and compares the covered area and the columns and rows it lies in.
static void check(int line, CAShapeLayer *layer, double area, int left, int bottom, int right, int top) {
    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    int box[4] = {W, H, -1, -1};
    double covered = 0;

    memset(pixels, 0, sizeof(pixels));
    CGContextRef context = CGBitmapContextCreate(pixels, W, H, 8, W * 4, space, kCGImageAlphaPremultipliedLast);
    [layer renderInContext: context];
    CGContextFlush(context);
    CGContextRelease(context);
    CGColorSpaceRelease(space);
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) {
            int alpha = alphaAt(x, y);

            covered += alpha / 255.0;
            if (alpha > 127) {
                box[0] = MIN(box[0], x);
                box[1] = MIN(box[1], y);
                box[2] = MAX(box[2], x);
                box[3] = MAX(box[3], y);
            }
        }
    }
    // The edges may be one pixel off where curves are drawn differently
    BOOL same = fabs(covered - area) <= MAX(area * 0.02, 1);
    if (area > 0)
        same = same && abs(box[0] - left) < 2 && abs(box[1] - bottom) < 2 && abs(box[2] - right) < 2 && abs(box[3] - top) < 2;
    if (!same) {
        failures++;
        printf("FAIL line %d: area %.2f (want %.2f), %d %d %d %d (want %d %d %d %d)\n", line, covered, area,
               box[0], box[1], box[2], box[3], left, bottom, right, top);
    }
}
#define CHECK(...) check(__LINE__, __VA_ARGS__)
#define EMPTY(layer) check(__LINE__, layer, 0, 0, 0, 0, 0)

int main(void) {
    @autoreleasepool {
        CGMutablePathRef lines = CGPathCreateMutable(), curve = CGPathCreateMutable(), parts = CGPathCreateMutable();
        CGMutablePathRef rects = CGPathCreateMutable();
        CGPathRef rect = CGPathCreateWithRect(CGRectMake(20, 20, 80, 20), NULL);
        CGPathRef ellipse = CGPathCreateWithEllipseInRect(CGRectMake(20, 20, 80, 80), NULL);

        CGPathMoveToPoint(lines, NULL, 20, 20);
        CGPathAddLineToPoint(lines, NULL, 60, 20);
        CGPathAddLineToPoint(lines, NULL, 180, 20);
        CGPathMoveToPoint(curve, NULL, 20, 20);
        CGPathAddCurveToPoint(curve, NULL, 20, 20, 20, 20, 180, 20);
        CGPathAddLineToPoint(curve, NULL, 220, 20);
        CGPathMoveToPoint(parts, NULL, 20, 20);
        CGPathAddLineToPoint(parts, NULL, 60, 20);
        CGPathMoveToPoint(parts, NULL, 100, 60);
        CGPathAddLineToPoint(parts, NULL, 180, 60);
        CGPathAddRect(rects, NULL, CGRectMake(20, 20, 40, 40));
        CGPathAddRect(rects, NULL, CGRectMake(100, 20, 40, 40));

        // By length, whatever the segments
        CHECK(shape(lines, 0, 1), 640, 20, 18, 179, 21);
        CHECK(shape(lines, 0, .5), 320, 20, 18, 99, 21);
        CHECK(shape(lines, .25, .5), 160, 60, 18, 99, 21);
        CHECK(shape(lines, .75, 1), 160, 140, 18, 179, 21);
        CHECK(shape(parts, 0, .5), 240, 20, 18, 119, 61);
        CHECK(shape(parts, .25, .5), 120, 50, 18, 119, 61);
        CHECK(shape(parts, .75, 1), 120, 150, 58, 179, 61);
        CHECK(shape(rect, 0, .5), 400, 20, 18, 101, 39);
        CHECK(shape(rect, .25, .5), 200, 70, 18, 101, 39);
        CHECK(shape(rect, .9, 1), 80, 18, 20, 21, 39);
        CHECK(shape(ellipse, 0, .25), 251.49, 60, 60, 101, 101);
        CHECK(shape(ellipse, .125, .375), 251.42, 31, 87, 88, 101);
        // QUIRK: in a curve by its parameter
        CHECK(shape(curve, 0, .5), 156.24, 20, 18, 58, 21);
        CHECK(shape(curve, .75, 1), 272.64, 152, 18, 219, 21);

        // A subpath that is in the range as a whole stays closed
        CHECK(shape(rect, 0, 1), 800, 18, 18, 101, 41);
        CHECK(shape(rects, 0, .5), 640, 18, 18, 61, 61);
        CHECK(shape(rects, .5, 1), 640, 98, 18, 141, 61);
        CHECK(shape(rects, .25, .5), 320, 18, 20, 59, 61);

        // Values outside 0 to 1, and nothing
        CHECK(shape(lines, -1, .5), 320, 20, 18, 99, 21);
        CHECK(shape(lines, .5, 2), 320, 100, 18, 179, 21);
        EMPTY(shape(lines, .6, .4));
        EMPTY(shape(lines, .5, .5));
        EMPTY(shape(lines, 0, 0));
        EMPTY(shape(rect, 1, 1));

        // The ends of the range have caps, and the dashes start with it
        CAShapeLayer *capped = shape(lines, .25, .75);
        capped.lineCap = kCALineCapSquare;
        CHECK(capped, 336, 58, 18, 141, 21);
        CAShapeLayer *dashed = shape(lines, .1, .6);
        dashed.lineDashPattern = @[@10, @6];
        CHECK(dashed, 200, 36, 18, 109, 21);
        if (alphaAt(44, 20) < 128 || alphaAt(49, 20) > 127 || alphaAt(53, 20) < 128) {
            failures++;
            printf("FAIL line %d: dashes do not start with the range\n", __LINE__);
        }

        // The fill is not cut
        CAShapeLayer *filled = shape(rect, 0, .5);
        filled.strokeColor = NULL;
        filled.fillColor = CGColorGetConstantColor(kCGColorBlack);
        CHECK(filled, 1600, 20, 20, 99, 39);

        CGPathRelease(lines);
        CGPathRelease(curve);
        CGPathRelease(parts);
        CGPathRelease(rects);
        CGPathRelease(rect);
        CGPathRelease(ellipse);
    }
    puts(failures == 0 ? "PASSED" : "FAILED");
    return failures != 0;
}
