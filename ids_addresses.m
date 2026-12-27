// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// The names of the private framework IDS that programs import, and how it turns addresses into destinations and back, as on
// macOS 26.7.3 with a home country in North America. Build on a Mac: clang ids_addresses.m -framework Foundation

#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>

static const struct { const char *function, *input, *output; } cases[] = {
	{ "IDSCopyIDForPhoneNumber", "+14155550123", "tel:+14155550123" },
	{ "IDSCopyIDForPhoneNumber", "4155550123", "tel:+14155550123" },
	{ "IDSCopyIDForPhoneNumber", "(415) 555-0123", "tel:+14155550123" },
	{ "IDSCopyIDForPhoneNumber", "911", "tel:911" },
	{ "IDSCopyIDForPhoneNumber", "tel:+14155550123", "tel:+14155550123" },
	{ "IDSCopyIDForPhoneNumber", "tel:(415) 555-0123", "tel:(415) 555-0123" },
	{ "IDSCopyIDForPhoneNumber", "TEL:+14155550123", "tel:TEL+14155550123" },
	{ "IDSCopyIDForPhoneNumber", "mailto:a@example.com", "tel:mailtoaexamplecom" },
	{ "IDSCopyIDForPhoneNumber", "", NULL },
	{ "IDSCopyIDForPhoneNumber", "x", "tel:x" },
	{ "IDSCopyIDForPhoneNumber", "+442079460958", "tel:+442079460958" },
	{ "IDSCopyIDForPhoneNumber", "14155550123", "tel:+14155550123" },
	{ "IDSCopyIDForPhoneNumber", "0301234567", "tel:0301234567" },
	{ "IDSCopyIDForPhoneNumber", "0114915112345678", "tel:+4915112345678" },
	{ "IDSCopyIDForPhoneNumber", "4155550123,,99", "tel:+14155550123,,99" },
	{ "IDSCopyIDForPhoneNumber", "#31#4155550123", "tel:+14155550123" },
	{ "IDSCopyIDForPhoneNumber", "1800FLOWERS", "tel:+18003569377" },
	{ "IDSCopyIDForPhoneNumber", "12345", "tel:12345" },
	{ "IDSCopyIDForPhoneNumber", "/", "tel:" },
	{ "IDSCopyIDForEmailAddress", "a@example.com", "mailto:a@example.com" },
	{ "IDSCopyIDForEmailAddress", "A.B@Example.COM", "mailto:a.b@example.com" },
	{ "IDSCopyIDForEmailAddress", "mailto:A.B@Example.COM", "mailto:a.b@example.com" },
	{ "IDSCopyIDForEmailAddress", "MAILTO:a@example.com", "mailto:a@example.com" },
	{ "IDSCopyIDForEmailAddress", "", NULL },
	{ "IDSCopyIDForEmailAddress", " a@example.com ", "mailto: a@example.com " },
	{ "IDSCopyIDForEmailAddress", "tel:+14155550123", "mailto:tel:+14155550123" },
	{ "IDSCopyIDForEmailAddress", "TEL:+14155550123", "mailto:tel:+14155550123" },
	{ "IDSCopyIDForEmailAddress", "+14155550123", "mailto:+14155550123" },
	{ "IDSCopyIDForEmailAddress", "token:abc/mailto:a@example.com", "mailto:token:abc/mailto:a@example.com" },
	{ "IDSCopyRawAddressForDestination", "a@example.com", "a@example.com" },
	{ "IDSCopyRawAddressForDestination", "mailto:A.B@Example.COM", "A.B@Example.COM" },
	{ "IDSCopyRawAddressForDestination", "MAILTO:a@example.com", "a@example.com" },
	{ "IDSCopyRawAddressForDestination", "tel:(415) 555-0123", "(415) 555-0123" },
	{ "IDSCopyRawAddressForDestination", "TEL:+14155550123", "+14155550123" },
	{ "IDSCopyRawAddressForDestination", "tel:", "" },
	{ "IDSCopyRawAddressForDestination", "", "" },
	{ "IDSCopyRawAddressForDestination", "device:1234", "1234" },
	{ "IDSCopyRawAddressForDestination", "group:12", "12" },
	{ "IDSCopyRawAddressForDestination", "pseud:abc", "pseud:abc" },
	{ "IDSCopyRawAddressForDestination", "urn:biz:123", "urn:biz:123" },
	{ "IDSCopyRawAddressForDestination", "token:abc", NULL },
	{ "IDSCopyRawAddressForDestination", "token:abc/tel:+14155550123", "+14155550123" },
	{ "IDSCopyRawAddressForDestination", "token:abc/mailto:a@example.com/mailto:b@example.com", "a@example.com/mailto:b@example.com" },
	{ "IDSCopyRawAddressForDestination", "self-token:abc/mailto:a@example.com", "a@example.com" },
	{ "IDSCopyRawAddressForDestination", "device:1234/mailto:a@example.com", "1234/mailto:a@example.com" },
	{ "IDSCopyRawAddressForDestination", "abc/def", "abc/def" },
};

static const char *const strings[][2] = {
	{ "IDSSendMessageOptionEncryptPayloadKey", "IDSSendMessageOptionEncryptPayload" },
	{ "IDSServiceAvailabilityDidChangeNotification", "__IDSServiceAvailabilityDidChangeNotification" },
};

int main(void)
{
	void *ids = dlopen("/System/Library/PrivateFrameworks/IDS.framework/IDS", RTLD_NOW);
	int failures = 0;

	if (!ids) {
		printf("FAIL: %s\n", dlerror());
		return 1;
	}
	NSString *region = [[NSLocale currentLocale] objectForKey:NSLocaleCountryCode];
	BOOL northAmerica = [region isEqualToString:@"US"] || [region isEqualToString:@"CA"];
	if (!northAmerica) puts("SKIP: the phone numbers, they need a home country in North America");
	for (size_t i = 0; i < sizeof(cases) / sizeof(cases[0]); i++) {
		if (!northAmerica && !strcmp(cases[i].function, "IDSCopyIDForPhoneNumber")) continue;
		CFStringRef (*function)(CFStringRef) = (CFStringRef (*)(CFStringRef))dlsym(ids, cases[i].function);
		CFStringRef input = CFStringCreateWithCString(NULL, cases[i].input, kCFStringEncodingUTF8);
		CFStringRef output = function ? function(input) : CFSTR("missing");
		if (function && function(NULL)) {
			printf("FAIL: %s(NULL) is not NULL\n", cases[i].function);
			failures++;
		}
		const char *text = output ? [(__bridge NSString *)output UTF8String] : NULL;
		if (text && cases[i].output ? strcmp(text, cases[i].output) : text != cases[i].output) {
			printf("FAIL: %s(%s) is %s, not %s\n", cases[i].function, cases[i].input, text ? text : "NULL",
				cases[i].output ? cases[i].output : "NULL");
			failures++;
		}
	}
	for (size_t i = 0; i < sizeof(strings) / sizeof(strings[0]); i++) {
		NSString *const __unsafe_unretained *value = (NSString *const __unsafe_unretained *)dlsym(ids, strings[i][0]);
		const char *text = value ? [*value UTF8String] : "missing";
		if (strcmp(text, strings[i][1])) {
			printf("FAIL: %s is %s\n", strings[i][0], text);
			failures++;
		}
	}

	CFStringRef (*account)(CFTypeRef) = (CFStringRef (*)(CFTypeRef))dlsym(ids, "IDSCopyIDForAccount");
	if (!account || !CFEqual(account(NULL), CFSTR("____--SENTINEL--SELF--ALIAS--V0--____"))) {
		puts("FAIL: IDSCopyIDForAccount(NULL)");
		failures++;
	}
	CFStringRef (*device)(CFTypeRef) = (CFStringRef (*)(CFTypeRef))dlsym(ids, "IDSCopyForDevice");
	if (!device || device(NULL)) {
		puts("FAIL: IDSCopyForDevice(NULL)");
		failures++;
	}
	for (int i = 0; i < 2; i++) {
		const char *name = i ? "IDSService" : "IDSBatchIDQueryController";
		Class class = objc_getClass(name);
		if (!class || class_getSuperclass(class) != [NSObject class]) {
			printf("FAIL: the class %s\n", name);
			failures++;
		}
	}
	puts(failures ? "FAILED" : "PASS");
	return failures != 0;
}
