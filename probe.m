#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include <stdio.h>
#define SHOW(e) do { @try { id v_ = (e); printf("P %s = %s <%s>\n", #e, [[v_ description] UTF8String], v_ ? object_getClassName(v_) : "nil"); } @catch (NSException *x) { printf("P %s raised %s: %s\n", #e, x.name.UTF8String, x.reason.UTF8String); } } while (0)
@interface UIApplication (Probe) - (id)_launchTestName; @end
static void list(Class c) { unsigned n; Method *m = class_copyMethodList(c, &n); for (unsigned i = 0; i < n; i++) { const char *s = sel_getName(method_getName(m[i])); if (strstr(s, "launchTest") || strstr(s, "LaunchTest") || strstr(s, "runTest") || strstr(s, "RunTest") || strstr(s, "unTest") || strstr(s, "TestName")) printf("P %s -%s %s\n", class_getName(c), s, method_getTypeEncoding(m[i])); } }
static void show(const char *w) { printf("P == %s\n", w); SHOW([[UIApplication sharedApplication] _launchTestName]); }
@interface D : UIResponder <UIApplicationDelegate> @end
@implementation D
- (BOOL)application:(UIApplication *)a willFinishLaunchingWithOptions:(NSDictionary *)o { show("will finish"); return YES; }
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o { show("did finish"); exit(0); }
@end
int main(int argc, char **argv) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	printf("P arguments"); for (int i = 1; i < argc; i++) printf(" %s", argv[i]); puts(""); list([UIApplication class]);
	SHOW([[UIApplication alloc] init]); show("before the run loop");
	return UIApplicationMain(1, argv, nil, @"D"); } }
