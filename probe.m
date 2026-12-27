// CFLAGS: -framework CoreGraphics
//
// An ellipse starts at its right end and goes through the largest y. The points were observed on macOS 26.7.3.
#include <CoreGraphics/CoreGraphics.h>
#include <math.h>
#include <stdio.h>

typedef struct {
    int elements, count;
    char types[16];
    CGPoint points[32];
} Path;

static int failures;

static void collect(void *info, const CGPathElement *element) {
    static const int counts[] = {1, 1, 2, 3, 0};
    Path *path = info;

    if (path->elements == 15)
        return;
    path->types[path->elements++] = "MLQCZ"[element->type];
    for (int i = 0; i < counts[element->type] && path->count < 32; i++)
        path->points[path->count++] = element->points[i];
}

static void compare(const char *name, CGPathRef path, const CGPoint *expected) {
    Path found = {0};

    CGPathApply(path, &found, collect);
    if (__builtin_strcmp(found.types, "MCCCCZ") != 0) {
        printf("FAIL %s: elements %s\n", name, found.types);
        failures++;
        return;
    }
    for (int i = 0; i < 13; i++) {
        if (fabs(found.points[i].x - expected[i].x) > 0.001 || fabs(found.points[i].y - expected[i].y) > 0.001) {
            printf("FAIL %s: point %d is %.4f %.4f\n", name, i, found.points[i].x, found.points[i].y);
            failures++;
        }
    }
}

int main(void) {
    static const CGPoint plain[] = {{40, 10},      {40, 15.5228}, {31.0457, 20}, {20, 20}, {8.9543, 20},
                                    {0, 15.5228},  {0, 10},       {0, 4.4772},   {8.9543, 0}, {20, 0},
                                    {31.0457, 0},  {40, 4.4772},  {40, 10}};
    CGAffineTransform transform = CGAffineTransformMake(0, 2, -1, 0, 5, 7);
    CGPoint turned[13];
    CGRect rect = CGRectMake(0, 0, 40, 20);

    for (int i = 0; i < 13; i++)
        turned[i] = CGPointApplyAffineTransform(plain[i], transform);

    CGMutablePathRef added = CGPathCreateMutable();
    CGPathAddEllipseInRect(added, NULL, rect);
    compare("added", added, plain);
    CGPathRelease(added);

    CGPathRef created = CGPathCreateWithEllipseInRect(rect, NULL);
    compare("created", created, plain);
    CGPathRelease(created);

    CGPathRef transformed = CGPathCreateWithEllipseInRect(rect, &transform);
    compare("transformed", transformed, turned);
    CGPathRelease(transformed);

    // A rectangle of negative size is the same rectangle
    CGPathRef negative = CGPathCreateWithEllipseInRect(CGRectMake(40, 20, -40, -20), NULL);
    compare("negative", negative, plain);
    CGPathRelease(negative);
    added = CGPathCreateMutable();
    CGPathAddEllipseInRect(added, NULL, CGRectMake(40, 0, -40, 20));
    compare("added negative", added, plain);
    CGPathRelease(added);

    CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
    CGContextRef context = CGBitmapContextCreate(NULL, 50, 50, 8, 0, space, kCGImageAlphaPremultipliedLast);
    CGContextAddEllipseInRect(context, rect);
    CGPathRef drawn = CGContextCopyPath(context);
    compare("context", drawn, plain);
    CGPathRelease(drawn);
    CGContextBeginPath(context);
    CGContextAddEllipseInRect(context, CGRectMake(40, 20, -40, -20));
    drawn = CGContextCopyPath(context);
    compare("context negative", drawn, plain);
    CGPathRelease(drawn);
    CGContextRelease(context);
    CGColorSpaceRelease(space);

    puts(failures == 0 ? "PASSED" : "FAILED");
    return failures != 0;
}
