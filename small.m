#import <CoreText/CoreText.h>
#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
#import <SystemConfiguration/SystemConfiguration.h>
#include <dlfcn.h>
#include <stdio.h>
#define P(...) printf("SML %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
#define FW(n) "/System/Library/Frameworks/" n ".framework/" n
static void callback(SCPreferencesRef p, SCPreferencesNotification n, void *i) { P(@"preferences callback %u main %d", n, [NSThread isMainThread]); }
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		const char *strings[][2] = { { FW("QuartzCore"), "kCAAnimationRelative" }, { FW("QuartzCore"), "kCAFilterPageCurl" }, { FW("CoreText"), "kCTFontAllowCellularDownloadAttribute" }, { FW("CoreText"), "kCTFontMarketingNameKey" },
			{ FW("UserNotifications"), "UNNotificationAttachmentOptionsHiddenFromDefaultExpandedViewKey" }, { FW("Vision"), "VNComputeStageMain" }, { FW("CoreBluetooth"), "CBManagerNeedsRestrictedStateOperation" } };
		for (size_t i = 0; i < 7; i++) { void *h = dlopen(strings[i][0], RTLD_LAZY); void **s = h ? dlsym(h, strings[i][1]) : NULL; P(@"%s %@", strings[i][1], s ? [NSString stringWithFormat:@"= %@ (%@)", *(__unsafe_unretained id *)s, [*(__unsafe_unretained id *)s class]] : @"missing"); }
		const char **x = dlsym(RTLD_DEFAULT, "XPC_ACTIVITY_PREVENT_DEVICE_SLEEP"); P(@"XPC_ACTIVITY_PREVENT_DEVICE_SLEEP = %s", x ? *x : "missing");
		CTFontRef f = CTFontCreateWithName(CFSTR("Helvetica"), 12, NULL); CFStringRef *k = dlsym(RTLD_DEFAULT, "kCTFontMarketingNameKey"); if (k) P(@"Helvetica marketing name %@, full name %@", CTFontCopyName(f, *k), CTFontCopyName(f, kCTFontFullNameKey));
		CTFontDescriptorRef d = CTFontDescriptorCreateWithNameAndSize(CFSTR("Helvetica"), 12); const void *l[] = { d }; CFArrayRef a = CFArrayCreate(NULL, l, 1, &kCFTypeArrayCallBacks);
		CTFontCollectionRef c = CTFontCollectionCreateWithFontDescriptors(a, NULL);
		for (int o = 0; o < 6; o++) P(@"collection attribute options %d: %@", o, CTFontCollectionCopyFontAttribute(c, kCTFontNameAttribute, o));
		P(@"collection missing attribute: %@", CTFontCollectionCopyFontAttribute(c, CFSTR("NoSuch"), 0));
		CTFontDescriptorRef d2 = CTFontDescriptorCreateWithNameAndSize(CFSTR("Courier"), 12); const void *m[] = { d, d2, d }; CTFontCollectionRef c2 = CTFontCollectionCreateWithFontDescriptors(CFArrayCreate(NULL, m, 3, &kCFTypeArrayCallBacks), NULL);
		for (int o = 0; o < 6; o++) P(@"three fonts options %d: %@", o, CTFontCollectionCopyFontAttribute(c2, kCTFontNameAttribute, o));
		SCPreferencesRef p = SCPreferencesCreate(NULL, CFSTR("probe"), NULL); P(@"preferences %d", p != NULL);
		P(@"signature before %@", SCPreferencesGetSignature(p)); SCPreferencesSynchronize(p); P(@"synchronized, status %d keys %lu", SCError(), (unsigned long)[(__bridge_transfer NSArray *)SCPreferencesCopyKeyList(p) count]);
		SCPreferencesContext ctx = { 0, NULL, NULL, NULL, NULL }; P(@"queue without callback %d error %d", SCPreferencesSetDispatchQueue(p, dispatch_get_main_queue()), SCError()); P(@"unset %d error %d", SCPreferencesSetDispatchQueue(p, NULL), SCError());
		P(@"set callback %d", SCPreferencesSetCallback(p, callback, &ctx)); P(@"queue %d error %d", SCPreferencesSetDispatchQueue(p, dispatch_get_main_queue()), SCError()); P(@"queue twice %d error %d", SCPreferencesSetDispatchQueue(p, dispatch_get_main_queue()), SCError());
		P(@"run loop while on a queue %d error %d", SCPreferencesScheduleWithRunLoop(p, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode), SCError()); P(@"unset %d error %d", SCPreferencesSetDispatchQueue(p, NULL), SCError()); P(@"unset twice %d error %d", SCPreferencesSetDispatchQueue(p, NULL), SCError());
		P(@"NULL preferences %d error %d", SCPreferencesSetDispatchQueue(NULL, dispatch_get_main_queue()), SCError());
		P(@"end");
	}
	return 0;
}
