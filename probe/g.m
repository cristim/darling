// getObjectValue:forString:errorDescription: and other public NSFormatter methods of AccountsPrefFormatter. Prints yes or no, kinds and lengths, no text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]);
	void *a = dlopen("/System/Library/PrivateFrameworks/PreferencePanesSupport.framework/PreferencePanesSupport", RTLD_NOW); NSFormatter *f = [[(Class)dlsym(a, "OBJC_CLASS_$_AccountsPrefFormatter") alloc] init];
	NSString *in[] = { @"abc", @"", @"a b", @"Abc", @"a/b:c", @"\u00e9", nil };
	if (k < 7) { id o = @"untouched"; NSString *e = nil; BOOL y = [f getObjectValue:&o forString:in[k] errorDescription:&e]; printf("object for string %d: answer %d, %s, equal to the string %d, untouched %d, error %d\n", k, y, o ? [o isKindOfClass:[NSString class]] ? "string" : "other object" : "nil", o && [o isEqual:in[k]], [o isEqual:@"untouched"], e != nil); return 0; }
	if (k < 14) { NSString *n = nil, *e = nil; BOOL y = [f isPartialStringValid:in[k - 7] ?: @"x" newEditingString:&n errorDescription:&e]; printf("partial string %d: valid %d, new string %s length %lu, error %d\n", k - 7, y, n ? "set" : "nil", (unsigned long)[n length], e != nil); return 0; }
	if (k == 14) { NSString *s = [f editingStringForObjectValue:@"abc"]; printf("editing string: equal %d\n", [s isEqual:@"abc"]); }
	if (k == 15) { NSMutableString *l = [NSMutableString string]; for (int i = 0; i < 300; i++) [l appendString:@"a"]; for (int n = 1; n <= 300; n *= 2) { NSString *w = nil; printf("partial of %d characters: valid %d\n", n, [f isPartialStringValid:[l substringToIndex:n] newEditingString:&w errorDescription:NULL]); } }
	return 0; } }
