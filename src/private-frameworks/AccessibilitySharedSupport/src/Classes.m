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

@interface AXSSActionHIDSender : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSActionHIDSender)
@interface AXSSActionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSActionManager)
@interface AXSSAudioDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSAudioDevice)
@interface AXSSAudioDeviceManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSAudioDeviceManager)
@interface AXSSAudioInputDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSAudioInputDevice)
@interface AXSSAudioOutputDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSAudioOutputDevice)
@interface AXSSCloudKitHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSCloudKitHelper)
@interface AXSSCloudKitHelperManagedObjectContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSCloudKitHelperManagedObjectContext)
@interface AXSSDatabaseManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSDatabaseManager)
@interface AXSSDialectMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSDialectMap)
@interface AXSSEventManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSEventManager)
@interface AXSSInterDeviceCommunicator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSInterDeviceCommunicator)
@interface AXSSInterDeviceSearchResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSInterDeviceSearchResult)
@interface AXSSInterDeviceSecurityHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSInterDeviceSecurityHelper)
@interface AXSSInterDeviceSwitchEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSInterDeviceSwitchEvent)
@interface AXSSKeyChord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSKeyChord)
@interface AXSSKeyboardCommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSKeyboardCommand)
@interface AXSSKeyboardCommandCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSKeyboardCommandCategory)
@interface AXSSKeyboardCommandInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSKeyboardCommandInfo)
@interface AXSSKeyboardCommandMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSKeyboardCommandMap)
@interface AXSSKeyboardEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSKeyboardEvent)
@interface AXSSLanguageLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSLanguageLoader)
@interface AXSSLanguageManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSLanguageManager)
@interface AXSSLanguageMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSLanguageMap)
@interface AXSSLanguageTag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSLanguageTag)
@interface AXSSLanguageTagger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSLanguageTagger)
@interface AXSSLiveSpeechPhraseManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSLiveSpeechPhraseManager)
@interface AXSSMotionTracker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTracker)
@interface AXSSMotionTrackingCameraInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingCameraInput)
@interface AXSSMotionTrackingExpressionConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingExpressionConfiguration)
@interface AXSSMotionTrackingExpressionConfiguration_Exclave : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingExpressionConfiguration_Exclave)
@interface AXSSMotionTrackingHIDInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingHIDInput)
@interface AXSSMotionTrackingHIDManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingHIDManager)
@interface AXSSMotionTrackingInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingInput)
@interface AXSSMotionTrackingInputConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingInputConfiguration)
@interface AXSSMotionTrackingInputManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingInputManager)
@interface AXSSMotionTrackingState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingState)
@interface AXSSMotionTrackingUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingUtilities)
@interface AXSSMotionTrackingVideoFileInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingVideoFileInput)
@interface AXSSMotionTrackingVirtualEyeTracker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSMotionTrackingVirtualEyeTracker)
@interface AXSSPronunciationSubstitution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSPronunciationSubstitution)
@interface AXSSPunctuationEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSPunctuationEntry)
@interface AXSSPunctuationGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSPunctuationGroup)
@interface AXSSPunctuationManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSPunctuationManager)
@interface AXSSRateLimitingLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSRateLimitingLogger)
@interface AXSSRemoteDesktop : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSRemoteDesktop)
@interface AXSSRemoteDesktopServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSRemoteDesktopServer)
@interface AXSSRemoteDesktopViewer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSRemoteDesktopViewer)
@interface AXSSRingBuffer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSRingBuffer)
@interface AXSSSpeechSynthesisController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSSpeechSynthesisController)
@interface AXSSSpeechSynthesisQueue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSSpeechSynthesisQueue)
@interface AXSSSpeechSynthesizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSSpeechSynthesizer)
@interface AXSSSwitchControlSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSSwitchControlSettings)
@interface AXSSSystemLocale : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSSystemLocale)
@interface AXSSVoiceTagger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSVoiceTagger)
@interface AXSSWordDescriptionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSSWordDescriptionManager)
@interface AXSS_PunctuationCloudDeletionCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSS_PunctuationCloudDeletionCache)
@interface AXSS_PunctuationContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSS_PunctuationContext)
@interface AXSS_PunctuationEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSS_PunctuationEntry)
@interface AXSS_PunctuationGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXSS_PunctuationGroup)
@interface AXVisualsAgentDelegateInterfaceImpl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(AXVisualsAgentDelegateInterfaceImpl)
@interface VOBundle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VOBundle)
@interface VOLanguage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VOLanguage)
@interface VOSubstitution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VOSubstitution)
@interface VOVoice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VOVoice)
@interface _TtC26AccessibilitySharedSupport12AXLLMManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26AccessibilitySharedSupport12AXLLMManager)
@interface _TtC26AccessibilitySharedSupport13VOMapsManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC26AccessibilitySharedSupport13VOMapsManager)
