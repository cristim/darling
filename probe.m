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
	if ([want isEqual:@"nav"]) try(want, ^{ UINavigationController *n = [[UINavigationController alloc] initWithRootViewController:[UIViewController new]]; UIViewController *plain = n.topViewController, *child = [UIViewController new]; [plain addChildViewController:child]; w.rootViewController = n; [w layoutIfNeeded]; pump(0.5);
		P("shown: nav own %d root %s child %s", GET(n, "_hostingNavigationBar") == n.navigationBar, u(GET(plain, "_hostingNavigationBar")), u(GET(child, "_hostingNavigationBar"))); UIViewController *second = [UIViewController new]; [n pushViewController:second animated:NO]; pump(0.3); P("pushed: nav own %d second %s", GET(n, "_hostingNavigationBar") == n.navigationBar, u(GET(second, "_hostingNavigationBar")));
		n.navigationBarHidden = YES; pump(0.3); P("hidden: nav own %d nil %d", GET(n, "_hostingNavigationBar") == n.navigationBar, GET(n, "_hostingNavigationBar") == nil); UINavigationController *e = [UINavigationController new]; P("empty nav own %d nil %d", GET(e, "_hostingNavigationBar") == e.navigationBar, GET(e, "_hostingNavigationBar") == nil); [e pushViewController:[UIViewController new] animated:NO]; P("empty after push own %d nil %d", GET(e, "_hostingNavigationBar") == e.navigationBar, GET(e, "_hostingNavigationBar") == nil); UINavigationController *f = [[UINavigationController alloc] initWithRootViewController:[UIViewController new]]; P("unloaded own %d nil %d", GET(f, "_hostingNavigationBar") == f.navigationBar, GET(f, "_hostingNavigationBar") == nil); [[UIViewController new] addChildViewController:f]; P("as child own %d nil %d", GET(f, "_hostingNavigationBar") == f.navigationBar, GET(f, "_hostingNavigationBar") == nil); });
	if ([want isEqual:@"scroll"]) try(want, ^{ UIScrollView *s = [[UIScrollView alloc] initWithFrame:w.bounds]; s.contentSize = CGSizeMake(300, 3000); [w.rootViewController.view addSubview:s]; [w layoutIfNeeded]; [s setContentOffset:CGPointMake(0, 900) animated:YES];
			P("in window: _isAnimatingScroll %d test %d scrollAnimating %d offset %g", GETB(s, "_isAnimatingScroll"), GETB(s, "_isAnimatingScrollTest"), s.isScrollAnimating, s.contentOffset.y); [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:1.5]]; P("later: _isAnimatingScroll %d test %d scrollAnimating %d offset %g", GETB(s, "_isAnimatingScroll"), GETB(s, "_isAnimatingScrollTest"), s.isScrollAnimating, s.contentOffset.y);
			[s setContentOffset:CGPointMake(0, 100) animated:NO]; P("no animation: %d %d", GETB(s, "_isAnimatingScroll"), GETB(s, "_isAnimatingScrollTest")); });
	if ([want isEqual:@"edge"]) try(want, ^{ UIScrollView *s = [UIScrollView new]; UIScrollEdgeEffect *f = s.topEdgeEffect; void (*set)(id, SEL, id) = (void *)objc_msgSend; UIColor *c = [UIColor colorWithRed:0.1 green:0.2 blue:0.3 alpha:1]; set(f, SELN("_setColor:"), c); P("same object %d, kept by the next topEdgeEffect %d, bottom %s", GET(f, "_color") == c, GET(s.topEdgeEffect, "_color") == c, u(GET(s.bottomEdgeEffect, "_color"))); set(f, SELN("_setColor:"), nil); P("after nil %s", u(GET(f, "_color"))); });
	if ([want isEqual:@"layout"]) try(want, ^{ Bar *t = [Bar new]; t.viewControllers = @[ [UIViewController new] ]; void (*go)(id, SEL) = (void *)objc_msgSend; go(t, SELN("_updateTabBarLayout")); P("loads the view %d", t.isViewLoaded); (void)t.view; [t.view layoutIfNeeded]; int b = layouts; go(t, SELN("_updateTabBarLayout")); int m = layouts; [t.view layoutIfNeeded]; P("layouts before %d right after %d after layoutIfNeeded %d", b, m, layouts); UIViewController *p = [UIViewController new]; go(p, SELN("_updateTabBarLayout")); P("plain loads the view %d", p.isViewLoaded); });
	if ([want isEqual:@"maximum"]) try(want, ^{ for (int first = 0; first < 2; first++) { UITabBarController *t = [UITabBarController new]; void (*set)(id, SEL, NSUInteger) = (void *)objc_msgSend; if (first) set(t, SELN("_setMaximumNumberOfItems:"), 3); NSMutableArray *v = [NSMutableArray array]; for (int k = 0; k < 7; k++) { UIViewController *c = [UIViewController new]; c.title = [NSString stringWithFormat:@"%d", k]; [v addObject:c]; } t.viewControllers = v; (void)t.view; [t.view layoutIfNeeded]; P("limit %s: controllers %lu items %lu tabs %lu", first ? "3" : "none", (unsigned long)t.viewControllers.count, (unsigned long)t.tabBar.items.count, (unsigned long)t.tabs.count); set(t, SELN("_setMaximumNumberOfItems:"), 4); [t.view setNeedsLayout]; [t.view layoutIfNeeded]; P("then 4: controllers %lu items %lu", (unsigned long)t.viewControllers.count, (unsigned long)t.tabBar.items.count); } });
	if ([want isEqual:@"pocket"]) try(want, ^{ Class c = objc_getClass("_UIScrollPocketInteraction"); UIScrollView *s = [UIScrollView new]; id x = ((id (*)(id, SEL, id, NSUInteger, int))objc_msgSend)([c alloc], SELN("initWithScrollView:edge:style:"), s, 1, 2); P("scrollView same %s edge %s style %s view %s", [x respondsToSelector:SELN("scrollView")] ? (GET(x, "scrollView") == s ? "yes" : "no") : "none", text(x, @"edge").UTF8String, text(x, @"style").UTF8String, text(x, @"view").UTF8String); UIView *v = [UIView new]; [v addInteraction:x]; P("added %d view same %d scroll view's interactions %lu", [v.interactions containsObject:x], [(id<UIInteraction>)x view] == v, (unsigned long)s.interactions.count); });
	P("%s end", want.UTF8String); exit(0);
}
@implementation App
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{ run(self); }); return YES; }
@end
int main(int argc, char **argv) { @autoreleasepool { want = @(argv[1]); char *one[] = { argv[0], NULL }; return UIApplicationMain(1, one, nil, @"App"); } }
