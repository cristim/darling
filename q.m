// Which places does _CFPreferencesCopyAppValueWithContainer look at, and in which order? Every place holds its own name under one key.
#import <Foundation/Foundation.h>
#include <stdio.h>
extern CFPropertyListRef _CFPreferencesCopyAppValueWithContainer(CFStringRef key, CFStringRef app, CFStringRef container);
#define APP CFSTR("org.darlinghq.prefq")
static void show(const char *what, CFStringRef app, NSString *box, NSString *key) {
	id v = CFBridgingRelease(_CFPreferencesCopyAppValueWithContainer((__bridge CFStringRef)key, app, (__bridge CFStringRef)box));
	id p = CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key, app));
	printf("PQ %s %s: container %s, plain %s\n", what, key.UTF8String, v ? [[v description] UTF8String] : "nil", p ? [[p description] UTF8String] : "nil");
}
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IOLBF, 0); @autoreleasepool {
	NSString *box = [NSTemporaryDirectory() stringByAppendingPathComponent:[[NSUUID UUID] UUIDString]], *prefs = [box stringByAppendingPathComponent:@"Library/Preferences"];
	[[NSFileManager defaultManager] createDirectoryAtPath:prefs withIntermediateDirectories:YES attributes:nil error:NULL];
	NSString *own = [[NSBundle mainBundle] bundleIdentifier] ?: [[NSProcessInfo processInfo] processName];
	// key k<n> is absent from the first n places
	NSArray *files = @[@"org.darlinghq.prefq.plist", @".GlobalPreferences.plist"], *names = @[@"box app", @"box global"];
	for (int f = 0; f < 2; f++) { NSMutableDictionary *d = [NSMutableDictionary dictionary]; for (int n = 0; n <= f; n++) d[[NSString stringWithFormat:@"k%d", n]] = names[f]; [d writeToFile:[prefs stringByAppendingPathComponent:files[f]] atomically:YES]; if (f == 0) [d writeToFile:[prefs stringByAppendingPathComponent:[own stringByAppendingString:@".plist"]] atomically:YES]; }
	for (NSString *k in @[@"k0", @"k1", @"k2", @"userapp"]) CFPreferencesSetValue((__bridge CFStringRef)k, CFSTR("user app"), APP, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
	for (NSString *k in @[@"k0", @"k1", @"k2", @"userglobal"]) CFPreferencesSetValue((__bridge CFStringRef)k, CFSTR("user global"), kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
	[[NSUserDefaults standardUserDefaults] registerDefaults:@{@"k0": @"registered", @"k1": @"registered", @"k2": @"registered", @"m0": @"registered", @"m1": @"registered", @"reg": @"registered"}];
	for (NSString *k in @[@"k0", @"k1", @"k2", @"userapp", @"userglobal", @"m0", @"m1", @"machineapp", @"machineglobal", @"reg", @"arg", @"AppleLanguages", @"AppleLocale", @"NSLanguages"]) { show("named", APP, box, k); show("current", kCFPreferencesCurrentApplication, box, k); }
	show("empty container", APP, @"", @"k0"); show("empty container", APP, @"", @"userapp");
	for (NSString *k in @[@"k0", @"k1", @"k2", @"userapp"]) CFPreferencesSetValue((__bridge CFStringRef)k, NULL, APP, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
	for (NSString *k in @[@"k0", @"k1", @"k2", @"userglobal"]) CFPreferencesSetValue((__bridge CFStringRef)k, NULL, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
	CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost); puts("PQ end"); } }
