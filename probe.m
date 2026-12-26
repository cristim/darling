#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdio.h>
static id make(NSString *name) {
	Class c = NSClassFromString(name); SEL s = NSSelectorFromString(@"initWithIdentifier:title:image:");
	if ([name hasPrefix:@"_UITabElement"]) return ((id (*)(id, SEL, id, id, id))objc_msgSend)([c alloc], s, @"id", @"title", [UIImage systemImageNamed:@"star"]);
	if ([name isEqual:@"UITab"]) return [[UITab alloc] initWithTitle:@"title" image:nil identifier:@"id" viewControllerProvider:^(UITab *t) { return [UIViewController new]; }];
	return [[UITabGroup alloc] initWithTitle:@"title" image:nil identifier:@"id" children:@[] viewControllerProvider:^(UITab *t) { return [UIViewController new]; }];
}
static void run(void) {
	SEL set = NSSelectorFromString(@"_setTabBarPlacement:"), get = NSSelectorFromString(@"_tabBarPlacement"), get2 = NSSelectorFromString(@"tabBarPlacement");
	for (NSString *name in @[@"UITab", @"UITabGroup", @"_UITabElement", @"_UITabElementGroup"]) {
		Class c = NSClassFromString(name); Method m = class_getInstanceMethod(c, set), g = class_getInstanceMethod(c, get);
		printf("P %s set %s get %s get2 %d implemented by %s\n", name.UTF8String, m ? method_getTypeEncoding(m) : "none", g ? method_getTypeEncoding(g) : "none", [c instancesRespondToSelector:get2],
			({ Class o = c; while (m && class_getSuperclass(o) && class_getInstanceMethod(class_getSuperclass(o), set) == m) o = class_getSuperclass(o); class_getName(o); }));
		if (!m) continue;
		@try {
			UITab *t = make(name);
			printf("P  new: placement %ld preferred %ld\n", g ? ((long (*)(id, SEL))objc_msgSend)(t, get) : -1, (long)t.preferredPlacement);
			for (long v = -1; v <= 8; v++) {
				((void (*)(id, SEL, long))objc_msgSend)(t, set, v);
				printf("P  set %ld: placement %ld preferred %ld hidden %d\n", v, g ? ((long (*)(id, SEL))objc_msgSend)(t, get) : -1, (long)t.preferredPlacement, t.hidden);
			}
			UITab *u = make(name);
			for (long v = 0; v <= 5; v++) { u.preferredPlacement = v; printf("P  preferred %ld: placement %ld\n", v, g ? ((long (*)(id, SEL))objc_msgSend)(u, get) : -1); }
		} @catch (NSException *e) { printf("P  exception %s\n", e.reason.UTF8String); }
	}
	printf("P constants automatic %ld default %ld optional %ld movable %ld pinned %ld fixed %ld sidebarOnly %ld\n", (long)UITabPlacementAutomatic, (long)UITabPlacementDefault, (long)UITabPlacementOptional, (long)UITabPlacementMovable, (long)UITabPlacementPinned, (long)UITabPlacementFixed, (long)UITabPlacementSidebarOnly);
}
@interface D : NSObject <UIApplicationDelegate> @end
@implementation D
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o { run(); fflush(stdout); exit(0); }
@end
int main(int c, char **v) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool { return UIApplicationMain(c, v, nil, @"D"); } }
