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
@interface _PASCrashHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASCrashHelper)
@interface _PASDatabaseJournal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASDatabaseJournal)
@interface _PASDatabaseJournalFile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASDatabaseJournalFile)
@interface _PASDatabaseMigrationContext : NSObject {
	id db;
	id migrations;
	id object;
	id version;
}
@end
STUBGEN_CLASS_IMPL(_PASDatabaseMigrationContext)
@interface _PASDatabaseMigrator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASDatabaseMigrator)
@interface _PASDeviceIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASDeviceIdentifier)
@interface _PASDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASDeviceInfo)
@interface _PASDeviceState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASDeviceState)
@interface _PASDispatch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASDispatch)
@interface _PASDomainSelection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASDomainSelection)
@interface _PASEntitlement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASEntitlement)
@interface _PASFileUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASFileUtils)
@interface _PASHistogramData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASHistogramData)
@interface _PASImmutableDomainSelection : _PASDomainSelection {
}
@end
STUBGEN_CLASS_IMPL(_PASImmutableDomainSelection)
@interface _PASZonedObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASZonedObject)
@interface _PASInternPool : _PASZonedObject {
}
@end
STUBGEN_CLASS_IMPL(_PASInternPool)
@interface _PASKVOHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASKVOHandler)
@interface _PASKVOHandlerTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASKVOHandlerTask)
@interface _PASLPArray : _PASLazyArrayBase {
}
@end
STUBGEN_CLASS_IMPL(_PASLPArray)
@interface _PASLPArrayContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLPArrayContext)
@interface _PASLPDictionary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLPDictionary)
@interface _PASLPDictionaryContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLPDictionaryContext)
@interface _PASLPDictionaryEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLPDictionaryEnumerator)
@interface _PASLPReaderBinaryPlist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLPReaderBinaryPlist)
@interface _PASLPReaderV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLPReaderV1)
@interface _PASLPWriterV1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLPWriterV1)
@interface _PASLRUCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLRUCache)
@interface _PASLRUCacheData : NSObject {
	id items;
	id keysMRU;
}
@end
STUBGEN_CLASS_IMPL(_PASLRUCacheData)
@interface _PASLazyResult : NSObject {
	id _block;
	id _data;
	id _lock;
}
@end
STUBGEN_CLASS_IMPL(_PASLazyResult)
@interface _PASLazyImmortalResult : _PASLazyResult {
}
@end
STUBGEN_CLASS_IMPL(_PASLazyImmortalResult)
@interface _PASLazyPlist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLazyPlist)
__attribute__((objc_exception))
@interface _PASLazyPlistCorruptException : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLazyPlistCorruptException)
@interface _PASLazyPlistWithBPlistSupport : _PASLazyPlist {
}
@end
STUBGEN_CLASS_IMPL(_PASLazyPlistWithBPlistSupport)
@interface _PASLazyPurgeableResult : _PASLazyResult {
}
@end
STUBGEN_CLASS_IMPL(_PASLazyPurgeableResult)
@interface _PASLevenshtein : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLevenshtein)
@interface _PASLock : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLock)
@interface _PASLowValueCardinalityMutableDictionary : NSObject {
	id _count;
	id _objectsAndKeys;
}
@end
STUBGEN_CLASS_IMPL(_PASLowValueCardinalityMutableDictionary)
@interface _PASLowValueCardinalityMutableDictionaryEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASLowValueCardinalityMutableDictionaryEnumerator)
@interface _PASMutableDomainSelection : _PASDomainSelection {
}
@end
STUBGEN_CLASS_IMPL(_PASMutableDomainSelection)
@interface _PASNotificationDescriptor : NSObject {
	id isCanceled;
}
@end
STUBGEN_CLASS_IMPL(_PASNotificationDescriptor)
@interface _PASNotificationToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASNotificationToken)
@interface _PASNotificationTracker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASNotificationTracker)
@interface _PASPosixDataCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASPosixDataCollector)
@interface _PASPosixPipeContext : NSObject {
	id _queue;
	id _readChannel;
	id _stop;
	id _writeHandle;
}
@end
STUBGEN_CLASS_IMPL(_PASPosixPipeContext)
@interface _PASPosixUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASPosixUtils)
@interface _PASProbablisticCrashesConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASProbablisticCrashesConfig)
@interface _PASProxyConcatenatedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASProxyConcatenatedString)
@interface _PASQueueLock : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASQueueLock)
@interface _PASRng : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASRng)
@interface _PASSQLColumnMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSQLColumnMapping)
@interface _PASSQLTelemetryApi : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSQLTelemetryApi)
@interface _PASSQLTelemetryContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSQLTelemetryContext)
@interface _PASSecureCodingHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSecureCodingHelper)
@interface _PASSimpleCoalescingTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSimpleCoalescingTimer)
@interface _PASSqlReadTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSqlReadTransaction)
@interface _PASSqlWriteTransaction : _PASSqlReadTransaction {
}
@end
STUBGEN_CLASS_IMPL(_PASSqlWriteTransaction)
@interface _PASSqliteCollectionsConstraintPlanInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteCollectionsConstraintPlanInfo)
@interface _PASSqliteCollectionsCursor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteCollectionsCursor)
@interface _PASSqliteDatabase : NSObject {
	id _bloomFilter;
	id _currentExclusivity;
	id _explainedQueriesLogFile;
	id _explainedQueriesLogged;
	id _explainedQueryForPlan;
	id _filename;
	id _hashArray;
	id _lock;
	id _preparedForFirstQuery;
	id _sqlTelemetryApi;
	id _statementCache;
	id _waitingForLock;
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteDatabase)
@interface _PASSqliteDefaultErrorHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteDefaultErrorHandler)
@interface _PASSqliteKeyValueCursor : _PASSqliteCollectionsCursor {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteKeyValueCursor)
@interface _PASSqliteRowIdCursor : _PASSqliteCollectionsCursor {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteRowIdCursor)
@interface _PASSqliteRowIdIndexSetCursor : _PASSqliteRowIdCursor {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteRowIdIndexSetCursor)
@interface _PASSqliteNSArrayCursor : _PASSqliteRowIdIndexSetCursor {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteNSArrayCursor)
@interface _PASSqliteNSDictionaryCursor : _PASSqliteKeyValueCursor {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteNSDictionaryCursor)
@interface _PASSqliteNSIndexSetCursor : _PASSqliteRowIdIndexSetCursor {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteNSIndexSetCursor)
@interface _PASSqliteNSOrderedSetCursor : _PASSqliteRowIdIndexSetCursor {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteNSOrderedSetCursor)
@interface _PASSqliteNSSetCursor : _PASSqliteCollectionsCursor {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteNSSetCursor)
@interface _PASSqliteStatement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteStatement)
@interface _PASSqliteStatementCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteStatementCache)
@interface _PASSqliteTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASSqliteTransaction)
@interface _PASStringPairs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASStringPairs)
@interface _PASTempfileDescr : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASTempfileDescr)
@interface _PASTuple2 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASTuple2)
@interface _PASUTF8String : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASUTF8String)
@interface _PASUnlockBlock : NSObject {
	id block;
	id qos;
}
@end
STUBGEN_CLASS_IMPL(_PASUnlockBlock)
@interface _PASXPCClientHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASXPCClientHelper)
@interface _PASXPCListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASXPCListener)
@interface _PASXPCServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASXPCServer)
@interface _PASXPCServerHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASXPCServerHelper)
@interface _PASXPCUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASXPCUtilities)
@interface _PASZoneSupport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PASZoneSupport)
