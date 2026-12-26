// What CGStyleCreateShadow draws for each field of its argument; calls with the layout WebKit declares.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#include <math.h>
#include <sys/wait.h>
#include <unistd.h>
typedef struct { unsigned version; CGFloat b, azimuth, c, height, radius, d; } Shadow;
typedef struct CGStyle *CGStyleRef;
extern CGStyleRef CGStyleCreateShadow(const Shadow *);
extern CGStyleRef CGStyleCreateShadow2(CGSize, CGFloat, CGColorRef);
extern const Shadow *CGStyleGetData(CGStyleRef);
extern CGColorRef CGStyleGetColor(CGStyleRef);
extern int CGStyleGetType(CGStyleRef);
extern bool CGStyleEqualToStyle(CGStyleRef, CGStyleRef);
extern void CGContextSetStyle(CGContextRef, CGStyleRef);
static void draw(const char *label, CGStyleRef s) {
	enum { N = 120 }; CGColorSpaceRef cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB); static unsigned char px[N * N * 4]; memset(px, 0, sizeof px);
	CGContextRef c = CGBitmapContextCreate(px, N, N, 8, N * 4, cs, kCGImageAlphaPremultipliedLast); CGContextSetStyle(c, s); CGFloat red[] = {1, 0, 0, 1}; CGColorRef r = CGColorCreate(cs, red); CGContextSetFillColorWithColor(c, r); CGContextFillRect(c, CGRectMake(50, 50, 20, 20));
	double sx = 0, sy = 0, sum = 0; int x0 = N, y0 = N, x1 = -1, y1 = -1, top = 0, rgb[3] = {0};
	for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) { unsigned char *q = px + ((N - 1 - y) * N + x) * 4; if (q[3] == 0 || (x >= 50 && x < 70 && y >= 50 && y < 70)) continue; sum += q[3]; sx += (x + .5) * q[3]; sy += (y + .5) * q[3]; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; if (q[3] > top) { top = q[3]; for (int i = 0; i < 3; i++) rgb[i] = q[i]; } }
	const Shadow *o = CGStyleGetData(s); printf("SHA %s: data %u %g %g %g %g %g %g | box %d..%d %d..%d alpha %d rgb %d %d %d sum %.0f\n", label, o->version, o->b, o->azimuth, o->c, o->height, o->radius, o->d, x0, x1, y0, y1, top, rgb[0], rgb[1], rgb[2], sum); CGContextRelease(c); }
static void one(const char *l, Shadow s) { fflush(stdout); if (!fork()) { alarm(10); CGStyleRef t = CGStyleCreateShadow(&s); if (t) draw(l, t); else printf("SHA %s NULL\n", l); fflush(stdout); _exit(0); } int w; wait(&w); if (!WIFEXITED(w)) printf("SHA %s signal %d\n", l, WTERMSIG(w)); }
int main(void) {
	setvbuf(stdout, NULL, _IOLBF, 0); char l[80]; Shadow n = {0, 45, 180, 0, 30, 0, 1};
	one("plain", n); for (int az = 0; az < 360; az += 45) { Shadow s = n; s.azimuth = az; snprintf(l, 80, "azimuth %d", az); one(l, s); }
	double b[] = {-30, 0, 10, 20, 30, 45, 60, 70, 80, 90, 100, 120, 180, 400}; for (int i = 0; i < 14; i++) { Shadow s = n; s.b = b[i]; snprintf(l, 80, "b %g", b[i]); one(l, s); s.height = 10; snprintf(l, 80, "b %g height 10", b[i]); one(l, s); }
	double z[] = {-1, 0, .25, .5, .75, 1, 2}; for (int i = 0; i < 7; i++) { Shadow s = n; s.c = z[i]; snprintf(l, 80, "c %g", z[i]); one(l, s); s = n; s.d = z[i]; snprintf(l, 80, "d %g", z[i]); one(l, s); s.c = .5; snprintf(l, 80, "c 0.5 d %g", z[i]); one(l, s); s = n; s.radius = z[i] * 6; snprintf(l, 80, "radius %g", z[i] * 6); one(l, s); s = n; s.version = i; snprintf(l, 80, "version %d", i); one(l, s); }
	double h[] = {-5, 0, .5, 1, 3.5, 12.25, 24}; for (int i = 0; i < 7; i++) { Shadow s = n; s.height = h[i]; snprintf(l, 80, "height %g", h[i]); one(l, s); }
	CGStyleRef x = CGStyleCreateShadow(&n), y = CGStyleCreateShadow(&n), q = CGStyleCreateShadow2(CGSizeMake(30, 0), 0, NULL), v = CGStyleCreateShadow2(CGSizeMake(0, 30), 0, NULL);
	printf("SHA type %d %d color %p %p equal %d with shadow2 %d\n", CGStyleGetType(x), CGStyleGetType(q), (void *)CGStyleGetColor(x), (void *)CGStyleGetColor(q), CGStyleEqualToStyle(x, y), CGStyleEqualToStyle(x, q)); draw("shadow2 30 0", q); draw("shadow2 0 30", v); printf("SHA end\n");
}
