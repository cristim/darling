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
static int calls;
static id nib(id self, SEL s, id n, id b)
{
	calls++;
	struct objc_super u = {self, class_getSuperclass(object_getClass(self))};
	return ((id (*)(struct objc_super *, SEL, id, id))objc_msgSendSuper)(&u, s, n, b);
}
static Class sub(Class c)
{
	static int k; Class d = objc_allocateClassPair(c, [NSString stringWithFormat:@"Sub%d", k++].UTF8String, 0);
	class_addMethod(d, @selector(initWithNibName:bundle:), (IMP)nib, "@@:@@"); objc_registerClassPair(d); return d;
}
static void try(NSString *what, void (^b)(void)) { @try { b(); } @catch (NSException *e) { P("%s raised %s: %.200s", what.UTF8String, e.name.UTF8String, e.reason.UTF8String); } }
#define INIT(cls, call) try(@#cls " " #call, ^{ calls = 0; cls *x = [(cls *)[sub([cls class]) alloc] call]; P("init %s %s: nib override called %d, result %s", #cls, #call, calls, x ? "object" : "nil"); })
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
static int styles, bars;
static id style(id self, SEL s, NSInteger v) { styles++; struct objc_super u = {self, class_getSuperclass(object_getClass(self))}; return ((id (*)(struct objc_super *, SEL, NSInteger))objc_msgSendSuper)(&u, s, v); }
static id barinit(id self, SEL s, Class a, Class b) { bars++; struct objc_super u = {self, class_getSuperclass(object_getClass(self))}; return ((id (*)(struct objc_super *, SEL, Class, Class))objc_msgSendSuper)(&u, s, a, b); }
static id decode(Class c) { NSKeyedArchiver *a = [[NSKeyedArchiver alloc] initRequiringSecureCoding:NO]; [a encodeObject:@"x" forKey:@"x"]; [a finishEncoding]; NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData:a.encodedData error:NULL]; return [[c alloc] initWithCoder:u]; }
int main(void)
{
	@autoreleasepool {
		Class t = sub(UITableViewController.class); class_addMethod(t, @selector(initWithStyle:), (IMP)style, "@@:q");
		calls = styles = 0; UITableViewController *x = [[t alloc] init]; P("table init: style override %d nib override %d style %ld clears %d", styles, calls, (long)x.tableView.style, x.clearsSelectionOnViewWillAppear);
		calls = styles = 0; x = [[t alloc] initWithNibName:nil bundle:nil]; P("table nib: style override %d", styles);
		x = [[UITableViewController alloc] initWithStyle:UITableViewStyleGrouped]; P("table style: clears %d", x.clearsSelectionOnViewWillAppear);
		Class n = sub(UINavigationController.class); class_addMethod(n, @selector(initWithNavigationBarClass:toolbarClass:), (IMP)barinit, "@@:##");
		bars = 0; (void)[[n alloc] init]; P("nav init: bar class override %d", bars); bars = 0; (void)[[n alloc] initWithRootViewController:[UIViewController new]]; P("nav root: bar class override %d", bars);
		Class sp = sub(UISplitViewController.class); class_addMethod(sp, @selector(initWithStyle:), (IMP)style, "@@:q"); styles = 0; UISplitViewController *sv = [[sp alloc] init]; P("split init: style override %d style %ld", styles, (long)sv.style);
		UICollectionViewController *cv = [[UICollectionViewController alloc] initWithCollectionViewLayout:[UICollectionViewFlowLayout new]]; P("collection: clears %d", cv.clearsSelectionOnViewWillAppear);
		for (Class c in @[UIViewController.class, UINavigationController.class, UITabBarController.class, UISplitViewController.class, UITableViewController.class]) try(NSStringFromClass(c), ^{ calls = 0; id o = decode(sub(c)); P("coder %s: nib override %d %s", class_getName(c), calls, o ? "object" : "nil"); });
		Class e = objc_getClass("_UITabElement"), g = objc_getClass("_UITabElementGroup");
		try(@"group", ^{
			UITab *a = [[e alloc] initWithIdentifier:@"a" title:@"A" image:nil]; UITabGroup *k = [[g alloc] initWithIdentifier:@"g" title:@"G" image:nil children:@[a]];
			P("selected child %s", k.selectedChild ? k.selectedChild.identifier.UTF8String : "nil");
			UITabGroup *o = [[g alloc] initWithIdentifier:@"o" title:@"O" image:nil]; P("three argument init: children %s count %lu", o.children ? "array" : "nil", (unsigned long)o.children.count);
			o = [[g alloc] initWithIdentifier:@"o" title:@"O" image:nil children:@[]]; P("empty children: %s", o.children ? "array" : "nil");
		});
		try(@"search", ^{ UITab *s = [e _searchElement]; P("search image is magnifyingglass %d", [s.image isEqual:[UIImage systemImageNamed:@"magnifyingglass"]]); id q = [[object_getClass(s) alloc] init]; tab("search init", q); });
		try(@"sidebar", ^{ UITabBarController *c = [UITabBarController new]; c.mode = UITabBarControllerModeTabSidebar; [c _uip_setPreferredSidebarMode:0]; P("from mode 2, sidebar mode 0 gives mode %ld", (long)c.mode); c.sidebar.hidden = YES; [c _uip_setPreferredSidebarMode:2]; P("hidden after sidebar mode 2: %d", c.sidebar.isHidden); });
		P("end");
	}
}
