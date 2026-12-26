// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

// Stubs: the methods of these classes are not known. Each class answers every message that it does not implement with
// nil, NO or 0, and logs it.
#define STUB_CLASS(name) \
	__attribute__((visibility("default"))) \
	@interface name : NSObject \
	@end \
	@implementation name \
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)selector \
	{ \
		return [super methodSignatureForSelector:selector] ?: DarlingStubMethodSignature(selector); \
	} \
	- (void)forwardInvocation:(NSInvocation *)invocation \
	{ \
		DarlingStubForwardInvocation(self, invocation); \
	} \
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)selector \
	{ \
		return [super methodSignatureForSelector:selector] ?: DarlingStubMethodSignature(selector); \
	} \
	+ (void)forwardInvocation:(NSInvocation *)invocation \
	{ \
		DarlingStubForwardInvocation(self, invocation); \
	} \
	@end

// The subclass forwards with the methods of its superclass.
#define STUB_SUBCLASS(name, parent) \
	__attribute__((visibility("default"))) \
	@interface name : parent \
	@end \
	@implementation name \
	@end

STUB_CLASS(SGMailIntelligenceComposeWarning)
STUB_CLASS(SGMailIntelligenceAttachmentProperties)
STUB_CLASS(SGPreferenceStorage)
STUB_CLASS(SGRecordId)
STUB_CLASS(SGSuggestionsService)
STUB_SUBCLASS(SGMailIntelligenceMissingAttachmentWarning, SGMailIntelligenceComposeWarning)
STUB_SUBCLASS(SGMailIntelligenceMissingRecipientWarning, SGMailIntelligenceComposeWarning)
