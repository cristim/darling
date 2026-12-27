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

// The segments of a path as cubic curves: four points each
typedef struct {
    CGPoint (*curves)[4];
    NSUInteger count, capacity;
    CGPoint start, current;
    BOOL failed;
} CARendererPath;

static CGPoint pointBetween(CGPoint a, CGPoint b, double fraction)
{
    return CGPointMake(a.x + (b.x - a.x) * fraction, a.y + (b.y - a.y) * fraction);
}

static void addPathElement(void *info, const CGPathElement *element)
{
    CARendererPath *path = info;
    const CGPoint *p = element->points;
    CGPoint from = path->current, one, two, to;

    switch (element->type) {
    case kCGPathElementMoveToPoint:
        path->start = path->current = p[0];
        return;
    case kCGPathElementAddCurveToPoint:
        one = p[0];
        two = p[1];
        to = p[2];
        break;
    case kCGPathElementAddQuadCurveToPoint:
        to = p[1];
        one = pointBetween(from, p[0], 2 / 3.0);
        two = pointBetween(to, p[0], 2 / 3.0);
        break;
    default: // a line, or back to the start, which counts even if the path is there already
        to = element->type == kCGPathElementCloseSubpath ? path->start : p[0];
        one = pointBetween(from, to, 1 / 3.0);
        two = pointBetween(from, to, 2 / 3.0);
        break;
    }
    if (path->count == path->capacity) {
        NSUInteger capacity = path->capacity * 2 + 8;
        void *curves = realloc(path->curves, capacity * sizeof(path->curves[0]));

        if (curves == NULL) {
            path->failed = YES;
            return;
        }
        path->curves = curves;
        path->capacity = capacity;
    }
    CGPoint *curve = path->curves[path->count++];
    curve[0] = from;
    curve[1] = one;
    curve[2] = two;
    curve[3] = path->current = to;
}

static CGPoint curvePoint(const CGPoint *p, double t)
{
    double u = 1 - t, a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t;

    return CGPointMake(a * p[0].x + b * p[1].x + c * p[2].x + d * p[3].x,
                       a * p[0].y + b * p[1].y + c * p[2].y + d * p[3].y);
}

// The length of a curve, or, given a t, up to `limit`: *t becomes the parameter there.
static double curveLength(const CGPoint *p, double limit, double *t)
{
    enum { Steps = 128 };
    CGPoint last = p[0];
    double length = 0;

    for (int i = 1; i <= Steps; i++) {
        CGPoint next = curvePoint(p, (double) i / Steps);
        double step = hypot(next.x - last.x, next.y - last.y);

        if (t != NULL && length + step >= limit) {
            *t = (i - 1 + (step > 0 ? (limit - length) / step : 0)) / Steps;
            return limit;
        }
        length += step;
        last = next;
    }
    if (t != NULL)
        *t = 1;
    return length;
}

static double curveAngle(const CGPoint *p, double t)
{
    double u = 1 - t, a = u * u, b = 2 * u * t, c = t * t;
    double x = a * (p[1].x - p[0].x) + b * (p[2].x - p[1].x) + c * (p[3].x - p[2].x);
    double y = a * (p[1].y - p[0].y) + b * (p[2].y - p[1].y) + c * (p[3].y - p[2].y);

    // QUIRK (observed on macOS 26.7.3): 0 where a control point on an end leaves no direction
    return hypot(x, y) < 1e-9 ? 0 : atan2(y, x);
}

// Where an animation along a path is and which way it goes there, and the ends of the path.
// Every segment takes as long as the others, or as long as its length if the animation is paced.
static BOOL pathPlace(const CARendererAnimation *entry, CGPoint *point, double *angle,
                      CGPoint *first, CGPoint *last)
{
    CAKeyframeAnimation *animation = (CAKeyframeAnimation *) entry->animation;
    CARendererPath path = {0};
    CARendererKeyframe place;
    double *lengths = NULL;
    BOOL found = NO;

    CGPathApply([animation path], &path, addPathElement);
    if (path.count > 0 && !path.failed) {
        BOOL discrete = [[animation calculationMode] isEqualToString: kCAAnimationDiscrete];

        if (isPaced(animation) && (lengths = malloc(path.count * sizeof(double))) != NULL) {
            for (NSUInteger i = 0; i < path.count; i++)
                lengths[i] = curveLength(path.curves[i], 0, NULL);
        }
        // A discrete animation stays at the start of every segment
        found = keyframePlace(entry, discrete ? path.count : path.count + 1, lengths, &place);
    }
    if (found) {
        BOOL atEnd = place.from >= path.count;
        const CGPoint *curve = path.curves[atEnd ? path.count - 1 : place.from];
        double t = atEnd ? 1 : place.fraction;

        if (lengths != NULL && !place.holds)
            curveLength(curve, lengths[place.from] * place.fraction, &t);
        *point = curvePoint(curve, t);
        *angle = curveAngle(curve, t);
        *first = path.curves[0][0];
        *last = path.curves[path.count - 1][3];
    }
    free(lengths);
    free(path.curves);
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
