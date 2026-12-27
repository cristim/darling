// s.m CASE: functions and texts of ScreenSharing. Prints kinds, numbers, lengths and whether our guess is equal, never a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#define DOM @"org.darlinghq.probe"
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); void *m = dlopen("/System/Library/PrivateFrameworks/ScreenSharing.framework/ScreenSharing", RTLD_NOW); if (!m) return 1;
	if (k == 0) { const char *g[][2] = { { "kSSDeviceInfoDeviceEnclosureColor", "DeviceEnclosureColor" }, { "kSSDeviceInfoDeviceEnclosureRGBColor", "DeviceEnclosureRGBColor" }, { "kSSDeviceInfoDeviceHousingColor", "DeviceHousingColor" }, { "kSSDeviceInfoDeviceIdentifier", "DeviceIdentifier" } }; for (int i = 0; i < 4; i++) printf("%s: equal to the guess %s: %d\n", g[i][0], g[i][1], [*(NSString **)dlsym(m, g[i][0]) isEqualToString:[NSString stringWithUTF8String:g[i][1]]]); }
	if (k == 1) printf("SSIsInternalBuild: BOOL %d\n", ((unsigned char (*)(void))dlsym(m, "SSIsInternalBuild"))());
	if (k == 2) { id o = ((id (*)(void))dlsym(m, "SSGetScreenSharingApplicationSupportFolder"))(); NSString *g = [[NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES) firstObject] stringByAppendingPathComponent:@"Screen Sharing"]; NSString *p = [o isKindOfClass:[NSURL class]] ? [o path] : o; printf("support folder: string %d, URL %d, equal to our guess %d", [o isKindOfClass:[NSString class]], [o isKindOfClass:[NSURL class]], [p isEqual:g]); printf(", exists afterwards %d\n", [[NSFileManager defaultManager] fileExistsAtPath:g]); }
	if (k == 3 || k == 4 || k == 5) { CFPreferencesSetAppValue(CFSTR("Key"), CFSTR("value"), (CFStringRef)DOM); CFPreferencesAppSynchronize((CFStringRef)DOM); }
	if (k == 3) { id (*f)(id, id) = dlsym(m, "TSPreferencesCopyAppValue"); printf("CopyAppValue: known key %d, unknown key gives nil %d\n", [f(@"Key", DOM) isEqual:@"value"], f(@"None", DOM) == nil); }
	if (k == 4) { id (*f)(id, id, CFStringRef, CFStringRef) = dlsym(m, "TSPreferencesCopyValue"); printf("CopyValue, user and host as in CFPreferencesCopyValue: known key %d", [f(@"Key", DOM, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) isEqual:@"value"]); printf(", other host gives nil %d, unknown key gives nil %d\n", f(@"Key", DOM, kCFPreferencesCurrentUser, kCFPreferencesCurrentHost) == nil, f(@"None", DOM, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) == nil); }
	if (k == 6) { ((void (*)(void))dlsym(m, "setupTimebase"))(); puts("setupTimebase: returns"); }
	return 0; } }
