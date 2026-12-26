#import <UIKit/UIKit.h>
#import <objc/runtime.h>
@interface UIApplication (P)
- (BOOL)launchedToTest;
@end
@interface UIView (P)
+ (void)_setAllowsUnsupportedMacIdiomBehavior:(BOOL)allows;
+ (BOOL)_allowsUnsupportedMacIdiomBehavior;
@end
@interface MySlider : UISlider
@end
@implementation MySlider
@end
static UIImage *image(void) {
    return [[[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(8, 8)] imageWithActions:^(UIGraphicsImageRendererContext *c) { [c fillRect:CGRectMake(0, 0, 8, 8)]; }];
}
static void attempt(const char *name, UIWindow *w, void (^block)(UISlider *)) {
    UISlider *s = [[UISlider alloc] initWithFrame:CGRectMake(20, 60, 200, 34)];
    NSString *r = @"ok";
    @try { block(s); [w addSubview:s]; [s layoutIfNeeded]; } @catch (NSException *e) { r = [NSString stringWithFormat:@"%@: %@", e.name, e.reason]; }
    printf("    %s: %s height=%g style=%ld\n", name, r.UTF8String, s.intrinsicContentSize.height, (long)s.behavioralStyle);
    [s removeFromSuperview];
}
static void series(const char *title, UIWindow *w) {
    printf("  %s\n", title);
    attempt("plain", w, ^(UISlider *s) {});
    attempt("thumb image", w, ^(UISlider *s) { [s setThumbImage:image() forState:UIControlStateNormal]; });
    attempt("nil thumb image", w, ^(UISlider *s) { [s setThumbImage:nil forState:UIControlStateNormal]; });
    attempt("min track image", w, ^(UISlider *s) { [s setMinimumTrackImage:image() forState:UIControlStateNormal]; });
    attempt("max track image", w, ^(UISlider *s) { [s setMaximumTrackImage:image() forState:UIControlStateNormal]; });
    attempt("min value image", w, ^(UISlider *s) { s.minimumValueImage = image(); });
    attempt("max value image", w, ^(UISlider *s) { s.maximumValueImage = image(); });
    attempt("thumb tint", w, ^(UISlider *s) { s.thumbTintColor = UIColor.redColor; });
    attempt("min tint", w, ^(UISlider *s) { s.minimumTrackTintColor = UIColor.redColor; });
    attempt("max tint", w, ^(UISlider *s) { s.maximumTrackTintColor = UIColor.redColor; });
    attempt("pad style + thumb", w, ^(UISlider *s) { s.preferredBehavioralStyle = UIBehavioralStylePad; [s setThumbImage:image() forState:UIControlStateNormal]; });
}
static void types(Class c, SEL s, BOOL meta) {
    Method m = meta ? class_getClassMethod(c, s) : class_getInstanceMethod(c, s);
    printf("  %s %s\n", sel_getName(s), m ? method_getTypeEncoding(m) : "missing");
}
@interface App : UIResponder <UIApplicationDelegate>
@property (strong) UIWindow *window;
@end
@implementation App
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)o {
    setvbuf(stdout, NULL, _IONBF, 0);
    printf("idiom %ld args %s\n", (long)UIDevice.currentDevice.userInterfaceIdiom, [[NSProcessInfo.processInfo.arguments componentsJoinedByString:@" "] lastPathComponent].UTF8String);
    types(UIApplication.class, @selector(launchedToTest), NO);
    types(UISlider.class, @selector(_setAllowsUnsupportedMacIdiomBehavior:), YES);
    types(UISlider.class, NSSelectorFromString(@"_allowsUnsupportedMacIdiomBehavior"), YES);
    types(UISlider.class, NSSelectorFromString(@"_allowsUnsupportedMacIdiomBehavior"), NO);
    types(UIButton.class, @selector(_setAllowsUnsupportedMacIdiomBehavior:), YES);
    types(UIView.class, @selector(_setAllowsUnsupportedMacIdiomBehavior:), YES);
    if ([app respondsToSelector:@selector(launchedToTest)]) printf("  launchedToTest = %d\n", [app launchedToTest]);
    if (getenv("FLAG")) {
        Class classes[] = { UIView.class, UIControl.class, UISlider.class, UIButton.class, UISwitch.class, MySlider.class };
        void (^show)(const char *) = ^(const char *what) {
            printf("  %s:", what);
            Class all[] = { UIView.class, UIControl.class, UISlider.class, UIButton.class, UISwitch.class, MySlider.class };
            for (int i = 0; i < 6; i++) printf(" %s=%d", class_getName(all[i]), [all[i] _allowsUnsupportedMacIdiomBehavior]);
            puts("");
        };
        show("default");
        for (int i = 0; i < 6; i++) {
            SEL set = @selector(_setAllowsUnsupportedMacIdiomBehavior:), get = @selector(_allowsUnsupportedMacIdiomBehavior);
            printf("  %s own setter %d own getter %d\n", class_getName(classes[i]),
                   i && class_getClassMethod(classes[i], set) != class_getClassMethod(UIView.class, set), i && class_getClassMethod(classes[i], get) != class_getClassMethod(UIView.class, get));
            [classes[i] _setAllowsUnsupportedMacIdiomBehavior:YES];
            show([NSString stringWithFormat:@"YES on %s", class_getName(classes[i])].UTF8String);
            [classes[i] _setAllowsUnsupportedMacIdiomBehavior:NO];
            show([NSString stringWithFormat:@"NO on %s", class_getName(classes[i])].UTF8String);
        }
        [UIView _setAllowsUnsupportedMacIdiomBehavior:YES]; [UISlider _setAllowsUnsupportedMacIdiomBehavior:NO]; show("UIView YES then UISlider NO");
    }
    if (getenv("SLIDERS")) {
        self.window = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 400, 300)];
        self.window.rootViewController = [UIViewController new];
        [self.window makeKeyAndVisible];
        series("default", self.window);
        UISlider *before = [[UISlider alloc] initWithFrame:CGRectMake(0, 0, 200, 34)];
        [UISlider _setAllowsUnsupportedMacIdiomBehavior:YES];
        series("allowed", self.window);
        @try { [before setThumbImage:image() forState:UIControlStateNormal]; [self.window addSubview:before]; [before layoutIfNeeded]; puts("    slider made before: ok"); } @catch (NSException *e) { printf("    slider made before: %s\n", e.reason.UTF8String); }
        [UISlider _setAllowsUnsupportedMacIdiomBehavior:NO];
        series("disallowed again", self.window);
    }
    puts("done");
    exit(0);
}
@end
int main(int argc, char **argv) { @autoreleasepool { return UIApplicationMain(argc, argv, nil, @"App"); } }
