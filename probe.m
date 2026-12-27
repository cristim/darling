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
BOOL CALayerTransformComponent(NSString *tail, CATransform3D *t, CGFloat *value, BOOL set) {
    CGFloat v = set ? *value : 0;

    if ([tail isEqualToString: @"scale"] || [tail isEqualToString: @"scale.x"]) {
        if (set) { t->m11 = v; if ([tail isEqualToString: @"scale"]) { t->m22 = v; t->m33 = v; } }
        else *value = t->m11;
    } else if ([tail isEqualToString: @"scale.y"]) {
        if (set) t->m22 = v; else *value = t->m22;
    } else if ([tail isEqualToString: @"scale.z"]) {
        if (set) t->m33 = v; else *value = t->m33;
    } else if ([tail isEqualToString: @"rotation"] || [tail isEqualToString: @"rotation.z"]) {
        if (set) { t->m11 = cos(v); t->m12 = sin(v); t->m21 = -sin(v); t->m22 = cos(v); }
        else *value = atan2(t->m12, t->m11);
    } else if ([tail isEqualToString: @"rotation.x"]) {
        if (set) { t->m22 = cos(v); t->m23 = sin(v); t->m32 = -sin(v); t->m33 = cos(v); }
        else *value = atan2(t->m23, t->m22);
    } else if ([tail isEqualToString: @"rotation.y"]) {
        if (set) { t->m11 = cos(v); t->m13 = -sin(v); t->m31 = sin(v); t->m33 = cos(v); }
        else *value = atan2(-t->m13, t->m11);
    } else if ([tail isEqualToString: @"translation.x"]) {
        if (set) t->m41 = v; else *value = t->m41;
    } else if ([tail isEqualToString: @"translation.y"]) {
        if (set) t->m42 = v; else *value = t->m42;
    } else if ([tail isEqualToString: @"translation.z"]) {
        if (set) t->m43 = v; else *value = t->m43;
    } else {
        return NO;
    }
    return YES;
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

// The position of the animation within its duration at the given time, in seconds,
// by the CAMediaTiming rules: the local time is (time - beginTime) * speed +
// timeOffset, a cycle is the duration (twice it with autoreverses) and the
// animation holds its end state after the active duration. beginTime is set by
// the first animation frame; a render before that (e.g. from a view display)
// shows the start value, unless the animation is paused at a time offset.
static CFTimeInterval animationElapsed(const CARendererAnimation *entry)
{
    CAAnimation *animation = entry->animation;
    CFTimeInterval duration = entry->duration;
    float speed = [animation speed];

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
    float repeatCount = [animation repeatCount];
    CFTimeInterval total = [animation repeatDuration];
    if (!(total > 0))
        total = cycle * (repeatCount > 0 ? repeatCount : 1);

    if (local >= total) {
        local = fmod(total, cycle);
        if (local == 0)
            local = cycle;
    } else {
        local = fmod(local, cycle);
    }
    return local > duration ? cycle - local : local;
}

static CGFloat mediaTimingScale(const CARendererAnimation *entry)
{
    CAAnimation *animation = entry->animation;
    CFTimeInterval duration = entry->duration;

    if (duration <= 0)
        return entry->begin == 0 && [animation speed] != 0 ? 0 : 1;

    CFTimeInterval elapsed = animationElapsed(entry);
    if ([animation isKindOfClass: [CASpringAnimation class]])
        return [(CASpringAnimation *) animation darlingSpring: elapsed];

    double zeroToOne = MIN(MAX(elapsed / duration, 0.0), 1.0);
    CAMediaTimingFunction *function = [animation timingFunction];

    if (function == nil)
        function = [CAMediaTimingFunction
                functionWithName: kCAMediaTimingFunctionDefault];

    return applyMediaTimingFunction(function, zeroToOne);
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
    CFTimeInterval elapsed = animationElapsed(parent);

    if (parent->duration > 0 && [group timingFunction] != nil)
        elapsed = parent->duration * applyMediaTimingFunction(
                [group timingFunction],
                MIN(MAX(elapsed / parent->duration, 0.0), 1.0));

    for (CAAnimation *member in [group animations]) {
        CFTimeInterval begin = [member beginTime];
        CFTimeInterval duration = [member duration];
        NSString *fill = [member fillMode];

        if (!(duration > 0))
            duration = parent->duration;

        CFTimeInterval cycle = [member autoreverses] ? duration * 2 : duration;
        CFTimeInterval total = [member repeatDuration];
        float speed = [member speed];

        if (!(total > 0))
            total = cycle * ([member repeatCount] > 0 ? [member repeatCount] : 1);
        if (elapsed < begin &&
            !([fill isEqualToString: kCAFillModeBackwards] ||
              [fill isEqualToString: kCAFillModeBoth]))
            continue;
        if (speed > 0 && (elapsed - begin) * speed + [member timeOffset] > total &&
            !([fill isEqualToString: kCAFillModeForwards] ||
              [fill isEqualToString: kCAFillModeBoth]))
            continue;

        // Shifted by one so that a member starting with the group is not
        // taken for one that has not begun.
        CARendererAnimation entry = {member, nil, begin + 1, elapsed + 1, duration};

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

        if ([animation isKindOfClass: [CAAnimationGroup class]])
            count = addGroupMembers((CAAnimationGroup *) animation, &entry,
                                    list, count, 0);
        else if (count < kMaxRendererAnimations)
            list[count++] = entry;
    }
    return count;
}

// The animation that drives a property: the one added under the property's name,
// else one whose keyPath is the property (an explicit animation may be added
// under any key).
static BOOL animationForProperty(CALayer *layer, NSString *property,
                                 CFTimeInterval time, CARendererAnimation *result)
{
    CARendererAnimation list[kMaxRendererAnimations];
    NSUInteger count = rendererAnimations(layer, time, list);
    BOOL found = NO;

    for (NSUInteger i = 0; i < count; i++) {
        CAAnimation *candidate = list[i].animation;
        NSString *keyPath = [candidate isKindOfClass: [CAPropertyAnimation class]]
                ? [(CAPropertyAnimation *) candidate keyPath] : nil;

        if ([list[i].key isEqualToString: property] &&
            (keyPath == nil || [keyPath isEqualToString: property])) {
            *result = list[i];
            return YES;
        }
        if (!found && [keyPath isEqualToString: property]) {
            *result = list[i];
            found = YES;
        }
    }
    return found;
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

// The two values a keyframe animation is between at the given time and how far
// through that span it is; for the cubic modes also their neighbours and the
// shape parameters of the spline. NO, so that the caller leaves the layer at its
// model value, for what is not covered: a path (the docs say values are then
// ignored), fewer than two values (an animation of one value shows nothing), and
// a paced animation of values without a distance.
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
static BOOL keyframeSpan(const CARendererAnimation *entry,
                         double (*distance)(id, id), CARendererSpan *span)
{
    CAKeyframeAnimation *animation = (CAKeyframeAnimation *) entry->animation;
    if ([animation path] != NULL)
        return NO;

    NSArray *values = [animation values];
    NSUInteger count = [values count];
    NSString *mode = [animation calculationMode];
    BOOL discrete = [mode isEqualToString: kCAAnimationDiscrete];
    BOOL paced = [mode isEqualToString: kCAAnimationPaced] ||
                 [mode isEqualToString: kCAAnimationCubicPaced];
    BOOL cubic = [mode isEqualToString: kCAAnimationCubic] ||
                 [mode isEqualToString: kCAAnimationCubicPaced];

    if (count < 2 || (!discrete && !paced && !cubic &&
                      ![mode isEqualToString: kCAAnimationLinear]))
        return NO;
    if (paced && distance == NULL)
        return NO;

    CFTimeInterval duration = entry->duration;
    double progress = 0;
    // As for the basic animations, nothing has started before beginTime is set.
    if (entry->begin != 0 || [animation speed] == 0)
        progress = duration > 0
                ? MIN(MAX(animationElapsed(entry) / duration, 0.0), 1.0)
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

    if (paced) {
        double total = 0;
        times[0] = 0;
        for (NSUInteger i = 1; i < count; i++) {
            total += distance([values objectAtIndex: i - 1],
                              [values objectAtIndex: i]);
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

    NSUInteger before = 0, from = 0, to = 0, after = 0;

    memset(span, 0, sizeof(*span));
    if (discrete) {
        // the value of a span holds from its key time until the next
        before = from = to = after = spanAtProgress(times, knots - 1, progress);
    } else if (progress <= times[0]) {
        before = from = to = after = 0;
    } else if (progress >= times[knots - 1]) {
        before = from = to = after = knots - 1;
    } else {
        from = spanAtProgress(times, knots - 1, progress);
        to = from + 1;
        before = from > 0 ? from - 1 : from;
        after = to + 1 < knots ? to + 1 : to;

        double start = times[from], end = times[to];
        double local = end > start ? (progress - start) / (end - start) : 1;
        NSArray *functions = paced ? nil : [animation timingFunctions];

        if (from < [functions count])
            local = applyMediaTimingFunction([functions objectAtIndex: from],
                                             local);
        span->fraction = local;
        span->cubic = cubic;
    }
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
    if (times != stackTimes)
        free(times);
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

static double spanFloat(const CARendererSpan *span)
{
    return spanValue(span, [span->before doubleValue], [span->from doubleValue],
                     [span->to doubleValue], [span->after doubleValue]);
}

static CGPoint spanPoint(const CARendererSpan *span)
{
    CGPoint a = [span->before pointValue], b = [span->from pointValue];
    CGPoint c = [span->to pointValue], d = [span->after pointValue];

    return CGPointMake(spanValue(span, a.x, b.x, c.x, d.x),
                       spanValue(span, a.y, b.y, c.y, d.y));
}

static CGRect spanRect(const CARendererSpan *span)
{
    CGRect a = [span->before rectValue], b = [span->from rectValue];
    CGRect c = [span->to rectValue], d = [span->after rectValue];

    return CGRectMake(
            spanValue(span, a.origin.x, b.origin.x, c.origin.x, d.origin.x),
            spanValue(span, a.origin.y, b.origin.y, c.origin.y, d.origin.y),
            spanValue(span, a.size.width, b.size.width, c.size.width, d.size.width),
            spanValue(span, a.size.height, b.size.height, c.size.height, d.size.height));
}

static double floatDistance(id a, id b) {
    return fabs([b floatValue] - [a floatValue]);
}

static double pointDistance(id a, id b) {
    CGPoint pa = [a pointValue], pb = [b pointValue];
    return hypot(pb.x - pa.x, pb.y - pa.y);
}

static CGFloat interpolateFloatInLayerKey(CALayer *layer, NSString *key,
                                          BOOL hasAnimations,
                                          CGFloat defaultValue,
                                          CFTimeInterval currentTime)
{
    if (!hasAnimations)
        return defaultValue;

    CARendererAnimation entry;

    if (!animationForProperty(layer, key, currentTime, &entry))
        return defaultValue;

    CAAnimation *animation = entry.animation;

    if ([animation isKindOfClass: [CABasicAnimation class]]) {
        CABasicAnimation *basic = (CABasicAnimation *) animation;

        id fromValue = [basic fromValue];
        id toValue = [basic toValue];

        CGFloat fromFloat = [fromValue floatValue];
        CGFloat toFloat = toValue != nil ? [toValue floatValue] : defaultValue;

        CGFloat resultFloat;
        double timingScale = mediaTimingScale(&entry);

        resultFloat = fromFloat + (toFloat - fromFloat) * timingScale;

        return resultFloat;
    }

    if ([animation isKindOfClass: [CAKeyframeAnimation class]]) {
        CARendererSpan span;

        if (keyframeSpan(&entry, floatDistance, &span))
            return spanFloat(&span);
        // a keyframe animation this renderer does not interpolate
        return defaultValue;
    }

    return 0;
}

static CGPoint interpolatePointInLayerKey(CALayer *layer, NSString *key,
                                          BOOL hasAnimations,
                                          CGPoint defaultValue,
                                          CFTimeInterval currentTime)
{
    if (!hasAnimations)
        return defaultValue;

    CARendererAnimation entry;

    if (!animationForProperty(layer, key, currentTime, &entry))
        return defaultValue;

    CAAnimation *animation = entry.animation;

    if ([animation isKindOfClass: [CABasicAnimation class]]) {
        CABasicAnimation *basic = (CABasicAnimation *) animation;

        id fromValue = [basic fromValue];
        id toValue = [basic toValue];

        CGPoint fromPoint = [fromValue pointValue];
        CGPoint toPoint = toValue != nil ? [toValue pointValue] : defaultValue;

        CGPoint resultPoint;
        double timingScale = mediaTimingScale(&entry);

        resultPoint.x = fromPoint.x + (toPoint.x - fromPoint.x) * timingScale;
        resultPoint.y = fromPoint.y + (toPoint.y - fromPoint.y) * timingScale;

        return resultPoint;
    }

    if ([animation isKindOfClass: [CAKeyframeAnimation class]]) {
        CARendererSpan span;

        if (keyframeSpan(&entry, pointDistance, &span))
            return spanPoint(&span);
        // a keyframe animation this renderer does not interpolate
        return defaultValue;
    }

    return CGPointMake(0, 0);
}

static CGRect interpolateRectInLayerKey(CALayer *layer, NSString *key,
                                        BOOL hasAnimations,
                                        CGRect defaultValue,
                                        CFTimeInterval currentTime)
{
    if (!hasAnimations)
        return defaultValue;

    CARendererAnimation entry;

    if (!animationForProperty(layer, key, currentTime, &entry))
        return defaultValue;

    CAAnimation *animation = entry.animation;

    if ([animation isKindOfClass: [CABasicAnimation class]]) {
        CABasicAnimation *basic = (CABasicAnimation *) animation;

        id fromValue = [basic fromValue];
        id toValue = [basic toValue];

        CGRect fromRect = [fromValue rectValue];
        CGRect toRect = toValue != nil ? [toValue rectValue] : defaultValue;

        double timingScale = mediaTimingScale(&entry);

        CGRect resultRect;

        resultRect.origin.x =
                fromRect.origin.x +
                (toRect.origin.x - fromRect.origin.x) * timingScale;
        resultRect.origin.y =
                fromRect.origin.y +
                (toRect.origin.y - fromRect.origin.y) * timingScale;
        resultRect.size.width =
                fromRect.size.width +
                (toRect.size.width - fromRect.size.width) * timingScale;
        resultRect.size.height =
                fromRect.size.height +
                (toRect.size.height - fromRect.size.height) * timingScale;

        return resultRect;
    }

    if ([animation isKindOfClass: [CAKeyframeAnimation class]]) {
        CARendererSpan span;

        if (keyframeSpan(&entry, NULL, &span))
            return spanRect(&span);
        // a keyframe animation this renderer does not interpolate
        return defaultValue;
    }

    return CGRectMake(0, 0, 0, 0);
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

// Colours between from and to, in the device RGB space. A missing end is the
// other one, fully transparent. The result is autoreleased or one of the ends.
static CGColorRef blendColors(CGColorRef from, CGColorRef to, CGFloat fraction)
{
    CGFloat a[4], b[4], r[4];
    BOOL haveFrom = rgbaComponents(from, a);
    BOOL haveTo = rgbaComponents(to, b);

    if (!haveFrom && !haveTo)
        return to;
    if (!haveFrom) {
        memcpy(a, b, sizeof(a));
        a[3] = 0;
    }
    if (!haveTo) {
        memcpy(b, a, sizeof(b));
        b[3] = 0;
    }
    for (int i = 0; i < 4; i++)
        r[i] = a[i] + (b[i] - a[i]) * fraction;

    CGColorRef color = CGColorCreateGenericRGB(r[0], r[1], r[2], r[3]);
    return (CGColorRef) [(id) color autorelease];
}

static CGColorRef blendSpanColors(const CARendererSpan *span)
{
    CGFloat c[4][4], r[4];

    if (!span->cubic ||
        !rgbaComponents((CGColorRef) span->before, c[0]) ||
        !rgbaComponents((CGColorRef) span->from, c[1]) ||
        !rgbaComponents((CGColorRef) span->to, c[2]) ||
        !rgbaComponents((CGColorRef) span->after, c[3]))
        return blendColors((CGColorRef) span->from, (CGColorRef) span->to,
                           span->fraction);

    for (int i = 0; i < 4; i++)
        r[i] = MIN(MAX(spanValue(span, c[0][i], c[1][i], c[2][i], c[3][i]), 0.0), 1.0);

    CGColorRef color = CGColorCreateGenericRGB(r[0], r[1], r[2], r[3]);
    return (CGColorRef) [(id) color autorelease];
}

static CGColorRef interpolateColorInLayerKey(CALayer *layer, NSString *key,
                                             BOOL hasAnimations,
                                             CGColorRef defaultValue,
                                             CFTimeInterval currentTime)
{
    if (!hasAnimations)
        return defaultValue;

    CARendererAnimation entry;

    if (!animationForProperty(layer, key, currentTime, &entry))
        return defaultValue;

    CAAnimation *animation = entry.animation;

    if ([animation isKindOfClass: [CABasicAnimation class]]) {
        CABasicAnimation *basic = (CABasicAnimation *) animation;
        CGColorRef to = (CGColorRef) [basic toValue];

        return blendColors((CGColorRef) [basic fromValue],
                           to != NULL ? to : defaultValue,
                           mediaTimingScale(&entry));
    }
    if ([animation isKindOfClass: [CAKeyframeAnimation class]]) {
        CARendererSpan span;

        if (keyframeSpan(&entry, NULL, &span))
            return blendSpanColors(&span);
    }
    return defaultValue;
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

// The transform with the animations of "transform" and then of its key paths
// (transform.rotation.z, transform.scale.x and so on) applied.
static CATransform3D interpolateTransformInLayerKey(CALayer *layer, NSString *key,
                                                    BOOL hasAnimations,
                                                    CATransform3D defaultValue,
                                                    CFTimeInterval currentTime)
{
    if (!hasAnimations)
        return defaultValue;

    CATransform3D result = defaultValue;
    CARendererAnimation entry;
    CAAnimation *animation =
            animationForProperty(layer, key, currentTime, &entry) ? entry.animation : nil;

    if ([animation isKindOfClass: [CABasicAnimation class]]) {
        CABasicAnimation *basic = (CABasicAnimation *) animation;
        id from = [basic fromValue], to = [basic toValue];

        result = blendTransforms(
                from != nil ? [from CATransform3DValue] : defaultValue,
                to != nil ? [to CATransform3DValue] : defaultValue,
                mediaTimingScale(&entry));
    } else if ([animation isKindOfClass: [CAKeyframeAnimation class]]) {
        CARendererSpan span;

        // GUESS: the cubic modes go straight from one transform to the next.
        if (keyframeSpan(&entry, NULL, &span))
            result = blendTransforms([span.from CATransform3DValue],
                                     [span.to CATransform3DValue], span.fraction);
    }

    NSString *prefix = [key stringByAppendingString: @"."];
    CARendererAnimation list[kMaxRendererAnimations];
    NSUInteger count = rendererAnimations(layer, currentTime, list);

    for (NSUInteger i = 0; i < count; i++) {
        CAAnimation *part = list[i].animation;
        if (![part isKindOfClass: [CAPropertyAnimation class]])
            continue;
        NSString *path = [(CAPropertyAnimation *) part keyPath];
        if (![path hasPrefix: prefix])
            continue;

        NSString *component = [path substringFromIndex: [prefix length]];
        CGFloat model = 0;
        if (!CALayerTransformComponent(component, &result, &model, NO))
            continue;

        CGFloat value = model;
        if ([part isKindOfClass: [CABasicAnimation class]]) {
            id from = [(CABasicAnimation *) part fromValue];
            id to = [(CABasicAnimation *) part toValue];
            CGFloat a = from != nil ? [from doubleValue] : model;
            CGFloat b = to != nil ? [to doubleValue] : model;

            value = a + (b - a) * mediaTimingScale(&list[i]);
        } else if ([part isKindOfClass: [CAKeyframeAnimation class]]) {
            CARendererSpan span;

            if (keyframeSpan(&list[i], floatDistance, &span))
                value = spanFloat(&span);
        }
        CALayerTransformComponent(component, &result, &value, YES);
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
// The values a presentation layer shows for the documented options of property animations:
// fromValue, toValue and byValue in every combination, additive and cumulative, several
// animations of a property, key paths of a component, and time outside the active duration.
// The expected values were observed on macOS 26.7.3.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <math.h>
#include <stdio.h>

static int failures;
static CALayer *layer;

static void check(int line, const char *what, const CGFloat *got, const double *want, int count) {
    BOOL same = got != NULL;

    for (int i = 0; same && i < count; i++)
        same = fabs(got[i] - want[i]) < 0.002;
    if (same)
        return;
    failures++;
    printf("FAIL line %d: %s:", line, what);
    for (int i = 0; i < count; i++)
        printf(" %.4f (want %.4f)", got != NULL ? got[i] : NAN, want[i]);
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

#define RADIUS(want, ...) do { CGFloat got = [shown(@[__VA_ARGS__]) cornerRadius]; \
    check(__LINE__, #__VA_ARGS__, &got, (double[]){want}, 1); } while (0)
#define POSITION(wantX, wantY, ...) do { CGPoint got = [shown(@[__VA_ARGS__]) position]; \
    check(__LINE__, #__VA_ARGS__, &got.x, (double[]){wantX, wantY}, 2); } while (0)
#define BOUNDS(wantX, wantY, wantW, wantH, ...) do { CGRect got = [shown(@[__VA_ARGS__]) bounds]; \
    check(__LINE__, #__VA_ARGS__, &got.origin.x, (double[]){wantX, wantY, wantW, wantH}, 4); } while (0)
#define COLOR(r, g, b, a, ...) do { CGColorRef got = [shown(@[__VA_ARGS__]) backgroundColor]; \
    check(__LINE__, #__VA_ARGS__, got != NULL ? CGColorGetComponents(got) : NULL, (double[]){r, g, b, a}, 4); } while (0)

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

static id reversing(CAPropertyAnimation *animation) {
    animation.autoreverses = YES;
    return animation;
}

// Began `ago` seconds ago and runs
static id running(CAPropertyAnimation *animation, double ago, NSString *fillMode) {
    animation.speed = 1;
    animation.timeOffset = 0;
    animation.beginTime = CACurrentMediaTime() - ago;
    animation.fillMode = fillMode;
    return animation;
}

static id lasting(CAPropertyAnimation *animation, double duration, float repeatCount) {
    animation.duration = duration;
    animation.repeatCount = repeatCount;
    return animation;
}

// A group of one that lasts as long as its member and began `ago` seconds ago
static id grouped(CAPropertyAnimation *member, double duration, double ago) {
    CAAnimationGroup *group = [CAAnimationGroup animation];

    member.speed = 1;
    member.timeOffset = 0;
    member.duration = duration;
    group.animations = @[member];
    group.duration = duration;
    group.beginTime = CACurrentMediaTime() - ago;
    group.fillMode = kCAFillModeForwards;
    group.removedOnCompletion = NO;
    return group;
}

#define P(x, y) [NSValue valueWithPoint: NSMakePoint(x, y)]
#define R(x, y, w, h) [NSValue valueWithRect: NSMakeRect(x, y, w, h)]

static id color(CGFloat red, CGFloat green, CGFloat blue, CGFloat alpha) {
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGColorRef made = CGColorCreate(space, (CGFloat[]){red, green, blue, alpha});

    CGColorSpaceRelease(space);
    return [(id) made autorelease];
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
        layer.cornerRadius = 10;
        layer.backgroundColor = (CGColorRef) color(.2, .4, .6, .5);
        [[[window contentView] layer] addSublayer: layer];
        [CATransaction commit];
        [CATransaction flush];

        NSString *radius = @"cornerRadius", *fill = @"backgroundColor";

        // What is missing of from, to and by comes from the layer
        RADIUS(10, basic(radius, nil, nil, nil));
        RADIUS(4, basic(radius, @2, nil, nil));
        RADIUS(15, basic(radius, nil, @30, nil));
        RADIUS(12, basic(radius, nil, nil, @8));
        RADIUS(9, basic(radius, @2, @30, nil));
        RADIUS(4, basic(radius, @2, nil, @8));
        RADIUS(24, basic(radius, nil, @30, @8));
        RADIUS(9, basic(radius, @2, @30, @8));

        // additive: the same, added to the layer's value
        RADIUS(10, additive(basic(radius, nil, nil, nil)));
        RADIUS(14, additive(basic(radius, @2, nil, nil)));
        RADIUS(25, additive(basic(radius, nil, @30, nil)));
        RADIUS(22, additive(basic(radius, nil, nil, @8)));
        RADIUS(19, additive(basic(radius, @2, @30, nil)));
        RADIUS(19, additive(frames(radius, @[@2, @30])));

        // Several: in the order they were added
        RADIUS(6, basic(radius, @4, @4, nil), basic(radius, @6, @6, nil));
        RADIUS(10, basic(radius, @4, @4, nil), additive(basic(radius, @6, @6, nil)));
        RADIUS(4, additive(basic(radius, @6, @6, nil)), basic(radius, @4, @4, nil));
        RADIUS(20, additive(basic(radius, @6, @6, nil)), additive(basic(radius, @4, @4, nil)));
        RADIUS(10.5, basic(radius, @4, @4, nil), basic(radius, nil, @30, nil));

        // One added again for its key goes to the end
        [layer removeAllAnimations];
        [layer addAnimation: basic(radius, @4, @4, nil) forKey: @"a"];
        [layer addAnimation: basic(radius, @6, @6, nil) forKey: @"b"];
        [layer addAnimation: basic(radius, @8, @8, nil) forKey: @"a"];
        [CATransaction flush];
        CGFloat again = [ours() cornerRadius];
        check(__LINE__, "a key used again", &again, (double[]){8}, 1);
        if (![[layer animationKeys] isEqual: (@[@"b", @"a"])]) {
            failures++;
            printf("FAIL line %d: order of the animation keys\n", __LINE__);
        }

        // cumulative: adds what a cycle ended with
        RADIUS(3, cumulative(basic(radius, @2, @6, nil), 0.25));
        RADIUS(9, cumulative(basic(radius, @2, @6, nil), 1.25));
        RADIUS(15, cumulative(basic(radius, @2, @6, nil), 2.25));
        RADIUS(9.5, cumulative(frames(radius, @[@2, @5, @6]), 1.25));
        RADIUS(19, additive(cumulative(basic(radius, @2, @6, nil), 1.25)));
        RADIUS(5, reversing(cumulative(basic(radius, @2, @6, nil), 1.25)));
        RADIUS(5, reversing(cumulative(basic(radius, @2, @6, nil), 2.25)));
        POSITION(5, 10, cumulative(basic(@"position", P(0, 0), P(4, 8), nil), 1.25));

        // Points and rectangles, whole and by component
        POSITION(60, 65, basic(@"position", nil, P(90, 80), nil));
        POSITION(52, 61, basic(@"position", nil, nil, P(8, 4)));
        POSITION(54, 68, additive(basic(@"position", P(4, 8), P(4, 8), nil)));
        POSITION(60, 60, basic(@"position.x", nil, @90, nil));
        POSITION(55, 60, additive(basic(@"position.x", @4, @8, nil)));
        POSITION(50, 64, additive(frames(@"position.y", @[@0, @8, @0])));
        POSITION(7, 2, basic(@"position", P(1, 2), P(1, 2), nil), basic(@"position.x", @7, @7, nil));
        POSITION(1, 2, basic(@"position.x", @7, @7, nil), basic(@"position", P(1, 2), P(1, 2), nil));
        BOUNDS(1, 1, 25, 35, basic(@"bounds", nil, R(4, 4, 40, 50), nil));
        BOUNDS(0, 0, 25, 35, basic(@"bounds.size", nil, [NSValue valueWithSize: NSMakeSize(40, 50)], nil));
        BOUNDS(0, 0, 25, 30, basic(@"bounds.size.width", nil, @40, nil));
        BOUNDS(0, 2, 20, 30, basic(@"bounds.origin.y", nil, @8, nil));
        BOUNDS(2, 1, 20, 30, basic(@"bounds.origin", nil, P(8, 4), nil));

        CGPoint anchor = [shown(@[basic(@"anchorPoint.x", nil, @1, nil)]) anchorPoint];
        check(__LINE__, "anchorPoint.x", &anchor.x, (double[]){.625, .5}, 2);
        CGRect part = [shown(@[basic(@"contentsRect.origin.x", nil, @1, nil)]) contentsRect];
        check(__LINE__, "contentsRect.origin.x", &part.origin.x, (double[]){.25, 0, 1, 1}, 4);

        // Colours
        COLOR(.4, .55, .7, .625, basic(fill, nil, color(1, 1, 1, 1), nil));
        COLOR(.8, .85, .9, .875, basic(fill, color(1, 1, 1, 1), nil, nil));
        COLOR(.3, .5, .7, .6, basic(fill, nil, nil, color(.4, .4, .4, .4)));
        COLOR(.25, .25, .25, .25, basic(fill, color(0, 0, 0, 0), color(1, 1, 1, 1), nil));
        COLOR(.3, .5, .7, .6, additive(basic(fill, color(.1, .1, .1, .1), color(.1, .1, .1, .1), nil)));

        // A layer without a colour has none to animate from
        [CATransaction begin];
        [CATransaction setDisableActions: YES];
        layer.backgroundColor = NULL;
        [CATransaction commit];
        COLOR(.75, .375, 0, 1, basic(fill, color(1, .5, 0, 1), color(0, 0, 0, 1), nil));
        if ([shown(@[basic(fill, nil, color(1, .5, 0, 1), nil)]) backgroundColor] != NULL ||
            [shown(@[basic(fill, color(1, .5, 0, 1), nil, nil)]) backgroundColor] != NULL ||
            [shown(@[additive(basic(fill, color(1, .5, 0, 1), color(1, .5, 0, 1), nil))]) backgroundColor] != NULL) {
            failures++;
            printf("FAIL line %d: a colour from none\n", __LINE__);
        }

        // so a change from or to no colour is not animated either
        [layer removeAllAnimations];
        [CATransaction begin];
        [CATransaction setAnimationDuration: 1000];
        layer.backgroundColor = (CGColorRef) color(1, .5, 0, 1);
        [CATransaction commit];
        [CATransaction flush];
        CGColorRef changed = [ours() backgroundColor];
        check(__LINE__, "from no colour", changed != NULL ? CGColorGetComponents(changed) : NULL, (double[]){1, .5, 0, 1}, 4);
        [layer removeAllAnimations];
        [CATransaction begin];
        [CATransaction setAnimationDuration: 1000];
        layer.backgroundColor = NULL;
        [CATransaction commit];
        [CATransaction flush];
        if ([ours() backgroundColor] != NULL) {
            failures++;
            printf("FAIL line %d: a colour to none\n", __LINE__);
        }

        // Before it begins and after it has ended an animation shows only if its fill mode says so
        RADIUS(10, running(basic(radius, @2, @6, nil), -100, kCAFillModeRemoved));
        RADIUS(10, running(basic(radius, @2, @6, nil), -100, kCAFillModeForwards));
        RADIUS(2, running(basic(radius, @2, @6, nil), -100, kCAFillModeBackwards));
        RADIUS(10, running(basic(radius, @2, @6, nil), 100, kCAFillModeRemoved));
        RADIUS(10, running(basic(radius, @2, @6, nil), 100, kCAFillModeBackwards));
        RADIUS(6, running(basic(radius, @2, @6, nil), 100, kCAFillModeForwards));
        RADIUS(18, running(cumulative(basic(radius, @2, @6, nil), 0), 100, kCAFillModeForwards));
        RADIUS(6, running(reversing(cumulative(basic(radius, @2, @6, nil), 0)), 100, kCAFillModeForwards));
        // Durations that are no binary fractions
        for (int tenths = 1; tenths <= 12; tenths++) {
            double duration = tenths / 10.0;

            for (int repeat = 1; repeat <= 7; repeat++) {
                RADIUS(6, running(lasting(basic(radius, @2, @6, nil), duration, repeat), 100, kCAFillModeForwards));
                RADIUS(6 * repeat, running(lasting(cumulative(basic(radius, @2, @6, nil), 0), duration, repeat), 100, kCAFillModeForwards));
            }
            RADIUS(6, grouped(basic(radius, @2, @6, nil), duration, 100));
        }
        RADIUS(3, grouped(basic(radius, @2, @6, nil), 1000, 250));
        [layer removeAllAnimations];
        [window release];
    }
    puts(failures == 0 ? "PASSED" : "FAILED");
    return failures != 0;
}
