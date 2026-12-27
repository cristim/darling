// f.m CASE: functions and texts. Prints kinds, numbers, lengths and whether our guess is equal, never a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#define P "/System/Library/PrivateFrameworks/"
static void *S(const char *f, const char *n) { char b[300]; snprintf(b, sizeof b, P "%s.framework/%s", f, f); void *m = dlopen(b, RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
static void kind(const char *n, id o) { if (!o) { printf("%s: nil\n", n); return; } const char *k = [o isKindOfClass:[NSString class]] ? "string" : [o isKindOfClass:[NSArray class]] ? "array" : [o isKindOfClass:[NSSet class]] ? "set" : [o isKindOfClass:[NSDictionary class]] ? "dictionary" : "other object"; printf("%s: %s", n, k); if ([o isKindOfClass:[NSString class]]) printf(" of length %lu", [o length]); else if ([o respondsToSelector:@selector(count)]) printf(" of %lu", [o count]); puts(""); }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); const char *A = "AccessibilitySharedSupport", *M = "MultitouchSupport";
	id (*list)(void) = k >= 2 && k <= 7 ? S(A, "AXSSVoiceOverAvailableTextualContextIdentifiers") : NULL;
	if (k == 0) { const char *g[][2] = { { "_mthid_kMTHIDDeviceTypeTrackpad", "Trackpad" }, { "_mthid_kMTHIDPropertyDeviceID", "Device ID" }, { "_mthid_kMTHIDPropertyDeviceType", "Device Type" } }; for (int i = 0; i < 3; i++) printf("%s: equal to the guess \"%s\": %d\n", g[i][0], g[i][1], [*(NSString **)S(M, g[i][0]) isEqualToString:[NSString stringWithUTF8String:g[i][1]]]); }
	if (k == 1) printf("BRLoggedInUserHasManagedAppleID: BOOL %d\n", ((unsigned char (*)(void))S("CloudDocs", "BRLoggedInUserHasManagedAppleID"))());
	if (k == 2) { id o = list(); kind("AvailableTextualContextIdentifiers", o); if ([o respondsToSelector:@selector(count)] && [o count]) kind(" one element", [o isKindOfClass:[NSArray class]] ? [o firstObject] : [o anyObject]); printf(" same object each time %d\n", list() == o); }
	id one = k >= 3 && k <= 7 ? [list() isKindOfClass:[NSArray class]] ? [list() firstObject] : nil : nil;
	id (*name)(id) = k == 3 || k == 4 || k == 5 ? S(A, "AXSSVoiceOverLocalizedNameForTextualContextIdentifier") : k == 6 || k == 7 ? S(A, "AXSSVoiceOverSymbolNameForTextualContextIdentifier") : NULL;
	if (k == 3) kind("LocalizedName(first)", name(one));
	if (k == 4) kind("LocalizedName(unknown text)", name(@"org.darlinghq.unknown"));
	if (k == 5) kind("LocalizedName(nil)", name(nil));
	if (k == 6) kind("SymbolName(first)", name(one));
	if (k == 7) { kind("SymbolName(unknown text)", name(@"org.darlinghq.unknown")); kind("SymbolName(nil)", name(nil)); }
	if (k == 8) printf("_mthid_anyAvailableDevice: BOOL %d\n", ((unsigned char (*)(void))S(M, "_mthid_anyAvailableDevice"))());
	if (k == 9) kind("_mthid_copyAvailableDevicesInfo", ((id (*)(void))S(M, "_mthid_copyAvailableDevicesInfo"))());
	return 0; } }
