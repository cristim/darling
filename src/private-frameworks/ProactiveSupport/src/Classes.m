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

@interface _PASArgOption : NSObject {
	id _longOptionFlag;
}
@end
STUBGEN_CLASS_IMPL(_PASArgOption)
@interface _PASArgParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASArgParser)
@interface _PASArgSubcommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASArgSubcommand)
@interface _PASArgSubcommandHandlerParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASArgSubcommandHandlerParams)
@interface _PASArgToplevelHandlerParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASArgToplevelHandlerParams)
@interface _PASLazyArrayBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLazyArrayBase)
@interface _PASArrayProxy : _PASLazyArrayBase {
	id _countBlock;
	id _objectAtIndexBlock;
}
@end
STUBGEN_CLASS_IMPL(_PASArrayProxy)
@interface _PASAsset2 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASAsset2)
@interface _PASAsset2GuardedData : NSObject {
	id _bestAssetVersionObserved;
	id _bestAvailableAsset;
	id _bestAvailableVersion;
	id _defaultBundlePath;
	id _defaultBundleVersion;
	id _overrides;
	id _purgeObsoleteInstalledAssets;
}
@end
STUBGEN_CLASS_IMPL(_PASAsset2GuardedData)
@interface _PASBigEndianUTF16String : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASBigEndianUTF16String)
@interface _PASBloomFilter : NSObject {
	id _data;
	id _hashArrayLength;
	id _numBits;
	id _numHashFunctions;
}
@end
STUBGEN_CLASS_IMPL(_PASBloomFilter)
@interface _PASBloomFilterDummy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASBloomFilterDummy)
@interface _PASBloomFilterForWriting : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASBloomFilterForWriting)
@interface _PASBloomFilterHashArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASBloomFilterHashArray)
@interface _PASBundleIdResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASBundleIdResolver)
@interface _PASBundleIdResolverGuardedData : NSObject {
	id bundleIdOrProcName;
	id isProcessName;
}
@end
STUBGEN_CLASS_IMPL(_PASBundleIdResolverGuardedData)
@interface _PASCFBurstTrie : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASCFBurstTrie)
@interface _PASCachedResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASCachedResult)
@interface _PASChangeUser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASChangeUser)
@interface _PASCoalescingTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASCoalescingTimer)
@interface _PASCoalescingTimerGuardedData : NSObject {
	id acc;
	id coalescingSource;
	id currentCoalescingTimerId;
	id currentNonCoalescingTimerGeneration;
	id nextCoalescedEventTime;
	id nonCoalescingSources;
}
@end
STUBGEN_CLASS_IMPL(_PASCoalescingTimerGuardedData)
@interface _PASCompression : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASCompression)
