// h.m CASE: arguments of two functions. Prints numbers, lengths and whether our guess is equal.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <pthread.h>
typedef unsigned char B;
static void text(const char *w, id s, NSString *g) { printf("%s: ", w); if (!s) puts("nil"); else if ([s isKindOfClass:[NSString class]]) printf("length %lu, equal to our guess %d\n", (unsigned long)[s length], [s isEqual:g]); else puts("another object"); }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); void *p = dlopen("/System/Library/PrivateFrameworks/PhotoFoundationLegacy.framework/PhotoFoundationLegacy", RTLD_NOW), *u = dlopen("/System/Library/PrivateFrameworks/UXKit.framework/UXKit", RTLD_NOW); if (!p || !u) return 1;
	void *f = dlsym(p, "_PFThreadName"); B (*d)(id, id) = dlsym(u, "UXNavigationDestinationIsEqualToDestination"); [[NSThread currentThread] setName:@"probe"];
	if (k == 0) text("thread name of an NSThread", ((id (*)(id))f)([NSThread currentThread]), @"probe");
	if (k == 1) text("thread name of a pthread", ((id (*)(pthread_t))f)(pthread_self()), @"probe");
	if (k == 2) { char b[64] = ""; ((void (*)(char *, size_t))f)(b, 64); printf("thread name into a buffer: length %zu, equal to our guess %d\n", strlen(b), !strcmp(b, "probe")); }
	if (k == 3) printf("destinations nil and nil: %d\n", d(nil, nil)); if (k == 4) printf("destination and nil: %d\n", d([NSObject new], nil)); if (k == 5) printf("nil and destination: %d\n", d(nil, [NSObject new])); if (k == 6) { id a = [NSObject new]; printf("the same destination: %d\n", d(a, a)); } if (k == 7) printf("two strings with the same text: %d\n", d(@"a", [NSMutableString stringWithString:@"a"]));
	return 0; } }
