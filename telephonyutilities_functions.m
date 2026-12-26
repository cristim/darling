// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// Results of TelephonyUtilities functions that do not depend on the machine, as on macOS 26.7.3.
// Build on a Mac: clang telephonyutilities_functions.m -framework Foundation

#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>

static const char *const formats[][3] = {
	{ "", "us", NULL },
	{ "5", "us", "5" },
	{ "55", "us", "55" },
	{ "555", "us", "555" },
	{ "5555", "us", "555-5" },
	{ "555555", "us", "555-555" },
	{ "5551234", "us", "555-1234" },
	{ "55555555", "us", "(555) 555-55" },
	{ "555555555", "us", "(555) 555-555" },
	{ "4155552671", "us", "(415) 555-2671" },
	{ "4155552671", "US", "(415) 555-2671" },
	{ "415.555.2671", "us", "(415) 555-2671" },
	{ "41555526711", "us", "41555526711" },
	{ "1415", "us", "1 (415)" },
	{ "14155", "us", "1 (415) 5" },
	{ "1415555", "us", "1 (415) 555" },
	{ "1415555267", "us", "1 (415) 555-267" },
	{ "14155552671", "us", "1 (415) 555-2671" },
	{ "141555526711", "us", "141555526711" },
	{ "+1415", "us", "+1 (415)" },
	{ "+1 415 555 2671", "us", "+1 (415) 555-2671" },
	{ "+14155552671", "gb", "+1 (415) 555-2671" },
	{ "14155552671", "gb", "14155552671" },
	{ "02079460958", "us", "02079460958" },
	{ "411", "us", "411" },
	{ "*82", "us", "*82" },
	{ "#31#5551234", "us", "#31# 555-1234" },
	{ "5551234,,99", "us", "555-1234,,99" },
	{ "4155552671x12", "us", "(415) 555-2671 x12" },
	{ "1-800-FLOWERS", "us", "1 (800) FLOWERS" },
	{ "someone@example.com", "us", "someoneexamplecom" },
	{ "not a number", "us", "notanumber" },
};

@interface Observer : NSObject
@property (nonatomic) int calls;
@end
@implementation Observer
- (void)note:(NSNotification *)note { self.calls++; }
@end

static void *handle;
static int failures;

static void *function(const char *name)
{
	void *address = dlsym(handle, name);
	if (!address) {
		printf("FAIL: %s is missing\n", name);
		failures++;
	}
	return address;
}

static void expect(const char *what, NSString *actual, NSString *expected)
{
	if (actual != expected && ![actual isEqual:expected]) {
		printf("FAIL: %s is %s, not %s\n", what, actual.description.UTF8String ?: "nil", expected.UTF8String ?: "nil");
		failures++;
	}
}

int main(void)
{
	@autoreleasepool {
		handle = dlopen("/System/Library/PrivateFrameworks/TelephonyUtilities.framework/TelephonyUtilities", RTLD_NOW);
		if (!handle) {
			printf("FAIL: %s\n", dlerror());
			return 1;
		}

		NSBundle *(*bundle)(void) = (NSBundle *(*)(void))function("TUBundle");
		if (bundle) expect("the last part of TUBundle's path", bundle().bundlePath.lastPathComponent, @"TelephonyUtilities.framework");

		NSURL *(*blocklist)(void) = (NSURL *(*)(void))function("TUBlocklistURL");
		if (blocklist) expect("TUBlocklistURL", blocklist().absoluteString, @"x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Blocklist");

		NSString *(*key)(NSString *) = (NSString *(*)(NSString *))function("TUStringKeyForNetworkAndProduct");
		if (key) {
			expect("the key for CALL", key(@"CALL"), @"CALL_WIFI_MAC");
			expect("the key for nil", key(nil), @"(null)_WIFI_MAC");
		}

		NSString *(*format)(NSString *, NSString *) = (NSString *(*)(NSString *, NSString *))function("TUFormattedPhoneNumber");
		for (size_t i = 0; format && i < sizeof(formats) / sizeof(formats[0]); i++)
			expect(formats[i][0], format(@(formats[i][0]), @(formats[i][1])), formats[i][2] ? @(formats[i][2]) : nil);
		if (format) expect("the format of nil", format(nil, @"us"), nil);

		NSString *region = [[NSLocale.currentLocale objectForKey:NSLocaleCountryCode] lowercaseString];
		NSString *(*home)(void) = (NSString *(*)(void))function("TUHomeCountryCode");
		if (home) expect("TUHomeCountryCode", home(), region);
		NSString *(*incoming)(id) = (NSString *(*)(id))function("TUCountryCodeForIncomingCall");
		if (incoming) expect("the country without a call", incoming(nil), region);

		void (*observe)(id, SEL, NSString *, id) = (void (*)(id, SEL, NSString *, id))function("TUAddLocalNSObserver");
		if (observe) {
			Observer *observer = [[Observer alloc] init];
			NSObject *sender = [[NSObject alloc] init];
			observe(observer, @selector(note:), @"DarlingTestNote", sender);
			[NSNotificationCenter.defaultCenter postNotificationName:@"DarlingTestNote" object:nil];
			[NSNotificationCenter.defaultCenter postNotificationName:@"DarlingTestNote" object:sender];
			if (observer.calls != 1) {
				printf("FAIL: the observer of one sender was called %d times\n", observer.calls);
				failures++;
			}
			[NSNotificationCenter.defaultCenter removeObserver:observer];
		}
		// What to pass to TUNumberToDial is not known.
		function("TUNumberToDial");

		for (NSString *name in @[@"_TUIsInternalInstall", @"_TUAssertShouldCrashApplication", @"TUCallScreeningRTTEnabled"]) {
			BOOL (*flag)(void) = (BOOL (*)(void))function(name.UTF8String);
			if (flag && flag()) {
				printf("FAIL: %s is not NO\n", name.UTF8String);
				failures++;
			}
		}
		puts(failures ? "FAILED" : "PASS");
		return failures != 0;
	}
}
