// Which elements a named key path finds, and replacing with a sibling. Public API only.
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
@interface Thing : NSObject <NSCopying> @property (copy) NSString *name; @property int value; @end
@implementation Thing - (id)copyWithZone: (NSZone *)z { return [self retain]; } @end
static Thing *T(NSString *n) { Thing *t = [Thing new]; t.name = n; t.value = 1; return t; }
static CALayer *L(NSString *n) { CALayer *l = [CALayer layer]; l.name = n; return l; }
static void show(const char *what, id array, NSString *name) { CALayer *l = [CALayer layer]; [l setValue: array forKey: @"mine"];
	@try { id r = [l valueForKeyPath: [@"mine." stringByAppendingString: name]]; printf("%s: %s, stored same array %d\n", what, r ? [NSStringFromClass([r class]) UTF8String] : "nil", [l valueForKey: @"mine"] == array); } @catch (NSException *e) { printf("%s raises %s\n", what, e.name.UTF8String); } }
static void names(const char *what, CALayer *l) { NSMutableString *s = [NSMutableString string]; for (CALayer *x in l.sublayers) [s appendFormat: @"%@ ", x.name]; printf("%s: %s\n", what, s.UTF8String); }
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
	show("thing alone", @[T(@"t")], @"t"); show("string then layer", @[@"x", L(@"t")], @"t"); show("thing then layer", @[T(@"q"), L(@"t")], @"t"); show("layer then thing", @[L(@"q"), T(@"t")], @"t"); show("number then layer", @[@1, L(@"t")], @"t");
	show("dictionary element", @[@{@"name": @"t"}], @"t"); show("animation-free string", @[@"t"], @"t"); show("mutable array", [NSMutableArray arrayWithObject: L(@"t")], @"t"); CIFilter *f = [CIFilter filterWithName: @"CIGaussianBlur"]; f.name = @"t"; show("filter in own key", @[f], @"t");
	show("empty name", @[L(@"")], @""); show("nil-named layer first", @[L(nil), L(@"t")], @"t");
	CALayer *l = [CALayer layer], *a = L(@"a"), *b = L(@"b"), *c = L(@"c"); l.sublayers = @[a, b, c];
	@try { [l setValue: c forKeyPath: @"sublayers.a"]; names("a replaced by sibling c", l); } @catch (NSException *e) { printf("sibling raises %s\n", e.name.UTF8String); }
	l = [CALayer layer]; a = L(@"a"); b = L(@"b"); l.sublayers = @[a, b]; @try { [l setValue: a forKeyPath: @"sublayers.a"]; names("a replaced by itself", l); } @catch (NSException *e) { printf("itself raises %s\n", e.name.UTF8String); }
	l = [CALayer layer]; a = L(@"a"); @try { l.sublayers = @[a, a]; names("setSublayers with a twice", l); } @catch (NSException *e) { printf("twice raises %s\n", e.name.UTF8String); }
	printf("DONE\n"); return 0; } }
