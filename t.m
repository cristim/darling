#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
typedef struct { double w[62]; } M;
static void diff(const char *n, M *a, M *b) { int c = 0; printf("B1 %s:", n); for (int i = 0; i < 62; i++) if (memcmp(&a->w[i], &b->w[i], 8)) { c++; printf(" %d %g>%g", i, a->w[i], b->w[i]); } printf(" (%d differ)\n", c); }
/* which words are not scaled, and is the result exactly double(word) times double(scale)? */
static void rule(M *a, M *b, float s) { printf("B1 scale %g flag %lld>%lld kept:", s, (long long)*(uint64_t *)&a->w[0] & 0xff, (long long)*(uint64_t *)&b->w[0] & 0xff); for (int i = 1; i < 62; i++) if (a->w[i] != 0 && !memcmp(&a->w[i], &b->w[i], 8)) printf(" %d", i); printf(" inexact:"); for (int i = 1; i < 62; i++) if (memcmp(&a->w[i], &b->w[i], 8) && b->w[i] != a->w[i] * (double)s) printf(" %d(%.17g>%.17g)", i, a->w[i], b->w[i]); printf("\n"); }
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(20); dlopen("/System/Library/Frameworks/MapKit.framework/MapKit", RTLD_NOW); int w = atoi(argv[1]); void *f = dlsym(RTLD_DEFAULT, "MKGuidanceManeuverArrowMetricsApplyScaleForContent"); M (*make)(void) = dlsym(RTLD_DEFAULT, w & 8 ? "MKDefaultJunctionManeuverMetrics" : "MKDefaultCompactManeuverMetrics"); M m = make(), r;
	double s[] = { 2, 1, 0.5, 1.3 };
	int v = w & 7;
	if (v < 4) { char n[60]; snprintf(n, 60, "%s value scale %g", w & 8 ? "junction" : "compact", s[v]); r = ((M (*)(M, float))f)(m, s[v]); rule(&m, &r, s[v]); }
	if (v == 4) { M before = m; ((void (*)(M *, double))f)(&m, 2); diff("pointer scale 2", &before, &m); }
	return 0; }
