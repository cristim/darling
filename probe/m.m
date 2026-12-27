// Public methods that two classes inherit from NSURLProtocol and NSFormatter. Prints yes or no, kinds and lengths, no text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]);
	void *h = dlopen("/System/Library/PrivateFrameworks/HelpData.framework/HelpData", RTLD_NOW), *a = dlopen("/System/Library/PrivateFrameworks/PreferencePanesSupport.framework/PreferencePanesSupport", RTLD_NOW);
	NSString *urls[] = { @"https://example.com/a", @"http://example.com/a", @"file:///tmp/a", @"help:anchor=a", @"about:blank", @"ddmasset://a/b", @"x-help-asset://a/b" };
	if (k < 7) { Class p = (Class)dlsym(h, "OBJC_CLASS_$_DDMAssetURLProtocol"); NSURLRequest *r = [NSURLRequest requestWithURL:[NSURL URLWithString:urls[k]]]; printf("request %s: can init %d", [urls[k] UTF8String], [p canInitWithRequest:r]); printf(", canonical is the same %d\n", [[p canonicalRequestForRequest:r] isEqual:r]); return 0; }
	id objects[] = { @"abc", @"", @42, nil, @[ @"abc" ], [NSURL URLWithString:@"https://example.com/a"] }; id o = objects[k - 7];
	NSFormatter *f = [[(Class)dlsym(a, "OBJC_CLASS_$_AccountsPrefFormatter") alloc] init]; id s = [f stringForObjectValue:o]; printf("format object %d: %s, length %lu, is the object %d\n", k - 7, s ? "string" : "nil", (unsigned long)[s length], s && [s isEqual:o]);
	return 0; } }
