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

@interface CCContentRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContentRecord)
@interface CCDaemon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDaemon)
@interface CCDataResourceReadAccess : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDataResourceReadAccess)
@interface CCDataResourceWriteAccess : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDataResourceWriteAccess)
@interface CCDatabaseCommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseCommand)
@interface CCDatabaseCommandBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseCommandBuilder)
@interface CCDatabaseConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseConnection)
@interface CCDatabaseDelete : CCDatabaseCommand {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseDelete)
@interface CCDatabaseDeleteBuilder : CCDatabaseCommandBuilder {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseDeleteBuilder)
@interface CCDatabaseDeviceMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseDeviceMapping)
@interface CCDatabaseInsert : CCDatabaseCommand {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseInsert)
@interface CCDatabaseInsertBuilder : CCDatabaseCommandBuilder {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseInsertBuilder)
@interface CCDatabaseOnConflict : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseOnConflict)
@interface CCDatabaseReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseReader)
@interface CCDatabaseSelect : CCDatabaseCommand {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseSelect)
@interface CCDatabaseSelectBuilder : CCDatabaseCommandBuilder {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseSelectBuilder)
@interface CCDatabaseSetEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseSetEnumerator)
@interface CCDatabaseSetStateReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseSetStateReader)
@interface CCDatabaseSetStateVectorBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseSetStateVectorBuilder)
@interface CCDatabaseUpdate : CCDatabaseCommand {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseUpdate)
@interface CCDatabaseUpdateBuilder : CCDatabaseCommandBuilder {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseUpdateBuilder)
@interface CCDatabaseUpdater : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDatabaseUpdater)
@interface CCDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDevice)
@interface CCDeviceRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDeviceRecord)
@interface CCDeviceSite : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDeviceSite)
@interface CCDonateServicePriors : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCDonateServicePriors)
@interface CCSetDonation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetDonation)
@interface CCFullSetDonation : CCSetDonation {
}
@end
STUBGEN_CLASS_IMPL(CCFullSetDonation)
@interface CCIncrementalSetDonation : CCSetDonation {
}
@end
STUBGEN_CLASS_IMPL(CCIncrementalSetDonation)
@interface CCInstanceRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCInstanceRecord)
@interface CCItemField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCItemField)
@interface CCItemInstance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCItemInstance)
@interface CCItemMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCItemMessage)
@interface CCMaintenanceClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMaintenanceClient)
@interface CCMaintenanceServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMaintenanceServer)
@interface CCMetaContentRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMetaContentRecord)
@interface CCRepeatedFieldValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedFieldValue)
@interface CCRepeatedBool : CCRepeatedFieldValue {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedBool)
@interface CCMutableRepeatedBool : CCRepeatedBool {
}
@end
STUBGEN_CLASS_IMPL(CCMutableRepeatedBool)
@interface CCRepeatedDouble : CCRepeatedFieldValue {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedDouble)
@interface CCMutableRepeatedDouble : CCRepeatedDouble {
}
@end
STUBGEN_CLASS_IMPL(CCMutableRepeatedDouble)
@interface CCRepeatedFloat : CCRepeatedFieldValue {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedFloat)
@interface CCMutableRepeatedFloat : CCRepeatedFloat {
}
@end
STUBGEN_CLASS_IMPL(CCMutableRepeatedFloat)
@interface CCRepeatedInt32 : CCRepeatedFieldValue {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedInt32)
@interface CCMutableRepeatedInt32 : CCRepeatedInt32 {
}
@end
STUBGEN_CLASS_IMPL(CCMutableRepeatedInt32)
@interface CCRepeatedInt64 : CCRepeatedFieldValue {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedInt64)
@interface CCMutableRepeatedInt64 : CCRepeatedInt64 {
}
@end
STUBGEN_CLASS_IMPL(CCMutableRepeatedInt64)
@interface CCRepeatedUInt32 : CCRepeatedFieldValue {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedUInt32)
@interface CCMutableRepeatedUInt32 : CCRepeatedUInt32 {
}
@end
STUBGEN_CLASS_IMPL(CCMutableRepeatedUInt32)
@interface CCRepeatedUInt64 : CCRepeatedFieldValue {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedUInt64)
@interface CCMutableRepeatedUInt64 : CCRepeatedUInt64 {
}
@end
STUBGEN_CLASS_IMPL(CCMutableRepeatedUInt64)
@interface CCPBDataReader : NSObject {
	id _bytes;
	id _data;
	id _error;
	id _length;
	id _pos;
}
@end
STUBGEN_CLASS_IMPL(CCPBDataReader)
@interface CCPBDataWriter : NSObject {
	id _data;
}
@end
STUBGEN_CLASS_IMPL(CCPBDataWriter)
@interface CCPBMutableData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPBMutableData)
@interface CCPersistedKeyValueRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPersistedKeyValueRecord)
@interface CCProvenanceRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCProvenanceRecord)
@interface CCRemoteCRDTSetDonation : CCSetDonation {
}
@end
STUBGEN_CLASS_IMPL(CCRemoteCRDTSetDonation)
@interface CCRepeatedEnum : CCRepeatedUInt32 {
}
@end
STUBGEN_CLASS_IMPL(CCRepeatedEnum)
@interface CCSQLCommandClause : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSQLCommandClause)
@interface CCSQLCommandCriterion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSQLCommandCriterion)
@interface CCSQLCommandGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSQLCommandGenerator)
@interface CCSQLCommandJoin : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSQLCommandJoin)
@interface CCSQLCommandJoinCriterion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSQLCommandJoinCriterion)
@interface CCSQLCommandJoinTable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSQLCommandJoinTable)
@interface CCSQLCommandOrder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSQLCommandOrder)
@interface CCScheduledTaskState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCScheduledTaskState)
@interface CCScheduledTasks : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCScheduledTasks)
@interface CCSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSet)
@interface CCSerializedSet : CCSet {
}
@end
STUBGEN_CLASS_IMPL(CCSerializedSet)
@interface CCSerializedSetEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSerializedSetEnumerator)
@interface CCSetChange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetChange)
@interface CCSetChangePublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetChangePublisher)
@interface CCSetChangeRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetChangeRegistry)
@interface CCSetChangeRemoteXPCNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetChangeRemoteXPCNotifier)
@interface CCSetChangeXPCEventHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetChangeXPCEventHandler)
@interface CCSetChangeXPCListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetChangeXPCListener)
@interface CCSetChangeXPCNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetChangeXPCNotifier)
@interface CCSetConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetConfiguration)
@interface CCSetDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetDescriptor)
@interface CCSetStoreAdminXPCClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetStoreAdminXPCClient)
@interface CCSetSyncPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetSyncPolicy)
@interface CCSetsAccessDaemonDelegate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetsAccessDaemonDelegate)
@interface CCSharedItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSharedItem)
@interface CCSnapshotUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSnapshotUtilities)
@interface CCTypeIdentifierRegistryBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCTypeIdentifierRegistryBase)
