// Public runtime API only (Mac Catalyst): a colour made from colours by trait collection, and a record's entitlements.
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
@interface UIColor (S) + (id)_dynamicColorWithColorsByTraitCollection:(NSDictionary *)d; @end
@interface NSObject (S) + (id)bundleRecordForCurrentProcess; - (id)entitlements; - (id)infoDictionary; - (id)objectForKey:(id)k ofClass:(Class)c; - (id)_expensiveDictionaryRepresentation; @end
static UITraitCollection *style(long s) { return [UITraitCollection traitCollectionWithUserInterfaceStyle:s]; }
static NSString *hex(UIColor *c) { CGFloat r = -1, g = -1, b = -1, a = -1; [c getRed:&r green:&g blue:&b alpha:&a]; return [NSString stringWithFormat:@"%.2f %.2f %.2f %.2f", r, g, b, a]; }
static void list(const char *n) { Class c = objc_getClass(n); if (!c) { printf("P no class %s\n", n); return; } printf("P class %s super %s\n", n, class_getName(class_getSuperclass(c))); for (int meta = 0; meta < 2; meta++) { unsigned k; Method *m = class_copyMethodList(meta ? object_getClass(c) : c, &k); for (unsigned i = 0; i < k; i++) printf("P   %c%s %s\n", meta ? '+' : '-', sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i])); } }
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { printf("P %s raised %s: %s\n", what, e.name.UTF8String, e.reason.UTF8String); }
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	UIColor *red = [UIColor colorWithRed:1 green:0 blue:0 alpha:1], *blue = [UIColor colorWithRed:0 green:0 blue:1 alpha:1], *green = [UIColor colorWithRed:0 green:1 blue:0 alpha:1];
	UITraitCollection *none = [UITraitCollection new], *hc = [UITraitCollection traitCollectionWithAccessibilityContrast:1], *nc = [UITraitCollection traitCollectionWithAccessibilityContrast:0], *el = [UITraitCollection traitCollectionWithUserInterfaceLevel:1], *pad = [UITraitCollection traitCollectionWithUserInterfaceIdiom:1], *mac = [UITraitCollection traitCollectionWithUserInterfaceIdiom:5], *p3 = [UITraitCollection traitCollectionWithDisplayGamut:1];
	UITraitCollection *(^mix)(NSArray *) = ^(NSArray *a) { return [UITraitCollection traitCollectionWithTraitsFromCollections:a]; };
	UIColor *(^gray)(int) = ^(int n) { return [UIColor colorWithRed:n / 100.0 green:0 blue:0 alpha:1]; };
	NSDictionary *queries = @{ @"0 none" : none, @"1 light" : style(1), @"2 dark" : style(2), @"3 dark+high" : mix(@[ style(2), hc ]), @"4 light+high" : mix(@[ style(1), hc ]), @"5 dark+elevated" : mix(@[ style(2), el ]), @"6 dark+high+elevated" : mix(@[ style(2), hc, el ]), @"7 pad+dark" : mix(@[ pad, style(2) ]), @"8 mac+dark" : mix(@[ mac, style(2) ]), @"9 p3+dark" : mix(@[ p3, style(2) ]), @"b dark+high+p3" : mix(@[ style(2), hc, p3 ]), @"c dark+elev+p3" : mix(@[ style(2), el, p3 ]), @"d pad+dark+high" : mix(@[ pad, style(2), hc ]), @"e light+elev" : mix(@[ style(1), el ]), @"f high+p3" : mix(@[ hc, p3 ]), @"a dark+normal" : mix(@[ style(2), nc ]) };
	NSArray *sets = @[
		@[ @"contrast v level: none .01, dark+high .02, dark+elev .03", @{ none : gray(1), mix(@[ style(2), hc ]) : gray(2), mix(@[ style(2), el ]) : gray(3) } ],
		@[ @"contrast v gamut: none .01, high .02, p3 .03", @{ none : gray(1), hc : gray(2), p3 : gray(3) } ],
		@[ @"level v gamut: none .01, dark+elev .02, dark+p3 .03", @{ none : gray(1), mix(@[ style(2), el ]) : gray(2), mix(@[ style(2), p3 ]) : gray(3) } ],
		@[ @"idiom v dark+high: none .01, pad .02, dark+high .03", @{ none : gray(1), pad : gray(2), mix(@[ style(2), hc ]) : gray(3) } ],
		@[ @"light+elev .02", @{ none : gray(1), mix(@[ style(1), el ]) : gray(2) } ],
		@[ @"none and normal contrast", @{ none : gray(1), nc : gray(2) } ],
		@[ @"none and elevated", @{ none : gray(1), el : gray(2) } ],
		@[ @"normal contrast only", @{ nc : gray(1), style(2) : gray(2) } ],
		@[ @"high only", @{ hc : gray(1), style(2) : gray(2) } ],
		@[ @"p3 only", @{ p3 : gray(1) } ],
	];
	for (NSArray *set in sets) { TRY("set", UIColor *c = [UIColor _dynamicColorWithColorsByTraitCollection:set[1]]; NSMutableString *o = [NSMutableString string]; for (NSString *q in [queries.allKeys sortedArrayUsingSelector:@selector(compare:)]) { CGFloat r = -1, x; [[c resolvedColorWithTraitCollection:queries[q]] getRed:&r green:&x blue:&x alpha:&x]; [o appendFormat:@" [%@ %.2f]", [q substringFromIndex:2], r]; } printf("P %s: %s ->%s\n", object_getClassName(c), [set[0] UTF8String], o.UTF8String)); }
	{ NSDictionary *d = @{ none : gray(1), style(2) : gray(3) }; UIColor *c = [UIColor _dynamicColorWithColorsByTraitCollection:d]; printf("P equal %d; description %s\n", [c isEqual:[UIColor _dynamicColorWithColorsByTraitCollection:d]], c.description.UTF8String); }
#if 0
	id r = [objc_getClass("LSBundleRecord") bundleRecordForCurrentProcess]; list("LSPropertyList");
	for (id l in @[ [r entitlements], [r infoDictionary] ]) { TRY("list", printf("P %s: string %s; wrong class %s; missing %s; nil class %s\n", object_getClassName(l), [[l objectForKey:@"CFBundleIdentifier" ofClass:[NSString class]] description].UTF8String, [[l objectForKey:@"CFBundleIdentifier" ofClass:[NSNumber class]] description].UTF8String, [[l objectForKey:@"nope" ofClass:[NSString class]] description].UTF8String, [[l objectForKey:@"CFBundleIdentifier" ofClass:nil] description].UTF8String)); TRY("dict", printf("P   dictionary %s\n", [[[l _expensiveDictionaryRepresentation] description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "].UTF8String)); }
	printf("P entitlements same object %d\n", [r entitlements] == [r entitlements]);
#endif
} return 0; }
