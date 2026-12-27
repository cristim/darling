// All answers of HUViewSizeSubclassForViewSize: columns with the same limits are printed once.
#import <Foundation/Foundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <math.h>
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); void *h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/HomeUI.framework/HomeUI", RTLD_NOW); long (*f)(CGSize) = h ? dlsym(h, "HUViewSizeSubclassForViewSize") : NULL; if (!f) return 1;
	char last[600] = "", now[600]; for (int x = 0; x <= 3000; x++) { long p = -99; int n = 0; now[0] = 0; for (int y = 0; y <= 3000; y++) { long r = f(CGSizeMake(x, y)); if (r != p && n < 560) n += snprintf(now + n, sizeof(now) - n, " %d:%ld", y, r); p = r; } if (strcmp(now, last)) printf("width %d, height:answer%s\n", x, now); strcpy(last, now); }
	double w[] = { 320, 375, 438, 640, 768, 1023, 1112 }; for (int i = 0; i < 7; i++) printf("width %g + 0, .25, .5, .75, 1: %ld %ld %ld %ld %ld\n", w[i], f(CGSizeMake(w[i], 5000)), f(CGSizeMake(w[i] + .25, 5000)), f(CGSizeMake(w[i] + .5, 5000)), f(CGSizeMake(w[i] + .75, 5000)), f(CGSizeMake(w[i] + 1, 5000)));
	printf("negative %ld, nan %ld, infinite %ld\n", f(CGSizeMake(-5, 10)), f(CGSizeMake(NAN, 10)), f(CGSizeMake(INFINITY, INFINITY))); return 0; } }
