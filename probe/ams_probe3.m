#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>

static const char *conforms(Class cls, Protocol *protocol)
{
	for (; cls; cls = class_getSuperclass(cls))
		if (class_conformsToProtocol(cls, protocol))
			return "yes";
	return "no";
}

int main(void)
{
	@autoreleasepool {
		printf("loaded %d\n", dlopen("/System/Library/PrivateFrameworks/AppleMediaServices.framework/AppleMediaServices", RTLD_NOW) != NULL);
		const char *classes[] = { "AMSAuthenticateTask", "AMSBiometrics", "AMSBiometricsTokenUpdateTask", "AMSBuyParams",
			"AMSDeviceOfferRegistrationTask", "AMSFeatureFlagITFE", "AMSKeychainOptions", "AMSMarketingItemTask",
			"AMSPurchase", "AMSSnapshotBagBuilder" };
		for (size_t i = 0; i < sizeof(classes) / sizeof(classes[0]); i++) {
			Class cls = objc_getClass(classes[i]);
			if (!cls) {
				printf("conform %s: missing\n", classes[i]);
				continue;
			}
			printf("conform %s: NSCopying %s NSCoding %s NSSecureCoding %s\n", classes[i], conforms(cls, @protocol(NSCopying)),
				conforms(cls, @protocol(NSCoding)), conforms(cls, @protocol(NSSecureCoding)));
		}
	}
	return 0;
}
