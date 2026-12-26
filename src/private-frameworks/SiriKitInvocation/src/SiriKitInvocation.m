/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

#import <SiriKitInvocation/SiriKitInvocation.h>
#import <darling-stub-forwarding.h>
#include <errno.h>

#if __has_feature(objc_arc)
#error "SiriKitInvocation.m must be compiled with MRC (-fno-objc-arc)"
#endif

/* GUESS: functions. Rung 4 shows only that they are on executable pages; signatures and results are unknown. */
#define SIRIKITINVOCATION_STUB_FN(fn) SIRIKITINVOCATION_EXPORT void *fn(void) { return NULL; }
SIRIKITINVOCATION_STUB_FN(SKIDefaultLog)
#undef SIRIKITINVOCATION_STUB_FN

/* Data by the Rung 4 probe. GUESS: type and value. */
SIRIKITINVOCATION_EXPORT const void * const SKILogSubsystem = NULL;

/* GUESS: unprobed version symbols; placeholders matching this stub's version 1.0.0. */
SIRIKITINVOCATION_EXPORT const double SiriKitInvocationVersionNumber = 1.0;
SIRIKITINVOCATION_EXPORT const unsigned char SiriKitInvocationVersionString[] = "1.0.0";

static inline void SiriKitInvocationForwardInvocation(id receiver, NSInvocation *invocation)
{
	int saved_errno = errno;
	DarlingStubForwardInvocation(receiver, invocation);
	errno = saved_errno;
}

#define SIRIKITINVOCATION_FWD_CLASS(Cls) \
	SIRIKITINVOCATION_EXPORT @implementation Cls \
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)s { \
		NSMethodSignature *sig = [super methodSignatureForSelector:s]; \
		return sig ? sig : DarlingStubMethodSignature(s); \
	} \
	+ (void)forwardInvocation:(NSInvocation *)inv { SiriKitInvocationForwardInvocation(self, inv); } \
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)s { \
		NSMethodSignature *sig = [super methodSignatureForSelector:s]; \
		return sig ? sig : DarlingStubMethodSignature(s); \
	} \
	- (void)forwardInvocation:(NSInvocation *)inv { SiriKitInvocationForwardInvocation(self, inv); } \
	@end

SIRIKITINVOCATION_FWD_CLASS(SKIAnnounceDirectInvocationUtilities)
SIRIKITINVOCATION_FWD_CLASS(SKIAnnounceNotificationDirectInvocationPayload)
SIRIKITINVOCATION_FWD_CLASS(SKIDirectInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIDirectInvocationContext)
SIRIKITINVOCATION_FWD_CLASS(SKIDirectInvocationPayload)
SIRIKITINVOCATION_FWD_CLASS(SKIFitnessInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIFoundationalAnnounceInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIHomeAutomationInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIMapsInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIMediaControlsInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIMessagesGatekeeperPayload)
SIRIKITINVOCATION_FWD_CLASS(SKIMessagesInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIMusicInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKINotebookInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKINotificationsInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIPhoneInvocation)
SIRIKITINVOCATION_FWD_CLASS(SKIVoiceShortcutsInvocation)

#undef SIRIKITINVOCATION_FWD_CLASS
