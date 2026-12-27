#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <sys/resource.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

typedef CFTypeRef (*CreateR)(CGRect, void *, void *, void *, void *);
typedef CGContextRef (*CtxC)(CFTypeRef, void *, void *);
typedef void (*Draw)(CFTypeRef, CGContextRef, void *, void *);
typedef void (*Rel)(CFTypeRef);
typedef void (*SetBox)(CFTypeRef, CGRect);
static CreateR Create; static CtxC CtxCreate; static Draw DrawIn; static Rel Release; static SetBox SetBounds;

static unsigned char px[100 * 100 * 4];
static CGContextRef bitmap(void) {
    memset(px, 0, sizeof px);
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef c = CGBitmapContextCreate(px, 100, 100, 8, 400, cs, (uint32_t)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(cs);
    return c;
}
// painted extent in bottom-left coordinates, count and first painted pixel colour
static void extent(const char *tag) {
    int minx = 100, miny = 100, maxx = -1, maxy = -1, n = 0, r = 0, g = 0, b = 0, a = 0;
    for (int y = 0; y < 100; y++)
        for (int x = 0; x < 100; x++) {
            unsigned char *p = px + (99 - y) * 400 + x * 4;
            if (!p[3]) continue;
            if (!n) { r = p[0]; g = p[1]; b = p[2]; a = p[3]; }
            n++;
            if (x < minx) minx = x; if (x > maxx) maxx = x;
            if (y < miny) miny = y; if (y > maxy) maxy = y;
        }
    printf("%s: n=%d x=%d..%d y=%d..%d rgba=%d,%d,%d,%d\n", tag, n, minx, maxx, miny, maxy, r, g, b, a);
}
static void red(CGContextRef c, CGRect r) { CGContextSetRGBFillColor(c, 1, 0, 0, 1); CGContextFillRect(c, r); }
static void play(const char *tag, CFTypeRef l) { CGContextRef b = bitmap(); DrawIn(l, b, NULL, NULL); CGContextFlush(b); extent(tag); CGContextRelease(b); }

static void basic(CGRect rect, CGRect fill, const char *tag) {
    CFTypeRef l = Create(rect, NULL, NULL, NULL, NULL);
    printf("%s create nonnull=%d\n", tag, l != NULL);
    CGContextRef c = CtxCreate(l, NULL, NULL);
    printf("%s ctx nonnull=%d\n", tag, c != NULL);
    CGRect clip = CGContextGetClipBoundingBox(c);
    CGAffineTransform m = CGContextGetCTM(c);
    printf("%s ctx clip=%g,%g,%g,%g ctm=%g,%g,%g,%g,%g,%g\n", tag, clip.origin.x, clip.origin.y, clip.size.width, clip.size.height, m.a, m.b, m.c, m.d, m.tx, m.ty);
    red(c, fill);
    play(tag, l);
    CGContextRelease(c);
    Release(l);
}
static void t_basic(void) { basic(CGRectMake(0, 0, 100, 100), CGRectMake(10, 20, 30, 40), "full"); }
static void t_small(void) { basic(CGRectMake(20, 20, 30, 30), CGRectMake(0, 0, 100, 100), "small"); }
static void t_target(void) {
    CFTypeRef l = Create(CGRectMake(0, 0, 100, 100), NULL, NULL, NULL, NULL);
    CGContextRef c = CtxCreate(l, NULL, NULL);
    red(c, CGRectMake(0, 0, 10, 10));
    CGContextRef b = bitmap();
    CGContextTranslateCTM(b, 20, 20); CGContextScaleCTM(b, 2, 2);
    DrawIn(l, b, NULL, NULL); extent("ctm");
    CGContextFillRect(b, CGRectMake(10, 10, 5, 5)); // state after playback
    extent("after");
    CGContextRelease(b);
    b = bitmap(); CGContextSetAlpha(b, 0.5); CGContextClipToRect(b, CGRectMake(0, 0, 5, 100)); DrawIn(l, b, NULL, NULL); extent("alpha-clip"); CGContextRelease(b);
    play("twice", l);
    red(c, CGRectMake(50, 50, 10, 10)); // record after a playback
    play("more", l);
    CGContextRelease(c);
    play("ctx-released", l);
    c = CtxCreate(l, NULL, NULL);
    CGContextSetRGBFillColor(c, 0, 1, 0, 1); CGContextFillRect(c, CGRectMake(70, 70, 10, 10));
    play("second-ctx", l);
}
static void t_state(void) {
    CFTypeRef l = Create(CGRectMake(0, 0, 100, 100), NULL, NULL, NULL, NULL);
    CGContextRef c = CtxCreate(l, NULL, NULL);
    CGContextTranslateCTM(c, 50, 0);
    red(c, CGRectMake(0, 0, 10, 10));
    play("rec-ctm", l);
    CGContextRef b = bitmap(); red(b, CGRectMake(90, 90, 10, 10)); CGContextSetRGBFillColor(b, 0, 0, 1, 1);
    DrawIn(l, b, NULL, NULL); CGContextFillRect(b, CGRectMake(0, 90, 1, 1)); extent("keeps-content");
    printf("blue=%d,%d,%d\n", px[(99 - 90) * 400], px[(99 - 90) * 400 + 1], px[(99 - 90) * 400 + 2]);
}
static void t_box(void) {
    CFTypeRef l = Create(CGRectMake(0, 0, 100, 100), NULL, NULL, NULL, NULL);
    CGContextRef c = CtxCreate(l, NULL, NULL);
    red(c, CGRectMake(0, 0, 100, 100));
    SetBounds(l, CGRectMake(10, 10, 20, 20));
    play("box-after", l);
    SetBounds(l, CGRectMake(0, 0, 100, 100));
    play("box-back", l);
    CFTypeRef e = Create(CGRectMake(0, 0, 10, 10), NULL, NULL, NULL, NULL);
    SetBounds(e, CGRectMake(0, 0, 100, 100));
    CGContextRef d = CtxCreate(e, NULL, NULL);
    red(d, CGRectMake(0, 0, 100, 100));
    play("box-grown", e);
}
static void t_type(void) {
    CFTypeRef l = Create(CGRectMake(0, 0, 10, 10), NULL, NULL, NULL, NULL);
    CFStringRef d = CFCopyTypeIDDescription(CFGetTypeID(l));
    printf("type equal CGDisplayList=%d\n", d && CFEqual(d, CFSTR("CGDisplayList")));
    printf("rc=%ld\n", (long)CFGetRetainCount(l));
    CGContextRef c = CtxCreate(l, NULL, NULL);
    printf("rc with ctx=%ld ctxrc=%ld\n", (long)CFGetRetainCount(l), (long)CFGetRetainCount(c));
    CFRetain(l); Release(l); printf("rc=%ld\n", (long)CFGetRetainCount(l));
}
static void t_nullrel(void) { Release(NULL); puts("release null ok"); }
static void t_nullctx(void) { CGContextRef c = CtxCreate(NULL, NULL, NULL); printf("ctx(null) nonnull=%d\n", c != NULL); }
static void t_nulldraw(void) { CGContextRef b = bitmap(); DrawIn(NULL, b, NULL, NULL); extent("draw null"); CFTypeRef l = Create(CGRectMake(0,0,1,1), NULL, NULL, NULL, NULL); DrawIn(l, NULL, NULL, NULL); puts("draw into null ok"); }
static void t_nullbox(void) { SetBounds(NULL, CGRectMake(0,0,1,1)); puts("box null ok"); }
static void t_emptyrect(void) { printf("null rect nonnull=%d\n", Create(CGRectNull, NULL, NULL, NULL, NULL) != NULL); printf("zero nonnull=%d\n", Create(CGRectZero, NULL, NULL, NULL, NULL) != NULL); basic(CGRectZero, CGRectMake(0,0,10,10), "zero"); }

int main(void) {
    struct rlimit core = {0, 0}; setrlimit(RLIMIT_CORE, &core);
    setvbuf(stdout, NULL, _IONBF, 0);
    const char *names[] = {"CGDisplayListCreateWithRect", "CGDisplayListContextCreate", "CGDisplayListDrawInContext", "CGDisplayListRelease", "CGDisplayListSetBoundingBox", "CGDisplayListRetain", "CGDisplayListGetTypeID"};
    for (int i = 0; i < 7; i++) printf("%s %d\n", names[i], dlsym(RTLD_DEFAULT, names[i]) != NULL);
    Create = dlsym(RTLD_DEFAULT, names[0]); CtxCreate = dlsym(RTLD_DEFAULT, names[1]); DrawIn = dlsym(RTLD_DEFAULT, names[2]);
    Release = dlsym(RTLD_DEFAULT, names[3]); SetBounds = dlsym(RTLD_DEFAULT, names[4]);
    void (*t[])(void) = {t_basic, t_small, t_target, t_state, t_box, t_type, t_nullrel, t_nullctx, t_nulldraw, t_nullbox, t_emptyrect};
    for (int i = 0; i < 11; i++) {
        if (fork() == 0) { alarm(20); t[i](); _exit(0); }
        int s; wait(&s);
        if (!WIFEXITED(s)) printf("test %d signal %d\n", i, WTERMSIG(s));
    }
    return 0;
}
