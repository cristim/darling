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
	if (c < 8) open_(P "CommonUtilities.framework/CommonUtilities"); else if (c < 20) open_(I "PhoneKit.framework/PhoneKit"); else open_(I "UIAccessibility.framework/UIAccessibility");
	id (*cls)(id, id) = F(id, "CUTWeakLinkClass", id, id); void *(*sym)(const char *, id) = F(void *, "CUTWeakLinkSymbol", const char *, id);
	switch (c) {
	case 0: say("class unknown", cls(@"NoSuchClass", @"Vision")); say("framework unknown", cls(@"VNRequest", @"NoSuch")); break;
	case 1: say("private", cls(@"UMUserManager", @"UserManagement")); break;
	case 2: say("path", cls(@"VNRequest", @"/System/Library/Frameworks/Vision.framework/Vision")); break;
	case 3: say("bundle path", cls(@"VNRequest", @"/System/Library/Frameworks/Vision.framework")); say("bundle name", cls(@"VNRequest", @"Vision.framework")); break;
	case 4: say("nil framework, loaded class", cls(@"NSObject", nil)); say("nil class", cls(nil, @"Vision")); break;
	case 5: say("loaded class, unknown framework", cls(@"NSObject", @"NoSuch")); printf("loaded symbol, unknown framework %d\n", sym("NSLog", @"NoSuch") != NULL); printf("loaded symbol, other framework %d\n", sym("NSLog", @"Vision") != NULL); say("loaded class, other framework", cls(@"NSObject", @"Vision")); break;
	case 6: printf("symbol path %d\n", sym("VNErrorDomain", @"/System/Library/Frameworks/Vision.framework/Vision") != NULL); printf("symbol private %d\n", sym("OBJC_CLASS_$_UMUserManager", @"UserManagement") != NULL); break;
	case 7: say("ios framework", cls(@"MKMapView", @"MapKit")); { Class k = cls(@"MKMapView", @"MapKit"); if (k) printf("image %s\n", class_getImageName(k)); } say("ios private", cls(@"SXContext", @"Silex")); break;
	case 8: F(void, "PHPreferencesSetValue", id, id)(@"ProbeKey", @"v1x"); say("get", F(id, "PHPreferencesGetValue", id)(@"ProbeKey")); CFPreferencesSynchronize(kCFPreferencesCurrentApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost); break;
	case 9: F(void, "PHPreferencesSetValue", id, id)(@"v1x", @"ProbeKey"); say("get after reversed set", F(id, "PHPreferencesGetValue", id)(@"ProbeKey")); break;
	case 10: { NSArray *d = @[@"com.apple.mobilephone", @"com.apple.TelephonyUtilities", @"com.apple.phonekit", @"com.apple.PhoneKit", @"com.apple.preferences.phone", @"com.apple.facetime", @"com.apple.FaceTime", @"com.apple.Preferences", @"com.apple.carrier", @"com.apple.springboard"]; for (NSString *n in d) { CFPreferencesSetAppValue(CFSTR("ProbeKey3"), n, n); } CFPreferencesSetAppValue(CFSTR("ProbeKey3"), CFSTR("app"), kCFPreferencesCurrentApplication); say("get from a domain", F(id, "PHPreferencesGetValue", id)(@"ProbeKey3")); break; }
	case 11: say("lcd(s,1)", F(id, "PHFormatDialerLCDViewText", id, long)(@"2125551234", 1)); say("lcd(s,s)", F(id, "PHFormatDialerLCDViewText", id, id)(@"2125551234", @"us")); break;
	case 12: { id a = nil, b = nil; say("lcd(s,&,&)", F(id, "PHFormatDialerLCDViewText", id, id *, id *)(@"2125551234", &a, &b)); say("a", a); say("b", b); break; }
	case 13: { id a = nil, b = nil; say("lcd(s,1,&,&)", F(id, "PHFormatDialerLCDViewText", id, long, id *, id *)(@"2125551234", 1, &a, &b)); say("a", a); say("b", b); break; }
	case 14: F(void, "PHPreferencesSetValueInDomain", id, id, id)(@"n", @[@1, @{@"a": @2}], @"com.example.probe"); say("array", F(id, "PHPreferencesGetValueInDomain", id, id)(@"n", @"com.example.probe")); F(void, "PHPreferencesSetValueInDomain", id, id, id)(@"n", nil, @"com.example.probe"); say("nil domain", F(id, "PHPreferencesGetValueInDomain", id, id)(@"n", nil)); break;
	case 20: { double v[] = { 3661.5, -3700, -61.25, 1e6, 59.9999999, 0.1234567, 7199.5 }; for (int i = 0; i < 7; i++) say([[NSString stringWithFormat:@"time(%.9g)", v[i]] UTF8String], F(id, "UIAXTimeStringForDuration", double)(v[i])); break; }
	case 21: { id o = F(id, "UIAXTimeStringForDuration", double)(61); for (Class k = object_getClass(o); k; k = class_getSuperclass(k)) printf("%s < ", class_getName(k)); printf("\nNSString %d NSAttributedString %d length %d equal %d\n", [o isKindOfClass:[NSString class]], [o isKindOfClass:[NSAttributedString class]], (int)[(NSString *)o length], [o isEqual:@"0:1:1.000000"]); break; }
	}
	return 0; } }
