// CFLAGS: -framework Foundation
// Classes and constants of AppleMediaServices that apps import to buy and to sign in.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>

// coding is for NSCoding and NSSecureCoding
static const struct { const char *name, *superclass; BOOL coding, copying; } classes[] = {
	{ "AMSAuthenticateTask", "AMSTask", NO, NO },
	{ "AMSBiometrics", "NSObject", NO, NO },
	{ "AMSBiometricsTokenUpdateTask", "AMSTask", NO, NO },
	{ "AMSBuyParams", "NSObject", YES, YES },
	{ "AMSDeviceOfferRegistrationTask", "AMSTask", NO, NO },
	{ "AMSFeatureFlagITFE", "NSObject", NO, NO },
	{ "AMSKeychainOptions", "NSObject", YES, YES },
	{ "AMSMarketingItemTask", "AMSTask", NO, NO },
	{ "AMSPurchase", "NSObject", YES, YES },
	{ "AMSSnapshotBagBuilder", "NSObject", NO, NO },
};

// only existence is checked: the values on macOS are not recorded here
static const char *const constants[] = {
	"AMSAccountMediaTypeiTunes",
	"AMSBuyParamPropertyHasBeenAuthedForBuy",
	"AMSHTTPHeaderSetCookie",
	"AMSAccountFlagAgeVerificationExpiration",
	"AMSHTTPHeaderSetUserCookies",
};

int main(void)
{
	int failures = 0;
	@autoreleasepool {
		void *handle = dlopen("/System/Library/PrivateFrameworks/AppleMediaServices.framework/Versions/A/AppleMediaServices", RTLD_NOW);
		if (handle == NULL) {
			printf("FAIL dlopen: %s\n", dlerror());
			return 1;
		}
		for (size_t i = 0; i < sizeof(classes) / sizeof(classes[0]); i++) {
			Class cls = objc_getClass(classes[i].name);
			Class superclass = class_getSuperclass(cls);
			if (superclass == Nil || strcmp(class_getName(superclass), classes[i].superclass) != 0) {
				printf("FAIL class %s\n", classes[i].name);
				failures++;
			}
			if ([cls conformsToProtocol:@protocol(NSCoding)] != classes[i].coding
					|| [cls conformsToProtocol:@protocol(NSSecureCoding)] != classes[i].coding
					|| [cls conformsToProtocol:@protocol(NSCopying)] != classes[i].copying) {
				printf("FAIL conformances of %s\n", classes[i].name);
				failures++;
			}
		}
		for (size_t i = 0; i < sizeof(constants) / sizeof(constants[0]); i++) {
			NSString *const *address = dlsym(handle, constants[i]);
			if (address == NULL || ![*address isKindOfClass:[NSString class]] || [*address length] == 0) {
				printf("FAIL constant %s\n", constants[i]);
				failures++;
			}
		}
	}
	if (failures == 0)
		puts("PASS");
	return failures != 0;
}
