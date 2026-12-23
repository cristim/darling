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

@interface FBKManagedFeedbackObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKManagedFeedbackObject)
@interface FBKAnnouncement : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKAnnouncement)
@interface FBKAnswer : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKAnswer)
@interface FBKAppListResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKAppListResolver)
@interface FBKQuestionChoice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKQuestionChoice)
@interface FBKAppQuestionChoice : FBKQuestionChoice {
}
@end
STUBGEN_CLASS_IMPL(FBKAppQuestionChoice)
@interface FBKAppScanMacOS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKAppScanMacOS)
@interface FBKAttachment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKAttachment)
@interface FBKAttachmentCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKAttachmentCollection)
@interface FBKAttachmentDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKAttachmentDescriptor)
@interface FBKAttachmentManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKAttachmentManager)
@interface FBKBoxedRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKBoxedRequest)
@interface FBKBugForm : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKBugForm)
@interface FBKManagedLocalIDObject : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKManagedLocalIDObject)
@interface FBKBugFormStub : FBKManagedLocalIDObject {
}
@end
STUBGEN_CLASS_IMPL(FBKBugFormStub)
@interface FBKBugSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKBugSession)
@interface FBKSharedConstants : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSharedConstants)
@interface FBKConstants : FBKSharedConstants {
}
@end
STUBGEN_CLASS_IMPL(FBKConstants)
@interface FBKContentItem : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKContentItem)
@interface FBKDECollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDECollector)
@interface FBKDEDHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDEDHelper)
@interface FBKData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKData)
@interface FBKDeferredAttachmentCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDeferredAttachmentCollection)
@interface FBKDeletedItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDeletedItem)
@interface FBKDeviceDiagnosticsController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDeviceDiagnosticsController)
@interface FBKDeviceManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDeviceManager)
@interface FBKDiffableSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDiffableSection)
@interface FBKDraftModelSnapshot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDraftModelSnapshot)
@interface FBKDraftModelSnapshotDiff : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDraftModelSnapshotDiff)
@interface FBKDraftModelSnapshotRow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDraftModelSnapshotRow)
@interface FBKDraftModelSnapshotSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDraftModelSnapshotSection)
@interface FBKDraftingController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKDraftingController)
@interface FBKEnhancedLoggingPersistence : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKEnhancedLoggingPersistence)
@interface FBKEnhancedLoggingSessionInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKEnhancedLoggingSessionInformation)
@interface FBKFeedback : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFeedback)
@interface FBKFeedbackFollowup : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFeedbackFollowup)
@interface FBKFeedbackFollowupResponse : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFeedbackFollowupResponse)
@interface FBKFeedbackStatus : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFeedbackStatus)
@interface FBKFileCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFileCollector)
@interface FBKFileManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFileManager)
@interface FBKFileMatcher : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFileMatcher)
@interface FBKFileMatcherHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFileMatcherHelper)
@interface FBKFilePredicate : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFilePredicate)
@interface FBKFilePredicateCondition : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFilePredicateCondition)
@interface FBKFilePromise : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFilePromise)
@interface FBKFilePromiseStub : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFilePromiseStub)
@interface FBKFilerToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFilerToken)
@interface FBKFormResponse : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFormResponse)
@interface FBKFormResponseStub : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKFormResponseStub)
@interface FBKGroupedDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKGroupedDevice)
@interface FBKHTTPClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKHTTPClient)
@interface FBKInstalledApp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKInstalledApp)
@interface FBKIssueDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKIssueDefinition)
@interface FBKIssueType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKIssueType)
@interface FBKLaunchAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKLaunchAction)
@interface FBKLicenseAgreement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKLicenseAgreement)
@interface FBKLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKLog)
@interface FBKLoginManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKLoginManager)
@interface FBKMatcherPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKMatcherPredicate)
@interface FBKMergePolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKMergePolicy)
@interface FBKModalConfiguration : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKModalConfiguration)
@interface FBKParticipant : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKParticipant)
@interface FBKPresubmissionConsent : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKPresubmissionConsent)
@interface FBKQuestion : FBKManagedLocalIDObject {
}
@end
STUBGEN_CLASS_IMPL(FBKQuestion)
@interface FBKQuestionAnswerPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKQuestionAnswerPair)
@interface FBKQuestionDependencyGraph : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKQuestionDependencyGraph)
@interface FBKQuestionDependencyNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKQuestionDependencyNode)
@interface FBKQuestionGroup : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKQuestionGroup)
@interface FBKQuestionGroupStub : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKQuestionGroupStub)
@interface FBKQuestionValueToDisplayNameTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKQuestionValueToDisplayNameTransformer)
@interface FBKRequestRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKRequestRecord)
@interface FBKRequestRecordWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKRequestRecordWrapper)
@interface FBKRequestsLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKRequestsLog)
@interface FBKResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKResolver)
@interface FBKResolverCurrentBuild : FBKResolver {
}
@end
STUBGEN_CLASS_IMPL(FBKResolverCurrentBuild)
@interface FBKResolverModelName : FBKResolver {
}
@end
STUBGEN_CLASS_IMPL(FBKResolverModelName)
@interface FBKSearchIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSearchIndex)
@interface FBKSectionIdentifierGroup : FBKDiffableSection {
}
@end
STUBGEN_CLASS_IMPL(FBKSectionIdentifierGroup)
@interface FBKSecureUnarchiveFromDataTransformer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSecureUnarchiveFromDataTransformer)
@interface FBKSeedPortalAPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSeedPortalAPI)
@interface FBKSubmissionTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSubmissionTimer)
@interface FBKTeam : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKTeam)
@interface FBKTeamPermissions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKTeamPermissions)
@interface FBKTimeIntervalEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKTimeIntervalEvent)
@interface FBKTimeIntervals : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKTimeIntervals)
@interface FBKURLExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKURLExtension)
@interface FBKUploadStatusManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKUploadStatusManager)
@interface FBKUploadTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKUploadTask)
@interface FBKUser : FBKManagedFeedbackObject {
}
@end
STUBGEN_CLASS_IMPL(FBKUser)
@interface FBKXMLDocument : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKXMLDocument)
@interface FBKXMLNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKXMLNode)
@interface _TtC12FeedbackCore16FBKFixtureLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12FeedbackCore16FBKFixtureLoader)
@interface _TtC12FeedbackCore16FBKOSEligibility : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12FeedbackCore16FBKOSEligibility)
@interface _TtC12FeedbackCore17FBKTargetedSurvey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12FeedbackCore17FBKTargetedSurvey)
@interface _TtC12FeedbackCore19FBKMonogramProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12FeedbackCore19FBKMonogramProvider)
@interface _TtC12FeedbackCore23FBKAttachmentAnnotation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12FeedbackCore23FBKAttachmentAnnotation)
@interface _TtC12FeedbackCore31FBKQuestionGroupDiffableSection : FBKDiffableSection {
}
@end
STUBGEN_CLASS_IMPL(_TtC12FeedbackCore31FBKQuestionGroupDiffableSection)
@interface _TtC12FeedbackCore37FBKDeviceDiagnosticsControllerCombine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12FeedbackCore37FBKDeviceDiagnosticsControllerCombine)
@interface _TtC12FeedbackCore8FBKColor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12FeedbackCore8FBKColor)
