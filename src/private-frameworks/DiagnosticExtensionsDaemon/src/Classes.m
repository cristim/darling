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

@interface AWDDEDBugSessionCreated : NSObject {
	id _has;
	id _hostapp;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDBugSessionCreated)
@interface AWDDEDBugSessionEnded : NSObject {
	id _has;
	id _sessionState;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDBugSessionEnded)
@interface AWDDEDDaemonStarted : NSObject {
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDDaemonStarted)
@interface AWDDEDDeferredCheckIn : NSObject {
	id _has;
	id _numtasks;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDDeferredCheckIn)
@interface AWDDEDExtensionCompleted : NSObject {
	id _duration;
	id _error;
	id _extension;
	id _has;
	id _numbytes;
	id _numfiles;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDExtensionCompleted)
@interface AWDDEDExtensionScheduled : NSObject {
	id _delay;
	id _extension;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDExtensionScheduled)
@interface AWDDEDExtensionStarted : NSObject {
	id _extension;
	id _has;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDExtensionStarted)
@interface AWDDEDFinisherEnded : NSObject {
	id _duration;
	id _has;
	id _numbytes;
	id _state;
	id _timestamp;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDFinisherEnded)
@interface AWDDEDFinisherStarted : NSObject {
	id _has;
	id _numbytes;
	id _numfiles;
	id _timestamp;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(AWDDEDFinisherStarted)
@interface DEDAEAEncryptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDAEAEncryptor)
@interface DEDActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDActivity)
@interface DEDAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDAnalytics)
@interface DEDAttachmentGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDAttachmentGroup)
@interface DEDAttachmentHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDAttachmentHandler)
@interface DEDAttachmentItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDAttachmentItem)
@interface DEDBugSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDBugSession)
@interface DEDBugSessionConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDBugSessionConfiguration)
@interface DEDBugSessionOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDBugSessionOperation)
@interface DEDCapability : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDCapability)
@interface DEDClientConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDClientConnection)
@interface DEDCloudKitBaseModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDCloudKitBaseModel)
@interface DEDCloudKitAttachmentGroupModel : DEDCloudKitBaseModel {
}
@end
STUBGEN_CLASS_IMPL(DEDCloudKitAttachmentGroupModel)
@interface DEDCloudKitAttachmentGroupStatusModel : DEDCloudKitBaseModel {
}
@end
STUBGEN_CLASS_IMPL(DEDCloudKitAttachmentGroupStatusModel)
@interface DEDCloudKitAttachmentModel : DEDCloudKitBaseModel {
}
@end
STUBGEN_CLASS_IMPL(DEDCloudKitAttachmentModel)
@interface DEDCloudKitClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDCloudKitClient)
@interface DEDCloudKitExtensionsUtil : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDCloudKitExtensionsUtil)
@interface DEDCloudKitFinisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDCloudKitFinisher)
@interface DEDCollectionNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDCollectionNotification)
@interface DEDCompressionDebouncer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDCompressionDebouncer)
@interface DEDConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDConfiguration)
@interface DEDConstants : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDConstants)
@interface DEDController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDController)
@interface DEDDaemon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDDaemon)
@interface DEDDataTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDDataTask)
@interface DEDDeferredExtensionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDDeferredExtensionInfo)
@interface DEDDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDDevice)
@interface DEDDiagnosticCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDDiagnosticCollector)
@interface DEDDirectoriesCleanup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDDirectoriesCleanup)
@interface DEDEncryptorFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDEncryptorFactory)
@interface DEDEnhancedLoggingNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDEnhancedLoggingNotifier)
@interface DEDExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDExtension)
@interface DEDExtensionIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDExtensionIdentifier)
@interface DEDExtensionIdentifierManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDExtensionIdentifierManager)
@interface DEDFBKFeedbackUpload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDFBKFeedbackUpload)
@interface DEDFeedbackAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDFeedbackAnalytics)
@interface DEDFollowUpNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDFollowUpNotifier)
@interface DEDHealthLogsEncryptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDHealthLogsEncryptor)
@interface DEDHomeKitManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDHomeKitManager)
@interface DEDIDSConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDIDSConnection)
@interface DEDIDSInbound : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDIDSInbound)
@interface DEDIDSOutbound : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDIDSOutbound)
@interface DEDImageResourceManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDImageResourceManager)
@interface DEDLocalTransport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDLocalTransport)
@interface DEDManager : DEDController {
}
@end
STUBGEN_CLASS_IMPL(DEDManager)
@interface DEDNotifierConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDNotifierConfiguration)
@interface DEDPersistence : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDPersistence)
@interface DEDRadarAttachment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDRadarAttachment)
@interface DEDRadarFinisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDRadarFinisher)
@interface DEDRadarUploadItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDRadarUploadItem)
@interface DEDRapportManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDRapportManager)
@interface DEDRequestAdvertiser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDRequestAdvertiser)
@interface DEDRequestRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDRequestRecord)
@interface DEDSeedingClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDSeedingClient)
@interface DEDSeedingFilerToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDSeedingFilerToken)
@interface DEDSeedingFinisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDSeedingFinisher)
@interface DEDSeedingUploadItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDSeedingUploadItem)
@interface DEDSharingConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDSharingConnection)
@interface DEDSharingInbound : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDSharingInbound)
@interface DEDSharingOutbound : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDSharingOutbound)
@interface DEDTestingFinisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDTestingFinisher)
@interface DEDUserNotificationNotifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDUserNotificationNotifier)
@interface DEDUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDUtils)
@interface DEDXPCConnector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDXPCConnector)
@interface DEDXPCInbound : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDXPCInbound)
@interface DEDXPCOutbound : NSObject {
}
@end
STUBGEN_CLASS_IMPL(DEDXPCOutbound)
@interface ResourceLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ResourceLoader)
@interface _TtC26DiagnosticExtensionsDaemon10AEAHandler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26DiagnosticExtensionsDaemon10AEAHandler)
