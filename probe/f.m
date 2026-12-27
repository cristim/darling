// f CASE: equality with one guess for each text, and how the functions behave. Never a text of the library.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <os/log.h>
static const char *const g[][2] = {
#include "g.h"
};
static void *h; static void *s(const char *n) { return dlsym(h, n); }
static void text(const char *w, id o, NSString *same) { if (!o) printf("%s nil\n", w); else if (![o isKindOfClass:NSString.class]) printf("%s other object url %d\n", w, [o isKindOfClass:NSURL.class]); else printf("%s string length %lu equal %d\n", w, (unsigned long)[o length], same && [o isEqualToString:same]); }
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/Home.framework/Home", RTLD_NOW); if (!h) return 1; int k = atoi(v[1]);
	if (k == 0) for (size_t i = 0; i < sizeof(g) / sizeof(*g); i++) { NSString **p = s(g[i][0]); printf("guess %s equal %d\n", g[i][0], p && [*p isEqualToString:@(g[i][1])]); }
	const char *b[] = { "HFForceAllowAutomationCreation", "HFForceFirstTimeOnboarding", "HFForceNewFeaturesOnboarding", "HFForceStoreToUseStagingURL" };
	if (k >= 1 && k <= 4) { unsigned long r = ((unsigned long (*)(void))s(b[k - 1]))(); printf("%s %#lx low byte %d\n", b[k - 1], r, (int)(r & 255)); }
	if (k == 5) { id (*f)(NSString *) = s("HFLocalizedString"); text("localized unknown", f(@"DarlingUnknownKey"), @"DarlingUnknownKey"); text("localized empty", f(@""), @""); }
	if (k == 6) { id (*f)(NSString *) = s("HFLocalizedString"); text("localized nil", f(nil), @""); }
	if (k == 7) { id (*f)(NSUInteger) = s("HFLogForCategory"); for (int i = 0; i < 4; i++) { id o = f(i); printf("log %d object %d is log %d same again %d same as 0 %d default %d\n", i, !!o, [o isKindOfClass:NSClassFromString(@"OS_os_log")], o == f(i), o == f(0), o == (id)OS_LOG_DEFAULT); } }
	if (k == 8) { id (*f)(NSUInteger) = s("HFLogForCategory"); for (int i = 4; i < 200; i += i < 100 ? 5 : 50) { id o = f(i); printf("log %d object %d same as 0 %d\n", i, !!o, o == f(0)); } }
	if (k == 9) text("staging", ((id (*)(void))s("HFStoreStagingURLString"))(), nil);
	if (k == 10) { id (*f)(NSUInteger) = s("NSStringFromHMHomeManagerDataSyncState"); id (*o)(NSUInteger) = dlsym(dlopen("/System/iOSSupport/System/Library/Frameworks/HomeKit.framework/HomeKit", RTLD_NOW), "HMHomeManagerDataSyncStateToString"); for (int i = 0; i < 10; i++) { char w[32]; snprintf(w, sizeof(w), "state %d", i); text(w, f(i), o ? o(i) : nil); } }
	return 0; } }
