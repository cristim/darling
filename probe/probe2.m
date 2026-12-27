#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <stdio.h>
static int hits[2][2];
static void cb(CFNotificationCenterRef c, void *o, CFStringRef n, const void *x, CFDictionaryRef u) { long i = (long)o; hits[i / 2][i % 2]++; }
int main(void) { void *h = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW);
	const char *k[] = {"kAXSApplicationAccessibilityEnabledNotification", "kAXSAccessibilityEnabledNotification"};
	for (long i = 0; i < 2; i++) { CFStringRef *n = dlsym(h, k[i]); printf("%s present %d\n", k[i], n != 0); if (!n) continue;
		CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), (void *)(2 * i), cb, *n, NULL, 4); CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), (void *)(2 * i + 1), cb, *n, NULL, 4); }
	void (*s)(unsigned char) = dlsym(h, "_AXSSetAutomationEnabled"); int v[] = {1, 1, 0, 0};
	for (int i = 0; i < 4; i++) { hits[0][0] = hits[0][1] = hits[1][0] = hits[1][1] = 0; s(v[i]); int a = hits[0][0], b = hits[1][0]; CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.7, false); printf("set %d: application local %d (at once %d) darwin %d; accessibility local %d (at once %d) darwin %d\n", v[i], hits[0][0], a, hits[0][1], hits[1][0], b, hits[1][1]); } }
