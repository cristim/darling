#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

// A line or curve of a path as a cubic curve
typedef struct {
    CGPoint points[4];
    BOOL line;
    BOOL starts; // a subpath
    BOOL closes; // it: the line back to its start
} CAPathSegment;

// The segments of a path, to be freed, or NULL if it has none
CAPathSegment *CAPathCopySegments(CGPathRef path, NSUInteger *count);

// Where the segment is at t (0 to 1) and which way it goes there
CGPoint CAPathSegmentPoint(const CAPathSegment *segment, double t);
double CAPathSegmentAngle(const CAPathSegment *segment, double t);

// The length of the segment. Given a t, sets it to the place where the segment is `limit` long.
double CAPathSegmentLength(const CAPathSegment *segment, double limit, double *t);

// The part of a path between two fractions (0 to 1) of its length, or NULL if there is none
CGPathRef CAPathCreateRange(CGPathRef path, double start, double end) CF_RETURNS_RETAINED;
#include <math.h>
#include <stdlib.h>

typedef struct {
    CAPathSegment *segments;
    NSUInteger count, capacity;
    CGPoint start, current;
    BOOL open; // the subpath has a segment
    BOOL failed;
} SegmentList;

static CGPoint pointBetween(CGPoint a, CGPoint b, double fraction) {
    return CGPointMake(a.x + (b.x - a.x) * fraction, a.y + (b.y - a.y) * fraction);
}

static void addElement(void *info, const CGPathElement *element) {
    SegmentList *list = info;
    const CGPoint *p = element->points;
    CAPathSegment segment = {{list->current}};

    switch (element->type) {
    case kCGPathElementMoveToPoint:
        list->start = list->current = p[0];
        list->open = NO;
        return;
    case kCGPathElementAddCurveToPoint:
        segment.points[1] = p[0];
        segment.points[2] = p[1];
        segment.points[3] = p[2];
        break;
    case kCGPathElementAddQuadCurveToPoint:
        segment.points[1] = pointBetween(list->current, p[0], 2 / 3.0);
        segment.points[2] = pointBetween(p[1], p[0], 2 / 3.0);
        segment.points[3] = p[1];
        break;
    default: // a line, or back to the start, which counts even if the path is there already
        segment.line = YES;
        segment.closes = element->type == kCGPathElementCloseSubpath;
        segment.points[3] = segment.closes ? list->start : p[0];
        segment.points[1] = pointBetween(list->current, segment.points[3], 1 / 3.0);
        segment.points[2] = pointBetween(list->current, segment.points[3], 2 / 3.0);
        break;
    }
    segment.starts = !list->open;
    list->open = !segment.closes;
    list->current = segment.points[3];

    if (list->count == list->capacity) {
        NSUInteger capacity = list->capacity * 2 + 8;
        CAPathSegment *segments = realloc(list->segments, capacity * sizeof(*segments));

        if (segments == NULL) {
            list->failed = YES;
            return;
        }
        list->segments = segments;
        list->capacity = capacity;
    }
    list->segments[list->count++] = segment;
}

CAPathSegment *CAPathCopySegments(CGPathRef path, NSUInteger *count) {
    SegmentList list = {0};

    CGPathApply(path, &list, addElement);
    if (list.failed) {
        free(list.segments);
        return NULL;
    }
    *count = list.count;
    return list.segments;
}

CGPoint CAPathSegmentPoint(const CAPathSegment *segment, double t) {
    const CGPoint *p = segment->points;
    double u = 1 - t, a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t;

    return CGPointMake(a * p[0].x + b * p[1].x + c * p[2].x + d * p[3].x,
                       a * p[0].y + b * p[1].y + c * p[2].y + d * p[3].y);
}

double CAPathSegmentAngle(const CAPathSegment *segment, double t) {
    const CGPoint *p = segment->points;
    double u = 1 - t, a = u * u, b = 2 * u * t, c = t * t;
    double x = a * (p[1].x - p[0].x) + b * (p[2].x - p[1].x) + c * (p[3].x - p[2].x);
    double y = a * (p[1].y - p[0].y) + b * (p[2].y - p[1].y) + c * (p[3].y - p[2].y);

    // QUIRK (observed on macOS 26.7.3): 0 where a control point on an end leaves no direction
    return hypot(x, y) < 1e-9 ? 0 : atan2(y, x);
}

double CAPathSegmentLength(const CAPathSegment *segment, double limit, double *t) {
    int steps = segment->line ? 1 : 128;
    CGPoint last = segment->points[0];
    double length = 0;

    for (int i = 1; i <= steps; i++) {
        CGPoint next = CAPathSegmentPoint(segment, (double) i / steps);
        double step = hypot(next.x - last.x, next.y - last.y);

        if (t != NULL && length + step >= limit) {
            *t = (i - 1 + (step > 0 ? (limit - length) / step : 0)) / steps;
            return limit;
        }
        length += step;
        last = next;
    }
    if (t != NULL)
        *t = 1;
    return length;
}

// The part of a segment between two values of t, by splitting it twice (de Casteljau)
static void cutSegment(CAPathSegment *segment, double from, double to) {
    CGPoint *p = segment->points;

    for (int end = 0; end < 2; end++) {
        double t = end == 0 ? to : from / to;
        CGPoint a = pointBetween(p[0], p[1], t), b = pointBetween(p[1], p[2], t), c = pointBetween(p[2], p[3], t);
        CGPoint d = pointBetween(a, b, t), e = pointBetween(b, c, t), f = pointBetween(d, e, t);

        if (end == 0) {
            p[1] = a;
            p[2] = d;
            p[3] = f;
        } else {
            p[0] = f;
            p[1] = e;
            p[2] = c;
        }
    }
}

// The place, or the end of the segment it differs from only by rounding
static double snap(double place, double length, double tolerance) {
    if (fabs(place) < tolerance)
        return 0;
    return fabs(place - length) < tolerance ? length : place;
}

// QUIRK (observed on macOS 26.7.3): the length decides which segment a fraction falls in and how
// far into it, but in a curve that is taken as the parameter of the curve, not as a length.
CGPathRef CAPathCreateRange(CGPathRef path, double start, double end) {
    NSUInteger count = 0;
    CAPathSegment *segments = CAPathCopySegments(path, &count);
    double *lengths = segments != NULL ? malloc(count * sizeof(double)) : NULL;
    double total = 0, passed = 0;
    CGMutablePathRef range = NULL;

    for (NSUInteger i = 0; lengths != NULL && i < count; i++)
        total += lengths[i] = CAPathSegmentLength(&segments[i], 0, NULL);

    if (total == 0 && count > 0) { // only points, which show with round caps
        range = CGPathCreateMutableCopy(path);
    } else if (total > 0) {
        BOOL drawing = NO; // the segment before this one is in the range up to its end
        BOOL whole = NO;   // and so is the subpath from its start

        range = CGPathCreateMutable();
        start *= total;
        end *= total;
        for (NSUInteger i = 0; i < count; i++) {
            CAPathSegment segment = segments[i];
            double length = lengths[i];
            double from = snap(start - passed, length, total * 1e-6);
            double to = snap(end - passed, length, total * 1e-6);

            passed += length;
            if (segment.starts) {
                drawing = NO;
                whole = from <= 0;
            }
            if (from >= length && !(length == 0 && from == 0))
                continue;
            if (to < 0 || (to == 0 && length > 0))
                break;
            if (length > 0 && (from > 0 || to < length))
                cutSegment(&segment, MAX(from / length, 0), MIN(to / length, 1));

            const CGPoint *p = segment.points;
            if (!drawing)
                CGPathMoveToPoint(range, NULL, p[0].x, p[0].y);
            if (segment.closes && whole && to >= length)
                CGPathCloseSubpath(range);
            else if (segment.line)
                CGPathAddLineToPoint(range, NULL, p[3].x, p[3].y);
            else
                CGPathAddCurveToPoint(range, NULL, p[1].x, p[1].y, p[2].x, p[2].y, p[3].x, p[3].y);
            drawing = YES;
        }
    }
    free(lengths);
    free(segments);
    return range;
}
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
    start = MAX(start, 0); end = MIN(end, 1);
    if (!(end > start)) layer.strokeColor = NULL;
    else if (start > 0 || end < 1) layer.path = CAPathCreateRange(path, start, end);
    return layer;
}

static CAShapeLayer *thick(CAShapeLayer *layer, NSString *cap) {
    layer.lineWidth = 12;
    layer.lineCap = cap;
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
        CGMutablePathRef rects = CGPathCreateMutable(), triangle = CGPathCreateMutable();
        CGMutablePathRef dotted = CGPathCreateMutable(), dot = CGPathCreateMutable();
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
        CGPathMoveToPoint(triangle, NULL, 165, 60);
        CGPathAddLineToPoint(triangle, NULL, 120 + 45 * cos(2 * M_PI / 3), 60 + 45 * sin(2 * M_PI / 3));
        CGPathAddLineToPoint(triangle, NULL, 120 + 45 * cos(4 * M_PI / 3), 60 + 45 * sin(4 * M_PI / 3));
        CGPathCloseSubpath(triangle);
        CGPathMoveToPoint(dotted, NULL, 20, 20);
        CGPathAddLineToPoint(dotted, NULL, 60, 20);
        CGPathMoveToPoint(dotted, NULL, 120, 80);
        CGPathAddLineToPoint(dotted, NULL, 120, 80);
        CGPathMoveToPoint(dotted, NULL, 160, 20);
        CGPathAddLineToPoint(dotted, NULL, 200, 20);
        CGPathMoveToPoint(dot, NULL, 120, 80);
        CGPathAddLineToPoint(dot, NULL, 120, 80);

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

        CHECK(shape(rect, 0, .9), 720, 20, 18, 101, 41);
        CHECK(shape(rect, 0, .95), 760, 18, 18, 101, 41);
        CHECK(shape(rect, .1, 1), 720, 18, 18, 101, 41);

        // A cut at the end of a side leaves nothing of the next one, although 2 / 3.0 is not exact
        CHECK(thick(shape(triangle, 0, 2 / 3.0), kCALineCapButt), 1870.84, 91, 21, 167, 108);
        CHECK(thick(shape(triangle, 0, 2 / 3.0), kCALineCapRound), 1983.23, 91, 15, 170, 108);
        CHECK(thick(shape(triangle, 1 / 3.0, 1), kCALineCapRound), 1983.38, 91, 11, 170, 104);

        // A point shows with round caps, on either side of a cut that falls on it
        CHECK(thick(shape(dotted, 0, .5), kCALineCapRound), 704.85, 14, 14, 125, 85);
        CHECK(thick(shape(dotted, .5, 1), kCALineCapRound), 704.85, 114, 14, 205, 85);
        CHECK(thick(shape(dotted, 0, .5), kCALineCapButt), 480, 20, 14, 59, 25);
        CHECK(thick(shape(dot, 0, .5), kCALineCapRound), 112.43, 114, 74, 125, 85);
        EMPTY(thick(shape(dot, 0, .5), kCALineCapButt));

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
        filled.path = rect; filled.strokeColor = NULL;
        filled.fillColor = CGColorGetConstantColor(kCGColorBlack);
        CHECK(filled, 1600, 20, 20, 99, 39);

        CGPathRelease(lines);
        CGPathRelease(curve);
        CGPathRelease(parts);
        CGPathRelease(rects);
        CGPathRelease(triangle);
        CGPathRelease(dotted);
        CGPathRelease(dot);
        CGPathRelease(rect);
        CGPathRelease(ellipse);
    }
    puts(failures == 0 ? "PASSED" : "FAILED");
    return failures != 0;
}
