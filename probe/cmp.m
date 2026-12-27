#import <Foundation/Foundation.h>
#include <dlfcn.h>
static void *lib[4];
static void *f(const char *n) { for (int i = 0; i < 4; i++) { void *p = lib[i] ? dlsym(lib[i], n) : NULL; if (p) return p; } printf("no %s\n", n); exit(3); }
#define F(ret, name, ...) ((ret (*)(__VA_ARGS__))f(name))
static void say(const char *w, id o) { printf("%s = %s\n", w, o ? [[o description] UTF8String] : "nil"); }
int main(int argc, char **argv) { @autoreleasepool { for (int i = 1; i < argc; i++) if (!(lib[i - 1] = dlopen(argv[i], RTLD_NOW))) puts(dlerror());
	id (*cls)(id, id) = F(id, "CUTWeakLinkClass", id, id); void *(*sym)(const char *, id) = F(void *, "CUTWeakLinkSymbol", const char *, id);
	NSArray *k = @[@"SCNNode", @"SceneKit", @"NLTagger", @"NaturalLanguage", @"MLModel", @"CoreML", @"SFSpeechRecognizer", @"/System/Library/Frameworks/Speech.framework", @"SNClassifySoundRequest", @"SoundAnalysis.framework", @"SXContext", @"Silex", @"SXContext", @"/System/iOSSupport/System/Library/PrivateFrameworks/Silex.framework"];
	for (int i = 0; i < k.count; i += 2) { printf("%s in %s before %d", [k[i] UTF8String], [k[i + 1] UTF8String], NSClassFromString(k[i]) != nil); printf(" after %d\n", cls(k[i], k[i + 1]) != nil); }
	NSArray *n = @[@"CalendarStore", @"GameKit", @"GameKit.framework", @"/System/Library/Frameworks/GameKit.framework/GameKit", @"/System/Library/Frameworks/GameKit.framework", @"GameKit.framework/GameKit", @"UserManagement", @"NoSuch", @"", @"/System/Library/Frameworks/GameKit.framework/", @"/System/Library/Frameworks/Nope.framework", @"System/Library/Frameworks/GameKit.framework", @"/System/Library/Frameworks/GameKit.framework/Versions/A"];
	for (NSString *x in n) printf("symbol in %s %d\n", x.UTF8String, sym("GKErrorDomain", x) != NULL);
	printf("Vision before %d\n", NSClassFromString(@"VNRequest") != nil); for (NSString *x in @[@"Vision.framework", @"/System/Library/Frameworks/Vision.framework", @"/System/Library/Frameworks/Vision.framework/Vision", @"Vision"]) say(x.UTF8String, cls(@"VNRequest", x));
	say("user", cls(@"UMUserManager", @"UserManagement")); say("none", cls(@"Nope", @"Vision")); say("nil", cls(nil, nil)); say("NSObject", cls(@"NSObject", @"Nope"));
	for (double v = -8000.75; v < 20000; v += 617.375) say("time", [NSString stringWithString:F(id, "UIAXTimeStringForDuration", double)(v)]);
	NSNumberFormatter *m = F(id, "SharedNumberFormatter", void)(); printf("formatter %ld %s %s\n", (long)m.numberStyle, [[m stringFromNumber:@1234.5] UTF8String], [[m stringFromNumber:@-0.25] UTF8String]);
	F(void, "PHPreferencesSetValueInDomain", id, id, id)(@"a", @{@"b": @1}, @"com.example.cmp"); say("preference", F(id, "PHPreferencesGetValueInDomain", id, id)(@"a", @"com.example.cmp")); F(void, "PHPreferencesSetValueInDomain", id, id, id)(@"a", nil, @"com.example.cmp"); say("removed", F(id, "PHPreferencesGetValueInDomain", id, id)(@"a", @"com.example.cmp"));
	printf("sim %d airplane %d trait %llx\n", F(BOOL, "PHDeviceSupportsDualSim", void)(), F(BOOL, "PHIsInAirplaneMode", void)(), *(uint64_t *)f("UIAccessibilityTraitTextEntry"));
	return 0; } }
