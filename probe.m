#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdio.h>
static void list(Class c) { unsigned n; Method *m = class_copyMethodList(c, &n); for (unsigned i = 0; i < n; i++) { NSString *s = NSStringFromSelector(method_getName(m[i])); if ([s rangeOfString:@"test" options:NSCaseInsensitiveSearch].length) printf("P %s %c%s %s\n", class_getName(c), class_isMetaClass(c) ? '+' : '-', s.UTF8String, method_getTypeEncoding(m[i])); } }
static const char *phase = "";
@interface Sub : UIApplication @end
@implementation Sub @end
@interface D : UIResponder <UIApplicationDelegate> @end
@implementation D
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o {
	list([UIApplication class]); list(object_getClass([UIApplication class]));
	printf("P subclass %s name %s\n", object_getClassName(a), [[a valueForKey:@"_launchTestName"] description].UTF8String);
	[[NSNotificationCenter defaultCenter] addObserverForName:nil object:nil queue:nil usingBlock:^(NSNotification *n) { if (*phase) printf("P   notification during %s: %s info %s\n", phase, n.name.UTF8String, n.userInfo.description.UTF8String); }];
	SEL one[] = { sel_registerName("startedTest:"), sel_registerName("finishedTest:"), sel_registerName("failedTest:"), sel_registerName("startedLaunchTest:") }; const char *names[] = { "launch", "other" };
	for (int j = 0; j < 2; j++) for (int i = 0; i < 4; i++) { if (![a respondsToSelector:one[i]]) { printf("P no %s\n", sel_getName(one[i])); continue; } phase = sel_getName(one[i]); @try { ((void (*)(id, SEL, id))objc_msgSend)(a, one[i], @(names[j])); printf("P %s %s returned\n", phase, names[j]); } @catch (NSException *x) { printf("P %s %s raised %s: %s\n", phase, names[j], x.name.UTF8String, x.reason.UTF8String); } phase = ""; }
	struct { const char *s; id b; } two[] = { { "finishedTest:extraResults:", @{ @"k" : @1 } }, { "failedTest:withFailure:", @"why" }, { "failedTest:withResults:", @{ @"k" : @1 } } };
	for (int i = 0; i < 3; i++) { SEL s = sel_registerName(two[i].s); if (![a respondsToSelector:s]) { printf("P no %s\n", two[i].s); continue; } phase = two[i].s; @try { ((void (*)(id, SEL, id, id))objc_msgSend)(a, s, @"launch", two[i].b); printf("P %s returned\n", phase); } @catch (NSException *x) { printf("P %s raised %s: %s\n", phase, x.name.UTF8String, x.reason.UTF8String); } phase = ""; }
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3e9), dispatch_get_main_queue(), ^{ puts("P still running after 3 s"); exit(0); }); return YES; }
@end
int main(int argc, char **argv) { setvbuf(stdout, 0, _IONBF, 0); atexit_b(^{ puts("P exit"); }); @autoreleasepool { return UIApplicationMain(argc, argv, @"Sub", @"D"); } }
