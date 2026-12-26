#import <UIKit/UIKit.h>
#include <objc/runtime.h>
#include <stdio.h>
@interface UIImage (P) + (UIImage *)_systemImageNamed:(NSString *)n; @end
@interface NSObject (P) - (id)initWithIdentifier:(NSString *)i title:(NSString *)t image:(UIImage *)m; @end
static const char *d(id o) { return o ? [[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "].UTF8String : "nil"; }
int main(void) { @autoreleasepool {
	setvbuf(stdout, NULL, _IONBF, 0);
	for (NSString *n in @[ @"newsplus.fill", @"newsplus", @"news", @"applenews" ]) { UIImage *a = [UIImage systemImageNamed:n], *b = [UIImage _systemImageNamed:n]; printf("P %s public %d private %d %.1fx%.1f\n", n.UTF8String, a != nil, b != nil, b.size.width, b.size.height); }
	for (NSString *name in @[ @"_UITab", @"_UITabElement", @"_UITabElementGroup", @"UITab", @"UITabGroup" ]) {
		Class c = NSClassFromString(name); if (!c) { printf("P %s no class\n", name.UTF8String); continue; }
		printf("P %s:", name.UTF8String); for (Class s = class_getSuperclass(c); s; s = class_getSuperclass(s)) printf(" %s", class_getName(s)); printf("\n");
		Method m = class_getInstanceMethod(c, @selector(initWithIdentifier:title:image:)); printf("P %s init %s\n", name.UTF8String, m ? method_getTypeEncoding(m) : "missing");
		if (!m) continue;
		UIImage *star = [UIImage systemImageNamed:@"star"]; id o = nil;
		@try { o = [[c alloc] initWithIdentifier:@"id" title:@"Title" image:star]; } @catch (NSException *e) { printf("P threw %s\n", d(e.reason)); }
		printf("P object %s\n", o ? object_getClassName(o) : "nil");
		for (NSString *k in @[ @"identifier", @"title", @"image", @"selectedImage", @"badgeValue", @"viewController", @"children", @"parent", @"hidden", @"subtitle" ]) { @try { printf("P   %s = %s\n", k.UTF8String, d([o valueForKey:k])); } @catch (NSException *e) { printf("P   %s: no key\n", k.UTF8String); } }
		@try { id z = [[c alloc] initWithIdentifier:nil title:nil image:nil]; printf("P nils: %s identifier %s title %s\n", z ? "object" : "nil", d([z valueForKey:@"identifier"]), d([z valueForKey:@"title"])); } @catch (NSException *e) { printf("P nils threw %s\n", d(e.reason)); }
	}
} return 0; }
