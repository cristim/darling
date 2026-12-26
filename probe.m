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
static void has(const char *cls, const char *sel) { Class c = objc_getClass(cls); SEL s = sel_registerName(sel); Method m = c ? class_getInstanceMethod(c, s) : NULL; Class o = c; while (o && class_getSuperclass(o) && class_getInstanceMethod(class_getSuperclass(o), s) == m) o = class_getSuperclass(o);
	P("%s %s: %s types %s on %s", cls, sel, m ? "yes" : (c ? "NO" : "no class"), m ? method_getTypeEncoding(m) : "-", m ? class_getName(o) : "-"); }
#define GETB(o, name) ((BOOL (*)(id, SEL))objc_msgSend)(o, sel_registerName(name))
#define GET(o, name) ((id (*)(id, SEL))objc_msgSend)(o, sel_registerName(name))
int main(void)
{
	@autoreleasepool {
		const char *pairs[][2] = { {"UINavigationController", "_hostingNavigationBar"}, {"UIViewController", "_hostingNavigationBar"}, {"UIScrollView", "_isAnimatingScroll"}, {"UIScrollView", "_isAnimatingScrollTest"}, {"UIScrollView", "_shouldDeriveVisibleBoundsFromContainingScrollView"}, {"UIScrollView", "_setShouldDeriveVisibleBoundsFromContainingScrollView:"}, {"UIView", "coordinateSpace"}, {"UIScrollEdgeEffect", "_setColor:"}, {"UIScrollEdgeEffect", "_color"}, {"UIViewController", "_updateTabBarLayout"}, {"UITabBarController", "_updateTabBarLayout"}, {"UITabBarController", "_setMaximumNumberOfItems:"}, {"UITabBarController", "_maximumNumberOfItems"}, {"_UIScrollPocketInteraction", "initWithScrollView:edge:style:"} };
		for (int i = 0; i < 14; i++) has(pairs[i][0], pairs[i][1]);
		try(@"navigation", ^{ UINavigationController *n = [[UINavigationController alloc] initWithRootViewController:[UIViewController new]]; if ([n respondsToSelector:sel_registerName("_hostingNavigationBar")]) { id b = GET(n, "_hostingNavigationBar"); P("_hostingNavigationBar %s same as navigationBar %d", b ? object_getClassName(b) : "nil", b == n.navigationBar); (void)n.view; b = GET(n, "_hostingNavigationBar"); P("after view: %s", b ? object_getClassName(b) : "nil"); UINavigationController *in = [UINavigationController new]; [n pushViewController:[UIViewController new] animated:NO]; (void)in; } });
		try(@"scroll", ^{ UIScrollView *s = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, 100, 100)]; s.contentSize = CGSizeMake(100, 1000); for (int k = 0; k < 2; k++) { if ([s respondsToSelector:sel_registerName("_isAnimatingScroll")]) P("_isAnimatingScroll %d", GETB(s, "_isAnimatingScroll")); if ([s respondsToSelector:sel_registerName("_isAnimatingScrollTest")]) P("_isAnimatingScrollTest %d", GETB(s, "_isAnimatingScrollTest")); [s setContentOffset:CGPointMake(0, 500) animated:YES]; P("after an animated scroll:"); }
			if ([s respondsToSelector:sel_registerName("_shouldDeriveVisibleBoundsFromContainingScrollView")]) P("_shouldDerive %d", GETB(s, "_shouldDeriveVisibleBoundsFromContainingScrollView")); });
		try(@"space", ^{ UIView *v = [UIView new]; if ([v respondsToSelector:@selector(coordinateSpace)]) { id c = GET(v, "coordinateSpace"); P("coordinateSpace %s is the view %d", c ? object_getClassName(c) : "nil", c == v); } });
		try(@"edge", ^{ UIScrollView *s = [UIScrollView new]; UIScrollEdgeEffect *f = s.topEdgeEffect; if ([f respondsToSelector:sel_registerName("_setColor:")]) { ((void (*)(id, SEL, id))objc_msgSend)(f, sel_registerName("_setColor:"), UIColor.redColor); if ([f respondsToSelector:sel_registerName("_color")]) { id c = GET(f, "_color"); P("_color %s same %d", c ? object_getClassName(c) : "nil", [c isEqual:UIColor.redColor]); } id d = GET(s.bottomEdgeEffect, "_color"); P("default _color %s", d ? object_getClassName(d) : "nil"); } });
		try(@"tabs", ^{ UITabBarController *t = [UITabBarController new]; NSInteger (*get)(id, SEL) = (void *)objc_msgSend; void (*set)(id, SEL, NSInteger) = (void *)objc_msgSend; SEL g = sel_registerName("_maximumNumberOfItems"), p = sel_registerName("_setMaximumNumberOfItems:"); if ([t respondsToSelector:g]) P("maximum %ld", (long)get(t, g)); if ([t respondsToSelector:p]) { set(t, p, 7); if ([t respondsToSelector:g]) P("after 7: %ld", (long)get(t, g)); set(t, p, 0); if ([t respondsToSelector:g]) P("after 0: %ld", (long)get(t, g)); } });
		try(@"pocket", ^{ Class c = objc_getClass("_UIScrollPocketInteraction"); P("pocket superclass %s", c ? class_getName(class_getSuperclass(c)) : "-"); if (c && [c instancesRespondToSelector:sel_registerName("initWithScrollView:edge:style:")]) { UIScrollView *s = [UIScrollView new]; id x = ((id (*)(id, SEL, id, NSUInteger, NSInteger))objc_msgSend)([c alloc], sel_registerName("initWithScrollView:edge:style:"), s, 1, 0); P("pocket %s conforms to UIInteraction %d", x ? object_getClassName(x) : "nil", [x conformsToProtocol:@protocol(UIInteraction)]); } });
		P("end");
	}
}
