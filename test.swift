#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
@interface Probe : UIView @property UIEdgeInsets fake; @property UITraitCollection *traits; @end
@implementation Probe
- (UIEdgeInsets)safeAreaInsets { return _fake; }
- (UITraitCollection *)traitCollection { return _traits ?: [super traitCollection]; }
@end
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    CGSize (*form)(id) = dlsym(RTLD_DEFAULT, "_UISheetFormSize"); double (*inset)(id) = dlsym(RTLD_DEFAULT, "_UISheetMinimumTopInset");
    Probe *v = [Probe new];
    if (!strcmp(argv[1], "form")) {
        double w[] = {0, 100, 320, 500, 540, 620, 700, 768, 800, 1024, 1366, 3000}, h[] = {0, 100, 500, 620, 700, 1000, 3000};
        for (int i = 0; i < 12; i++) { printf("w%g:", w[i]); for (int j = 0; j < 7; j++) { v.bounds = CGRectMake(0, 0, w[i], h[j]); CGSize s = form(v); printf(" h%g=%gx%g", h[j], s.width, s.height); } printf("\n"); }
    } else if (!strcmp(argv[1], "form-traits")) {
        v.bounds = CGRectMake(0, 0, 1024, 1000);
        for (UIContentSizeCategory c in @[UIContentSizeCategoryExtraSmall, UIContentSizeCategoryLarge, UIContentSizeCategoryExtraExtraExtraLarge, UIContentSizeCategoryAccessibilityMedium, UIContentSizeCategoryAccessibilityExtraExtraExtraLarge]) {
            v.traits = [UITraitCollection traitCollectionWithPreferredContentSizeCategory:c]; CGSize s = form(v); printf("%s %gx%g\n", c.UTF8String, s.width, s.height); }
        for (int i = -1; i < 7; i++) { v.traits = [UITraitCollection traitCollectionWithUserInterfaceIdiom:i]; CGSize s = form(v); printf("idiom %d %gx%g inset %g\n", i, s.width, s.height, inset(v)); }
        v.traits = nil; v.fake = UIEdgeInsetsMake(30, 7, 11, 5); CGSize s = form(v); printf("safe area %gx%g\n", s.width, s.height);
    } else {
        double t[] = {0, 1, 5, 9, 10, 11, 19, 20, 21, 24, 30, 44, 47, 59, 100};
        for (int k = 0; k < 2; k++) { v.bounds = k ? CGRectMake(0, 0, 1024, 768) : CGRectMake(0, 0, 390, 844);
            printf("inset %s:", k ? "wide" : "tall"); for (int i = 0; i < 15; i++) { v.fake = UIEdgeInsetsMake(t[i], 0, 0, 0); printf(" %g=%g", t[i], inset(v)); } printf("\n"); }
        v.fake = UIEdgeInsetsMake(0, 7, 34, 5); printf("other edges %g\n", inset(v));
        UIWindow *w = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 800, 600)]; CGSize s = form(w); printf("window %g form %gx%g\n", inset(w), s.width, s.height);
    }
} }
