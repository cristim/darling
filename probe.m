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
int main(void)
{
	@autoreleasepool {
		for (NSString *n in @[@"_setAllowsReordering:", @"_setSidebarAppearance:", @"_setChildren:", @"_setDelegate:", @"_identifier"]) { method("_UITabElementGroup", NO, n.UTF8String); method("_UITabElement", NO, n.UTF8String); method("UITabGroup", NO, n.UTF8String); }
		method("UITabBarControllerSidebar", NO, "_setDelegate:"); method("UITabBarControllerSidebar", NO, "_setEditable:");
		method("UINavigationController", NO, "_setAllowsInteractivePopWhenNavigationBarHidden:"); method("UINavigationController", NO, "_uip_setTabElement:"); method("UIViewController", NO, "_uip_setTabElement:");
		Class e = objc_getClass("_UITabElement"), g = objc_getClass("_UITabElementGroup"); NSArray *keys = @[@"allowsReordering", @"_allowsReordering", @"sidebarAppearance", @"_sidebarAppearance", @"delegate", @"_delegate", @"displayOrder", @"displayOrderIdentifiers", @"managingNavigationController", @"defaultChildIdentifier"];
		UITab *a = [[e alloc] initWithIdentifier:@"a" title:@"A" image:nil], *b = [[e alloc] initWithIdentifier:@"b" title:@"B" image:nil]; id x = [[g alloc] initWithIdentifier:@"g" title:@"G" image:nil children:@[a]];
		try(@"identifier", ^{ P("_identifier %s same as identifier %d", [[a _identifier] UTF8String], [[a _identifier] isEqual:a.identifier]); });
		all("group new", x, keys);
		try(@"reordering", ^{ [x _setAllowsReordering:YES]; all("after reordering YES", x, keys); [x _setAllowsReordering:NO]; });
		for (NSInteger i = -1; i < 5; i++) try(@"appearance", ^{ [x _setSidebarAppearance:i]; P("appearance %ld: public %s private %s", (long)i, text(x, @"sidebarAppearance").UTF8String, text(x, @"_sidebarAppearance").UTF8String); });
		try(@"children", ^{ NSMutableArray *k = [@[b, a] mutableCopy]; [x _setChildren:k]; [k removeAllObjects]; P("children after set: %lu first is b %d parent %s", (unsigned long)[[x children] count], [[x children] firstObject] == b, b.parent ? "yes" : "nil"); });
		try(@"children nil", ^{ [x _setChildren:nil]; P("children after nil: %s", [x children] ? [NSString stringWithFormat:@"%lu", (unsigned long)[[x children] count]].UTF8String : "nil"); });
		try(@"group delegate", ^{ __weak id w; @autoreleasepool { NSObject *d = [NSObject new]; w = d; [x _setDelegate:d]; all("group with delegate", x, @[@"delegate", @"_delegate"]); } P("group delegate is %s", w ? "kept" : "weak"); });
		UITabBarController *c = [UITabBarController new]; UITabBarControllerSidebar *s = c.sidebar; NSArray *sk = @[@"delegate", @"_delegate", @"editable", @"isEditable", @"_isEditable", @"_editable", @"isEditing", @"preferredLayout", @"isHidden"];
		all("sidebar new", s, sk); try(@"editable", ^{ [s _setEditable:YES]; all("sidebar editable YES", s, sk); [s _setEditable:NO]; all("sidebar editable NO", s, sk); });
		try(@"sidebar delegate", ^{ __weak id w; @autoreleasepool { NSObject *d = [NSObject new]; w = d; [s _setDelegate:d]; all("sidebar with delegate", s, @[@"delegate", @"_delegate"]); } P("sidebar delegate is %s", w ? "kept" : "weak"); });
		UINavigationController *n = [[UINavigationController alloc] initWithRootViewController:[UIViewController new]]; NSArray *nk = @[@"_allowsInteractivePopWhenNavigationBarHidden", @"_uip_tabElement", @"tab", @"isNavigationBarHidden"];
		all("navigation new", n, nk); try(@"pop", ^{ [n _setAllowsInteractivePopWhenNavigationBarHidden:YES]; all("navigation pop YES", n, nk); });
		try(@"element", ^{ [n _uip_setTabElement:a]; all("navigation with element", n, nk); P("tab is the element %d; element's controller %s same %d; item title '%s'", n.tab == a, a.viewController ? "yes" : "nil", a.viewController == n, n.tabBarItem.title.UTF8String ?: "nil"); });
		try(@"controllers", ^{ c.viewControllers = @[n]; P("tab bar: tabs %lu first is the element %d selected %d element's controller %s", (unsigned long)c.tabs.count, c.tabs.firstObject == a, c.selectedTab == a, a.tabBarController ? "yes" : "nil"); });
		try(@"element nil", ^{ [n _uip_setTabElement:nil]; all("navigation without element", n, nk); });
		P("end");
	}
}
