#import <Foundation/Foundation.h>
#include <dlfcn.h>
#define P(...) do { printf("P " __VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
int main(void)
{
	void *h = dlopen("/System/Library/Frameworks/CloudKit.framework/CloudKit", RTLD_NOW);
	void *(*make)(void) = dlsym(h, "CKCreateGUID"); P("found %d", make != NULL); if (!make) return 1;
	void *raw[3]; @autoreleasepool { for (int i = 0; i < 3; i++) { raw[i] = make(); id o = (__bridge id)raw[i]; P("%s '%s' length %lu string %d retain count %ld", object_getClassName(o), [[o description] UTF8String], (unsigned long)[o length], [o isKindOfClass:[NSString class]], (long)CFGetRetainCount(raw[i])); }
		NSString *s = (__bridge id)raw[0]; NSUUID *u = [[NSUUID alloc] initWithUUIDString:s]; P("is a UUID %d, upper case %d, version digit %c, all differ %d", u != nil, [s isEqual:s.uppercaseString], [s characterAtIndex:14], ![s isEqual:(__bridge id)raw[1]] && ![(__bridge id)raw[1] isEqual:(__bridge id)raw[2]]); }
	// Owned by the caller or not: a weak reference to a long string object, after the pool is gone.
	__weak id left; @autoreleasepool { left = (__bridge id)make(); } P("after the pool %s", left ? "alive" : "gone");
	P("end"); return 0;
}
