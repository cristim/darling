#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
typedef struct { double w[62]; } M;
static void diff(const char *n, M *a, M *b) { int c = 0; printf("A9 %s:", n); for (int i = 0; i < 62; i++) if (memcmp(&a->w[i], &b->w[i], 8)) { c++; printf(" %d %g>%g", i, a->w[i], b->w[i]); } printf(" (%d differ)\n", c); }
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(20); dlopen("/System/Library/Frameworks/MapKit.framework/MapKit", RTLD_NOW); int w = atoi(argv[1]); void *f = dlsym(RTLD_DEFAULT, "MKGuidanceManeuverArrowMetricsApplyScaleForContent"); M (*make)(void) = dlsym(RTLD_DEFAULT, w & 8 ? "MKDefaultJunctionManeuverMetrics" : "MKDefaultCompactManeuverMetrics"); M m = make(), r;
	double s[] = { 2, 1, 0.5, 3 };
	int v = w & 7;
	if (v < 4) { char n[60]; snprintf(n, 60, "%s value scale %g", w & 8 ? "junction" : "compact", s[v]); r = ((M (*)(M, double))f)(m, s[v]); diff(n, &m, &r); }
	if (v == 4) { M before = m; ((void (*)(M *, double))f)(&m, 2); diff("pointer scale 2", &before, &m); }
	return 0; }
