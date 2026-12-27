// Calls functions of PhoneKit, CallsDialer, CommonUtilities and UIAccessibility with guessed arguments; one case for each process.
#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <objc/runtime.h>
static void *lib;
#define F(ret, name, ...) ((ret (*)(__VA_ARGS__))dlsym(lib, name))
static void say(const char *w, id o) { NSString *d = [o description]; if (d.length > 500) d = [d substringToIndex:500]; printf("%s = %s %s\n", w, o ? class_getName(object_getClass(o)) : "nil", d.UTF8String); }
#define P "/System/Library/PrivateFrameworks/"
#define I "/System/iOSSupport/System/Library/PrivateFrameworks/"
static void open_(const char *p) { lib = dlopen(p, RTLD_NOW); if (!lib) { puts(dlerror()); exit(3); } }
int main(int argc, char **argv) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); int c = atoi(argv[1]);
	if (c < 12) open_(P "CommonUtilities.framework/CommonUtilities"); else if (c < 26) open_(I "PhoneKit.framework/PhoneKit"); else if (c < 32) open_(I "CallsDialer.framework/CallsDialer"); else open_(I "UIAccessibility.framework/UIAccessibility");
	switch (c) {
	case 0: say("class(c,ns)", F(id, "CUTWeakLinkClass", const char *, id)("VNRequest", @"Vision")); break;
	case 1: say("class(ns,ns)", F(id, "CUTWeakLinkClass", id, id)(@"VNRequest", @"Vision")); break;
	case 2: say("class(c,c)", F(id, "CUTWeakLinkClass", const char *, const char *)("VNRequest", "Vision")); break;
	case 3: printf("symbol(c,ns) = %d\n", F(void *, "CUTWeakLinkSymbol", const char *, id)("VNErrorDomain", @"Vision") != NULL); break;
	case 4: { void *p = F(void *, "CUTWeakLinkSymbol", const char *, id)("VNErrorDomain", @"Vision"); printf("symbol same as dlsym %d\n", p && p == dlsym(RTLD_DEFAULT, "VNErrorDomain")); break; }
	case 5: printf("symbol(c,c) = %d\n", F(void *, "CUTWeakLinkSymbol", const char *, const char *)("VNErrorDomain", "Vision") != NULL); break;
	case 6: printf("symbol(ns,ns) = %d\n", F(void *, "CUTWeakLinkSymbol", id, id)(@"VNErrorDomain", @"Vision") != NULL); break;
	case 7: say("class unknown", F(id, "CUTWeakLinkClass", const char *, id)("NoSuchClass", @"Vision")); say("framework unknown", F(id, "CUTWeakLinkClass", const char *, id)("VNRequest", @"NoSuchFramework")); break;
	case 8: printf("symbol unknown %d\n", F(void *, "CUTWeakLinkSymbol", const char *, id)("NoSuch", @"Vision") != NULL); printf("framework unknown %d\n", F(void *, "CUTWeakLinkSymbol", const char *, id)("VNErrorDomain", @"NoSuch") != NULL); break;
	case 9: say("private framework", F(id, "CUTWeakLinkClass", const char *, id)("UMUserManager", @"UserManagement")); break;
	case 10: printf("nil framework: loaded symbol %d\n", F(void *, "CUTWeakLinkSymbol", const char *, id)("NSLog", nil) != NULL); break;
	case 11: printf("nil name %d\n", F(void *, "CUTWeakLinkSymbol", const char *, id)(NULL, @"Vision") != NULL); break;
	case 12: printf("dual %d airplane %d\n", F(int, "PHDeviceSupportsDualSim", void)(), F(int, "PHIsInAirplaneMode", void)()); break;
	case 13: say("get(none)", F(id, "PHPreferencesGetValue", id)(@"ProbeNone")); say("get(none,domain)", F(id, "PHPreferencesGetValueInDomain", id, id)(@"ProbeNone", @"com.example.probe")); break;
	case 14: F(void, "PHPreferencesSetValue", id, id)(@"ProbeKey", @"v1"); say("get after set", F(id, "PHPreferencesGetValue", id)(@"ProbeKey")); say("standard", [[NSUserDefaults standardUserDefaults] objectForKey:@"ProbeKey"]); say("mobilephone", [(id)CFPreferencesCopyAppValue(CFSTR("ProbeKey"), CFSTR("com.apple.mobilephone")) autorelease]); break;
	case 15: say("get in new process", F(id, "PHPreferencesGetValue", id)(@"ProbeKey")); break;
	case 16: F(void, "PHPreferencesSetValueInDomain", id, id, id)(@"ProbeKey2", @"v2", @"com.example.probe"); say("get(key,domain)", F(id, "PHPreferencesGetValueInDomain", id, id)(@"ProbeKey2", @"com.example.probe")); say("CF", [(id)CFPreferencesCopyAppValue(CFSTR("ProbeKey2"), CFSTR("com.example.probe")) autorelease]); break;
	case 17: say("get(key,domain) in new process", F(id, "PHPreferencesGetValueInDomain", id, id)(@"ProbeKey2", @"com.example.probe")); say("get(domain,key)", F(id, "PHPreferencesGetValueInDomain", id, id)(@"com.example.probe", @"ProbeKey2")); break;
	case 18: F(void, "PHPreferencesSetValueInDomain", id, id, id)(@"ProbeKey2", nil, @"com.example.probe"); say("after nil", F(id, "PHPreferencesGetValueInDomain", id, id)(@"ProbeKey2", @"com.example.probe")); break;
	case 19: { NSArray *n = @[@"", @"1", @"12", @"555", @"5551", @"5551234", @"2125551234", @"12125551234", @"+12125551234", @"+4930123456", @"*67", @"911", @"*#06#", @"12125551234123456789", @"abc"]; for (NSString *s in n) say([[NSString stringWithFormat:@"lcd(%@)", s] UTF8String], F(id, "PHFormatDialerLCDViewText", id)(s)); break; }
	case 20: say("lcd(nil)", F(id, "PHFormatDialerLCDViewText", id)(nil)); break;
	case 21: say("lcd(s,nil)", F(id, "PHFormatDialerLCDViewText", id, id)(@"2125551234", nil)); break;
	case 26: { NSNumberFormatter *f = F(id, "SharedNumberFormatter", void)(); say("formatter", (id)[f class]); if ([f isKindOfClass:[NSNumberFormatter class]]) printf("style %ld locale %s format 1234.5 = %s same %d\n", (long)f.numberStyle, f.locale.localeIdentifier.UTF8String, [[f stringFromNumber:@1234.5] UTF8String], f == F(id, "SharedNumberFormatter", void)()); break; }
	case 32: { double v[] = { 0, 0.4, 0.6, 1, 2, 59, 60, 61, 119, 120, 3599, 3600, 3661, 7325, 86400, 90061, -5 }; for (int i = 0; i < 17; i++) say([[NSString stringWithFormat:@"time(%g)", v[i]] UTF8String], F(id, "UIAXTimeStringForDuration", double)(v[i])); break; }
	case 33: F(void, "UIAccessibilitySpeakAndDoNotBeInterrupted", id)(@"x"); puts("spoken"); break;
	case 34: F(void, "UIAccessibilitySpeakAndDoNotBeInterrupted", id)(nil); puts("nil spoken"); break;
	}
	return 0; } }
