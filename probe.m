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
int main(void)
{
	@autoreleasepool {
		Class e = objc_getClass("_UITabElement"), g = objc_getClass("_UITabElementGroup");
		UITab *(^el)(NSString *) = ^(NSString *i) { return (UITab *)[[e alloc] initWithIdentifier:i title:i.uppercaseString image:[UIImage systemImageNamed:@"star"]]; };
		try(@"item", ^{
			UITab *a = el(@"a"); UINavigationController *n = nav(@"root"), *m = nav(@"other"); UITabBarItem *own = n.tabBarItem; P("before: title '%s' controller title '%s'", u(own.title), u(n.title));
			[n _uip_setTabElement:a]; [m _uip_setTabElement:a]; P("same item object as before %d, shared by two controllers %d, title '%s' image %d controller title '%s'", n.tabBarItem == own, n.tabBarItem == m.tabBarItem, u(n.tabBarItem.title), n.tabBarItem.image != nil, u(n.title));
			a.title = @"A2"; P("after element title A2: item '%s' controller '%s'", u(n.tabBarItem.title), u(n.title));
			n.viewControllers.firstObject.title = @"root2"; P("after root title: item '%s' element '%s' controller '%s'", u(n.tabBarItem.title), u(a.title), u(n.title));
			n.tabBarItem.badgeValue = @"5"; P("item badge 5: element badge %s", u(a.badgeValue)); a.badgeValue = @"7"; P("element badge 7: item badge %s", u(n.tabBarItem.badgeValue));
			[n _uip_setTabElement:nil]; P("after nil: item title '%s' badge %s same as own %d", u(n.tabBarItem.title), u(n.tabBarItem.badgeValue), n.tabBarItem == own);
			UITabBarItem *mine = [[UITabBarItem alloc] initWithTitle:@"mine" image:nil tag:3]; UINavigationController *k = nav(@"k"); k.tabBarItem = mine; [k _uip_setTabElement:el(@"z")]; P("own item set first: item '%s' same %d", u(k.tabBarItem.title), k.tabBarItem == mine);
		});
		try(@"plain", ^{ UITabBarController *c = [UITabBarController new]; UINavigationController *n = nav(@"one"), *m = nav(@"two"); [n _uip_setTabElement:el(@"a")]; [m _uip_setTabElement:el(@"b")]; c.viewControllers = @[n, m]; bar("elements set before", c); P("n.tab %s element controller %s element's tab bar controller %d", u(n.tab.identifier), u([[(id)n valueForKey:@"_uip_tabElement"] viewController] ? @"yes" : nil), [(UITab *)[(id)n valueForKey:@"_uip_tabElement"] tabBarController] == c); c.selectedIndex = 1; bar("second selected", c); });
		try(@"later", ^{ UITabBarController *c = [UITabBarController new]; UINavigationController *n = nav(@"one"), *m = nav(@"two"); c.viewControllers = @[n, m]; bar("no elements", c); [n _uip_setTabElement:el(@"a")]; bar("element set later", c); });
		try(@"group", ^{ UITabBarController *c = [UITabBarController new]; UINavigationController *n = nav(@"one"), *m = nav(@"two"), *o = nav(@"three"); UITab *a = el(@"a"), *b = el(@"b"), *t = el(@"t"); id x = [[g alloc] initWithIdentifier:@"g" title:@"G" image:nil children:@[a, b]]; (void)x; [n _uip_setTabElement:a]; [m _uip_setTabElement:b]; [o _uip_setTabElement:t]; c.viewControllers = @[o, n, m]; bar("top element first, then two in a group", c); });
		try(@"group element", ^{ UITabBarController *c = [UITabBarController new]; UINavigationController *n = nav(@"one"); id x = [[g alloc] initWithIdentifier:@"g" title:@"G" image:nil children:@[el(@"a")]]; [n _uip_setTabElement:x]; c.viewControllers = @[n]; bar("the group itself", c); });
		P("end");
	}
}
