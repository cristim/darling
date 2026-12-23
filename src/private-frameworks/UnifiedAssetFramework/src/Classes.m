// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

// Answers every message it does not implement with a zero result and reports it to libdarlingstubs.
#define STUBGEN_CLASS_IMPL(name) \
	@implementation name \
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	- (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	+ (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	@end

@interface UAFAppleIntelligenceReporting : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAppleIntelligenceReporting)
@interface UAFAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAsset)
@interface UAFAssetConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetConfiguration)
@interface UAFAssetExpansion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetExpansion)
@interface UAFAssetSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSet)
@interface UAFAssetSetConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetConfiguration)
@interface UAFAssetSetConsistencyToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetConsistencyToken)
@interface UAFAssetSetExperiment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetExperiment)
@interface UAFAssetSetExperimentConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetExperimentConfiguration)
@interface UAFAssetSetManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetManager)
@interface UAFAssetSetMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetMetadata)
@interface UAFAssetSetObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetObserver)
@interface UAFAssetSetProgress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetProgress)
@interface UAFAssetSetStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetStatus)
@interface UAFAssetSetSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetSubscription)
@interface UAFAssetSetSubscriptionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetSetSubscriptionManager)
@interface UAFAssetStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetStatus)
@interface UAFAssetUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetUtilities)
@interface UAFAssetUtilitiesService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAssetUtilitiesService)
@interface UAFAutoAssetHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAutoAssetHistory)
@interface UAFAutoAssetInstance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAutoAssetInstance)
@interface UAFAutoAssetManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAutoAssetManager)
@interface UAFAutoAssetProgress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAutoAssetProgress)
@interface UAFAutoAssetSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAutoAssetSet)
@interface UAFAutoBugCapture : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFAutoBugCapture)
@interface UAFBiomeInstrumenter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFBiomeInstrumenter)
@interface UAFCommonUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFCommonUtilities)
@interface UAFConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFConfiguration)
@interface UAFConfigurationManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFConfigurationManager)
@interface UAFCoreAnalyticsInstrumenter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFCoreAnalyticsInstrumenter)
@interface UAFExperimentalAssetsConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFExperimentalAssetsConfiguration)
@interface UAFExpiredAssets : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFExpiredAssets)
@interface UAFGestalt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFGestalt)
@interface UAFInstrumentationProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFInstrumentationProvider)
@interface UAFManagedSubscriptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFManagedSubscriptions)
@interface UAFMinVersionConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFMinVersionConfiguration)
@interface UAFPlatform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFPlatform)
@interface UAFPreinstalledAssetsCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFPreinstalledAssetsCache)
@interface UAFPrestageConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFPrestageConfiguration)
@interface UAFRetryState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFRetryState)
@interface UAFStagingLogManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFStagingLogManager)
@interface UAFSubscriptionStoreManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFSubscriptionStoreManager)
@interface UAFTrialConversions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFTrialConversions)
@interface UAFUsageAliasConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFUsageAliasConfiguration)
@interface UAFUser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFUser)
@interface UAFUserManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFUserManager)
@interface UAFXPCActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFXPCActivity)
@interface UAFXPCConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFXPCConnection)
@interface UAFXPCProxyServiceInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFXPCProxyServiceInterface)
@interface UAFXPCService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(UAFXPCService)
