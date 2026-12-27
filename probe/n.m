// n.m CASE: functions of NewsFoundation, called by name. Prints kinds, numbers and lengths, never a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <malloc/malloc.h>
static void kind(const char *n, void *p) { if ((unsigned long)p < 65536) { printf("%s: integer %lu\n", n, (unsigned long)p); return; } printf("%s: pointer, main queue %d, ", n, p == (void *)dispatch_get_main_queue()); fflush(stdout); id o = p; printf("string %d, dispatch queue %d", [o isKindOfClass:[NSString class]], [o isKindOfClass:NSClassFromString(@"OS_dispatch_queue")]); if ([o isKindOfClass:[NSString class]]) printf(", length %lu", (unsigned long)[o length]); puts(""); }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); void *m = dlopen("/System/Library/PrivateFrameworks/NewsFoundation.framework/NewsFoundation", RTLD_NOW); if (!m) return 1;
	const char *n[] = { "NFDeviceHasExtendedColorDisplay", "NFInternalBuild", "NFDevicePlatform", "zalgo" };
	if (k < 2) printf("%s: BOOL %d\n", n[k], ((unsigned char (*)(void))dlsym(m, n[k]))()); else if (k < 4) { void *(*f)(void) = dlsym(m, n[k]); kind(n[k], f()); printf("%s: the same again %d\n", n[k], f() == f()); }
	if (k == 4) { Class C = NSClassFromString(@"NFUnfairLock"); printf("lock: NSLocking %d, lock %d, unlock %d\n", [C conformsToProtocol:@protocol(NSLocking)], [C instancesRespondToSelector:@selector(lock)], [C instancesRespondToSelector:@selector(unlock)]); id l = [[C alloc] init]; printf("lock: init gives an object %d\n", l != nil); }
	return 0; } }
