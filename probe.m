#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include <stdio.h>
#define SHOW(e) do { @try { id v_ = (e); printf("P   %s = %s <%s>\n", #e, [[v_ description] UTF8String], v_ ? object_getClassName(v_) : "nil"); } @catch (NSException *x) { printf("P   %s raised %s: %s\n", #e, x.name.UTF8String, x.reason.UTF8String); } } while (0)
@interface UIApplication (Probe) - (id)_launchTestName; - (BOOL)isLaunchTest:(id)n; - (id)_extendLaunchTest; @end
static void show(const char *w) { UIApplication *a = [UIApplication sharedApplication]; printf("P == %s, application %s state %ld\n", w, a ? "exists" : "nil", (long)a.applicationState); SHOW([a _launchTestName]); SHOW([a _extendLaunchTest]); if (a) { SHOW(@([a isLaunchTest:nil])); SHOW(@([a isLaunchTest:@"x"])); SHOW(@([a isLaunchTest:[a _launchTestName]])); printf("P   same object %d\n", [a _launchTestName] == [a _launchTestName]); } }
@interface S : UIResponder <UIWindowSceneDelegate> @end
@implementation S
- (void)scene:(UIScene *)s willConnectToSession:(UISceneSession *)e options:(UISceneConnectionOptions *)o { show("scene will connect"); }
@end
@interface D : UIResponder <UIApplicationDelegate> @end
@implementation D
- (instancetype)init { if ((self = [super init])) show("delegate init"); return self; }
- (BOOL)application:(UIApplication *)a willFinishLaunchingWithOptions:(NSDictionary *)o { show("will finish"); return YES; }
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o { show("did finish"); dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4e9), dispatch_get_main_queue(), ^{ show("4 s later"); exit(0); }); return YES; }
- (UISceneConfiguration *)application:(UIApplication *)a configurationForConnectingSceneSession:(UISceneSession *)s options:(UISceneConnectionOptions *)o { UISceneConfiguration *c = [[UISceneConfiguration alloc] initWithName:nil sessionRole:s.role]; c.delegateClass = [S class]; return c; }
@end
int main(int argc, char **argv) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool { printf("P ######## arguments"); for (int i = 1; i < argc; i++) printf(" %s", argv[i]); puts(""); return UIApplicationMain(argc, argv, nil, @"D"); } }
