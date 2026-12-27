#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
@interface CAMediaTimingFunction (Shim) - (float) darlingSolve: (float) x; @end
@implementation CAMediaTimingFunction (Shim) - (float) darlingSolve: (float) x {
    float a[2], b[2]; [self getControlPointAtIndex: 1 values: a]; [self getControlPointAtIndex: 2 values: b];
    double lo = 0, hi = 1, t = 0;
    for (int i = 0; i < 50; i++) { t = (lo + hi) / 2; double u = 1 - t; if (3*u*u*t*a[0] + 3*u*t*t*b[0] + t*t*t < x) lo = t; else hi = t; }
    double u = 1 - t; return 3*u*u*t*a[1] + 3*u*t*t*b[1] + t*t*t; } @end
@interface CASpringAnimation (Shim) - (CGFloat) darlingSpring: (CFTimeInterval) t; @end
@implementation CASpringAnimation (Shim) - (CGFloat) darlingSpring: (CFTimeInterval) t { return 0; } @end
@interface CALayer (Shim) - (BOOL) darlingHasAnimations; @end
@implementation CALayer (Shim) - (BOOL) darlingHasAnimations { return [[self animationKeys] count] > 0; } @end
static void transformParts(const CATransform3D *t, double scale[3], double angle[3], double axes[3][3]) {
    double rows[3][3] = {{t->m11, t->m12, t->m13}, {t->m21, t->m22, t->m23}, {t->m31, t->m32, t->m33}};
    int flat = -1, flats = 0;

    memcpy(axes, rows, sizeof(rows));
    for (int i = 0; i < 3; i++) {
        double *a = axes[i];
        for (int j = 0; j < i; j++) {
            const double *b = axes[j];
            double along = a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
            for (int k = 0; k < 3; k++)
                a[k] -= along * b[k];
        }
        scale[i] = sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]);
        if (scale[i] < 1e-9) {
            scale[i] = 0;
            flat = i;
            flats++;
        }
        for (int k = 0; k < 3; k++)
            a[k] = scale[i] != 0 ? a[k] / scale[i] : 0;
    }
    if (flats > 1) {
        for (int i = 0; i < 9; i++)
            axes[i / 3][i % 3] = i % 4 == 0;
    } else {
        // The cross product of two axes is the third, or its opposite in a mirror image
        int last = flats == 1 ? flat : 2;
        const double *a = axes[(last + 1) % 3], *b = axes[(last + 2) % 3];
        double cross[3] = {a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]};

        if (flats == 1) {
            memcpy(axes[last], cross, sizeof(cross));
        } else if (cross[0] * axes[2][0] + cross[1] * axes[2][1] + cross[2] * axes[2][2] < 0) {
            for (int i = 0; i < 9; i++)
                axes[i / 3][i % 3] = -axes[i / 3][i % 3];
            for (int i = 0; i < 3; i++)
                scale[i] = -scale[i];
        }
    }

    double y = asin(MIN(MAX(-axes[0][2], -1), 1)), x, z = 0;

    if (cos(y) > 1e-7) {
        x = atan2(axes[1][2], axes[2][2]);
        z = atan2(axes[0][1], axes[0][0]);
    } else {
        x = atan2(-axes[2][1], axes[1][1]);
    }

    if (M_PI - fabs(x) < 1e-6 && M_PI - fabs(z) < 1e-6) {
        x = z = 0;
        y = (y < 0 ? -M_PI : M_PI) - y;
    }
    angle[0] = x;
    angle[1] = y;
    angle[2] = z;
}

// The part of a transform that a key path like transform.rotation.z or transform.scale.x
// addresses. Setting one leaves the others as they are.
BOOL CALayerTransformComponent(NSString *tail, CATransform3D *t, CGFloat *value, BOOL set) {
    static NSString *const names[] = {@"scale.x", @"scale.y", @"scale.z", @"rotation.x", @"rotation.y",
                                      @"rotation.z", @"translation.x", @"translation.y", @"translation.z",
                                      @"rotation", @"scale"};
    CGFloat *translation[3] = {&t->m41, &t->m42, &t->m43};
    CGFloat *rows[3] = {&t->m11, &t->m21, &t->m31};
    double scale[3], angle[3], axes[3][3];
    int part = 0;

    while (part < 11 && ![tail isEqualToString: names[part]])
        part++;
    if (part == 11)
        return NO;
    if (part >= 6 && part < 9) {
        if (set)
            *translation[part - 6] = *value;
        else
            *value = *translation[part - 6];
        return YES;
    }
    if (part == 9)
        part = 5;

    transformParts(t, scale, angle, axes);
    if (!set) {
        *value = part == 10 ? (scale[0] + scale[1] + scale[2]) / 3 : part < 3 ? scale[part] : angle[part - 3];
        return YES;
    }

    if (part < 3 || part == 10) {
        for (int i = 0; i < 3; i++) {
            if (part != 10 && part != i)
                continue;
            for (int k = 0; k < 4; k++)
                rows[i][k] = scale[i] != 0 ? rows[i][k] * *value / scale[i] : k < 3 ? axes[i][k] * *value : 0;
        }
        return YES;
    }

    // The perspective comes after the rotation: take it off, turn what is left from the old
    // rotation to the new one and put it back.
    CATransform3D linear = *t, perspective = CATransform3DIdentity, old = CATransform3DIdentity;
    CGFloat *back[3] = {&old.m11, &old.m21, &old.m31};

    linear.m14 = linear.m24 = linear.m34 = linear.m41 = linear.m42 = linear.m43 = 0;
    linear.m44 = 1;
    if ((t->m14 != 0 || t->m24 != 0 || t->m34 != 0) && scale[0] * scale[1] * scale[2] != 0) {
        CATransform3D inverse = CATransform3DInvert(linear);
        perspective.m14 = inverse.m11 * t->m14 + inverse.m12 * t->m24 + inverse.m13 * t->m34;
        perspective.m24 = inverse.m21 * t->m14 + inverse.m22 * t->m24 + inverse.m23 * t->m34;
        perspective.m34 = inverse.m31 * t->m14 + inverse.m32 * t->m24 + inverse.m33 * t->m34;
    }
    for (int i = 0; i < 3; i++) {
        for (int k = 0; k < 3; k++)
            back[k][i] = axes[i][k];
    }

    CATransform3D turned = linear;
    if (part == 5) {
        // The last rotation: only x and y change, and what is flat stays exactly flat
        turned = CATransform3DConcat(turned, CATransform3DMakeRotation(*value - angle[2], 0, 0, 1));
    } else {
        angle[part - 3] = *value;
        turned = CATransform3DConcat(turned, old);
        turned = CATransform3DConcat(turned, CATransform3DMakeRotation(angle[0], 1, 0, 0));
        turned = CATransform3DConcat(turned, CATransform3DMakeRotation(angle[1], 0, 1, 0));
        turned = CATransform3DConcat(turned, CATransform3DMakeRotation(angle[2], 0, 0, 1));
    }
    turned = CATransform3DConcat(turned, perspective);
    const CGFloat *from[3] = {&turned.m11, &turned.m21, &turned.m31};
    for (int i = 0; i < 3; i++)
        memcpy(rows[i], from[i], 4 * sizeof(CGFloat));
    return YES;
}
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
        double t = end == 0 ? to : to > 0 ? from / to : 0;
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

    if (total > 0) {
        BOOL drawing = NO; // the segment before this one is in the range up to its end
        BOOL whole = NO;   // and so is the subpath from its start

        range = CGPathCreateMutable();
        start *= total;
        end *= total;
        for (NSUInteger i = 0; i < count; i++) {
            CAPathSegment segment = segments[i];
            double length = lengths[i], from = start - passed, to = end - passed;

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
static CGFloat applyMediaTimingFunction(CAMediaTimingFunction *function,
                                        CGFloat t)
{
    return [function darlingSolve: t];
}

// An animation as the renderer applies it: with the time it is asked about, the
// time it began and how long a cycle of it lasts. These are the animation's own,
// except for the members of a group, whose clock is the group's.
typedef struct {
    CAAnimation *animation;
    NSString *key;
    CFTimeInterval begin;
    CFTimeInterval time;
    CFTimeInterval duration;
} CARendererAnimation;

// How long an animation is active, in its own time, given how long a cycle of it takes
static CFTimeInterval activeDuration(CAAnimation *animation, CFTimeInterval cycle)
{
    CFTimeInterval total = [animation repeatDuration];

    return total > 0 ? total : cycle * ([animation repeatCount] > 0 ? [animation repeatCount] : 1);
}

// The position of the animation within its duration at the given time, in seconds,
// by the CAMediaTiming rules: the local time is (time - beginTime) * speed +
// timeOffset, a cycle is the duration (twice it with autoreverses) and the
// animation holds its end state after the active duration. beginTime is set by
// the first animation frame; a render before that (e.g. from a view display)
// shows the start value, unless the animation is paused at a time offset.
static CFTimeInterval animationElapsed(const CARendererAnimation *entry, double *cycles)
{
    CAAnimation *animation = entry->animation;
    CFTimeInterval duration = entry->duration;
    float speed = [animation speed];

    if (cycles != NULL)
        *cycles = 0;
    if (speed != 0 && entry->begin == 0)
        return 0;
    if (duration <= 0)
        return 0;

    CFTimeInterval local = [animation timeOffset];
    if (speed != 0)
        local += (entry->time - entry->begin) * speed;
    if (local < 0)
        local = 0;

    BOOL reverses = [animation autoreverses];
    CFTimeInterval cycle = reverses ? duration * 2 : duration;
    CFTimeInterval total = activeDuration(animation, cycle);

    // The end of the last cycle is not the start of another one. The tolerance is for
    // durations like 0.1, of which a multiple is not quite the total.
    double passed = MIN(local, total) / cycle, nearest = round(passed);
    if (fabs(passed - nearest) < 1e-9)
        passed = nearest;

    double whole = floor(passed);
    if (whole > 0 && passed == whole && passed >= total / cycle - 1e-9)
        whole -= 1;
    local = isfinite(cycle) ? MIN((passed - whole) * cycle, cycle) : MIN(local, total);
    if (cycles != NULL)
        *cycles = whole;
    return local > duration ? cycle - local : local;
}

static CGFloat mediaTimingScale(const CARendererAnimation *entry)
{
    CAAnimation *animation = entry->animation;
    CFTimeInterval duration = entry->duration;

    if (duration <= 0)
        return entry->begin == 0 && [animation speed] != 0 ? 0 : 1;

    CFTimeInterval elapsed = animationElapsed(entry, NULL);
    if ([animation isKindOfClass: [CASpringAnimation class]])
        return [(CASpringAnimation *) animation darlingSpring: elapsed];

    double zeroToOne = MIN(MAX(elapsed / duration, 0.0), 1.0);
    CAMediaTimingFunction *function = [animation timingFunction];

    if (function == nil)
        function = [CAMediaTimingFunction
                functionWithName: kCAMediaTimingFunctionDefault];

    return applyMediaTimingFunction(function, zeroToOne);
}

// Whether an animation shows at its time: before it begins and after it has ended only if its fillMode says so.
static BOOL animationShows(const CARendererAnimation *entry)
{
    CAAnimation *animation = entry->animation;
    NSString *fill = [animation fillMode];
    float speed = [animation speed];
    CFTimeInterval cycle = [animation autoreverses] ? entry->duration * 2 : entry->duration;
    CFTimeInterval total = activeDuration(animation, cycle);

    if (entry->begin == 0 || speed == 0)
        return YES;
    if (entry->time < entry->begin)
        return [fill isEqualToString: kCAFillModeBackwards] || [fill isEqualToString: kCAFillModeBoth];
    // The tolerance is for the members of a group, whose times are sums
    return !(speed > 0 && total > 0 && (entry->time - entry->begin) * speed + [animation timeOffset] > total + 1e-6) ||
           [fill isEqualToString: kCAFillModeForwards] || [fill isEqualToString: kCAFillModeBoth];
}

enum { kMaxRendererAnimations = 64, kMaxGroupDepth = 4 };

// Adds the members of a group to the list. A member runs on the group's local
// time: its beginTime is measured from the group's start, and it shows nothing
// outside its own active time unless its fillMode says so.
// GUESS: a member without a duration lasts as long as the group, and the group's
// timing function (linear when it has none) warps the time the members see.
static NSUInteger addGroupMembers(CAAnimationGroup *group,
                                  const CARendererAnimation *parent,
                                  CARendererAnimation *list, NSUInteger count,
                                  int depth)
{
    CFTimeInterval elapsed = animationElapsed(parent, NULL);

    if (parent->duration > 0 && [group timingFunction] != nil)
        elapsed = parent->duration * applyMediaTimingFunction(
                [group timingFunction],
                MIN(MAX(elapsed / parent->duration, 0.0), 1.0));

    for (CAAnimation *member in [group animations]) {
        CFTimeInterval begin = [member beginTime];
        CFTimeInterval duration = [member duration];

        if (!(duration > 0))
            duration = parent->duration;

        // Shifted by one so that a member starting with the group is not
        // taken for one that has not begun.
        CARendererAnimation entry = {member, nil, begin + 1, elapsed + 1, duration};

        if (!animationShows(&entry))
            continue;
        if ([member isKindOfClass: [CAAnimationGroup class]]) {
            if (depth < kMaxGroupDepth)
                count = addGroupMembers((CAAnimationGroup *) member, &entry,
                                        list, count, depth + 1);
        } else if (count < kMaxRendererAnimations) {
            list[count++] = entry;
        }
    }
    return count;
}

// The layer's animations at its local time, groups replaced by their members.
static NSUInteger rendererAnimations(CALayer *layer, CFTimeInterval time,
                                     CARendererAnimation *list)
{
    NSUInteger count = 0;

    for (NSString *key in [layer animationKeys]) {
        CAAnimation *animation = [layer animationForKey: key];

        if (animation == nil)
            continue;

        CARendererAnimation entry = {animation, key, [animation beginTime], time,
                                     [animation duration]};

        if (!animationShows(&entry))
            continue;
        if ([animation isKindOfClass: [CAAnimationGroup class]])
            count = addGroupMembers((CAAnimationGroup *) animation, &entry,
                                    list, count, 0);
        else if (count < kMaxRendererAnimations)
            list[count++] = entry;
    }
    return count;
}

// Copies the first `knots` key times into times when they are usable: every one a
// number in [0,1] and none smaller than the one before (a NaN is not a number in
// range). Anything else is ignored, as documented for CAKeyframeAnimation.keyTimes.
static BOOL copyUsableKeyTimes(NSArray *keyTimes, NSUInteger knots,
                               double *times)
{
    if ([keyTimes count] < knots || knots < 2)
        return NO;

    double previous = 0;
    for (NSUInteger i = 0; i < knots; i++) {
        double time = [[keyTimes objectAtIndex: i] doubleValue];
        if (!(time >= previous && time <= 1))
            return NO;
        times[i] = previous = time;
    }
    return YES;
}

// The index of the span of knot times that progress falls in: the last knot at or
// before progress starts the span, the first span when there is none, and there
// are `spans` spans.
static NSUInteger spanAtProgress(const double *times, NSUInteger spans,
                                 double progress)
{
    NSUInteger index = 0;

    while (index + 1 < spans && times[index + 1] <= progress)
        index++;
    return index;
}

typedef struct {
    id before, from, to, after;
    double fraction;
    BOOL cubic;
    double shape[2][3]; // tension, continuity and bias at from and to
} CARendererSpan;

enum { StackKnots = 32 };

// Where a keyframe animation is: between the values `from` and `from + 1`, or, when it holds a
// value, at `from`. Only the first `knots` values take part.
typedef struct {
    NSUInteger from, knots;
    double fraction;
    BOOL holds;
} CARendererKeyframe;

static BOOL isPaced(CAKeyframeAnimation *animation)
{
    NSString *mode = [animation calculationMode];

    return [mode isEqualToString: kCAAnimationPaced] || [mode isEqualToString: kCAAnimationCubicPaced];
}

// The place of an animation of `count` values; `distances` are those between the values if it is
// paced. For a discrete animation count is the number of values it holds.
//
// QUIRK: the documentation says little about key times that do not fit the values.
// Black-box observation of macOS 26.7.3 (tier 2): the key times are used as long as
// there are at least two numbers in [0,1] that never decrease, whatever the first and
// last are: before the first key time the first value is shown and after the last
// one the last value; with more key times than values, or fewer, only as many of the
// leading ones as there are knots are used (fewer than values: only the leading values
// take part); with no usable key times the knots are evenly spaced. A discrete
// animation takes one more key time than values, or just as many, in which case the
// last value is not reached before the end of the animation: the value of a span holds
// from its key time until the next.
// Test: the key time checks of tests/quartzcore-keyframe-animation-render.m
//
// GUESS: a paced animation ignores timingFunctions (the header says it ignores
// keyTimes and timingFunctions) but still gets the animation's own timingFunction.
static BOOL keyframePlace(const CARendererAnimation *entry, NSUInteger count,
                          const double *distances, CARendererKeyframe *place)
{
    CAKeyframeAnimation *animation = (CAKeyframeAnimation *) entry->animation;
    BOOL discrete = [[animation calculationMode] isEqualToString: kCAAnimationDiscrete];

    CFTimeInterval duration = entry->duration;
    double progress = 0;
    // As for the basic animations, nothing has started before beginTime is set.
    if (entry->begin != 0 || [animation speed] == 0)
        progress = duration > 0
                ? MIN(MAX(animationElapsed(entry, NULL) / duration, 0.0), 1.0)
                : 1;
    // The animation's own timing function comes first, then the one of the span.
    if ([animation timingFunction] != nil)
        progress = applyMediaTimingFunction([animation timingFunction],
                                            progress);

    // Linear and paced animations have a knot per value, a discrete one a knot at the
    // start of every value and one at the end of the last.
    NSUInteger knots = discrete ? count + 1 : count;
    double stackTimes[StackKnots];
    double *times = knots <= StackKnots ? stackTimes
                                        : malloc(knots * sizeof(double));

    if (times == NULL)
        return NO;

    if (distances != NULL) {
        double total = 0;
        times[0] = 0;
        for (NSUInteger i = 1; i < count; i++) {
            total += distances[i - 1];
            times[i] = total;
        }
        for (NSUInteger i = 1; i < count; i++)
            times[i] = total > 0 ? times[i] / total : (double) i / (count - 1);
    } else {
        NSArray *keyTimes = [animation keyTimes];
        NSUInteger given = [keyTimes count];
        NSUInteger used = MIN(given, knots);

        if (copyUsableKeyTimes(keyTimes, used, times)) {
            knots = used;
        } else {
            for (NSUInteger i = 0; i < knots; i++)
                times[i] = (double) i / (knots - 1);
        }
    }

    place->knots = knots;
    place->fraction = 0;
    place->holds = YES;
    if (discrete) {
        // the value of a span holds from its key time until the next
        place->from = spanAtProgress(times, knots - 1, progress);
    } else if (progress <= times[0]) {
        place->from = 0;
    } else if (progress >= times[knots - 1]) {
        place->from = knots - 1;
    } else {
        NSUInteger from = spanAtProgress(times, knots - 1, progress);
        double start = times[from], end = times[from + 1];
        double local = end > start ? (progress - start) / (end - start) : 1;
        NSArray *functions = distances != NULL ? nil : [animation timingFunctions];

        if (from < [functions count])
            local = applyMediaTimingFunction([functions objectAtIndex: from], local);
        place->from = from;
        place->fraction = local;
        place->holds = NO;
    }
    if (times != stackTimes)
        free(times);
    return YES;
}

// The two values a keyframe animation is between at the given time and how far
// through that span it is; for the cubic modes also their neighbours and the
// shape parameters of the spline. NO, so that the caller leaves the layer at its
// model value, for what is not covered: a path (the docs say values are then
// ignored), fewer than two values (an animation of one value shows nothing), and
// a paced animation of values without a distance.
static BOOL keyframeSpan(const CARendererAnimation *entry,
                         double (*distance)(id, id), CARendererSpan *span)
{
    CAKeyframeAnimation *animation = (CAKeyframeAnimation *) entry->animation;
    NSArray *values = [animation values];
    NSUInteger count = [values count];
    NSString *mode = [animation calculationMode];
    BOOL paced = isPaced(animation);
    BOOL cubic = [mode isEqualToString: kCAAnimationCubic] ||
                 [mode isEqualToString: kCAAnimationCubicPaced];
    double *distances = NULL;
    CARendererKeyframe place;

    if ([animation path] != NULL || count < 2 || (paced && distance == NULL))
        return NO;
    if (!paced && !cubic && ![mode isEqualToString: kCAAnimationLinear] &&
        ![mode isEqualToString: kCAAnimationDiscrete])
        return NO;
    if (paced) {
        distances = malloc((count - 1) * sizeof(double));
        if (distances == NULL)
            return NO;
        for (NSUInteger i = 0; i + 1 < count; i++)
            distances[i] = distance([values objectAtIndex: i], [values objectAtIndex: i + 1]);
    }

    BOOL found = keyframePlace(entry, count, distances, &place);
    free(distances);
    if (!found)
        return NO;

    NSUInteger from = place.from, to = place.holds ? from : from + 1;
    NSUInteger before = place.holds || from == 0 ? from : from - 1;
    NSUInteger after = place.holds || to + 1 >= place.knots ? to : to + 1;

    memset(span, 0, sizeof(*span));
    span->fraction = place.fraction;
    span->cubic = cubic && !place.holds;
    span->before = [values objectAtIndex: before];
    span->from = [values objectAtIndex: from];
    span->to = [values objectAtIndex: to];
    span->after = [values objectAtIndex: after];

    if (cubic) {
        // tensionValues, continuityValues and biasValues hold a value per
        // keyframe; what is missing is 0.
        NSArray *shape[3] = {[animation tensionValues],
                             [animation continuityValues],
                             [animation biasValues]};

        for (int i = 0; i < 3; i++) {
            if (from < [shape[i] count])
                span->shape[0][i] = [[shape[i] objectAtIndex: from] doubleValue];
            if (to < [shape[i] count])
                span->shape[1][i] = [[shape[i] objectAtIndex: to] doubleValue];
        }
    }
    return YES;
}

// A component of the value of a span, given that component of the four values:
// linear, or for the cubic modes a Kochanek-Bartels spline (which with all
// parameters 0 is a Catmull-Rom spline).
// GUESS: the tangents take no account of uneven key times, and an end keyframe
// stands in for its missing neighbour.
static double spanValue(const CARendererSpan *span, double p0, double p1,
                        double p2, double p3)
{
    double f = span->fraction;

    if (!span->cubic)
        return p1 + (p2 - p1) * f;

    const double *a = span->shape[0], *b = span->shape[1];
    double m1 = (1 - a[0]) * ((1 + a[2]) * (1 + a[1]) * (p1 - p0) +
                              (1 - a[2]) * (1 - a[1]) * (p2 - p1)) / 2;
    double m2 = (1 - b[0]) * ((1 + b[2]) * (1 - b[1]) * (p2 - p1) +
                              (1 - b[2]) * (1 + b[1]) * (p3 - p2)) / 2;
    double f2 = f * f, f3 = f2 * f;

    return (2 * f3 - 3 * f2 + 1) * p1 + (f3 - 2 * f2 + f) * m1 +
           (-2 * f3 + 3 * f2) * p2 + (f3 - f2) * m2;
}

// The RGBA components of a grey or RGB colour.
static BOOL rgbaComponents(CGColorRef color, CGFloat *rgba)
{
    if (color == NULL)
        return NO;

    size_t count = CGColorGetNumberOfComponents(color);
    const CGFloat *c = CGColorGetComponents(color);
    CGColorSpaceModel model = CGColorSpaceGetModel(CGColorGetColorSpace(color));

    if (model == kCGColorSpaceModelRGB && count >= 3) {
        rgba[0] = c[0]; rgba[1] = c[1]; rgba[2] = c[2];
        rgba[3] = count > 3 ? c[3] : 1;
    } else if (model == kCGColorSpaceModelMonochrome && count >= 2) {
        rgba[0] = rgba[1] = rgba[2] = c[0];
        rgba[3] = c[1];
    } else {
        return NO;
    }
    return YES;
}

// Animated values as numbers: a number has one component, a point or size two, a
// rectangle four (x, y, width, height) and a colour four (red, green, blue, alpha).
enum { kMaxComponents = 4 };

typedef BOOL (*ComponentReader)(id value, double *components, NSUInteger count);

static BOOL readColor(id value, double *components, NSUInteger count)
{
    CGFloat rgba[4];

    if (!rgbaComponents((CGColorRef) value, rgba))
        return NO;
    for (NSUInteger i = 0; i < count; i++)
        components[i] = rgba[i];
    return YES;
}

static BOOL readNumbers(id value, double *components, NSUInteger count)
{
    if (count == 1) {
        if (![value respondsToSelector: @selector(doubleValue)])
            return NO;
        components[0] = [value doubleValue];
        return YES;
    }

    CGFloat numbers[kMaxComponents];
    NSUInteger size = 0;

    if (![value isKindOfClass: [NSValue class]] || [value isKindOfClass: [NSNumber class]])
        return NO;
    NSGetSizeAndAlignment([value objCType], &size, NULL);
    if (size != count * sizeof(CGFloat))
        return NO;
    [value getValue: numbers];
    for (NSUInteger i = 0; i < count; i++)
        components[i] = numbers[i];
    return YES;
}

static double numberDistance(id a, id b)
{
    double p, q;

    if (!readNumbers(a, &p, 1) || !readNumbers(b, &q, 1))
        return 0;
    return fabs(q - p);
}

static double pointDistance(id a, id b)
{
    double p[2], q[2];

    if (!readNumbers(a, p, 2) || !readNumbers(b, q, 2))
        return 0;
    return hypot(q[0] - p[0], q[1] - p[1]);
}

// Where an animation along a path is and which way it goes there, and the ends of the path.
// Every segment takes as long as the others, or as long as its length if the animation is paced.
static BOOL pathPlace(const CARendererAnimation *entry, CGPoint *point, double *angle,
                      CGPoint *first, CGPoint *last)
{
    CAKeyframeAnimation *animation = (CAKeyframeAnimation *) entry->animation;
    CARendererKeyframe place;
    NSUInteger count;
    CAPathSegment *segments = CAPathCopySegments([animation path], &count);
    double *lengths = NULL;

    if (segments == NULL)
        return NO;
    if (isPaced(animation) && (lengths = malloc(count * sizeof(double))) != NULL) {
        for (NSUInteger i = 0; i < count; i++)
            lengths[i] = CAPathSegmentLength(&segments[i], 0, NULL);
    }

    // A discrete animation stays at the start of every segment
    BOOL discrete = [[animation calculationMode] isEqualToString: kCAAnimationDiscrete];
    BOOL found = keyframePlace(entry, discrete ? count : count + 1, lengths, &place);
    if (found) {
        BOOL atEnd = place.from >= count;
        const CAPathSegment *segment = &segments[atEnd ? count - 1 : place.from];
        double t = atEnd ? 1 : place.fraction;

        if (lengths != NULL && !place.holds)
            CAPathSegmentLength(segment, lengths[place.from] * place.fraction, &t);
        *point = CAPathSegmentPoint(segment, t);
        *angle = CAPathSegmentAngle(segment, t);
        *first = segments[0].points[0];
        *last = segments[count - 1].points[3];
    }
    free(lengths);
    free(segments);
    return found;
}

// What follows the property and a dot in a key path below the property, else nil
static NSString *tailOfKeyPath(NSString *keyPath, NSString *property)
{
    NSUInteger length = [property length];

    if ([keyPath length] <= length + 1 || ![keyPath hasPrefix: property] ||
        [keyPath characterAtIndex: length] != '.')
        return nil;
    return [keyPath substringFromIndex: length + 1];
}

// The components a key path below a property stands for, as the "x" of position.x
static BOOL componentsOfKeyPath(NSString *tail, NSUInteger count,
                                NSUInteger *first, NSUInteger *width)
{
    static const struct {
        NSString *tail;
        NSUInteger count, first, width;
    } parts[] = {
        {@"x", 2, 0, 1}, {@"y", 2, 1, 1},
        {@"origin", 4, 0, 2}, {@"origin.x", 4, 0, 1}, {@"origin.y", 4, 1, 1},
        {@"size", 4, 2, 2}, {@"size.width", 4, 2, 1}, {@"size.height", 4, 3, 1},
    };

    for (size_t i = 0; i < sizeof(parts) / sizeof(parts[0]); i++) {
        if (parts[i].count == count && [parts[i].tail isEqualToString: tail]) {
            *first = parts[i].first;
            *width = parts[i].width;
            return YES;
        }
    }
    return NO;
}

// The value an animation gives, `current` being the value without it. NO if it gives none.
// QUIRK (observed on macOS 26.7.3): a cumulative animation adds, for every cycle it has
// completed, the value a cycle ends with, not the difference between its two ends.
static BOOL animatedComponents(const CARendererAnimation *entry, const double *current,
                               double *result, NSUInteger count, ComponentReader read)
{
    CAPropertyAnimation *animation = (CAPropertyAnimation *) entry->animation;
    double first[kMaxComponents], last[kMaxComponents];

    if ([animation isKindOfClass: [CABasicAnimation class]]) {
        CABasicAnimation *basic = (CABasicAnimation *) animation;
        id from = [basic fromValue], to = [basic toValue], by = [basic byValue];
        double change[kMaxComponents];

        if ((from != nil && !read(from, first, count)) ||
            (to != nil && !read(to, last, count)) ||
            (by != nil && !read(by, change, count)))
            return NO;

        double fraction = mediaTimingScale(entry);

        for (NSUInteger i = 0; i < count; i++) {
            if (from == nil)
                first[i] = to != nil && by != nil ? last[i] - change[i] : current[i];
            if (to == nil)
                last[i] = by != nil ? first[i] + change[i] : current[i];
            result[i] = first[i] + (last[i] - first[i]) * fraction;
        }
        if (from == nil && to == nil && by == nil && [animation isAdditive])
            return NO;
    } else if ([animation isKindOfClass: [CAKeyframeAnimation class]] && count == 2 &&
               [(CAKeyframeAnimation *) animation path] != NULL) {
        CGPoint point, start, end;
        double angle;

        if (!pathPlace(entry, &point, &angle, &start, &end))
            return NO;
        result[0] = point.x; result[1] = point.y;
        first[0] = start.x; first[1] = start.y;
        last[0] = end.x; last[1] = end.y;
    } else if ([animation isKindOfClass: [CAKeyframeAnimation class]]) {
        CARendererSpan span;
        double p[4][kMaxComponents];
        NSArray *values = [(CAKeyframeAnimation *) animation values];
        // GUESS: a paced animation of rectangles or colours, for which no distance is documented, shows nothing
        double (*distance)(id, id) = count == 1 ? numberDistance : count == 2 ? pointDistance : NULL;

        if (!keyframeSpan(entry, distance, &span) ||
            !read(span.before, p[0], count) || !read(span.from, p[1], count) ||
            !read(span.to, p[2], count) || !read(span.after, p[3], count) ||
            !read([values objectAtIndex: 0], first, count) ||
            !read([values lastObject], last, count))
            return NO;
        for (NSUInteger i = 0; i < count; i++)
            result[i] = spanValue(&span, p[0][i], p[1][i], p[2][i], p[3][i]);
    } else {
        return NO;
    }

    if ([animation isCumulative]) {
        double cycles;

        animationElapsed(entry, &cycles);
        for (NSUInteger i = 0; i < count; i++)
            result[i] += cycles * ([animation autoreverses] ? first[i] : last[i]);
    }
    return YES;
}

// Applies the animations of a property and of its components to its value, in the order
// they were added: each one works on what those before it gave.
static void animateComponents(CALayer *layer, NSString *property, CFTimeInterval time,
                              double *value, NSUInteger count, ComponentReader read)
{
    CARendererAnimation list[kMaxRendererAnimations];
    NSUInteger animations = rendererAnimations(layer, time, list);

    for (NSUInteger i = 0; i < animations; i++) {
        CAPropertyAnimation *animation = (CAPropertyAnimation *) list[i].animation;
        NSUInteger first = 0, width = count;
        double result[kMaxComponents];

        if (![animation isKindOfClass: [CAPropertyAnimation class]])
            continue;

        // One without a key path animates the property it was added for
        NSString *keyPath = [animation keyPath] ?: list[i].key;

        if (![keyPath isEqualToString: property] &&
            !(read == readNumbers &&
              componentsOfKeyPath(tailOfKeyPath(keyPath, property), count, &first, &width)))
            continue;
        if (!animatedComponents(&list[i], value + first, result, width, read))
            continue;
        for (NSUInteger c = 0; c < width; c++)
            value[first + c] = result[c] + ([animation isAdditive] ? value[first + c] : 0);
    }
}

static CGFloat interpolateFloatInLayerKey(CALayer *layer, NSString *key, BOOL hasAnimations,
                                          CGFloat defaultValue, CFTimeInterval currentTime)
{
    double value = defaultValue;

    if (hasAnimations)
        animateComponents(layer, key, currentTime, &value, 1, readNumbers);
    return value;
}

static CGPoint interpolatePointInLayerKey(CALayer *layer, NSString *key, BOOL hasAnimations,
                                          CGPoint defaultValue, CFTimeInterval currentTime)
{
    double value[2] = {defaultValue.x, defaultValue.y};

    if (hasAnimations)
        animateComponents(layer, key, currentTime, value, 2, readNumbers);
    return CGPointMake(value[0], value[1]);
}

static CGRect interpolateRectInLayerKey(CALayer *layer, NSString *key, BOOL hasAnimations,
                                        CGRect defaultValue, CFTimeInterval currentTime)
{
    double value[4] = {defaultValue.origin.x, defaultValue.origin.y,
                       defaultValue.size.width, defaultValue.size.height};

    if (hasAnimations)
        animateComponents(layer, key, currentTime, value, 4, readNumbers);
    return CGRectMake(value[0], value[1], value[2], value[3]);
}

// The colour is interpolated in the device RGB space and autoreleased.
static CGColorRef interpolateColorInLayerKey(CALayer *layer, NSString *key, BOOL hasAnimations,
                                             CGColorRef defaultValue, CFTimeInterval currentTime)
{
    if (!hasAnimations)
        return defaultValue;

    // No colour is NAN, and so is all that an animation makes of it
    double value[4] = {NAN, NAN, NAN, NAN}, before[4];

    readColor((id) defaultValue, value, 4);
    memcpy(before, value, sizeof(value));
    animateComponents(layer, key, currentTime, value, 4, readColor);
    if (memcmp(before, value, sizeof(value)) == 0 || isnan(value[0]))
        return defaultValue;
    for (int i = 0; i < 4; i++)
        value[i] = MIN(MAX(value[i], 0.0), 1.0);

    CGColorRef color = CGColorCreateGenericRGB(value[0], value[1], value[2], value[3]);
    return (CGColorRef) [(id) color autorelease];
}

// Transforms between from and to. Affine transforms of the plane are taken apart
// into translation, rotation, scale and shear, so that a rotation turns instead
// of collapsing the layer half way; others are blended element by element.
static CATransform3D blendTransforms(CATransform3D from, CATransform3D to,
                                     CGFloat fraction)
{
    if (CATransform3DIsAffine(from) && CATransform3DIsAffine(to)) {
        CGAffineTransform ends[2] = {CATransform3DGetAffineTransform(from),
                                     CATransform3DGetAffineTransform(to)};
        CGFloat sx[2], sy[2], angle[2], shear[2];
        BOOL regular = YES;

        for (int i = 0; i < 2; i++) {
            CGAffineTransform t = ends[i];
            CGFloat determinant = t.a * t.d - t.b * t.c;

            sx[i] = hypot(t.a, t.b);
            if (sx[i] < 1e-9 || fabs(determinant) < 1e-9) {
                regular = NO;
                break;
            }
            angle[i] = atan2(t.b, t.a);
            sy[i] = determinant / sx[i];
            shear[i] = (t.a * t.c + t.b * t.d) / determinant;
        }
        if (regular) {
            CGFloat turn = remainder(angle[1] - angle[0], 2 * M_PI);
            CGFloat x = sx[0] + (sx[1] - sx[0]) * fraction;
            CGFloat y = sy[0] + (sy[1] - sy[0]) * fraction;
            CGFloat r = angle[0] + turn * fraction;
            CGFloat m = shear[0] + (shear[1] - shear[0]) * fraction;
            CGAffineTransform t;

            t.a = x * cos(r);
            t.b = x * sin(r);
            t.c = y * (m * cos(r) - sin(r));
            t.d = y * (m * sin(r) + cos(r));
            t.tx = ends[0].tx + (ends[1].tx - ends[0].tx) * fraction;
            t.ty = ends[0].ty + (ends[1].ty - ends[0].ty) * fraction;
            return CATransform3DMakeAffineTransform(t);
        }
    }

    CATransform3D result;
    const CGFloat *a = &from.m11, *b = &to.m11;
    CGFloat *r = &result.m11;

    for (int i = 0; i < 16; i++)
        r[i] = a[i] + (b[i] - a[i]) * fraction;
    return result;
}

static BOOL readTransform(id value, CATransform3D *transform)
{
    NSUInteger size = 0;

    if (![value isKindOfClass: [NSValue class]])
        return NO;
    NSGetSizeAndAlignment([value objCType], &size, NULL);
    if (size != sizeof(*transform))
        return NO;
    *transform = [value CATransform3DValue];
    return YES;
}

// What an animation of whole transforms gives. byValue and what a cumulative animation adds
// are applied before the value they change.
static BOOL animatedTransform(const CARendererAnimation *entry, CATransform3D current,
                              CATransform3D *result)
{
    CAPropertyAnimation *animation = (CAPropertyAnimation *) entry->animation;
    CATransform3D first = current, last = current;

    if ([animation isKindOfClass: [CABasicAnimation class]]) {
        CABasicAnimation *basic = (CABasicAnimation *) animation;
        id from = [basic fromValue], to = [basic toValue], by = [basic byValue];
        CATransform3D change;

        if ((from == nil && to == nil && by == nil) || (from != nil && !readTransform(from, &first)) ||
            (to != nil && !readTransform(to, &last)) || (by != nil && !readTransform(by, &change)))
            return NO;
        if (by != nil && to == nil)
            last = CATransform3DConcat(change, first);
        else if (by != nil && from == nil)
            first = CATransform3DConcat(CATransform3DInvert(change), last);
        *result = blendTransforms(first, last, mediaTimingScale(entry));
    } else if ([animation isKindOfClass: [CAKeyframeAnimation class]]) {
        NSArray *values = [(CAKeyframeAnimation *) animation values];
        CARendererSpan span;
        CATransform3D a, b;

        // GUESS: the cubic modes go straight from one transform to the next.
        if (!keyframeSpan(entry, NULL, &span) || !readTransform(span.from, &a) || !readTransform(span.to, &b) ||
            !readTransform([values objectAtIndex: 0], &first) || !readTransform([values lastObject], &last))
            return NO;
        *result = blendTransforms(a, b, span.fraction);
    } else {
        return NO;
    }

    if ([animation isCumulative]) {
        double cycles;
        CATransform3D power = [animation autoreverses] ? first : last;

        animationElapsed(entry, &cycles);
        for (uint64_t n = MIN(cycles, 1e15); n > 0; n >>= 1) {
            if (n & 1)
                *result = CATransform3DConcat(power, *result);
            power = CATransform3DConcat(power, power);
        }
    }
    return YES;
}

static BOOL readVector(id value, double *components, NSUInteger count)
{
    if (count == 1)
        return readNumbers(value, components, 1);
    if (![value isKindOfClass: [NSArray class]] || [value count] != count)
        return NO;
    for (NSUInteger i = 0; i < count; i++) {
        if (!readNumbers([value objectAtIndex: i], &components[i], 1))
            return NO;
    }
    return YES;
}

// The transform that a value function makes of the numbers of an animation.
// QUIRK: macOS raises an exception when a value is missing; here the animation shows nothing.
static BOOL functionTransform(const CARendererAnimation *entry, CATransform3D *result)
{
    enum { Translate, Scale, Rotate };
    static const struct {
        NSString *const *name;
        int kind, axis; // axis 3: a number for each
    } functions[] = {
        {&kCAValueFunctionTranslateX, Translate, 0}, {&kCAValueFunctionTranslateY, Translate, 1},
        {&kCAValueFunctionTranslateZ, Translate, 2}, {&kCAValueFunctionTranslate, Translate, 3},
        {&kCAValueFunctionScaleX, Scale, 0}, {&kCAValueFunctionScaleY, Scale, 1},
        {&kCAValueFunctionScaleZ, Scale, 2}, {&kCAValueFunctionScale, Scale, 3},
        {&kCAValueFunctionRotateX, Rotate, 0}, {&kCAValueFunctionRotateY, Rotate, 1},
        {&kCAValueFunctionRotateZ, Rotate, 2},
    };
    NSString *name = [[(CAPropertyAnimation *) entry->animation valueFunction] name];
    const double missing[3] = {NAN, NAN, NAN};

    for (size_t i = 0; i < sizeof(functions) / sizeof(functions[0]); i++) {
        if (![name isEqualToString: *functions[i].name])
            continue;

        int kind = functions[i].kind, axis = functions[i].axis;
        double rest = kind == Scale ? 1 : 0, given[3], v[3] = {rest, rest, rest};

        if (!animatedComponents(entry, missing, given, axis == 3 ? 3 : 1, readVector) || isnan(given[0]))
            return NO;
        if (axis == 3)
            memcpy(v, given, sizeof(v));
        else
            v[axis] = given[0];
        *result = kind == Translate ? CATransform3DMakeTranslation(v[0], v[1], v[2])
                : kind == Scale ? CATransform3DMakeScale(v[0], v[1], v[2])
                                : CATransform3DMakeRotation(given[0], axis == 0, axis == 1, axis == 2);
        return YES;
    }
    return NO;
}

// The transform with the animations of "transform", of its parts (transform.rotation.z,
// transform.scale.x and so on) and of a rotationMode applied, in the order they were added.
static CATransform3D interpolateTransformInLayerKey(CALayer *layer, NSString *key,
                                                    BOOL hasAnimations,
                                                    CATransform3D defaultValue,
                                                    CFTimeInterval currentTime)
{
    if (!hasAnimations)
        return defaultValue;

    CATransform3D result = defaultValue;
    CARendererAnimation list[kMaxRendererAnimations];
    NSUInteger count = rendererAnimations(layer, currentTime, list);

    for (NSUInteger i = 0; i < count; i++) {
        CAPropertyAnimation *animation = (CAPropertyAnimation *) list[i].animation;

        if (![animation isKindOfClass: [CAPropertyAnimation class]])
            continue;

        NSString *keyPath = [animation keyPath] ?: list[i].key, *tail;
        BOOL additive = [animation isAdditive];

        if ([keyPath isEqualToString: key]) {
            CATransform3D value;

            if ([animation valueFunction] != nil ? functionTransform(&list[i], &value)
                                                 : animatedTransform(&list[i], result, &value))
                result = additive ? CATransform3DConcat(value, result) : value;
        } else if ((tail = tailOfKeyPath(keyPath, key)) != nil) {
            double now[2] = {result.m41, result.m42}, value[2];
            CGFloat part;

            if ([tail isEqualToString: @"translation"]) {
                if (animatedComponents(&list[i], now, value, 2, readNumbers)) {
                    result.m41 = value[0] + (additive ? now[0] : 0);
                    result.m42 = value[1] + (additive ? now[1] : 0);
                }
            } else if (CALayerTransformComponent(tail, &result, &part, NO)) {
                now[0] = part;
                if (animatedComponents(&list[i], now, value, 1, readNumbers)) {
                    part = value[0] + (additive ? now[0] : 0);
                    CALayerTransformComponent(tail, &result, &part, YES);
                }
            }
        } else if ([keyPath isEqualToString: @"position"] &&
                   [animation isKindOfClass: [CAKeyframeAnimation class]] &&
                   [(CAKeyframeAnimation *) animation path] != NULL) {
            NSString *mode = [(CAKeyframeAnimation *) animation rotationMode];
            BOOL reverse = [mode isEqualToString: kCAAnimationRotateAutoReverse];
            CGPoint point, first, last;
            double angle;

            if ((reverse || [mode isEqualToString: kCAAnimationRotateAuto]) &&
                pathPlace(&list[i], &point, &angle, &first, &last))
                result = CATransform3DConcat(CATransform3DMakeRotation(angle + (reverse ? M_PI : 0), 0, 0, 1), result);
        }
    }
    return result;
}

void _CALayerApplyAnimations(CALayer *model, CALayer *presentation,
                             CFTimeInterval time)
{
    if (![model darlingHasAnimations])
        return;

    [presentation setAnchorPoint: interpolatePointInLayerKey(
            model, @"anchorPoint", YES, model.anchorPoint, time)];
    [presentation setPosition: interpolatePointInLayerKey(
            model, @"position", YES, model.position, time)];
    [presentation setBounds: interpolateRectInLayerKey(
            model, @"bounds", YES, model.bounds, time)];
    [presentation setContentsRect: interpolateRectInLayerKey(
            model, @"contentsRect", YES, model.contentsRect, time)];
    [presentation setContentsCenter: interpolateRectInLayerKey(
            model, @"contentsCenter", YES, model.contentsCenter, time)];
    [presentation setTransform: interpolateTransformInLayerKey(
            model, @"transform", YES, model.transform, time)];
    [presentation setOpacity: interpolateFloatInLayerKey(
            model, @"opacity", YES, model.opacity, time)];
    [presentation setZPosition: interpolateFloatInLayerKey(
            model, @"zPosition", YES, model.zPosition, time)];
    [presentation setCornerRadius: interpolateFloatInLayerKey(
            model, @"cornerRadius", YES, model.cornerRadius, time)];
    [presentation setBorderWidth: interpolateFloatInLayerKey(
            model, @"borderWidth", YES, model.borderWidth, time)];
    [presentation setBackgroundColor: interpolateColorInLayerKey(
            model, @"backgroundColor", YES, model.backgroundColor, time)];
    [presentation setBorderColor: interpolateColorInLayerKey(
            model, @"borderColor", YES, model.borderColor, time)];
}

// CFLAGS: -fno-objc-arc -framework AppKit -framework QuartzCore
//
// Animations of a transform, of its parts, by a value function and along a path, and the parts
// of a transform that key paths name. The expected values were observed on macOS 26.7.3.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include <stdio.h>

static int failures;
static CALayer *layer;

static void check(int line, const char *what, const CGFloat *got, const double *want, int count) {
    BOOL same = YES;

    for (int i = 0; i < count; i++)
        same = same && fabs(got[i] - want[i]) < 0.005;
    if (same)
        return;
    failures++;
    printf("FAIL line %d: %s:", line, what);
    for (int i = 0; i < count; i++)
        printf(" %.4f (want %.4f)", got[i], want[i]);
    printf("\n");
}

static CALayer *ours(void) {
    CALayer *copy = [[[CALayer alloc] init] autorelease];
    [CATransaction begin]; [CATransaction setDisableActions: YES];
    copy.anchorPoint = layer.anchorPoint; copy.position = layer.position; copy.bounds = layer.bounds; copy.transform = layer.transform;
    copy.cornerRadius = layer.cornerRadius; copy.backgroundColor = layer.backgroundColor; copy.contentsRect = layer.contentsRect;
    _CALayerApplyAnimations(layer, copy, [layer convertTime: CACurrentMediaTime() fromLayer: nil]);
    [CATransaction commit];
    return copy;
}

// Adds the animations in order and returns the presentation layer.
static CALayer *shown(NSArray *animations) {
    int i = 0;

    [layer removeAllAnimations];
    for (CAAnimation *animation in animations)
        [layer addAnimation: animation forKey: [NSString stringWithFormat: @"key%d", i++]];
    [CATransaction flush];
    return ours();
}

#define TRANSFORM(want, ...) do { CATransform3D got = [shown(@[__VA_ARGS__]) transform], wanted = (want); \
    double numbers[16]; for (int n = 0; n < 16; n++) numbers[n] = (&wanted.m11)[n]; \
    check(__LINE__, #__VA_ARGS__, &got.m11, numbers, 16); } while (0)
#define POSITION(wantX, wantY, ...) do { CGPoint got = [shown(@[__VA_ARGS__]) position]; \
    check(__LINE__, #__VA_ARGS__, &got.x, (double[]){wantX, wantY}, 2); } while (0)

// Stopped `time` seconds after it began; it lasts one second.
static id stopped(CAPropertyAnimation *animation, double time) {
    animation.duration = 1;
    animation.speed = 0;
    animation.timeOffset = time;
    animation.timingFunction = [CAMediaTimingFunction functionWithName: kCAMediaTimingFunctionLinear];
    animation.removedOnCompletion = NO;
    return animation;
}

static id basic(NSString *keyPath, id from, id to, id by) {
    CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath: keyPath];

    animation.fromValue = from;
    animation.toValue = to;
    animation.byValue = by;
    return stopped(animation, 0.25);
}

static id frames(NSString *keyPath, NSArray *values) {
    CAKeyframeAnimation *animation = [CAKeyframeAnimation animationWithKeyPath: keyPath];

    animation.values = values;
    return stopped(animation, 0.25);
}

static id additive(CAPropertyAnimation *animation) {
    animation.additive = YES;
    return animation;
}

static id cumulative(CAPropertyAnimation *animation, double time) {
    animation.cumulative = YES;
    animation.repeatCount = 3;
    animation.timeOffset = time;
    return animation;
}

static id function(NSString *name, CAPropertyAnimation *animation) {
    animation.valueFunction = [CAValueFunction functionWithName: name];
    return animation;
}

static id along(CGPathRef path, NSString *mode, double time) {
    CAKeyframeAnimation *animation = [CAKeyframeAnimation animationWithKeyPath: @"position"];

    animation.path = path;
    animation.calculationMode = mode;
    return stopped(animation, time);
}

static id turning(CAKeyframeAnimation *animation, NSString *mode) {
    animation.rotationMode = mode;
    return animation;
}

#define T(transform) [NSValue valueWithCATransform3D: transform]
#define IDENTITY CATransform3DIdentity
#define MOVE(x, y, z) CATransform3DMakeTranslation(x, y, z)
#define SCALE(x, y, z) CATransform3DMakeScale(x, y, z)
#define TURN(angle) CATransform3DMakeRotation(angle, 0, 0, 1)
#define TURNX(angle) CATransform3DMakeRotation(angle, 1, 0, 0)
#define TURNY(angle) CATransform3DMakeRotation(angle, 0, 1, 0)
#define THEN(a, b) CATransform3DConcat(a, b)

static void setModel(CATransform3D transform) {
    [layer removeAllAnimations];
    [CATransaction begin];
    [CATransaction setDisableActions: YES];
    layer.transform = transform;
    [CATransaction commit];
    [CATransaction flush];
}

// Reads the parts of a transform: scale x, y, z and rotation x, y, z
static void parts(int line, CATransform3D transform, double sx, double sy, double sz, double rx, double ry, double rz) {
    NSString *names[] = {@"scale.x", @"scale.y", @"scale.z", @"rotation.x", @"rotation.y", @"rotation.z", @"rotation", @"scale"};
    CGFloat got[8];

    setModel(transform);
    for (int i = 0; i < 8; i++)
        got[i] = ({ CATransform3D m = layer.transform; CGFloat v = 0; CALayerTransformComponent(names[i], &m, &v, NO); v; });
    // A half turn one way is one the other way
    for (int i = 3; i < 7; i++)
        got[i] = fabs(got[i] + M_PI) < 1e-6 ? M_PI : got[i];
    check(line, "parts of a transform", got, (double[]){sx, sy, sz, rx, ry, rz, rz, (sx + sy + sz) / 3}, 8);
}
#define PARTS(...) parts(__LINE__, __VA_ARGS__)

// Sets a part of a transform to 0.7
static void set(int line, CATransform3D transform, NSString *part, CATransform3D want) {
    double numbers[16];

    setModel(transform);
    [CATransaction begin];
    [CATransaction setDisableActions: YES];
    { CATransform3D m = layer.transform; CGFloat v = 0.7; CALayerTransformComponent(part, &m, &v, YES); layer.transform = m; }
    [CATransaction commit];
    CATransform3D got = layer.transform;
    for (int i = 0; i < 16; i++)
        numbers[i] = (&want.m11)[i];
    check(line, [part UTF8String], &got.m11, numbers, 16);
}
#define SET(...) set(__LINE__, __VA_ARGS__)

static void testParts(void) {
    CATransform3D scale = SCALE(2, 3, 4), all = THEN(THEN(THEN(scale, TURNX(.4)), TURNY(.3)), TURN(.5));
    CATransform3D far = IDENTITY;

    far.m34 = -.01;
    PARTS(scale, 2, 3, 4, 0, 0, 0);
    PARTS(THEN(all, MOVE(4, 8, 12)), 2, 3, 4, .4, .3, .5);
    PARTS(THEN(TURN(.5), scale), 2.2692, 2.6441, 4, 0, 0, .6865);
    PARTS(TURNX(3), 1, 1, 1, 3, 0, 0);
    PARTS(TURNY(3), 1, 1, 1, 0, 3, 0);
    PARTS(TURN(3), 1, 1, 1, 0, 0, 3);
    // Several large angles: the one about y is brought below a quarter turn
    PARTS(THEN(TURNX(2.5), TURNY(2.5)), 1, 1, 1, -.6416, .6416, M_PI);
    PARTS(THEN(TURNY(2), TURN(1)), 1, 1, 1, M_PI, 1.1416, -2.1416);
    PARTS(THEN(TURNX(1.5), TURNY(1.6)), 1, 1, 1, -1.6416, 1.5416, M_PI);
    PARTS(THEN(TURNX(1.6), TURNY(1.5)), 1, 1, 1, 1.6, 1.5, 0);
    PARTS(THEN(THEN(TURNX(.4), TURNY(M_PI / 2)), TURN(.3)), 1, 1, 1, .1, M_PI / 2, 0);
    PARTS(SCALE(-2, 3, 1), -2, -3, -1, M_PI, 0, 0);
    PARTS(SCALE(2, -3, 1), -2, -3, -1, 0, M_PI, 0);
    PARTS(SCALE(-1, -1, 1), 1, 1, 1, 0, 0, M_PI);
    PARTS(SCALE(0, 1, 1), 0, 1, 1, 0, 0, 0);
    PARTS(far, 1, 1, 1, 0, 0, 0);

    SET(all, @"scale", THEN(THEN(THEN(SCALE(.7, .7, .7), TURNX(.4)), TURNY(.3)), TURN(.5)));
    SET(all, @"scale.y", THEN(THEN(THEN(SCALE(2, .7, 4), TURNX(.4)), TURNY(.3)), TURN(.5)));
    SET(all, @"rotation.x", THEN(THEN(THEN(scale, TURNX(.7)), TURNY(.3)), TURN(.5)));
    SET(all, @"rotation.y", THEN(THEN(THEN(scale, TURNX(.4)), TURNY(.7)), TURN(.5)));
    SET(all, @"rotation", THEN(THEN(THEN(scale, TURNX(.4)), TURNY(.3)), TURN(.7)));
    SET(THEN(all, MOVE(4, 8, 12)), @"translation.y", THEN(all, MOVE(4, .7, 12)));
    SET(THEN(scale, MOVE(4, 8, 12)), @"rotation.z", THEN(THEN(scale, TURN(.7)), MOVE(4, 8, 12)));
    SET(far, @"rotation.y", THEN(TURNY(.7), far));
    SET(THEN(all, far), @"rotation.x", THEN(THEN(THEN(THEN(scale, TURNX(.7)), TURNY(.3)), TURN(.5)), far));
    SET(THEN(all, far), @"rotation.z", THEN(THEN(THEN(THEN(scale, TURNX(.4)), TURNY(.3)), TURN(.7)), far));
    SET(far, @"scale.z", THEN(SCALE(1, 1, .7), far));
    SET(SCALE(0, 1, 1), @"scale.x", SCALE(.7, 1, 1));
    SET(SCALE(0, 1, 1), @"rotation.z", THEN(SCALE(0, 1, 1), TURN(.7)));
    SET(SCALE(-2, 3, 1), @"scale.x", SCALE(.7, 3, 1));
    SET(SCALE(1, -1, 1), @"rotation.z", THEN(SCALE(1, -1, 1), TURN(.7)));
    if (!CATransform3DIsAffine(layer.transform)) {
        failures++;
        printf("FAIL line %d: a flat transform no longer is after a turn\n", __LINE__);
    }
}

// Part of the way from a turn to a move
static CATransform3D blend(CATransform3D turn, CATransform3D move, double fraction) {
    CATransform3D result = TURN(atan2(turn.m12, turn.m11) * (1 - fraction));

    result.m41 = move.m41 * fraction;
    result.m42 = move.m42 * fraction;
    return result;
}

static void testTransforms(void) {
    NSString *key = @"transform", *turn = @"transform.rotation.z";
    CATransform3D scale = SCALE(2, 3, 1);
    NSValue *turned = T(TURN(1)), *moved = T(MOVE(4, 8, 0));

    // Value functions make a transform of numbers
    setModel(scale);
    TRANSFORM(TURN(.5), function(kCAValueFunctionRotateZ, basic(key, @0, @2, nil)));
    TRANSFORM(TURN(2), function(kCAValueFunctionRotateZ, basic(key, @0, @8, nil)));
    TRANSFORM(TURN(1.5), function(kCAValueFunctionRotateZ, basic(key, @1, nil, @2)));
    TRANSFORM(TURN(-.5), function(kCAValueFunctionRotateZ, basic(key, nil, @1, @2)));
    TRANSFORM(TURN(1), function(kCAValueFunctionRotateZ, frames(key, @[@0, @2, @4])));
    TRANSFORM(TURN(2.5), cumulative(function(kCAValueFunctionRotateZ, basic(key, @0, @2, nil)), 1.25));
    TRANSFORM(THEN(TURN(1), scale), additive(function(kCAValueFunctionRotateZ, basic(key, @1, @1, nil))));
    TRANSFORM(TURNX(.5), function(kCAValueFunctionRotateX, basic(key, @0, @2, nil)));
    TRANSFORM(TURNY(.5), function(kCAValueFunctionRotateY, basic(key, @0, @2, nil)));
    TRANSFORM(SCALE(1.5, 1, 1), function(kCAValueFunctionScaleX, basic(key, @1, @3, nil)));
    TRANSFORM(SCALE(1.5, 2, 3), function(kCAValueFunctionScale, basic(key, @[@1, @1, @1], @[@3, @5, @9], nil)));
    TRANSFORM(MOVE(0, 2, 0), function(kCAValueFunctionTranslateY, basic(key, @0, @8, nil)));
    TRANSFORM(MOVE(1, 2, 3), function(kCAValueFunctionTranslate, basic(key, @[@0, @0, @0], @[@4, @8, @12], nil)));

    // Transforms: additive ones, and byValue, go before the value they change
    TRANSFORM(THEN(MOVE(4, 8, 0), scale), additive(basic(key, moved, moved, nil)));
    TRANSFORM(THEN(MOVE(1, 2, 0), scale), basic(key, nil, nil, moved));
    TRANSFORM(THEN(MOVE(-3, -6, 0), TURN(1)), basic(key, nil, turned, moved));
    TRANSFORM(THEN(MOVE(4, 8, 0), TURN(1)), basic(key, turned, turned, nil), additive(basic(key, moved, moved, nil)));
    TRANSFORM(THEN(TURN(1), THEN(MOVE(4, 8, 0), scale)),
              additive(basic(key, moved, moved, nil)), additive(basic(key, turned, turned, nil)));
    TRANSFORM(TURN(1.25), cumulative(basic(key, T(IDENTITY), turned, nil), 1.25));
    TRANSFORM(THEN(TURN(1), MOVE(4, 8, 0)), cumulative(basic(key, moved, turned, nil), 1));
    TRANSFORM(THEN(TURN(2), MOVE(4, 8, 0)), cumulative(basic(key, moved, turned, nil), 2));
    TRANSFORM(THEN(MOVE(8, 16, 0), TURN(1)), cumulative(basic(key, turned, moved, nil), 2));
    CABasicAnimation *back = cumulative(basic(key, turned, moved, nil), 2.25);
    back.autoreverses = YES;
    TRANSFORM(THEN(TURN(1), blend(TURN(1), MOVE(4, 8, 0), .25)), back);
    TRANSFORM(MOVE(5, 0, 0), frames(key, @[T(IDENTITY), T(MOVE(10, 0, 0)), T(MOVE(40, 0, 0))]));

    // Parts, which leave the others alone, in order with whole transforms
    TRANSFORM(THEN(scale, TURN(.25)), basic(turn, nil, @1, nil));
    TRANSFORM(THEN(scale, TURN(.25)), basic(turn, nil, nil, @1));
    TRANSFORM(THEN(scale, TURN(1.25)), cumulative(basic(turn, @0, @1, nil), 1.25));
    TRANSFORM(SCALE(2.5, 3, 1), basic(@"transform.scale.x", nil, @4, nil));
    TRANSFORM(SCALE(2.5, 2.5, 2.5), additive(basic(@"transform.scale", @.5, @.5, nil)));
    TRANSFORM(THEN(scale, MOVE(2, 0, 0)), basic(@"transform.translation.x", nil, @8, nil));
    TRANSFORM(THEN(scale, MOVE(8, 0, 0)), additive(basic(@"transform.translation.x", @8, @8, nil)));
    TRANSFORM(THEN(scale, MOVE(2, 1, 0)), basic(@"transform.translation", nil, [NSValue valueWithSize: NSMakeSize(8, 4)], nil));
    TRANSFORM(MOVE(4, 8, 0), basic(turn, @1, @1, nil), basic(key, moved, moved, nil));
    TRANSFORM(THEN(TURN(1), MOVE(4, 8, 0)), basic(key, moved, moved, nil), basic(turn, @1, @1, nil));
}

static void testPaths(void) {
    NSString *linear = kCAAnimationLinear, *paced = kCAAnimationPaced, *discrete = kCAAnimationDiscrete;
    NSString *forward = kCAAnimationRotateAuto, *backward = kCAAnimationRotateAutoReverse;
    CGMutablePathRef lines = CGPathCreateMutable(), curves = CGPathCreateMutable(), two = CGPathCreateMutable();
    CGMutablePathRef one = CGPathCreateMutable(), cusp = CGPathCreateMutable();
    CGPathRef ellipse = CGPathCreateWithEllipseInRect(CGRectMake(0, 0, 40, 20), NULL);

    CGPathMoveToPoint(lines, NULL, 0, 0);
    CGPathAddLineToPoint(lines, NULL, 10, 0);
    CGPathAddLineToPoint(lines, NULL, 10, 30);
    CGPathMoveToPoint(curves, NULL, 0, 0);
    CGPathAddCurveToPoint(curves, NULL, 0, 40, 40, 40, 40, 0);
    CGPathAddQuadCurveToPoint(curves, NULL, 60, 0, 80, 0);
    CGPathCloseSubpath(curves);
    CGPathMoveToPoint(two, NULL, 0, 0);
    CGPathAddLineToPoint(two, NULL, 10, 0);
    CGPathMoveToPoint(two, NULL, 50, 50);
    CGPathAddLineToPoint(two, NULL, 50, 90);
    CGPathMoveToPoint(one, NULL, 5, 6);
    CGPathMoveToPoint(cusp, NULL, 0, 0);
    CGPathAddCurveToPoint(cusp, NULL, 0, 0, 0, 40, 40, 40);

    setModel(IDENTITY);
    // Every segment takes as long as the others
    POSITION(2.5, 0, along(lines, linear, .125));
    POSITION(10, 7.5, along(lines, linear, .625));
    POSITION(12.6566, 28.1252, along(curves, linear, .125));
    POSITION(45, 0, along(curves, linear, .375));
    POSITION(30, 0, along(curves, linear, .875));
    POSITION(50, 60, along(two, linear, .625));
    POSITION(5.8579, 2.9289, along(ellipse, linear, .5));
    POSITION(40, 10, along(ellipse, linear, .9));
    // or as long as it is long
    POSITION(5, 0, along(lines, paced, .125));
    POSITION(10, 15, along(lines, paced, .625));
    // (macOS measures a curve roughly: it shows 7.0542, 23.5117 here, the exact place is 7.0272, 23.4796)
    CGPoint place = [shown(@[along(curves, paced, .125)]) position];
    if (hypot(place.x - 7.0272, place.y - 23.4796) > .05) {
        failures++;
        printf("FAIL line %d: paced along a curve: %.4f %.4f\n", __LINE__, place.x, place.y);
    }
    POSITION(50, 58.75, along(two, paced, .375));
    POSITION(34.1162, 17.084, along(ellipse, paced, .1));
    // or stays at its start
    POSITION(0, 0, along(lines, discrete, .375));
    POSITION(10, 0, along(lines, discrete, .625));
    POSITION(80, 0, along(curves, discrete, .875));
    // Key times and timing functions are those of the segments
    CAKeyframeAnimation *timed = along(lines, linear, .25);
    timed.keyTimes = @[@0, @.75, @1];
    POSITION(3.3333, 0, timed);
    timed = along(lines, linear, .25);
    timed.timingFunctions = @[[CAMediaTimingFunction functionWithName: kCAMediaTimingFunctionEaseIn],
                              [CAMediaTimingFunction functionWithName: kCAMediaTimingFunctionLinear]];
    POSITION(3.1536, 0, timed);
    timed = along(lines, linear, .25);
    timed.values = @[[NSValue valueWithPoint: NSMakePoint(7, 7)], [NSValue valueWithPoint: NSMakePoint(7, 7)]];
    POSITION(5, 0, timed);
    POSITION(55, 60, additive(along(lines, linear, .25)));
    POSITION(15, 30, cumulative(along(lines, linear, 0), 1.25));
    POSITION(50, 60, along(one, linear, .25));

    // rotationMode turns the layer along the path
    TRANSFORM(IDENTITY, along(lines, linear, .75));
    TRANSFORM(TURN(M_PI / 2), turning(along(lines, linear, .75), forward));
    TRANSFORM(TURN(-M_PI / 2), turning(along(lines, linear, .75), backward));
    TRANSFORM(TURN(M_PI / 2), turning(along(lines, linear, .5), forward));
    TRANSFORM(TURN(2.678), turning(along(ellipse, linear, .1), forward));
    TRANSFORM(IDENTITY, turning(along(ellipse, linear, .9), forward));
    // A curve that starts with a control point on its start has no direction there
    TRANSFORM(IDENTITY, turning(along(cusp, linear, 0), forward));
    TRANSFORM(TURN(1.5657), turning(along(cusp, linear, .01), forward));
    setModel(SCALE(2, 3, 1));
    TRANSFORM(THEN(TURN(M_PI / 2), SCALE(2, 3, 1)), turning(along(lines, linear, .75), forward));
    TRANSFORM(THEN(TURN(M_PI / 2), MOVE(4, 8, 0)),
              basic(@"transform", T(MOVE(4, 8, 0)), T(MOVE(4, 8, 0)), nil), turning(along(lines, linear, .75), forward));
    TRANSFORM(MOVE(4, 8, 0),
              turning(along(lines, linear, .75), forward), basic(@"transform", T(MOVE(4, 8, 0)), T(MOVE(4, 8, 0)), nil));

    CGPathRelease(lines);
    CGPathRelease(curves);
    CGPathRelease(two);
    CGPathRelease(one);
    CGPathRelease(cusp);
    CGPathRelease(ellipse);
}

int main(void) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSWindow *window = [[NSWindow alloc] initWithContentRect: NSMakeRect(0, 0, 200, 200)
                                                       styleMask: NSBorderlessWindowMask
                                                         backing: NSBackingStoreBuffered
                                                           defer: NO];
        [[window contentView] setWantsLayer: YES];
        [window orderFront: nil];
        [CATransaction begin];
        [CATransaction setDisableActions: YES];
        layer = [CALayer layer];
        layer.bounds = CGRectMake(0, 0, 20, 30);
        layer.position = CGPointMake(50, 60);
        [[[window contentView] layer] addSublayer: layer];
        [CATransaction commit];
        [CATransaction flush];

        testParts();
        testTransforms();
        testPaths();
        [layer removeAllAnimations];
        [window release];
    }
    puts(failures == 0 ? "PASSED" : "FAILED");
    return failures != 0;
}
