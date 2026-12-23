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
@end
STUBGEN_CLASS_IMPL(CHSControlIdentity)
@interface CHSControlInstanceIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSControlInstanceIdentity)
@interface CHSControlService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSControlService)
@interface CHSDescriptorEnablementChangeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSDescriptorEnablementChangeRequest)
@interface CHSDescriptorService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSDescriptorService)
@interface CHSDictionaryBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSDictionaryBox)
@interface CHSDynamicColor : NSObject {
	id _colors;
	id _sameColor;
}
@end
STUBGEN_CLASS_IMPL(CHSDynamicColor)
@interface CHSEntitlementCollection : NSObject {
	id _canKeepAlive;
	id _canOpenSystemURLs;
	id _invalidatesOnStorefrontChange;
	id _usesEventService;
}
@end
STUBGEN_CLASS_IMPL(CHSEntitlementCollection)
@interface CHSEquivalentBundleIdentifierResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSEquivalentBundleIdentifierResolver)
@interface CHSExtensionIdentity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSExtensionIdentity)
@interface CHSFeatureFlag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSFeatureFlag)
@interface CHSFontSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSFontSpecification)
@interface CHSFontSpecificationFontFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSFontSpecificationFontFeature)
@interface CHSGaugeParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSGaugeParameters)
@interface CHSGlassOptions : NSObject {
	id _backdropGroupName;
	id _wantsHighlightsDisplayAngle;
	id _wantsSubduedGlass;
	id _wantsWhitePointBoost;
}
@end
STUBGEN_CLASS_IMPL(CHSGlassOptions)
@interface CHSIconResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSIconResolver)
@interface CHSInlineTextParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSInlineTextParameters)
@interface CHSIntentRecommendation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSIntentRecommendation)
@interface CHSIntentRecommendationsContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSIntentRecommendationsContainer)
@interface CHSIntentReference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSIntentReference)
@interface CHSInteractionEventService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSInteractionEventService)
@interface CHSKeepAliveService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSKeepAliveService)
@interface CHSMacDisplayProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMacDisplayProperties)
@interface CHSMutableAvocadoDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableAvocadoDescriptor)
@interface CHSMutableConfiguredWidgetDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableConfiguredWidgetDescriptor)
@interface CHSMutableControlActionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableControlActionMetadata)
@interface CHSMutableControlConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableControlConfiguration)
@interface CHSMutableControlConfigurationItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableControlConfigurationItem)
@interface CHSMutableControlDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableControlDescriptor)
@interface CHSMutableDynamicColor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableDynamicColor)
@interface CHSMutableEntitlementCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableEntitlementCollection)
@interface CHSMutableGlassOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableGlassOptions)
@interface CHSMutableRemoteDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableRemoteDevice)
@interface CHSMutableScreenshotPresentationAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableScreenshotPresentationAttributes)
@interface CHSMutableSessionPlatterDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableSessionPlatterDescriptor)
@interface CHSMutableWatchComplicationsCurvedLabelMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableWatchComplicationsCurvedLabelMetrics)
@interface CHSMutableWidgetConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableWidgetConfiguration)
@interface CHSMutableWidgetDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableWidgetDescriptor)
@interface CHSMutableWidgetExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableWidgetExtension)
@interface CHSMutableWidgetExtensionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableWidgetExtensionInfo)
@interface CHSMutableWidgetMetricsSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableWidgetMetricsSpecification)
@interface CHSMutableWidgetRenderScheme : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableWidgetRenderScheme)
@interface CHSMutableWidgetTintParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSMutableWidgetTintParameters)
@interface CHSNSURLSessiondService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSNSURLSessiondService)
@interface CHSPlaceholderRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSPlaceholderRequest)
@interface CHSReaperRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSReaperRequest)
@interface CHSReaperResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSReaperResult)
@interface CHSRelevanceEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSRelevanceEntry)
@interface CHSRemoteDevice : NSObject {
	id _currentSupportedVersion;
	id _deviceID;
	id _deviceType;
	id _isPossibleSource;
	id _lastConnectionDate;
	id _minSupportedVersion;
	id _name;
	id _pairingState;
	id _relationshipID;
}
@end
STUBGEN_CLASS_IMPL(CHSRemoteDevice)
@interface CHSRemoteDevicePredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSRemoteDevicePredicate)
@interface CHSRemoteDeviceService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSRemoteDeviceService)
@interface CHSRemoteDevicesBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSRemoteDevicesBox)
@interface CHSScreenshotManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSScreenshotManager)
@interface CHSScreenshotPresentationAttributes : NSObject {
	id _additionalSettingsContext;
	id _allowsPrivacySensitiveContent;
	id _colorScheme;
	id _idealizedDateComponents;
	id _tintParameters;
	id _userWantsWidgetDataWhenPasscodeLocked;
}
@end
STUBGEN_CLASS_IMPL(CHSScreenshotPresentationAttributes)
@interface CHSServerSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSServerSubscription)
@interface CHSServerSubscriptionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSServerSubscriptionResult)
@interface CHSSessionPlatterDescriptor : NSObject {
	id _activityAttributesType;
}
@end
STUBGEN_CLASS_IMPL(CHSSessionPlatterDescriptor)
@interface CHSSnapshotContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSSnapshotContext)
@interface CHSTimelineController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSTimelineController)
@interface CHSTimelineEntryRelevance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSTimelineEntryRelevance)
@interface CHSTimelineEntryRelevanceBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSTimelineEntryRelevanceBox)
@interface CHSTimelineReloadRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSTimelineReloadRequest)
@interface CHSToolServiceConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSToolServiceConnection)
@interface CHSToolServiceSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSToolServiceSpecification)
@interface CHSToolSupportService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSToolSupportService)
@interface CHSURLSessionToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSURLSessionToken)
@interface CHSVersionedWidgetMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSVersionedWidgetMetrics)
@interface CHSWatchComplicationsCurvedLabelMetrics : NSObject {
	id _accessoryMaxSize;
	id _accessoryPadding;
	id _accessoryPlacement;
	id _bezierPath;
	id _centerAngle;
	id _circleCenter;
	id _circleRadius;
	id _fontSize;
	id _interior;
	id _maximumAngularWidth;
	id _textColor;
	id _tracking;
}
@end
STUBGEN_CLASS_IMPL(CHSWatchComplicationsCurvedLabelMetrics)
@interface CHSWidget : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidget)
@interface CHSWidgetConfiguration : NSObject {
	id _automaticallyOrphaned;
	id _containerDescriptors;
	id _expirationTimeout;
	id _metricsSpecification;
	id _rateLimitPolicies;
	id _replicationPredicate;
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetConfiguration)
@interface CHSWidgetConfigurationHostsBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetConfigurationHostsBox)
@interface CHSWidgetConfigurationReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetConfigurationReader)
@interface CHSWidgetDescriptor : NSObject {
	id _associatedKind;
	id _backgroundRemovable;
	id _defaultIntentProvider;
	id _defaultIntentReference;
	id _didMigrateToRecommendationsContainer;
	id _disfavoredLocations;
	id _enablesMultipleTapTargets;
	id _fetchDefaultIntentCompletions;
	id _intentRecommendationsContainer;
	id _intentType;
	id _kind;
	id _relevanceBacked;
	id _spatialChromeStyles;
	id _spatialSurface;
	id _supportedFamilies;
	id _supportsAccentedContent;
	id _supportsInteraction;
	id _supportsPush;
	id _targetLiveSceneBundleIdentifier;
	id _wantsLiveScene;
	id _widgetVisibility;
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetDescriptor)
@interface CHSWidgetDescriptorProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetDescriptorProvider)
@interface CHSWidgetDescriptorsBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetDescriptorsBox)
@interface CHSWidgetDescriptorsPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetDescriptorsPredicate)
@interface CHSWidgetDisplayProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetDisplayProperties)
@interface CHSWidgetEventServiceListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetEventServiceListener)
@interface CHSWidgetEventServicePublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetEventServicePublisher)
@interface CHSWidgetEventServiceSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetEventServiceSpecification)
@interface CHSWidgetExtension : NSObject {
	id _containerBundleLocalizedDisplayName;
	id _dataProtectionLevel;
	id _entitlements;
	id _hasValidHash;
	id _hashValue;
	id _identity;
	id _liveActivityDescriptors;
	id _localizedDisplayName;
	id _orderedControlDescriptors;
	id _orderedWidgetDescriptors;
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetExtension)
@interface CHSWidgetExtensionContainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetExtensionContainer)
@interface CHSWidgetExtensionInfo : NSObject {
	id _allowsMixedLocalizations;
	id _availableLocalizations;
	id _bundleIdentifier;
	id _bundleURL;
	id _containerBundleIdentifier;
	id _containerURL;
	id _controlConfigurations;
	id _controlTemplates;
	id _dataProtectionLevel;
	id _descriptors;
	id _disablesImplicitDiscovery;
	id _effectiveContainerBundleIdentifier;
	id _entitlements;
	id _isDevelopmentExtension;
	id _lastModifiedDate;
	id _liveControlURLs;
	id _livePlaceholderControlURLs;
	id _nominatedContainerBundleIdentifiers;
	id _placeholderURLs;
	id _previewControlURLs;
	id _sdkVersion;
	id _snapshotURLs;
	id _systemDataContainerURL;
	id _timelineURLs;
	id _version;
	id _wantsLocation;
	id _widgetConfigurations;
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetExtensionInfo)
@interface CHSWidgetExtensionProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetExtensionProvider)
@interface CHSWidgetExtensionProviderOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetExtensionProviderOptions)
@interface CHSWidgetExtensionSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetExtensionSet)
@interface CHSWidgetExtensionsBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetExtensionsBox)
@interface CHSWidgetHost : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetHost)
@interface CHSWidgetIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetIcon)
@interface CHSWidgetKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetKey)
@interface CHSWidgetKeysBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetKeysBox)
@interface CHSWidgetMargins : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetMargins)
@interface CHSWidgetMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetMetrics)
@interface CHSWidgetMetricsSpecification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetMetricsSpecification)
@interface CHSWidgetRateLimit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRateLimit)
@interface CHSWidgetRateLimitPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRateLimitPolicy)
@interface CHSWidgetRefreshStrategyFactory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRefreshStrategyFactory)
@interface CHSWidgetRelevance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRelevance)
@interface CHSWidgetRelevanceAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRelevanceAttribute)
@interface CHSWidgetRelevanceGroupAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRelevanceGroupAttribute)
@interface CHSWidgetRelevanceKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRelevanceKey)
@interface CHSWidgetRelevanceProperties : NSObject {
	id _relevanceFunction;
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRelevanceProperties)
@interface CHSWidgetRelevanceRelevantContextAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRelevanceRelevantContextAttribute)
@interface CHSWidgetRelevanceService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRelevanceService)
@interface CHSWidgetRelevanceServiceEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRelevanceServiceEvent)
@interface CHSWidgetRenderScheme : NSObject {
	id _backgroundViewPolicy;
	id _renderingMode;
	id _renderingModes;
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetRenderScheme)
@interface CHSWidgetService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetService)
@interface CHSWidgetTintParameters : NSObject {
	id _accentedAlternateBackground;
	id _accentedDesaturatedMode;
	id _filterStyle;
	id _fraction;
	id _glassOptions;
	id _primaryTintColor;
	id _secondaryTintColor;
}
@end
STUBGEN_CLASS_IMPL(CHSWidgetTintParameters)
@interface _CHSControlConfigurationHost : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSControlConfigurationHost)
@interface _CHSControlConfigurationReference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSControlConfigurationReference)
@interface _CHSDynamicColorCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSDynamicColorCache)
@interface _CHSDynamicColorKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSDynamicColorKey)
@interface _CHSExtensionIdentityBuf : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSExtensionIdentityBuf)
@interface _CHSExtensionIdentityBufBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSExtensionIdentityBufBuilder)
@interface _CHSExtensionIdentityBufChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSExtensionIdentityBufChanges)
@interface _CHSIntentReferenceBuf : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSIntentReferenceBuf)
@interface _CHSIntentReferenceBufBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSIntentReferenceBufBuilder)
@interface _CHSIntentReferenceBufChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSIntentReferenceBufChanges)
@interface _CHSRelevanceCacheBuf : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSRelevanceCacheBuf)
@interface _CHSRelevanceCacheBufBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSRelevanceCacheBufBuilder)
@interface _CHSRelevanceCacheBufChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSRelevanceCacheBufChanges)
@interface _CHSSimpleWidgetRefreshStrategy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSSimpleWidgetRefreshStrategy)
@interface _CHSWidgetConfigurationHost : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSWidgetConfigurationHost)
@interface _CHSWidgetHostForConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSWidgetHostForConnection)
@interface _CHSWidgetRelevanceBuf : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSWidgetRelevanceBuf)
@interface _CHSWidgetRelevanceBufBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSWidgetRelevanceBufBuilder)
@interface _CHSWidgetRelevanceBufChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSWidgetRelevanceBufChanges)
@interface _CHSWidgetRelevancePropertiesBuf : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSWidgetRelevancePropertiesBuf)
@interface _CHSWidgetRelevancePropertiesBufBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSWidgetRelevancePropertiesBufBuilder)
@interface _CHSWidgetRelevancePropertiesBufChanges : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_CHSWidgetRelevancePropertiesBufChanges)
@interface _TtC14ChronoServices14ControlsClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC14ChronoServices14ControlsClient)
@interface _TtC14ChronoServices16StateCaptureItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC14ChronoServices16StateCaptureItem)
@interface _TtC14ChronoServices18AuditedFileManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC14ChronoServices18AuditedFileManager)
@interface _TtC14ChronoServices19StateCaptureService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC14ChronoServices19StateCaptureService)
@interface _TtC14ChronoServices33CHSRemoteActivityLaunchController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC14ChronoServices33CHSRemoteActivityLaunchController)
