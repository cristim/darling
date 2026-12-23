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

@interface VSKAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKAsset)
@interface VSKAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKAttribute)
@interface VSKClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKClient)
@interface VSKColumnType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKColumnType)
@interface VSKConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKConfig)
@interface VSKDatabaseValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKDatabaseValue)
@interface VSKDisjunctiveFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKDisjunctiveFilter)
@interface VSKFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKFilter)
@interface VSKPagination : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKPagination)
@interface VSKSearchResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKSearchResult)
@interface VSKStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(VSKStatistics)
@interface _TtC12VectorSearch15VSKAssetWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12VectorSearch15VSKAssetWrapper)
@interface _TtC12VectorSearch16VSKConfigWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12VectorSearch16VSKConfigWrapper)
@interface _TtC12VectorSearch16VSKFilterWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12VectorSearch16VSKFilterWrapper)
@interface _TtC12VectorSearch19VSKAttributeWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12VectorSearch19VSKAttributeWrapper)
@interface _TtC12VectorSearch20VSKColumnTypeWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12VectorSearch20VSKColumnTypeWrapper)
@interface _TtC12VectorSearch21VSKSwiftClientWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12VectorSearch21VSKSwiftClientWrapper)
@interface _TtC12VectorSearch23VSKDatabaseValueWrapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC12VectorSearch23VSKDatabaseValueWrapper)
