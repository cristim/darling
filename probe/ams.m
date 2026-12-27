// CFLAGS: -framework Foundation
// Classes and constants of AppleMediaServices that apps import to buy and to sign in.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>

static const struct { const char *name, *superclass; } classes[] = {
	{ "AMSAuthenticateTask", "AMSTask" },
	{ "AMSBiometrics", "NSObject" },
	{ "AMSBiometricsTokenUpdateTask", "AMSTask" },
	{ "AMSBuyParams", "NSObject" },
	{ "AMSDeviceOfferRegistrationTask", "AMSTask" },
	{ "AMSFeatureFlagITFE", "NSObject" },
	{ "AMSKeychainOptions", "NSObject" },
	{ "AMSMarketingItemTask", "AMSTask" },
	{ "AMSPurchase", "NSObject" },
	{ "AMSSnapshotBagBuilder", "NSObject" },
};

static const struct { const char *name, *value; } constants[] = {
	{ "AMSAccountMediaTypeiTunes", "com.apple.AppleMediaServices.accountmediatype.itunes" },
	{ "AMSBuyParamPropertyHasBeenAuthedForBuy", "hasBeenAuthedForBuy" },
	{ "AMSHTTPHeaderSetCookie", "Set-Cookie" },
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
		}
		for (size_t i = 0; i < sizeof(constants) / sizeof(constants[0]); i++) {
			NSString *const *address = dlsym(handle, constants[i].name);
			if (address == NULL || ![*address isEqual:@(constants[i].value)]) {
				printf("FAIL constant %s\n", constants[i].name);
				failures++;
			}
		}
	}
	if (failures == 0)
		puts("PASS");
	return failures != 0;
}
