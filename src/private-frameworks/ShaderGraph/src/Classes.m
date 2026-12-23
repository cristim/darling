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

@interface SGEdge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGEdge)
@interface SGGeometryPropertyDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGGeometryPropertyDefinition)
@interface SGGraph : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGGraph)
@interface SGInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGInput)
@interface SGMaterialConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGMaterialConfiguration)
@interface SGNode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGNode)
@interface SGOutput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGOutput)
@interface SGPropertyDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGPropertyDescription)
@interface SGREMaterial : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGREMaterial)
@interface SGREMaterialCompilationOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGREMaterialCompilationOptions)
@interface SGREMaterialFunctionConstantValues : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGREMaterialFunctionConstantValues)
@interface SGREMaterialSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGREMaterialSource)
@interface SGTypeDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGTypeDescription)
@interface SGWarning : NSObject {
}
@end
STUBGEN_CLASS_IMPL(SGWarning)
@interface ShaderGraphService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ShaderGraphService)
@interface _TtC11ShaderGraph17XMLParserDelegate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC11ShaderGraph17XMLParserDelegate)
@interface _TtC11ShaderGraph7SGError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC11ShaderGraph7SGError)
