#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>

int main(void)
{
	@autoreleasepool {
		void *ams = dlopen("/System/Library/PrivateFrameworks/AppleMediaServices.framework/AppleMediaServices", RTLD_NOW);
		void *ak = dlopen("/System/Library/PrivateFrameworks/AuthKit.framework/AuthKit", RTLD_NOW);
		printf("loaded ams=%d ak=%d\n", ams != NULL, ak != NULL);
		const char *classes[] = { "AMSAuthenticateTask", "AMSBiometrics", "AMSBiometricsTokenUpdateTask", "AMSBuyParams",
			"AMSDeviceOfferRegistrationTask", "AMSFeatureFlagITFE", "AMSKeychainOptions", "AMSMarketingItemTask",
			"AMSPurchase", "AMSSnapshotBagBuilder" };
		for (size_t i = 0; i < sizeof(classes) / sizeof(classes[0]); i++) {
			Class cls = objc_getClass(classes[i]);
			Class super = cls ? class_getSuperclass(cls) : Nil;
			printf("class %s: %s\n", classes[i], cls == Nil ? "missing" : super == Nil ? "root" : class_getName(super));
		}
		struct { void *image; const char *name, *guess; } constants[] = {
			{ ams, "AMSAccountFlagAgeVerificationExpiration", "ageVerificationExpiration" },
			{ ams, "AMSAccountMediaTypeiTunes", "com.apple.AppleMediaServices.accountmediatype.itunes" },
			{ ams, "AMSBuyParamPropertyHasBeenAuthedForBuy", "hasBeenAuthedForBuy" },
			{ ams, "AMSHTTPHeaderSetCookie", "Set-Cookie" },
			{ ams, "AMSHTTPHeaderSetUserCookies", "AMSHTTPHeaderSetUserCookies" },
			{ ak, "AKAppleIDEmailsDidChangeNotification", "AKAppleIDEmailsDidChangeNotification" },
			{ ak, "AKAuthenticationDSIDKey", "AKAuthenticationDSIDKey" },
			{ ak, "AKAuthenticationPasswordKey", "AKAuthenticationPasswordKey" },
			{ ak, "AKAuthenticationRememberPasswordKey", "AKAuthenticationRememberPasswordKey" },
		};
		for (size_t i = 0; i < sizeof(constants) / sizeof(constants[0]); i++) {
			NSString *const *address = dlsym(constants[i].image, constants[i].name);
			printf("constant %s: %s\n", constants[i].name, !address ? "missing" :
				[*address isEqual:@(constants[i].guess)] ? "equal" : "not equal");
		}
	}
	return 0;
}
