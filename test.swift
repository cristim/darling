#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>
int main(void) {
    void *ak = dlopen("/System/Library/Frameworks/AppKit.framework/AppKit", RTLD_NOW); CGRect (*f)(CGRect, CGFloat) = dlsym(ak, "UIRectIntegralWithScale"); Dl_info i;
    const char *n[] = {"UICollectionLayoutSectionOrthogonalScrollingDecelerationRateFast", "UIRectCenteredAboutPointScale"}; for (int k = 0; k < 2; k++) printf("%s in %s\n", n[k], dladdr(dlsym(ak, n[k]), &i) ? i.dli_fname : "?");
    double s[] = {1, 2, 3}, base[] = {1, 100, 1000};
    for (int b = 0; b < 3; b++) for (int k = 0; k < 3; k++) { double up = 0, down = 0;   // smallest overshoot that adds a pixel; smallest undershoot of the origin that moves it
        for (double e = 1e-17; e < 0.2; e *= 1.05) { if (!up && f(CGRectMake(0, 0, base[b] + e, 1), s[k]).size.width > base[b]) up = e; if (!down && f(CGRectMake(base[b] - e, 0, 1, 1), s[k]).origin.x < base[b]) down = e; }
        printf("base %g scale %g: end moves from %.3g, origin moves from %.3g\n", base[b], s[k], up, down); }
    CGRect r = f(CGRectMake(-0.3, -0.6, 1.1, 1.1), 2); printf("%.17g %.17g\n", r.origin.y, r.size.height);
    for (double e = 1e-16; e < 1e-14; e *= 1.3) { r = f(CGRectMake(0, -0.6, 1, 1.1 + e), 2); printf("%.3g:%g ", e, r.size.height); } printf("\n");
    // the other end: origin just above a pixel, and the same end reached with different origins
    double o[] = {0, 0.1, 0.3, 0.7, -0.3, -0.6, 3.3}; for (int k = 0; k < 7; k++) for (int j = 1; j < 3; j++) { r = f(CGRectMake(o[k], 0, 2 - o[k] + 1e-15 * j, 1), 2); printf("o %g sum-2 %.3g end %.17g\n", o[k], o[k] + (2 - o[k] + 1e-15 * j) - 2, r.origin.x + r.size.width); }
}
