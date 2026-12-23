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

@interface FBKSAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSAnalytics)
@interface FBKSAnnotatedContentObjc : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSAnnotatedContentObjc)
@interface FBKSCampaign : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSCampaign)
@interface FBKSCampaignError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSCampaignError)
@interface FBKSCampaignError_FrameworkPrivateName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSCampaignError_FrameworkPrivateName)
@interface FBKSCampaign_FrameworkPrivateName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSCampaign_FrameworkPrivateName)
@interface FBKSCustomBehavior : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSCustomBehavior)
@interface FBKSDeviceToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSDeviceToken)
@interface FBKSDraftLauncher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSDraftLauncher)
@interface FBKSDraftLauncher_FrameworkPrivateName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSDraftLauncher_FrameworkPrivateName)
@interface FBKSFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSFeedback)
@interface FBKSFeedbackCount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSFeedbackCount)
@interface FBKSFeedbackCount_FrameworkPrivateName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSFeedbackCount_FrameworkPrivateName)
@interface FBKSFeedback_FrameworkPrivateName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSFeedback_FrameworkPrivateName)
@interface FBKSForm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSForm)
@interface FBKSForm_FrameworkPrivateName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSForm_FrameworkPrivateName)
@interface FBKSHTTPClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSHTTPClient)
@interface FBKSInteractionObjc : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSInteractionObjc)
@interface FBKSLaunchConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSLaunchConfiguration)
@interface FBKSLaunchConfiguration_FrameworkPrivateName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSLaunchConfiguration_FrameworkPrivateName)
@interface FBKSPendingConsent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSPendingConsent)
@interface FBKSSeedPortalAPI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSSeedPortalAPI)
@interface FBKSSharedConstants : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSSharedConstants)
@interface FBKSUserLoginInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(FBKSUserLoginInfo)
@interface _TtC15FeedbackService11FBKSStrings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService11FBKSStrings)
@interface _TtC15FeedbackService12FBKSDonation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService12FBKSDonation)
@interface _TtC15FeedbackService14FBKSEvaluation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService14FBKSEvaluation)
@interface _TtC15FeedbackService15FBKSInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService15FBKSInteraction)
@interface _TtC15FeedbackService16DaemonConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService16DaemonConnection)
@interface _TtC15FeedbackService19CFBDaemonConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService19CFBDaemonConnection)
@interface _TtC15FeedbackService23FeedbackDaemonInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService23FeedbackDaemonInterface)
@interface _TtC15FeedbackService24ReportAConcernObjCBridge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService24ReportAConcernObjCBridge)
@interface _TtC15FeedbackService28FeedbackDaemonAdminInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService28FeedbackDaemonAdminInterface)
@interface _TtC15FeedbackService34CentralizedFeedbackDaemonInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC15FeedbackService34CentralizedFeedbackDaemonInterface)
