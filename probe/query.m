// query.m supported | match N: two functions that only answer a question; one process for each call.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <sys/sysctl.h>
int main(int c, char **v) { @autoreleasepool {
	if (!strcmp(v[1], "supported")) { int (*f)(void) = dlsym(dlopen("/System/Library/PrivateFrameworks/MobileObliteration.framework/MobileObliteration", RTLD_NOW), "Mobile_Obliterate_IsSupported"); int r = f(); printf("supported: bool %d int %d\n", (r & 0xff) != 0, r); return 0; }
	int (*g)(const void *) = dlsym(dlopen("/System/Library/PrivateFrameworks/ExpansionSlotSupport.framework/ExpansionSlotSupport", RTLD_NOW), "MatchPlatformName");
	char m[128] = ""; size_t z = sizeof m; sysctlbyname("hw.model", m, &z, NULL, 0); int k = atoi(v[2]);
	const void *a[] = { m, @(m), "MacPro7,1", @"MacPro7,1", "none", @"none", NULL }; const char *n[] = { "own model, C", "own model, NSString", "MacPro7,1, C", "MacPro7,1, NSString", "other, C", "other, NSString", "NULL" };
	int r = g(a[k]); printf("match %s: byte %d int %d\n", n[k], r & 0xff, r); return 0; } }
