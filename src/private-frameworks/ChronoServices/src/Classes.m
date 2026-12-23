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

@interface CHSActivityService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSActivityService)
@interface CHSAppIntentsXPCListenerEndpointProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSAppIntentsXPCListenerEndpointProvider)
@interface CHSApplicationProcessStateChangeConsumer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSApplicationProcessStateChangeConsumer)
@interface CHSArrayBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSArrayBox)
@interface CHSAvocadoDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSAvocadoDescriptor)
@interface CHSBaseDescriptor : NSObject {
	id _configurationAccentColor;
	id _configurationBackgroundColor;
	id _displayName;
	id _enablement;
	id _eventMachServiceName;
	id _extensionIdentity;
	id _hiddenBySensitiveUI;
	id _localeToken;
	id _nativeContainerBundleIdentifier;
	id _platform;
	id _preferredBackgroundStyle;
	id _promptsForUserConfiguration;
	id _requestedDataProtection;
	id _requiredFeatureFlags;
	id _sdkVersion;
	id _supportsVibrantContent;
	id _version;
	id _widgetDescription;
}
@end
STUBGEN_CLASS_IMPL(CHSBaseDescriptor)
@interface CHSBezierPath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSBezierPath)
@interface CHSChronoEventServiceListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSChronoEventServiceListener)
@interface CHSChronoServicesConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSChronoServicesConnection)
@interface CHSChronoWidgetServiceSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSChronoWidgetServiceSpecification)
@interface CHSConfiguredWidgetContainerDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSConfiguredWidgetContainerDescriptor)
@interface CHSConfiguredWidgetContainerDescriptorsBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSConfiguredWidgetContainerDescriptorsBox)
@interface CHSConfiguredWidgetDescriptor : NSObject {
	id _displayProperties;
	id _idealizedDateComponents;
	id _refreshStrategy;
	id _showsWidgetLabel;
	id _suggestion;
	id _supportedColorSchemes;
	id _supportedProximities;
	id _supportedRenderSchemes;
	id _supportsLowLuminance;
	id _systemConfigured;
}
@end
STUBGEN_CLASS_IMPL(CHSConfiguredWidgetDescriptor)
@interface CHSControlActionMetadata : NSObject {
	id _intentType;
	id _isCameraCapture;
	id _isLauncher;
}
@end
STUBGEN_CLASS_IMPL(CHSControlActionMetadata)
@interface CHSControlConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSControlConfiguration)
@interface CHSControlConfigurationHostsBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSControlConfigurationHostsBox)
@interface CHSControlConfigurationItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSControlConfigurationItem)
@interface CHSControlConfigurationReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSControlConfigurationReader)
@interface CHSControlDescriptor : NSObject {
	id _actionMetadata;
	id _controlType;
	id _controlVersion;
	id _defaultIntentReference;
	id _disablesControlStateCaching;
	id _disfavoredLocations;
	id _hiddenControl;
	id _intentType;
	id _kind;
	id _preferredControlSize;
	id _showsContextualMenu;
	id _supportsForwardingToRemoteDevices;
	id _supportsPush;
	id _visibility;
}
@end
STUBGEN_CLASS_IMPL(CHSControlDescriptor)
@interface CHSControlDescriptorsPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSControlDescriptorsPredicate)
@interface CHSControlHost : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSControlHost)
@interface CHSControlIdentity : NSObject {
}
