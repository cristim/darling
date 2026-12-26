// Public runtime API only: what the methods News calls do on macOS, and which initializers reach a subclass's initWithNibName:bundle:.
#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <stdio.h>
#define P(...) do { printf("P " __VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
@interface NSObject (Probe)
- (id)initWithIdentifier:(NSString *)i title:(NSString *)t image:(UIImage *)m;
- (id)initWithIdentifier:(NSString *)i title:(NSString *)t image:(UIImage *)m children:(NSArray *)c;
- (NSInteger)_tabBarPlacement;
+ (id)_searchElement;
- (id)_uip_sidebar;
- (void)_uip_setPreferredSidebarMode:(NSInteger)m;
@end
static void try(NSString *what, void (^b)(void)) { @try { b(); } @catch (NSException *e) { P("%s raised %s: %.200s", what.UTF8String, e.name.UTF8String, e.reason.UTF8String); } }
static void method(const char *cls, BOOL meta, const char *name)
{
	Class c = objc_getClass(cls); if (meta) c = object_getClass(c); Method m = class_getInstanceMethod(c, sel_registerName(name)); if (!m) { P("%s %s: none", cls, name); return; }
	Class o = c; while (class_getSuperclass(o) && class_getInstanceMethod(class_getSuperclass(o), sel_registerName(name))) o = class_getSuperclass(o);
	P("%s %s: %s from %s", cls, name, method_getTypeEncoding(m), class_getName(o));
}
static void tab(const char *w, UITab *t)
{
	if (!t) { P("%s nil", w); return; }
	NSMutableString *c = [NSMutableString string]; for (Class k = object_getClass(t); k; k = class_getSuperclass(k)) [c appendFormat:@"%s ", class_getName(k)];
	P("%s: [%s] id '%s' title '%s' image %s symbol %d placement %ld preferred %ld hidden %d enabled %d vc %s parent %s group %d", w, c.UTF8String, t.identifier.UTF8String, t.title.UTF8String, t.image ? "yes" : "nil", t.image.isSymbolImage,
	  [t respondsToSelector:@selector(_tabBarPlacement)] ? (long)[t _tabBarPlacement] : -99, (long)t.preferredPlacement, t.isHidden, t.isEnabled, t.viewController ? "yes" : "nil", t.parent.identifier.UTF8String ?: "nil", [t isKindOfClass:UITabGroup.class]);
}

@interface NSObject (Next)
- (void)_setAllowsReordering:(BOOL)x; - (void)_setSidebarAppearance:(NSInteger)x; - (void)_setChildren:(NSArray *)x; - (NSString *)_identifier;
- (void)_setDelegate:(id)x; - (void)_setEditable:(BOOL)x; - (void)_setAllowsInteractivePopWhenNavigationBarHidden:(BOOL)x; - (void)_uip_setTabElement:(id)x;
@end
static NSString *text(id o, NSString *key) { @try { SEL s = NSSelectorFromString(key); if (![o respondsToSelector:s]) return @"none"; Method m = class_getInstanceMethod(object_getClass(o), s); char t = method_getTypeEncoding(m)[0];
	if (t == '@') return [NSString stringWithFormat:@"%@", ((id (*)(id, SEL))objc_msgSend)(o, s) ? @"object" : @"nil"]; if (t == 'B' || t == 'c') return ((BOOL (*)(id, SEL))objc_msgSend)(o, s) ? @"YES" : @"NO"; return [NSString stringWithFormat:@"%ld", ((long (*)(id, SEL))objc_msgSend)(o, s)]; } @catch (NSException *e) { return e.name; } }
static void all(const char *w, id o, NSArray *keys) { NSMutableString *r = [NSMutableString string]; for (NSString *k in keys) [r appendFormat:@"%@=%@ ", k, text(o, k)]; P("%s: %s", w, r.UTF8String); }
static const char *u(id o) { return o ? [[o description] UTF8String] : "nil"; }
static void bar(const char *w, UITabBarController *c) { NSMutableString *t = [NSMutableString string], *i = [NSMutableString string]; for (UITab *x in c.tabs) [t appendFormat:@"%s:%@ ", class_getName(object_getClass(x)), x.identifier]; @try { for (UITabBarItem *x in c.tabBar.items) [i appendFormat:@"%@ ", x.title]; } @catch (NSException *e) { [i appendString:e.name]; }
	P("%s: tabs [%s] selectedTab %s selectedIndex %ld items [%s] controllers %lu", w, t.UTF8String, u(c.selectedTab.identifier), (long)c.selectedIndex, i.UTF8String, (unsigned long)c.viewControllers.count); }
static UINavigationController *nav(NSString *title) { UIViewController *r = [UIViewController new]; r.title = title; return [[UINavigationController alloc] initWithRootViewController:r]; }
#define SELN(n) sel_registerName(n)
#define GET(o, name) ((id (*)(id, SEL))objc_msgSend)(o, SELN(name))
#define GETB(o, name) ((BOOL (*)(id, SEL))objc_msgSend)(o, SELN(name))
static int layouts; @interface Bar : UITabBarController @end @implementation Bar - (void)viewDidLayoutSubviews { [super viewDidLayoutSubviews]; layouts++; } @end
static NSString *want;
@interface App : UIResponder <UIApplicationDelegate> @property (strong) UIWindow *window; @end
static void pump(double s) { [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
static void run(App *app)
{
	UIWindow *w = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 600, 600)]; app.window = w; w.rootViewController = [UIViewController new]; [w makeKeyAndVisible]; P("%s: window scene %s", want.UTF8String, w.windowScene ? "yes" : "nil");
	void (*set)(id, SEL, NSUInteger) = (void *)objc_msgSend; SEL m = SELN("_setMaximumNumberOfItems:");
	UITabBarController *(^make)(int) = ^(int count) { UITabBarController *t = [UITabBarController new]; NSMutableArray *v = [NSMutableArray array]; for (int k = 0; k < count; k++) { UIViewController *c = [UIViewController new]; c.title = [NSString stringWithFormat:@"%d", k]; [v addObject:c]; } t.viewControllers = v; return t; };
	void (^show)(const char *, UITabBarController *) = ^(const char *what, UITabBarController *t) { NSMutableString *r = [NSMutableString string]; for (UITabBarItem *x in t.tabBar.items) [r appendFormat:@"%@%s ", x.title ?: @"(none)", x == t.tabBar.selectedItem ? "*" : ""]; P("%s: items [%s] selectedIndex %ld title %s", what, r.UTF8String, (long)t.selectedIndex, u(t.selectedViewController.title)); };
	if ([want isEqual:@"keep"]) try(want, ^{ UITabBarController *t = make(7); w.rootViewController = t; [w layoutIfNeeded]; show("start", t); set(t, m, 3); show("3, at once", t); [t.view layoutIfNeeded]; show("after layoutIfNeeded", t); pump(0.3); show("later", t); set(t, m, 5); pump(0.3); show("5", t); set(t, m, 0); pump(0.3); show("0", t); set(t, m, 20); pump(0.3); show("20", t); });
	if ([want isEqual:@"select"]) try(want, ^{ UITabBarController *t = make(7); w.rootViewController = t; t.selectedIndex = 5; [w layoutIfNeeded]; show("5 selected", t); set(t, m, 3); pump(0.3); show("then 3", t); t.selectedIndex = 1; show("select 1", t); t.selectedIndex = 6; show("select 6", t); });
	if ([want isEqual:@"few"]) try(want, ^{ UITabBarController *t = make(3); w.rootViewController = t; set(t, m, 3); pump(0.3); show("3 of 3", t); set(t, m, 2); pump(0.3); show("2 of 3", t); set(t, m, 1); pump(0.3); show("1 of 3", t); t.viewControllers = @[ t.viewControllers[2] ]; show("one controller", t); });
	if ([want isEqual:@"unloaded"]) try(want, ^{ UITabBarController *t = make(7); set(t, m, 3); show("not loaded", t); t.viewControllers = [t.viewControllers subarrayWithRange:NSMakeRange(1, 6)]; show("new controllers", t); });
	if ([want isEqual:@"empty"]) try(want, ^{ UINavigationController *e = [UINavigationController new]; id a = GET(e, "_hostingNavigationBar"); id b = GET(e, "_hostingNavigationBar"); UINavigationBar *bar = e.navigationBar; id c = GET(e, "_hostingNavigationBar"); P("first %s second %s after navigationBar same %d", u(a), u(b), c == bar); UINavigationController *h = [[UINavigationController alloc] initWithRootViewController:[UIViewController new]]; h.navigationBarHidden = YES; P("hidden before loading %s", u(GET(h, "_hostingNavigationBar"))); h.navigationBarHidden = NO; P("shown again same %d", GET(h, "_hostingNavigationBar") == h.navigationBar); });
	if ([want isEqual:@"update"]) try(want, ^{ UITabBarController *t = make(2); P("loaded before %d", t.isViewLoaded); ((void (*)(id, SEL))objc_msgSend)(t, SELN("_updateTabBarLayout")); P("loaded after %d", t.isViewLoaded); w.rootViewController = t; [w layoutIfNeeded]; CGRect good = t.tabBar.frame; t.tabBar.frame = CGRectMake(1, 2, 30, 40); ((void (*)(id, SEL))objc_msgSend)(t, SELN("_updateTabBarLayout")); P("frame put back at once %d", CGRectEqualToRect(t.tabBar.frame, good)); [t.view layoutIfNeeded]; P("after layoutIfNeeded %d", CGRectEqualToRect(t.tabBar.frame, good)); });
	P("%s end", want.UTF8String); exit(0);
}
@implementation App
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{ run(self); }); return YES; }
@end
int main(int argc, char **argv) { @autoreleasepool { want = @(argv[1]); char *one[] = { argv[0], NULL }; return UIApplicationMain(1, one, nil, @"App"); } }
