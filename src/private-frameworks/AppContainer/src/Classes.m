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

@interface ASBContainer : NSObject {
	id _containerPath;
	id _dataPath;
	id _homeDirPath;
	id _legacyACL;
	id _metadata;
	id _owners;
	id _personaVolume;
}
@end
STUBGEN_CLASS_IMPL(ASBContainer)
@interface ASBContainerAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ASBContainerAction)
@interface ASBContainerActionMove : ASBContainerAction {
	id _destSpec;
	id _sourceSpec;
}
@end
STUBGEN_CLASS_IMPL(ASBContainerActionMove)
@interface ASBContainerActionMoveContents : ASBContainerAction {
	id _destSpec;
	id _sourceSpec;
}
@end
STUBGEN_CLASS_IMPL(ASBContainerActionMoveContents)
@interface ASBContainerActionSymlink : ASBContainerAction {
	id _destSpec;
	id _linkSpec;
}
@end
STUBGEN_CLASS_IMPL(ASBContainerActionSymlink)
@interface ASBContainerActionUnlink : ASBContainerAction {
	id _pathSpec;
}
@end
STUBGEN_CLASS_IMPL(ASBContainerActionUnlink)
@interface ASBContainerFileManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ASBContainerFileManager)
@interface ASBContainerUpgradeScript : NSObject {
	id _actions;
}
@end
STUBGEN_CLASS_IMPL(ASBContainerUpgradeScript)
@interface ASBLegacyContainerACL : NSObject {
	id _requirements;
}
@end
STUBGEN_CLASS_IMPL(ASBLegacyContainerACL)
@interface ASBMutableContainer : ASBContainer {
}
@end
STUBGEN_CLASS_IMPL(ASBMutableContainer)
@interface ASBMutableContainerSynchronization : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ASBMutableContainerSynchronization)
