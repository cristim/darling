// The colour and the blur of CGStyleCreateShadow, next to CGStyleCreateShadow2 (layout as WebKit declares it).
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#include <sys/wait.h>
#include <unistd.h>
typedef struct { unsigned version; CGFloat b, azimuth, c, height, radius, d; } Shadow;
typedef struct CGStyle *CGStyleRef;
extern CGStyleRef CGStyleCreateShadow(const Shadow *); extern CGStyleRef CGStyleCreateShadow2(CGSize, CGFloat, CGColorRef); extern CGColorRef CGStyleGetColor(CGStyleRef); extern void CGContextSetStyle(CGContextRef, CGStyleRef);
enum { N = 120 };
static CGColorSpaceRef cs;
static void draw(unsigned char *px, CGStyleRef s) { memset(px, 0, N * N * 4); CGContextRef c = CGBitmapContextCreate(px, N, N, 8, N * 4, cs, kCGImageAlphaPremultipliedLast); CGContextSetStyle(c, s); CGContextSetRGBFillColor(c, 1, 0, 0, 1); CGContextFillRect(c, CGRectMake(50, 50, 20, 20)); CGContextRelease(c); }
static NSString *color(CGColorRef c) { if (!c) return @"NULL"; NSMutableString *m = [NSMutableString stringWithFormat:@"%@", CGColorSpaceCopyName(CGColorGetColorSpace(c))]; for (size_t i = 0; i < CGColorGetNumberOfComponents(c); i++) [m appendFormat:@" %g", CGColorGetComponents(c)[i]]; return m; }
static void child(const char *l, void (^f)(void)) { fflush(stdout); if (!fork()) { alarm(15); f(); fflush(stdout); _exit(0); } int w; wait(&w); if (!WIFEXITED(w)) printf("SH2 %s signal %d\n", l, WTERMSIG(w)); }
int main(void) { setvbuf(stdout, NULL, _IOLBF, 0); cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB); Shadow n = {0, 45, 180, 0, 30, 0, 1};
	static double v[] = {0, .25, .5, .75, 1}; for (int i = 0; i < 5; i++) for (int j = 0; j < 5; j++) child("color", ^{ Shadow s = n; s.c = v[i]; s.d = v[j]; printf("SH2 color c %g d %g = %s\n", v[i], v[j], color(CGStyleGetColor(CGStyleCreateShadow(&s))).UTF8String); });
	static double r[] = {0, 1.5, 3, 6, 9, 12, 20}; for (int i = 0; i < 7; i++) child("blur", ^{ static unsigned char a[N * N * 4], b[N * N * 4]; Shadow s = n; s.radius = r[i]; CGFloat k[] = {0, 0, 0, 1}; draw(a, CGStyleCreateShadow(&s)); draw(b, CGStyleCreateShadow2(CGSizeMake(30, 0), r[i], CGColorCreate(cs, k))); int most = 0; long sa = 0, sb = 0; for (int p = 3; p < N * N * 4; p += 4) { int d = abs(a[p] - b[p]); if (d > most) most = d; sa += a[p]; sb += b[p]; } printf("SH2 blur %g most %d sums %ld %ld\n", r[i], most, sa, sb); });
	static double e[] = {-30, 0, 1, 90, 95, 100, 135, 180}; for (int i = 0; i < 8; i++) child("angle", ^{ static unsigned char a[N * N * 4]; Shadow s = n; s.b = e[i]; s.radius = 6; s.height = 10; draw(a, CGStyleCreateShadow(&s)); int x0 = N, x1 = -1, y0 = N, y1 = -1; for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) if (a[(y * N + x) * 4 + 3]) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; } printf("SH2 angle %g box %d..%d %d..%d\n", e[i], x0, x1, y0, y1); });
	child("null color", ^{ static unsigned char a[N * N * 4]; draw(a, CGStyleCreateShadow2(CGSizeMake(30, 0), 0, NULL)); printf("SH2 null color drawn %d\n", a[(60 * N + 90) * 4 + 3]); });
	printf("SH2 end\n"); }
