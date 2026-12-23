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

@interface ExternalTextCompositionClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ExternalTextCompositionClient)
@interface TextCompositionClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(TextCompositionClient)
@interface _TtC4Sage17SchemaXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage17SchemaXPCEnvelope)
@interface _TtC4Sage19DocumentXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage19DocumentXPCEnvelope)
@interface _TtC4Sage19TemplateXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage19TemplateXPCEnvelope)
@interface _TtC4Sage19ToolTypeXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage19ToolTypeXPCEnvelope)
@interface _TtC4Sage21ToolChoiceXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage21ToolChoiceXPCEnvelope)
@interface _TtC4Sage22SummarizationXPCResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage22SummarizationXPCResult)
@interface _TtC4Sage23ChatMessagesXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage23ChatMessagesXPCEnvelope)
@interface _TtC4Sage23ClassificationXPCResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage23ClassificationXPCResult)
@interface _TtC4Sage23SummarizationXPCRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage23SummarizationXPCRequest)
@interface _TtC4Sage24ClassificationXPCRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage24ClassificationXPCRequest)
@interface _TtC4Sage26GenerativeErrorXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage26GenerativeErrorXPCEnvelope)
@interface _TtC4Sage27BindingVariablesXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage27BindingVariablesXPCEnvelope)
@interface _TtC4Sage29DocumentIdentifierXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage29DocumentIdentifierXPCEnvelope)
@interface _TtC4Sage29SamplingParametersXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage29SamplingParametersXPCEnvelope)
@interface _TtC4Sage31DocumentRegistrationXPCResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage31DocumentRegistrationXPCResponse)
@interface _TtC4Sage31SessionConfigurationXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage31SessionConfigurationXPCEnvelope)
@interface _TtC4Sage33CompletePromptResponseXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage33CompletePromptResponseXPCEnvelope)
@interface _TtC4Sage34GenerativeExperiencesSessionClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage34GenerativeExperiencesSessionClient)
@interface _TtC4Sage34StringResponseSanitizerXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage34StringResponseSanitizerXPCEnvelope)
@interface _TtC4Sage40CompletePromptResponseElementXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage40CompletePromptResponseElementXPCEnvelope)
@interface _TtC4Sage40StringRenderedPromptSanitizerXPCEnvelope : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage40StringRenderedPromptSanitizerXPCEnvelope)
@interface _TtC4Sage8XPCValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC4Sage8XPCValue)
