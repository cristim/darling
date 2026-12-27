// a.m CASE: does BUClassAndProtocolCast take its protocols as variable arguments? On arm64 those are on the stack. Prints numbers only.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); void *m = dlopen("/System/Library/PrivateFrameworks/BookUtility.framework/BookUtility", RTLD_NOW); if (!m) return 1;
	id s = @"12345"; Class C = [NSString class], X = [NSArray class]; Protocol *p = @protocol(NSCopying), *q = @protocol(NSSecureCoding), *w = @protocol(NSLocking); id (*f)(id, Class, long, ...) = dlsym(m, "BUClassAndProtocolCast"); id (*g)(id, Class, long, id, id, id) = (void *)f;
	if (k == 0) printf("machine arm64 %d\n",
#ifdef __arm64__
		1
#else
		0
#endif
		);
	if (k == 1) printf("variable, 1 right: %d\n", f(s, C, 1, p) == s); if (k == 2) printf("variable, 1 wrong: %d\n", f(s, C, 1, w) == s); if (k == 3) printf("variable, 2 right: %d\n", f(s, C, 2, p, q) == s); if (k == 4) printf("variable, 2, second wrong: %d\n", f(s, C, 2, p, w) == s); if (k == 5) printf("variable, 2, first wrong: %d\n", f(s, C, 2, w, p) == s); if (k == 6) printf("variable, wrong class: %d\n", f(s, X, 1, p) == s); if (k == 7) printf("number 0: %d\n", f(s, C, 0) == s); if (k == 8) printf("nil object: %d\n", f(nil, C, 1, p) != nil); if (k == 9) printf("number 1, the second wrong: %d\n", f(s, C, 1, p, w) == s);
	if (k == 10) printf("fixed, 1 right: %d\n", g(s, C, 1, p, nil, nil) == s); if (k == 11) printf("no class, 1 right: %d\n", f(s, Nil, 1, p) == s);
	return 0; } }
