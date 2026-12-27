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
// More on how CAShapeLayer trims a stroke to strokeStart and strokeEnd. Public API; prints numbers only.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
#define W 240
#define H 120
static unsigned char px[W*H*4];
static void draw(const char *label, CAShapeLayer *l) {
  memset(px,0,sizeof px); CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB(); CGContextRef c = CGBitmapContextCreate(px,W,H,8,W*4,cs,kCGImageAlphaPremultipliedLast);
  [l renderInContext:c]; CGContextFlush(c); double sum = 0; int x0=W,y0=H,x1=-1,y1=-1;
  for (int y=0;y<H;y++) for (int x=0;x<W;x++) { int a = px[((H-1-y)*W+x)*4+3]; sum += a/255.0; if (a>127) { if(x<x0)x0=x; if(x>x1)x1=x; if(y<y0)y0=y; if(y>y1)y1=y; } }
  printf("%-34s area %8.2f box %d %d %d %d\n", label, sum, x0,y0,x1,y1); CGContextRelease(c); CGColorSpaceRelease(cs); }
static CAShapeLayer *mk(CGPathRef p, double s, double e) { CAShapeLayer *l = [CAShapeLayer layer]; l.bounds = CGRectMake(0,0,W,H); l.anchorPoint = CGPointZero; s = MAX(s,0); e = MIN(e,1); l.path = s > 0 || e < 1 ? CAPathCreateRange(p,s,e) : p; l.fillColor = NULL; l.strokeColor = CGColorGetConstantColor(kCGColorBlack); l.lineWidth = 4; return l; }

static CGMutablePathRef poly(int n, double R) { CGMutablePathRef p = CGPathCreateMutable(); for (int k=0;k<n;k++) { double a = 2*M_PI*k/n; if (k) CGPathAddLineToPoint(p,0,120+R*cos(a),60+R*sin(a)); else CGPathMoveToPoint(p,0,120+R,60); } CGPathCloseSubpath(p); return p; }
static void both(const char *n, CGPathRef p, double s, double e) { for (int k=0;k<2;k++) { CAShapeLayer *l = mk(p,s,e); l.lineWidth = 12; l.lineCap = k ? kCALineCapRound : kCALineCapButt; char t[80]; snprintf(t,80,"%s %.4g..%.4g %s",n,s,e,k?"round":"butt"); draw(t,l); } }
int main(void) { @autoreleasepool {
  CGPathRef rect = CGPathCreateWithRect(CGRectMake(20,20,80,20),0);
  double e[] = {.7,.8,.9,.95}; for (int i=0;i<4;i++) { draw("rect 0..x w4", mk(rect,0,e[i])); } draw("rect .1..1 w4", mk(rect,.1,1));
  both("triangle",poly(3,45),0,2/3.0); both("triangle",poly(3,45),0,2/3.0-1e-4); both("triangle",poly(3,45),0,2/3.0+1e-4); both("triangle",poly(3,45),1/3.0,1); both("triangle",poly(3,45),1/3.0,2/3.0);
  for (int n=5;n<8;n++) for (int k=1;k<n;k++) both("polygon",poly(n,45),0,(double)k/n);
  CGMutablePathRef p = CGPathCreateMutable(); for (int k=0;k<11;k++) CGPathAddRect(p,0,CGRectMake(5+k*21,20,10,10));
  for (int k=1;k<11;k+=2) { CAShapeLayer *l = mk(p,k/11.0,1); l.lineWidth = 2; l.lineCap = kCALineCapRound; char t[80]; snprintf(t,80,"eleven squares %d/11..1",k); draw(t,l); }
  p = CGPathCreateMutable(); for (int k=0;k<2;k++) { double x = 20+k*100; CGPathMoveToPoint(p,0,x,20); CGPathAddLineToPoint(p,0,x+40,20); CGPathAddLineToPoint(p,0,x+40,60); CGPathAddLineToPoint(p,0,x,60); CGPathAddLineToPoint(p,0,x,20); CGPathCloseSubpath(p); }
  both("returning squares",p,0,.5); both("returning squares",p,.5,1);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,20,20); CGPathAddLineToPoint(p,0,60,20); CGPathMoveToPoint(p,0,120,80); CGPathAddLineToPoint(p,0,120,80); CGPathMoveToPoint(p,0,160,20); CGPathAddLineToPoint(p,0,200,20);
  both("line dot line",p,0,.5); both("line dot line",p,.5,1); both("line dot line",p,0,1); both("line dot line",p,0,.75); both("line dot line",p,.25,.5);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,120,80); CGPathAddLineToPoint(p,0,120,80); CGPathMoveToPoint(p,0,160,20); CGPathAddLineToPoint(p,0,200,20);
  both("dot line",p,0,.5); both("dot line",p,.5,1); both("dot line",p,.0001,1);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,160,20); CGPathAddLineToPoint(p,0,200,20); CGPathMoveToPoint(p,0,120,80); CGPathAddLineToPoint(p,0,120,80);
  both("line dot",p,0,.5); both("line dot",p,.5,1); both("line dot",p,0,.9999); both("line dot",p,0,1);
  p = CGPathCreateMutable(); CGPathMoveToPoint(p,0,120,80); CGPathAddLineToPoint(p,0,120,80);
  both("dot",p,0,1); both("dot",p,0,.5); both("dot",p,.5,1);
} return 0; }
