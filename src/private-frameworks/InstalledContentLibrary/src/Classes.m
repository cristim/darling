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

@interface ICLBundleRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ICLBundleRecord)
@interface ICLAppExtensionRecord : ICLBundleRecord {
}
@end
STUBGEN_CLASS_IMPL(ICLAppExtensionRecord)
@interface ICLPlaceholderRecord : ICLBundleRecord {
}
@end
STUBGEN_CLASS_IMPL(ICLPlaceholderRecord)
@interface ICLAppRecord : ICLPlaceholderRecord {
}
@end
STUBGEN_CLASS_IMPL(ICLAppRecord)
@interface ICLBundlePersonaRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ICLBundlePersonaRecord)
@interface ICLFeatureFlags : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ICLFeatureFlags)
@interface ICLFrameworkRecord : ICLBundleRecord {
}
@end
STUBGEN_CLASS_IMPL(ICLFrameworkRecord)
@interface ICLHelperServiceClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ICLHelperServiceClient)
@interface ICLRegistrationOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ICLRegistrationOptions)
@interface ICLSinfInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ICLSinfInfo)
@interface ICLStashedAppRecord : ICLAppRecord {
}
@end
STUBGEN_CLASS_IMPL(ICLStashedAppRecord)
@interface ICLSystemAppPlaceholderRecord : ICLPlaceholderRecord {
}
@end
STUBGEN_CLASS_IMPL(ICLSystemAppPlaceholderRecord)
@interface ICLUninstallRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ICLUninstallRecord)
@interface ICLWorkspace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ICLWorkspace)
@interface MIBundle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIBundle)
@interface MIExecutableBundle : MIBundle {
}
@end
STUBGEN_CLASS_IMPL(MIExecutableBundle)
@interface MIAppExtensionBundle : MIExecutableBundle {
}
@end
STUBGEN_CLASS_IMPL(MIAppExtensionBundle)
@interface MIAppIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIAppIdentity)
@interface MIContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIContainer)
@interface MIBundleContainer : MIContainer {
}
@end
STUBGEN_CLASS_IMPL(MIBundleContainer)
@interface MIContainerToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIContainerToken)
@interface MIBundleContainerToken : MIContainerToken {
}
@end
STUBGEN_CLASS_IMPL(MIBundleContainerToken)
@interface MIBundleMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIBundleMetadata)
@interface MICapabilitiesManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MICapabilitiesManager)
@interface MICodeSigningInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MICodeSigningInfo)
@interface MICodeSigningVerifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MICodeSigningVerifier)
@interface MIGlobalConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIGlobalConfiguration)
@interface MIDaemonConfiguration : MIGlobalConfiguration {
}
@end
STUBGEN_CLASS_IMPL(MIDaemonConfiguration)
@interface MIDriverKitBundle : MIExecutableBundle {
}
@end
STUBGEN_CLASS_IMPL(MIDriverKitBundle)
@interface MIExtensionKitBundle : MIAppExtensionBundle {
}
@end
STUBGEN_CLASS_IMPL(MIExtensionKitBundle)
@interface MIFileManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIFileManager)
@interface MIFilesystemScanner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIFilesystemScanner)
@interface MIInstalledInfoGatherer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIInstalledInfoGatherer)
@interface MILaunchServicesDatabaseGatherer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MILaunchServicesDatabaseGatherer)
@interface MILocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MILocation)
@interface MILocationSystemDefinedBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MILocationSystemDefinedBase)
@interface MILocationSystemDefinedCommon : MILocationSystemDefinedBase {
}
@end
STUBGEN_CLASS_IMPL(MILocationSystemDefinedCommon)
@interface MILocationUserDefined : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MILocationUserDefined)
@interface MILocationUserDefinedDirectory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MILocationUserDefinedDirectory)
@interface MIMCMContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIMCMContainer)
@interface MIMachOImageSlice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIMachOImageSlice)
@interface MIPluginKitBundle : MIAppExtensionBundle {
}
@end
STUBGEN_CLASS_IMPL(MIPluginKitBundle)
@interface MIStagingLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIStagingLocation)
@interface MIStagingRootAbsolute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIStagingRootAbsolute)
@interface MIStagingRootVolumeUUID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIStagingRootVolumeUUID)
@interface MIStoreMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIStoreMetadata)
@interface MIStoreMetadataDistributor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIStoreMetadataDistributor)
@interface MIStoreMetadataSubGenre : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIStoreMetadataSubGenre)
@interface MITestManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MITestManager)
@interface MIUnwrappedBundleContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIUnwrappedBundleContainer)
@interface MIWrappedBundleContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MIWrappedBundleContainer)
@interface MIWrappedBundleContainerToken : MIBundleContainerToken {
}
@end
STUBGEN_CLASS_IMPL(MIWrappedBundleContainerToken)
