// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// The classes and constants of the private framework PassKitCore, and that PassKit does not have its own copies of them, as on
// macOS 26.7.3. Build on a Mac: clang passkitcore.m -framework Foundation, and for Mac Catalyst
// clang -target x86_64-apple-ios26.0-macabi passkitcore.m -framework Foundation

#import <Foundation/Foundation.h>
#include <TargetConditionals.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>

// Darling has PassKit only for Mac Catalyst.
#if TARGET_OS_MACCATALYST || defined(DARLING)
#define PASSKIT "/System/iOSSupport/System/Library/Frameworks/PassKit.framework/PassKit"
#else
#define PASSKIT "/System/Library/Frameworks/PassKit.framework/PassKit"
#endif

static const char *const classes[][2] = {
	{ "PKObject", "NSObject" },
	{ "PKPass", "PKObject" },
	{ "PKPassLibrary", "NSObject" },
	{ "PKPaymentSummaryItem", "NSObject" },
	{ "PKShippingMethod", "PKPaymentSummaryItem" },
	{ "PKRecurringPaymentSummaryItem", "PKPaymentSummaryItem" },
	{ "PKRecurringPaymentRequest", "NSObject" },
	{ "PKPaymentRequest", "NSObject" },
	{ "PKPaymentAuthorizationResult", "NSObject" },
	{ "PKPaymentMerchantSession", "NSObject" },
	{ "PKPaymentRequestUpdate", "NSObject" },
	{ "PKPaymentRequestShippingContactUpdate", "PKPaymentRequestUpdate" },
	{ "PKPaymentRequestShippingMethodUpdate", "PKPaymentRequestUpdate" },
	{ "PKPaymentRequestMerchantSessionUpdate", "NSObject" },
	{ "PKCurrencyAmount", "NSObject" },
	{ "PKPaymentService", "NSObject" },
	{ "PKPaymentSetupConfiguration", "NSObject" },
	{ "PKWalletVisibility", "NSObject" },
};

static const char *const strings[][2] = {
	{ "PKPassKitErrorDomain", "PKPassKitErrorDomain" },
	{ "PKPaymentErrorDomain", "PKPaymentErrorDomain" },
	{ "PKPaymentNetworkAmex", "AmEx" },
	{ "PKPaymentNetworkChinaUnionPay", "ChinaUnionPay" },
	{ "PKPaymentNetworkDiscover", "Discover" },
	{ "PKPaymentNetworkJCB", "JCB" },
	{ "PKPaymentNetworkMasterCard", "MasterCard" },
	{ "PKPaymentNetworkVisa", "Visa" },
	{ "PKPaymentErrorContactFieldUserInfoKey", "PKPaymentErrorContactField" },
	{ "PKPaymentErrorPostalAddressUserInfoKey", "PKPaymentErrorPostalAddress" },
	{ "PKContactFieldPostalAddress", "post" },
	{ "PKContactFieldEmailAddress", "email" },
	{ "PKContactFieldPhoneNumber", "phone" },
	{ "PKContactFieldName", "name" },
	{ "PKContactFieldPhoneticName", "phoneticName" },
	{ "PKPassLibraryDidChangeNotification", "PKPassLibraryDidChangeNotification" },
};

static const struct { long type; const char *identifier; } transit[] = {
	{ -1, NULL }, { 0, NULL }, { 1, "com.apple.transit.emv.americanexpress" }, { 5, NULL }, { 6, "com.apple.transit.emv.jcb" },
	{ 30, "com.apple.transit.emv.mydebit" }, { 31, NULL }, { 103, "transit.felica.suica" }, { 108, "transit.apple.bmac" },
	{ 109, "transit.apple.sptcc" }, { 110, NULL },
};

static int failures;

static void expect(BOOL condition, const char *what)
{
	if (condition) return;
	printf("FAIL: %s\n", what);
	failures++;
}

static BOOL inPassKitCore(const void *address)
{
	Dl_info info;
	const char *end = address && dladdr(address, &info) ? strrchr(info.dli_fname, '/') : NULL;
	return end && !strcmp(end, "/PassKitCore");
}

int main(void)
{
	setvbuf(stdout, NULL, _IOLBF, 0);
	void *core = dlopen("/System/Library/PrivateFrameworks/PassKitCore.framework/PassKitCore", RTLD_NOW);
	void *passkit = dlopen(PASSKIT, RTLD_NOW);
	expect(core != NULL, "PassKitCore does not load");
	expect(passkit != NULL, "PassKit does not load");
	if (failures) {
		puts("FAILED");
		return 1;
	}

	for (size_t i = 0; i < sizeof(classes) / sizeof(classes[0]); i++) {
		char symbol[128];
		snprintf(symbol, sizeof(symbol), "OBJC_CLASS_$_%s", classes[i][0]);
		void *class = dlsym(core, symbol);
		expect(class && !strcmp(class_getName(class_getSuperclass((__bridge Class)class)), classes[i][1]), classes[i][0]);
		expect(class && dlsym(passkit, symbol) == class && inPassKitCore(class), "PassKit has the class of PassKitCore");
	}
	for (size_t i = 0; i < sizeof(strings) / sizeof(strings[0]); i++) {
		NSString *const __unsafe_unretained *value = (NSString *const __unsafe_unretained *)dlsym(core, strings[i][0]);
		expect(value && !strcmp([*value UTF8String], strings[i][1]), strings[i][0]);
		expect(value && dlsym(passkit, strings[i][0]) == value && inPassKitCore(value), "PassKit has the constant of PassKitCore");
	}

	NSString *(*identifier)(NSInteger) = (NSString *(*)(NSInteger))dlsym(core, "PKLegacyTransitNetworkIdentifierForCredentialType");
	expect(identifier != NULL, "PKLegacyTransitNetworkIdentifierForCredentialType is missing");
	for (size_t i = 0; identifier && i < sizeof(transit) / sizeof(transit[0]); i++) {
		const char *text = [identifier(transit[i].type) UTF8String];
		expect(text && transit[i].identifier ? !strcmp(text, transit[i].identifier) : text == transit[i].identifier, "transit network");
	}
	puts(failures ? "FAILED" : "PASS");
	return failures != 0;
}
