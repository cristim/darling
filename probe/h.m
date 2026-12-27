// h.m CASE: the last questions about functions of BookUtility. Prints numbers and which guess is equal, never a text of macOS.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); void *m = dlopen("/System/Library/PrivateFrameworks/BookUtility.framework/BookUtility", RTLD_NOW); if (!m) return 1;
	NSArray *a = @[ @12345, @"12345", @"", @"0", @0, @(-5), @"abc", @"12abc", @" 12 ", @1.5, @"1.5", @1.9, @9999999999LL, @"9999999999", @YES, [NSNull null], @[], @"007", @"-5", @(1ULL << 63), @"99999999999999999999", [NSDate date] ];
	if (k == 0) { long long (*f)(id) = dlsym(m, "BUStoreIdFromObject"); for (id o in a) printf("store id from %s %s = %lld\n", NSStringFromClass([o class]).UTF8String, [o isKindOfClass:[NSDate class]] ? "" : [[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@""].UTF8String, f(o)); printf("from nil = %lld\n", f(nil)); }
	if (k == 1) { NSArray *l = ((id (*)(void))dlsym(m, "BUOnboardingAllBundleIDs"))(); printf("onboarding id equal to com.apple.onboarding.ibooks %d\n", [l.firstObject isEqual:@"com.apple.onboarding.ibooks"]); }
	if (k == 2) { const char *n[] = { "CGRectFitRectInRect", "CGRectFitRectInRectAbsoluteNoRounding", "CGRectFitRectInRectClip" }; CGRect t = { { 10, 20 }, { 33, 77 } }, s[] = { { { 0, 0 }, { 0, 5 } }, { { 0, 0 }, { 5, 0 } }, { { 0, 0 }, { -10, 5 } } }; for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) { CGRect r = ((CGRect (*)(CGRect, CGRect))dlsym(m, n[i]))(s[j], t); printf("%s size %g %g: %g %g %g %g\n", n[i] + 6, s[j].size.width, s[j].size.height, r.origin.x, r.origin.y, r.size.width, r.size.height); } }
	if (k >= 3 && k < 11) { id s = @"12345"; Class C = [NSString class], X = [NSArray class]; Protocol *p = @protocol(NSCopying), *w = @protocol(NSLocking); id (*f)() = dlsym(m, "BUClassAndProtocolCast"), r = nil, q = nil, z = nil; typedef id (*F)(id, id, id, id, id); typedef id (*V)(id, id, ...); const char *n = "";
		if (k == 3) { n = "object, class, 1, protocol"; r = ((F)f)(s, C, (id)1, p, nil); q = ((F)f)(s, X, (id)1, p, nil); z = ((F)f)(s, C, (id)1, w, nil); }
		if (k == 4) { n = "class, 1, protocol, object"; r = ((F)f)(C, (id)1, p, s, nil); q = ((F)f)(X, (id)1, p, s, nil); z = ((F)f)(C, (id)1, w, s, nil); }
		if (k == 5) { n = "class, object, 1, protocol"; r = ((F)f)(C, s, (id)1, p, nil); q = ((F)f)(X, s, (id)1, p, nil); z = ((F)f)(C, s, (id)1, w, nil); }
		if (k == 6) { n = "protocol, class, object"; r = ((F)f)(p, C, s, nil, nil); q = ((F)f)(p, X, s, nil, nil); z = ((F)f)(w, C, s, nil, nil); }
		if (k == 7) { n = "class, array of protocols, object"; r = ((F)f)(C, @[ p ], s, nil, nil); q = ((F)f)(X, @[ p ], s, nil, nil); z = ((F)f)(C, @[ w ], s, nil, nil); }
		if (k == 8) { n = "class, object, array of protocols"; r = ((F)f)(C, s, @[ p ], nil, nil); q = ((F)f)(X, s, @[ p ], nil, nil); z = ((F)f)(C, s, @[ w ], nil, nil); }
		if (k == 9) { n = "variadic: class, object, protocol, nil"; r = ((V)f)(C, s, p, nil); q = ((V)f)(X, s, p, nil); z = ((V)f)(C, s, w, nil); }
		if (k == 10) { n = "variadic: class, 1, protocol, object"; id (*g)(id, long, ...) = (void *)f; r = g(C, 1, p, s); q = g(X, 1, p, s); z = g(C, 1, w, s); }
		printf("%s: right gives the object %d, wrong class %d, wrong protocol %d\n", n, r == s, q == s, z == s); }
	return 0; } }
