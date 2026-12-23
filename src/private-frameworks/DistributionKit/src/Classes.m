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

@interface IFJS_Context : NSObject {
	id allowInsecure;
	id choiceItem;
	id choicesDelegate;
	id currentBundle;
	id currentChoice;
	id destinationPath;
	id distributionController;
	id distributionScriptsPath;
	id document;
	id evaluatorMetaInfo;
	id legacySystemVersion;
	id result;
	id searchContext;
	id systemVersionToBeInstalled;
	id target;
	id targetContentIgnored;
}
@end
STUBGEN_CLASS_IMPL(IFJS_Context)
@interface PKPredicateRequirements : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKPredicateRequirements)
@interface PKBasicHardwareRequirements : PKPredicateRequirements {
	id _requiredHardwarePredicate;
}
@end
STUBGEN_CLASS_IMPL(PKBasicHardwareRequirements)
@interface PKDistributionChoiceItem : NSObject {
	id _childItems;
	id _choice;
	id _customLocation;
	id _displayDescription;
	id _displayName;
	id _displayVersion;
	id _enabledNode;
	id _evaluator;
	id _isPkgRefDirty;
	id _parentNode;
	id _pkgRefActiveNodes;
	id _pkgRefActiveQueue;
	id _product;
	id _selectedNode;
	id _startEnabledNode;
	id _startSelectedNode;
	id _startVisibleNode;
	id _visibleNode;
	id tooltip;
}
@end
STUBGEN_CLASS_IMPL(PKDistributionChoiceItem)
@interface PKDistributionChoiceTitleButtonCell : NSObject {
	id _item;
}
@end
STUBGEN_CLASS_IMPL(PKDistributionChoiceTitleButtonCell)
@interface PKDistributionController : NSObject {
	id _choiceItemDictionary;
	id _distribution;
	id _evaluator;
	id _interfaceType;
	id _isEvaluating;
	id _localizedProductName;
	id _product;
	id _searchResultsByIdentifier;
}
@end
STUBGEN_CLASS_IMPL(PKDistributionController)
@interface PKDistributionControllerCommonCheckRecoveryAttempter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKDistributionControllerCommonCheckRecoveryAttempter)
@interface PKDistributionEvaluator : NSObject {
	id _context;
	id _evaluationGroup;
	id _evaluationQueue;
	id _globalObject;
	id _isEnabled;
	id _isTerminating;
	id _nodeBeingEvaluated;
	id _notifyQueue;
	id _registeredNodes;
	id _unevaluatedTopScript;
}
@end
STUBGEN_CLASS_IMPL(PKDistributionEvaluator)
@interface PKDistributionHelperController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKDistributionHelperController)
@interface PKDistributionValueNode : NSObject {
	id _callingNodes;
	id _choiceItem;
	id _currentValue;
	id _delegate;
	id _evaluationError;
	id _identifier;
	id _script;
	id _valueQueue;
}
@end
STUBGEN_CLASS_IMPL(PKDistributionValueNode)
@interface PKGraphicsHardwareRequirements : PKPredicateRequirements {
	id _requireSingleDevice;
	id _requiredCLPredicate;
	id _requiredGLPredicate;
	id _requiredMetalPredicate;
	id _symbolTable;
}
@end
STUBGEN_CLASS_IMPL(PKGraphicsHardwareRequirements)
@interface PKRequiredCLDevice : NSObject {
	id _device;
	id _extensions;
	id _symbolTable;
}
@end
STUBGEN_CLASS_IMPL(PKRequiredCLDevice)
@interface PKRequiredGLRenderer : NSObject {
	id _extensions;
	id _queryVersion;
	id _symbolTable;
}
@end
STUBGEN_CLASS_IMPL(PKRequiredGLRenderer)
@interface PKRequiredMetalDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PKRequiredMetalDevice)
@interface _PKBasicHardwareRequirementsMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_PKBasicHardwareRequirementsMatcher)
