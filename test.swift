#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <objc/message.h>
#include <objc/runtime.h>
static void show(const char *what, CGRect r) { printf("%s {%.17g, %.17g, %.17g, %.17g}\n", what, r.origin.x, r.origin.y, r.size.width, r.size.height); }
static void methods(Class c, char k) { unsigned n; Method *m = class_copyMethodList(c, &n); for (unsigned i = 0; i < n; i++) printf(" %c[%s %s] %s\n", k, class_getName(c), sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i])); }
static id helper(void) { id (*f)(void) = dlsym(RTLD_DEFAULT, "UINSSharedApplicationDelegate"); return f ? f() : nil; }
@interface D : UIResponder <UIApplicationDelegate> @end
@implementation D
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o {
    id d = helper(); Class ns = NSClassFromString(@"NSApplication"); id app = ((id(*)(id, SEL))objc_msgSend)(ns, NSSelectorFromString(@"sharedApplication")); id nd = ((id(*)(id, SEL))objc_msgSend)(app, NSSelectorFromString(@"delegate"));
    printf("in app: helper %s same as NSApp.delegate %d same as UIApplication.delegate %d\n", d ? object_getClassName(d) : "nil", d == nd, d == (id)a.delegate); exit(0); }
@end
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/ShareSheet.framework/ShareSheet", RTLD_NOW); void *ak = dlopen("/System/Library/Frameworks/AppKit.framework/AppKit", RTLD_NOW), *mh = dlopen("/System/Library/PrivateFrameworks/UIKitMacHelper.framework/UIKitMacHelper", RTLD_NOW);
    if (!strcmp(argv[1], "integral")) {
        CGRect (*f)(CGRect, CGFloat) = dlsym(ak, "UIRectIntegralWithScale"); Dl_info i; printf("found %d in %s\n", !!f, f && dladdr(f, &i) ? strrchr(i.dli_fname, '/') : "-");
        CGRect in[] = {{{0.3, 0.6}, {10.2, 5.5}}, {{1, 2}, {3, 4}}, {{-0.3, -0.6}, {1.1, 1.1}}, {{0.25, 0.5}, {0.5, 0.25}}, {{1.001, 2.999}, {3.0001, 4.9999}}, {{5, 5}, {0, 0}}, {{5.4, 5.4}, {-2.2, -3.3}}, CGRectNull, CGRectInfinite};
        double s[] = {1, 2, 3, 0, 1.5}; for (int k = 0; k < 5; k++) { printf("scale %g\n", s[k]); for (int j = 0; j < 9; j++) show("  ", f(in[j], s[k])); }
    } else if (!strcmp(argv[1], "centered")) {
        CGRect (*f)(CGRect, CGPoint, CGFloat) = dlsym(ak, "UIRectCenteredAboutPointScale"); Dl_info i; printf("found %d in %s\n", !!f, f && dladdr(f, &i) ? strrchr(i.dli_fname, '/') : "-");
        CGRect in[] = {{{0, 0}, {10, 5}}, {{7, 9}, {10, 5}}, {{0, 0}, {3.3, 4.7}}, {{1.5, 1.5}, {0, 0}}}; CGPoint p[] = {{0, 0}, {20, 30}, {10.3, 11.7}, {-4.4, 2.2}};
        double s[] = {1, 2, 3, 0}; for (int k = 0; k < 4; k++) { printf("scale %g\n", s[k]); for (int j = 0; j < 4; j++) for (int q = 0; q < 4; q++) show("  ", f(in[j], p[q], s[k])); }
    } else if (!strcmp(argv[1], "classes")) {
        for (NSString *n in @[@"_UIActivityItemCustomization", @"_UIActivityItemCustomizationGroup"]) { Class c = NSClassFromString(n); printf("%s super %s\n", n.UTF8String, c ? class_getName(class_getSuperclass(c)) : "absent"); if (!c) continue; methods(c, '-'); methods(object_getClass(c), '+');
            unsigned k; objc_property_t *p = class_copyPropertyList(c, &k); for (unsigned i = 0; i < k; i++) printf(" @%s %s\n", property_getName(p[i]), property_getAttributes(p[i])); Protocol *__unsafe_unretained *q = class_copyProtocolList(c, &k); for (unsigned i = 0; i < k; i++) printf(" <%s>\n", protocol_getName(q[i])); }
    } else if (!strcmp(argv[1], "noapp")) { id d = helper(); printf("symbol %d without an application: %s\n", !!dlsym(mh, "UINSSharedApplicationDelegate"), d ? object_getClassName(d) : "nil");
    } else { alarm(25); return UIApplicationMain(argc, argv, nil, @"D"); }
} }
