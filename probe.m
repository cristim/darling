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
int main(void)
{
	@autoreleasepool {
		for (NSString *n in @[@"headphones", @"square.stack.fill", @"darling.unknown"]) P("symbol %s %s", n.UTF8String, [UIImage systemImageNamed:n] ? "image" : "nil");
		UIViewController *root = [UIViewController new];
		INIT(UIViewController, init);
		INIT(UINavigationController, init); INIT(UINavigationController, initWithRootViewController:root); INIT(UINavigationController, initWithNavigationBarClass:nil toolbarClass:nil); INIT(UINavigationController, initWithNavigationBarClass:UINavigationBar.class toolbarClass:UIToolbar.class);
		INIT(UITabBarController, init); INIT(UITabBarController, initWithTabs:@[]);
		INIT(UISplitViewController, init); INIT(UISplitViewController, initWithStyle:UISplitViewControllerStyleDoubleColumn);
		INIT(UITableViewController, init); INIT(UITableViewController, initWithStyle:UITableViewStylePlain);
		INIT(UICollectionViewController, initWithCollectionViewLayout:[UICollectionViewFlowLayout new]);
		INIT(UIPageViewController, init); INIT(UIPageViewController, initWithTransitionStyle:UIPageViewControllerTransitionStyleScroll navigationOrientation:UIPageViewControllerNavigationOrientationHorizontal options:nil);
		INIT(UISearchController, init); INIT(UISearchController, initWithSearchResultsController:nil);
		INIT(UIAlertController, init); 
		method("_UITabElementGroup", NO, "initWithIdentifier:title:image:children:"); method("_UITabElement", NO, "initWithIdentifier:title:image:children:"); method("_UITabElement", YES, "_searchElement"); method("UITabBarController", NO, "_uip_sidebar"); method("UITabBarController", NO, "_uip_setPreferredSidebarMode:");
		try(@"group", ^{
			UIImage *im = [UIImage systemImageNamed:@"star"]; Class e = objc_getClass("_UITabElement"), g = objc_getClass("_UITabElementGroup");
			UITab *a = [[e alloc] initWithIdentifier:@"a" title:@"A" image:im], *b = [[e alloc] initWithIdentifier:@"b" title:@"B" image:nil];
			NSMutableArray *kids = [@[a, b] mutableCopy]; UITab *x = [[g alloc] initWithIdentifier:@"g" title:@"G" image:im children:kids];
			tab("group", x); tab("child a", a); P("group.image same %d", x.image == im);
			BOOL has = [x respondsToSelector:@selector(children)]; P("responds children %d setChildren %d selectedChild %d", has, [x respondsToSelector:@selector(setChildren:)], [x respondsToSelector:@selector(selectedChild)]);
			if (has) { NSArray *c = [(UITabGroup *)x children]; P("children %lu first is a %d", (unsigned long)c.count, c.firstObject == a); [kids removeLastObject]; P("after changing the array: %lu", (unsigned long)[[(UITabGroup *)x children] count]); }
			UITab *n = [[g alloc] initWithIdentifier:@"n" title:@"N" image:nil children:nil]; tab("nil children", n); if (has) P("nil children gives %s", [(UITabGroup *)n children] ? "array" : "nil");
			UITab *o = [[g alloc] initWithIdentifier:@"o" title:@"O" image:nil]; if (has) P("three argument init gives %s", [(UITabGroup *)o children] ? "array" : "nil");
		});
		try(@"search", ^{ Class e = objc_getClass("_UITabElement"); UITab *s = [e _searchElement], *t = [e _searchElement]; tab("search", s); P("search same object %d", s == t); tab("search of group", [objc_getClass("_UITabElementGroup") _searchElement]); });
		try(@"sidebar", ^{
			UITabBarController *c = [UITabBarController new]; id s = [c _uip_sidebar]; P("sidebar %s same as public %d stable %d", s ? class_getName(object_getClass(s)) : "nil", s == c.sidebar, s == [c _uip_sidebar]);
			P("new: layout %ld hidden %d mode %ld", (long)c.sidebar.preferredLayout, c.sidebar.isHidden, (long)c.mode);
			for (NSInteger m = -1; m < 5; m++) try([NSString stringWithFormat:@"mode %ld", (long)m], ^{ [c _uip_setPreferredSidebarMode:m]; P("sidebar mode %ld: layout %ld hidden %d mode %ld", (long)m, (long)c.sidebar.preferredLayout, c.sidebar.isHidden, (long)c.mode); });
		});
		P("end");
	}
}
