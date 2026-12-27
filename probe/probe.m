// What the 8 names do on macOS. Strings are printed as length and equal/not equal to a guess of ours.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <notify.h>
typedef unsigned char (*Get)(void); typedef void (*Set)(unsigned char);
static NSString *D = @"com.apple.Accessibility";
static NSDictionary *prefs(void) { CFPreferencesAppSynchronize((CFStringRef)D); NSArray *k = (NSArray *)CFPreferencesCopyKeyList((CFStringRef)D, kCFPreferencesCurrentUser, kCFPreferencesAnyHost); return k ? (NSDictionary *)CFPreferencesCopyMultiple((CFArrayRef)k, (CFStringRef)D, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) : @{}; }
static void changed(const char *what, NSDictionary *a, NSDictionary *b, NSArray *guesses) {
	int n = 0; NSMutableSet *all = [NSMutableSet setWithArray:a.allKeys]; [all addObjectsFromArray:b.allKeys];
	for (NSString *k in all) if (![a[k] isEqual:b[k]] && (a[k] || b[k])) { n++; NSUInteger g = [guesses indexOfObject:k];
		printf("  %s: key len %lu guess %d value %s=%d\n", what, k.length, g == NSNotFound ? -1 : (int)g, [b[k] isKindOfClass:NSNumber.class] ? (CFGetTypeID((CFTypeRef)b[k]) == CFBooleanGetTypeID() ? "bool" : "number") : "other", [b[k] respondsToSelector:@selector(intValue)] ? [b[k] intValue] : -1); }
	printf("  %s: changed keys %d\n", what, n); }
static int hits[8]; static void cb(CFNotificationCenterRef c, void *o, CFStringRef n, const void *x, CFDictionaryRef u) { hits[(long)o]++; }
int main(int argc, char **argv) { @autoreleasepool {
	setvbuf(stdout, 0, _IONBF, 0);
	void *h = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW); printf("loaded %d\n", h != 0);
	const char *get[] = {"_AXSAutomationEnabled", "_AXSAccessibilityEnabled", "_AXSApplicationAccessibilityEnabled", "_AXSAutomaticSubtitlesShowWhenLanguageMismatch", "_AXSCommandAndControlEnabled"};
	for (int i = 0; i < 5; i++) { Get g = dlsym(h, get[i]); printf("%s present %d value %d\n", get[i], g != 0, g ? g() : -1); }
	NSString **note = dlsym(h, "kAXSAutomaticSubtitlesShowWhenLanguageMismatchEnabledNotification");
	NSArray *ng = @[@"com.apple.accessibility.automatic.subtitles.show.when.language.mismatch", @"com.apple.accessibility.automaticsubtitlesshowwhenlanguagemismatch", @"com.apple.accessibility.automatic.subtitles.language.mismatch", @"com.apple.accessibility.automatic.subtitles.show.when.language.mismatch.enabled", @"com.apple.accessibility.AutomaticSubtitlesShowWhenLanguageMismatch", @"com.apple.accessibility.automatic.subtitles.show.language.mismatch", @"kAXSAutomaticSubtitlesShowWhenLanguageMismatchEnabledNotification"];
	if (note) { printf("notification len %lu type string %d guess %ld prefix %d lower %d\n", (*note).length, [*note isKindOfClass:NSString.class], (long)(NSInteger)[ng indexOfObject:*note], [*note hasPrefix:@"com.apple.accessibility."], [*note isEqual:(*note).lowercaseString]);
		CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), (void *)0, cb, (CFStringRef)*note, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
		CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), (void *)1, cb, (CFStringRef)*note, NULL, CFNotificationSuspensionBehaviorDeliverImmediately); }
	struct { const char *s, *g; NSArray *k; } t[] = {
		{"_AXSSetAutomationEnabled", "_AXSAutomationEnabled", @[@"AutomationEnabled", @"_AXSAutomationEnabled", @"AccessibilityEnabled", @"ApplicationAccessibilityEnabled"]},
		{"_AXSSetAutomaticSubtitlesShowWhenLanguageMismatch", "_AXSAutomaticSubtitlesShowWhenLanguageMismatch", @[@"AutomaticSubtitlesShowWhenLanguageMismatch", @"AutomaticSubtitlesShowWhenLanguageMismatchEnabled", @"AutomaticSubtitlesShowWhenLanguageMismatchPreference", @"_AXSAutomaticSubtitlesShowWhenLanguageMismatch"]}};
	for (int i = 0; i < 2; i++) for (int v = 0; v < 5; v++) { static const unsigned char vs[] = {1, 1, 0, 2, 0}; Set s = dlsym(h, t[i].s); Get g = dlsym(h, t[i].g); if (!s || !g) { printf("missing %d\n", i); break; }
		NSDictionary *a = prefs(); hits[0] = hits[1] = 0; s(vs[v]); int now = g(); [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.6]];
		printf("%s(%d): get at once %d, later %d, posted local %d darwin %d; app %d ax %d\n", t[i].s, vs[v], now, g(), hits[0], hits[1], ((Get)dlsym(h, get[2]))(), ((Get)dlsym(h, get[1]))()); changed("prefs", a, prefs(), t[i].k); }
	// Do the getters read the keys that we guess?
	NSArray *rk = @[@"AutomationEnabled", @"AccessibilityEnabled", @"ApplicationAccessibilityEnabled", @"AutomaticSubtitlesShowWhenLanguageMismatch", @"CommandAndControlEnabled"];
	for (int i = 0; i < 5; i++) { CFPreferencesSetAppValue((CFStringRef)rk[i], kCFBooleanTrue, (CFStringRef)D); CFPreferencesAppSynchronize((CFStringRef)D);
		printf("key %d written: same process %d\n", i, ((Get)dlsym(h, get[i]))()); if (argc > 1) { int r = 0; FILE *p = popen([[NSString stringWithFormat:@"%s-get %d", argv[0], i] UTF8String], "r"); if (fscanf(p, "%d", &r) == 1) printf("   new process %d\n", r); pclose(p); }
		CFPreferencesSetAppValue((CFStringRef)rk[i], NULL, (CFStringRef)D); CFPreferencesAppSynchronize((CFStringRef)D); }
	puts("end"); } }
