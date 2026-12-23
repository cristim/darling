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

@interface BMAccessAllowList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessAllowList)
@interface BMAccessAssertionCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessAssertionCache)
@interface BMAccessClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessClient)
@interface BMAccessControlPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessControlPolicy)
@interface BMAccessDaemon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessDaemon)
@interface BMAccessDelegate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessDelegate)
@interface BMAccessDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessDescriptor)
@interface BMAccessServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessServer)
@interface BMAccessServiceListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessServiceListener)
@interface BMAccessTracker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccessTracker)
@interface BMAccount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccount)
@interface BMAccountManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMAccountManager)
@interface BMCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCache)
@interface BMCoreAnalyticsEvents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCoreAnalyticsEvents)
@interface BMCurrentDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMCurrentDevice)
@interface BMDataProtection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDataProtection)
@interface BMDeviceMetadataUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMDeviceMetadataUtils)
@interface BMFileAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFileAttributes)
@interface BMFileBackedCounter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFileBackedCounter)
@interface BMFileBackedDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFileBackedDictionary)
@interface BMFileHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFileHandle)
@interface BMFileManager : NSObject {
	id _cachingOptions;
	id _directory;
	id _fileHandleCache;
}
@end
STUBGEN_CLASS_IMPL(BMFileManager)
@interface BMFileServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFileServer)
@interface BMIndirectHeap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMIndirectHeap)
@interface BMPathEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPathEnumerator)
@interface BMPaths : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPaths)
@interface BMPersonaUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPersonaUtilities)
@interface BMProcess : NSObject {
	id _auditToken;
	id _entitlementCache;
	id _entitlementCacheLock;
	id _executablePath;
	id _machLookupCache;
	id _machLookupCacheLock;
	id _reliesOnCoreDuetAccess;
	id _reliesOnCoreDuetAccessLock;
}
@end
STUBGEN_CLASS_IMPL(BMProcess)
@interface BMProcessCurrent : BMProcess {
}
@end
STUBGEN_CLASS_IMPL(BMProcessCurrent)
@interface BMPublicStreamUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPublicStreamUtilities)
@interface BMResourceContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMResourceContainer)
@interface BMResourceContainerAvailabilityMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMResourceContainerAvailabilityMonitor)
@interface BMResourceContainerManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMResourceContainerManager)
@interface BMResourceDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMResourceDescriptor)
@interface BMResourceSpecifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMResourceSpecifier)
@interface BMResourceSyncPlatformPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMResourceSyncPlatformPolicy)
@interface BMResourceSyncPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMResourceSyncPolicy)
@interface BMStoreDirectory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreDirectory)
@interface BMStreamMigrations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamMigrations)
@interface BMVanillaContainer : BMResourceContainer {
}
@end
STUBGEN_CLASS_IMPL(BMVanillaContainer)
@interface BMWeakProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWeakProxy)
@interface BMXPCActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMXPCActivity)
@interface BMXPCConnectionFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMXPCConnectionFactory)
@interface BMXPCConnectionWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMXPCConnectionWrapper)
@interface BMXPCListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMXPCListener)
@interface _BMAccessAssertionNotApplicable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMAccessAssertionNotApplicable)
@interface _BMAccessTrackerGuardedData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMAccessTrackerGuardedData)
@interface _BMDirectFileManager : BMFileManager {
}
@end
STUBGEN_CLASS_IMPL(_BMDirectFileManager)
@interface _BMManagedConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMManagedConfiguration)
@interface _BMSandboxExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMSandboxExtension)
@interface _BMSandboxExtensionAccessAssertion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMSandboxExtensionAccessAssertion)
@interface _BMXPCConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMXPCConnection)
@interface _BMXPCConnectionCacheKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMXPCConnectionCacheKey)
@interface _BMXPCFileManager : BMFileManager {
}
@end
STUBGEN_CLASS_IMPL(_BMXPCFileManager)
@interface _BMXPCTransport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMXPCTransport)
@interface _BMXPCTransportContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_BMXPCTransportContext)
