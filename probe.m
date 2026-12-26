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
		void (^show)(const char *, UIViewController *, UITab *) = ^(const char *w, UIViewController *n, UITab *a) { UITabBarItem *i = n.tabBarItem; P("%s: item '%s' image %d badge %s enabled %d controller '%s' | element '%s' badge %s", w, u(i.title), i.image != nil, u(i.badgeValue), i.enabled, u(n.title), u(a.title), u(a.badgeValue)); };
		for (int titled = 0; titled < 2; titled++) try(titled ? @"titled" : @"untitled", ^{
			UITab *a = el(@"a"), *b = el(@"b"); UINavigationController *n = nav(titled ? @"root" : nil), *m = nav(nil); UITabBarItem *own = n.tabBarItem; own.badgeValue = @"1"; show("new", n, a);
			[n _uip_setTabElement:a]; show("set", n, a);
			a.title = @"A2"; show("element title", n, a); a.image = nil; show("element image nil", n, a); a.badgeValue = @"7"; show("element badge", n, a); a.enabled = NO; show("element disabled", n, a);
			n.tabBarItem.badgeValue = @"5"; show("item badge", n, a); n.tabBarItem.title = @"I"; show("item title", n, a); n.viewControllers.firstObject.title = @"root2"; show("root title", n, a); a.title = @"A3"; show("element title again", n, a);
			[n _uip_setTabElement:b]; show("other element", n, b); a.title = @"old"; show("old element title", n, a);
			[m _uip_setTabElement:b]; show("m has it too", m, b); b.title = @"B2"; show("title, first", n, b); show("title, second", m, b);
			[m _uip_setTabElement:nil]; show("second nil", m, b); b.title = @"B3"; show("title after, first", n, b); show("title after, second", m, b);
			[n _uip_setTabElement:nil]; show("first nil", n, b); b.title = @"B4"; show("title after nil", n, b); P("same item %d", n.tabBarItem == own);
			UITabBarItem *mine = [[UITabBarItem alloc] initWithTitle:@"mine" image:nil tag:3]; [n _uip_setTabElement:a]; n.tabBarItem = mine; show("own item set later", n, a); a.title = @"A9"; show("element title then", n, a);
		});
		P("end");
	}
}
