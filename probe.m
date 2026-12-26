#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include <stdio.h>
@interface UIImage (P) + (UIImage *)_systemImageNamed:(NSString *)n; + (UIImage *)_systemImageNamed:(NSString *)n withConfiguration:(id)c; @end
@interface UIStatusBarManager (P) - (void)setDebugMenuHandler:(id)h; - (id)debugMenuHandler; @end
static int argc_;
static void list(Class c, NSString *part) { unsigned n; Method *m = class_copyMethodList(c, &n); for (unsigned i = 0; i < n; i++) { NSString *s = NSStringFromSelector(method_getName(m[i])); if (!part || [s rangeOfString:part options:NSCaseInsensitiveSearch].length) printf("P %s %c%s %s\n", class_getName(c), class_isMetaClass(c) ? '+' : '-', s.UTF8String, method_getTypeEncoding(m[i])); } }
static void show(const char *w, UIImage *i) { printf("P %-46s %s symbol %d size %.1fx%.1f mode %ld class %s\n", w, i ? "image" : "nil", i.isSymbolImage, i.size.width, i.size.height, (long)i.renderingMode, object_getClassName(i)); }
@interface D : UIResponder <UIApplicationDelegate> @end
@implementation D
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o {
	list(object_getClass([UIImage class]), @"systemImageNamed"); list([UIStatusBarManager class], @"debug"); objc_property_t p = class_getProperty([UIStatusBarManager class], "debugMenuHandler"); printf("P property %s\n", p ? property_getAttributes(p) : "none");
	for (NSString *n in @[ @"star", @"star.fill", @"chevron.backward", @"news", @"no.such.symbol.name", @"" ]) { show([NSString stringWithFormat:@"systemImageNamed %@", n].UTF8String, [UIImage systemImageNamed:n]); show([NSString stringWithFormat:@"_systemImageNamed %@", n].UTF8String, [UIImage _systemImageNamed:n]); }
	UIImage *x = [UIImage systemImageNamed:@"star"], *y = [UIImage _systemImageNamed:@"star"]; printf("P star equal %d same %d private twice same %d\n", [x isEqual:y], x == y, [UIImage _systemImageNamed:@"star"] == y);
	@try { UIImage *z = [UIImage _systemImageNamed:nil]; show("_systemImageNamed nil", z); } @catch (NSException *e) { printf("P nil raised %s: %s\n", e.name.UTF8String, e.reason.UTF8String); }
	@try { UIImage *z = [UIImage systemImageNamed:nil]; show("systemImageNamed nil", z); } @catch (NSException *e) { printf("P public nil raised %s: %s\n", e.name.UTF8String, e.reason.UTF8String); }
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2e9), dispatch_get_main_queue(), ^{
		printf("P scenes %lu\n", (unsigned long)a.connectedScenes.count);
		for (UIScene *s in a.connectedScenes) if ([s isKindOfClass:[UIWindowScene class]]) { UIStatusBarManager *m = ((UIWindowScene *)s).statusBarManager; printf("P manager %s same object %d handler %s\n", object_getClassName(m), m == ((UIWindowScene *)s).statusBarManager, [[m debugMenuHandler] description].UTF8String); int captured = argc_; id h = ^{ printf("%d", captured); }; [m setDebugMenuHandler:h]; id g = [((UIWindowScene *)s).statusBarManager debugMenuHandler]; printf("P handler kept %d same %d class %s\n", g != nil, g == h, object_getClassName(g)); [m setDebugMenuHandler:nil]; printf("P after nil %s\n", [m debugMenuHandler] ? "set" : "nil"); }
		exit(0); }); return YES; }
@end
int main(int argc, char **argv) { setvbuf(stdout, 0, _IONBF, 0); argc_ = argc; @autoreleasepool { return UIApplicationMain(argc, argv, nil, @"D"); } }
