// q.m CASE: one guess for each text, and functions that take no argument or one type name. Never prints a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>
#ifdef CATALYST
#define LIB "/System/iOSSupport/System/Library/PrivateFrameworks/IMSharedUtilities.framework/IMSharedUtilities"
static const char *const g[][2] = { { "IMServiceNameiMessage", "iMessage" }, { "IMServiceNameSMS", "SMS" }, { "IMBalloonPluginIdentifierDT", "com.apple.DigitalTouchBalloonProvider" }, { "IMBalloonPluginIdentifierHandwriting", "com.apple.Handwriting.HandwritingProvider" }, { "IMBalloonPluginIdentifierMessageExtension", "com.apple.messages.MSMessageExtensionBalloonPlugin" }, { "IMBalloonPluginIdentifierPhotos", "com.apple.messages.MSMessageExtensionBalloonPlugin:0000000000:com.apple.mobileslideshow.PhotosMessagesApp" }, { "IMServiceCapabilitySpamFilteringExtensions", "SpamFilteringExtensions" }, { "IMClientSetupContextPinnedChatIdentifiers", "pinnedChatIdentifiers" } };
#else
#define LIB "/System/Library/PrivateFrameworks/"
static const char *const g[][2] = { { "SBLShareKitSharingParameterBounds", "bounds" }, { "SBLShareKitSharingParameterImage", "image" }, { "WBSPasswordsEnableMenuBarExtraKey", "EnableMenuBarExtra" }, { "WBSPasswordsMenuBarAppBundleIdentifier", "com.apple.Passwords.MenuBarExtra" } };
#endif
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL);
#ifdef CATALYST
	void *m = dlopen(LIB, RTLD_NOW); if (!m) return 1;
	const char *b[] = { "IMIsRunningInScreenshotTesting", "IMSupportsUserNotifications" };
	if (k == 1 || k == 2) printf("%s: BOOL %d\n", b[k - 1], ((unsigned char (*)(void))dlsym(m, b[k - 1]))());
	if (k == 3) { const char *t[] = { "public.jpeg", "public.png", "public.heic", "public.image", "public.data", "public.plain-text", "public.mpeg-4", "com.adobe.pdf", "public.folder", "com.apple.application", "public.zip-archive", "no.such.type", "" }; for (int i = 0; i < 13; i++) printf("IMIsSupportedUTIType %s: BOOL %d\n", t[i], ((unsigned char (*)(id))dlsym(m, "IMIsSupportedUTIType"))([NSString stringWithUTF8String:t[i]])); printf("IMIsSupportedUTIType nil: BOOL %d\n", ((unsigned char (*)(id))dlsym(m, "IMIsSupportedUTIType"))(nil)); }
	if (k == 4) { id l = ((id (*)(void))dlsym(m, "IMClientTelemetryLogHandle"))(); printf("IMClientTelemetryLogHandle: log %d, the same again %d\n", [l isKindOfClass:NSClassFromString(@"OS_os_log")], l == ((id (*)(void))dlsym(m, "IMClientTelemetryLogHandle"))()); }
	if (k == 5) { id (*f)(id) = dlsym(m, "IMLogHandleForCategory"); id l = f(@"Probe"); printf("IMLogHandleForCategory: log %d, the same again %d, for another category %d\n", [l isKindOfClass:NSClassFromString(@"OS_os_log")], l == f(@"Probe"), l == f(@"Other")); }
	if (k == 6) { id (*f)(const char *) = dlsym(m, "IMLogHandleForCategory"); id l = f("Probe"); printf("IMLogHandleForCategory with a C string: log %d\n", [l isKindOfClass:NSClassFromString(@"OS_os_log")]); }
#else
	void *m = dlopen(LIB "SocialUI.framework/SocialUI", RTLD_NOW), *s = dlopen(LIB "SPOwner.framework/SPOwner", RTLD_NOW); dlopen(LIB "SafariCore.framework/SafariCore", RTLD_NOW); dlopen(LIB "ShareServicesCore.framework/ShareServicesCore", RTLD_NOW); if (!m || !s) return 1;
	if (k == 1) { NSBundle *o = ((id (*)(void))dlsym(m, "SOUIBundle"))(); printf("SOUIBundle: bundle %d, that of the framework %d\n", [o isKindOfClass:[NSBundle class]], o == [NSBundle bundleForClass:NSClassFromString(@"SOTokenField")]); }
	if (k == 2) { void *p = dlsym(s, "SPBeaconRoleIdOther"); Dl_info i; unsigned long n = 0; dladdr(p, &i); uint8_t *a = getsectiondata(i.dli_fbase, "__TEXT", "__const", &n); BOOL in = (uint8_t *)p >= a && (uint8_t *)p < a + n; printf("SPBeaconRoleIdOther: inside the constants %d", in); if (in) printf(", value %lld", *(long long *)p); puts(""); }
#endif
	if (k == 0) for (int i = 0; i < (int)(sizeof(g) / sizeof(g[0])); i++) { NSString **t = dlsym(RTLD_DEFAULT, g[i][0]); printf("%s: equal to the guess %s: %d\n", g[i][0], g[i][1], t && [*t isEqualToString:[NSString stringWithUTF8String:g[i][1]]]); }
	return 0; } }
