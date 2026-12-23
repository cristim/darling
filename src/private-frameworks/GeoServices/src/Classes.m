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

@interface GEOABAssignmentRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABAssignmentRequest)
@interface GEOABAssignmentResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABAssignmentResponse)
@interface GEOABBranchInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABBranchInfo)
@interface GEOABClientConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABClientConfig)
@interface GEOABClientDebugPanelExperimentBranch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABClientDebugPanelExperimentBranch)
@interface GEOABConfigKeyValuePair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABConfigKeyValuePair)
@interface GEOABConfigValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABConfigValue)
@interface GEOABDebugPanelExperimentBranch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABDebugPanelExperimentBranch)
@interface GEOABExperimentAssignment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABExperimentAssignment)
@interface GEOABSecondPartyPlaceRequestClientMetaData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOABSecondPartyPlaceRequestClientMetaData)
@interface GEOACResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOACResult)
@interface GEOAPNavSessionData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAPNavSessionData)
@interface GEOAPPlaceCardModule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAPPlaceCardModule)
@interface GEOAPSessionData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAPSessionData)
@interface GEOARElementDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOARElementDetails)
@interface GEOARGuidance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOARGuidance)
@interface GEOARInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOARInfo)
@interface GEOARPRating : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOARPRating)
@interface GEOARSessionThermalPressure : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOARSessionThermalPressure)
@interface GEOAbAssignInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAbAssignInfo)
@interface GEOAbstractTicket : NSObject {
	id _cachePolicy;
	id _cancelled;
	id _throttlerToken;
	id _traits;
}
@end
STUBGEN_CLASS_IMPL(GEOAbstractTicket)
@interface GEOAbstractMapServiceTicket : GEOAbstractTicket {
	id _browseCategories;
	id _categorySearchResultSection;
	id _chainResultSet;
	id _clientResolvedResult;
	id _collectionResults;
	id _defaultRelatedSuggestion;
	id _directionIntent;
	id _disableAdditionalViewportPadding;
	id _displayHeaderSubstitutes;
	id _dotPlaces;
	id _dymSuggestionVisibleTime;
	id _enableStructuredRAPAffordance;
	id _geoMIFAutocompleteRequestParameters;
	id _geoMapItemIdentifierForSpotlight;
	id _guideSummaryLayoutMetadata;
	id _mapDisplayType;
	id _merchantLookupResult;
	id _placeSummaryLayoutMetadata;
	id _publisherResults;
	id _relatedEntitySections;
	id _relatedSearchSuggestions;
	id _resultBoundingRegion;
	id _resultDisplayHeader;
	id _resultRefinementGroup;
	id _resultSectionHeader;
	id _retainedSearchMetadata;
	id _searchAutoRedoThreshold;
	id _searchRedoButtonThreshold;
	id _searchResultSections;
	id _searchResultType;
	id _searchResultViewType;
	id _searchSectionList;
	id _searchSessionData;
	id _shouldAllowManualRedoSearch;
	id _shouldEnableRedoSearch;
	id _showDymSuggestionCloseButton;
}
@end
STUBGEN_CLASS_IMPL(GEOAbstractMapServiceTicket)
@interface GEOAbstractRequestResponseTicket : GEOAbstractTicket {
	id _request;
	id _requestToken;
	id _response;
}
@end
STUBGEN_CLASS_IMPL(GEOAbstractRequestResponseTicket)
@interface GEOAccoladeItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAccoladeItem)
@interface GEOActionBarModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOActionBarModuleConfiguration)
@interface GEOActionButtonDetail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOActionButtonDetail)
@interface GEOActiveResourceFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOActiveResourceFilter)
@interface GEOActiveResourceFilters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOActiveResourceFilters)
@interface GEOActiveTileGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOActiveTileGroup)
@interface GEOActiveTileGroupReserved : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOActiveTileGroupReserved)
@interface GEOActiveTileSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOActiveTileSet)
@interface GEOAddStopRouteInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddStopRouteInfo)
@interface GEOAdditionalEnabledMarkets : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAdditionalEnabledMarkets)
@interface GEOAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddress)
@interface GEOAddressCorrectionAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionAddress)
@interface GEOAddressCorrectionInitRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionInitRequest)
@interface GEOAddressCorrectionInitResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionInitResponse)
@interface GEOAddressCorrectionRequester : NSObject {
	id _pendingRequests;
	id _pendingRequestsLock;
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionRequester)
@interface GEOAddressCorrectionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionResult)
@interface GEOAddressCorrectionTaggedLocationRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionTaggedLocationRequest)
@interface GEOAddressCorrectionTaggedLocationResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionTaggedLocationResponse)
@interface GEOAddressCorrectionUpdateRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionUpdateRequest)
@interface GEOAddressCorrectionUpdateResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressCorrectionUpdateResponse)
@interface GEOAddressFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressFilter)
@interface GEOAddressObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAddressObject)
@interface GEOAdvisoriesInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAdvisoriesInfo)
@interface GEOAdvisoryCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAdvisoryCard)
@interface GEOAdvisoryCardAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAdvisoryCardAction)
@interface GEOAdvisoryClientCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAdvisoryClientCapabilities)
@interface GEOAdvisoryItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAdvisoryItem)
@interface GEOAdvisoryNotice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAdvisoryNotice)
@interface GEOAlertNonRecommendedRouteText : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAlertNonRecommendedRouteText)
@interface GEOAlightNotificationFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAlightNotificationFeedback)
@interface GEOAllCollectionsViewResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAllCollectionsViewResult)
@interface GEOAllCollectionsViewResultFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAllCollectionsViewResultFilter)
@interface GEOAllCollectionsViewResultFilterTypeAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAllCollectionsViewResultFilterTypeAddress)
@interface GEOAllCollectionsViewResultFilterTypeKeyword : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAllCollectionsViewResultFilterTypeKeyword)
@interface GEOAllGuidesLocationsSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAllGuidesLocationsSection)
@interface GEOAllGuidesLocationsViewResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAllGuidesLocationsViewResult)
@interface GEOAlmanac : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAlmanac)
@interface GEOAltitudeManifest : NSObject {
	id _reserved;
}
@end
STUBGEN_CLASS_IMPL(GEOAltitudeManifest)
@interface GEOAmenityItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAmenityItem)
@interface GEOAmenityRibbonItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAmenityRibbonItem)
@interface GEOAnalyticsDataFile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAnalyticsDataFile)
@interface GEOAnalyticsDataService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAnalyticsDataService)
@interface GEOAnalyticsDataServiceLocalProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAnalyticsDataServiceLocalProxy)
@interface GEOAnalyticsDataServiceRemoteProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAnalyticsDataServiceRemoteProxy)
@interface GEOAnalyticsPipelineStateData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAnalyticsPipelineStateData)
@interface GEOAnnotatedItemList : NSObject {
	id _annotatedItemStyle;
	id _attribution;
	id _pictureItemContainer;
	id _textItemContainer;
	id _title;
}
@end
STUBGEN_CLASS_IMPL(GEOAnnotatedItemList)
@interface GEOAnnouncement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAnnouncement)
@interface GEOAppStoreAppClip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAppStoreAppClip)
@interface GEOAppleMediaServicesResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAppleMediaServicesResult)
@interface GEOAppleRating : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAppleRating)
@interface GEOAppleRatingCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAppleRatingCategory)
@interface GEOApplicationAuditToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOApplicationAuditToken)
@interface GEOArchiveFileInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOArchiveFileInfo)
@interface GEOArrivalParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOArrivalParameters)
@interface GEOArrivalPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOArrivalPoint)
@interface GEOArrivalRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOArrivalRegion)
@interface GEOArrivalTimeAndDistanceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOArrivalTimeAndDistanceInfo)
@interface GEOArrivalTimeInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOArrivalTimeInfo)
@interface GEOArtworkCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOArtworkCapabilities)
@interface GEOAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAsset)
@interface GEOAssociatedApp : NSObject {
	id _geoAssociatedApp;
}
@end
STUBGEN_CLASS_IMPL(GEOAssociatedApp)
@interface GEOAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAttribute)
@interface GEOAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAttribution)
@interface GEOAttributionApp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAttributionApp)
@interface GEOAutoCompleteResultInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAutoCompleteResultInfo)
@interface GEOAutocompleteSessionData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAutocompleteSessionData)
@interface GEOAutomobileOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAutomobileOptions)
@interface GEOAvailableAnnouncements : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOAvailableAnnouncements)
@interface GEOAvailableExperiment : NSObject {
	id _branches;
	id _identifier;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(GEOAvailableExperiment)
@interface GEOAvailableExperimentBranch : NSObject {
	id _assignments;
	id _clientConfig;
	id _experimentIdentifier;
	id _label;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(GEOAvailableExperimentBranch)
@interface GEOBGSystemTaskCompleter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBGSystemTaskCompleter)
@interface GEOBaseMapItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBaseMapItem)
@interface GEOBluePOIAOI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBluePOIAOI)
@interface GEOBluePOIAOIRing : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBluePOIAOIRing)
@interface GEOBluePOIAOIPolygon : GEOBluePOIAOIRing {
}
@end
STUBGEN_CLASS_IMPL(GEOBluePOIAOIPolygon)
@interface GEOBookedTable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBookedTable)
@interface GEOBrandInfoMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBrandInfoMapping)
@interface GEOBrowseCategoryFilter : NSObject {
	id _category;
}
@end
STUBGEN_CLASS_IMPL(GEOBrowseCategoryFilter)
@interface GEOBuildingFootprintFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBuildingFootprintFeature)
@interface GEOBusiness : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBusiness)
@interface GEOBusinessAssets : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBusinessAssets)
@interface GEOBusinessHours : NSObject {
	id _hours;
	id _isBrandTypeHours;
	id _placeDailyHours;
	id _placeDailyNormalizedHours;
}
@end
STUBGEN_CLASS_IMPL(GEOBusinessHours)
@interface GEOBusinessInfoModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBusinessInfoModuleConfiguration)
@interface GEOBusinessOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOBusinessOptions)
@interface GEOButtonItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOButtonItem)
@interface GEOButtonItemGroup : GEOButtonItem {
}
@end
STUBGEN_CLASS_IMPL(GEOButtonItemGroup)
@interface GEOButtonModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOButtonModuleConfiguration)
@interface GEOCacheHit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCacheHit)
@interface GEOCacheHitLogMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCacheHitLogMessage)
@interface GEOCacheInvalidationData : NSObject {
	id _timestamp;
	id _ttl;
	id _version;
	id _versionDomains;
}
@end
STUBGEN_CLASS_IMPL(GEOCacheInvalidationData)
@interface GEOCacheMiss : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCacheMiss)
@interface GEOCacheMissLoadError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCacheMissLoadError)
@interface GEOCameraFrame : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCameraFrame)
@interface GEOCameraInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCameraInput)
@interface GEOCaptionedPhotoAlbum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCaptionedPhotoAlbum)
@interface GEOCarInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCarInfo)
@interface GEOCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCategory)
@interface GEOCategorySearchResultSection : NSObject {
	id _cellType;
	id _headerDisplayName;
	id _styleAttributes;
	id _subHeaderDisplayName;
}
@end
STUBGEN_CLASS_IMPL(GEOCategorySearchResultSection)
@interface GEOCelestialEphemeris : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCelestialEphemeris)
@interface GEOCellConnectionQuality : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCellConnectionQuality)
@interface GEOChargeLocationDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOChargeLocationDetails)
@interface GEOChargerPlug : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOChargerPlug)
@interface GEOChargerPlugsInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOChargerPlugsInfo)
@interface GEOChargingNetworkInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOChargingNetworkInfo)
@interface GEOClickableAdvisory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClickableAdvisory)
@interface GEOClientACSuggestionEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientACSuggestionEntry)
@interface GEOClientCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientCapabilities)
@interface GEOClientFeedbackInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientFeedbackInfo)
@interface GEOClientMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientMetrics)
@interface GEOClientNetworkMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientNetworkMetrics)
@interface GEOClientNetworkTransactionMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientNetworkTransactionMetrics)
@interface GEOClientRankingFeatureUnit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingFeatureUnit)
@interface GEOClientRankingFeatureUnitExponentPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingFeatureUnitExponentPair)
@interface GEOClientRankingModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModel)
@interface GEOClientRankingModelFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModelFeature)
@interface GEOClientRankingModelFeatureIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModelFeatureIdentifier)
@interface GEOClientRankingModelFeatureCompositeIdentifier : GEOClientRankingModelFeatureIdentifier {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModelFeatureCompositeIdentifier)
@interface GEOClientRankingModelFeatureFunction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModelFeatureFunction)
@interface GEOClientRankingModelFeatureFunctionDiscrete : GEOClientRankingModelFeatureFunction {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModelFeatureFunctionDiscrete)
@interface GEOClientRankingModelFeatureFunctionLinear : GEOClientRankingModelFeatureFunction {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModelFeatureFunctionLinear)
@interface GEOClientRankingModelFeatureSourceIdentifier : GEOClientRankingModelFeatureIdentifier {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModelFeatureSourceIdentifier)
@interface GEOClientRankingModelFeatureTypeIdentifier : GEOClientRankingModelFeatureIdentifier {
}
@end
STUBGEN_CLASS_IMPL(GEOClientRankingModelFeatureTypeIdentifier)
@interface GEOCoalescingTimer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoalescingTimer)
@interface GEOCoarseLocationMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoarseLocationMetadata)
@interface GEOCoarseLocationPolygon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoarseLocationPolygon)
@interface GEOCoarseLocationProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoarseLocationProvider)
@interface GEOCoarseLocationRing : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoarseLocationRing)
@interface GEOCoarseLocationTerritoryInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoarseLocationTerritoryInfo)
@interface GEOCoarseLocationTileData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoarseLocationTileData)
@interface GEOCollectionDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCollectionDetails)
@interface GEOCollectionPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCollectionPlace)
@interface GEOCollectionPublisherAttributionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCollectionPublisherAttributionManager)
@interface GEOCollectionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCollectionResult)
@interface GEOCollectionSuggestionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCollectionSuggestionResult)
@interface GEOColor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOColor)
@interface GEOCombinedFactoid : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCombinedFactoid)
@interface GEOCommonOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCommonOptions)
@interface GEOCommonResponseAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCommonResponseAttributes)
@interface GEOCommuteNotificationDetails : NSObject {
	id _commuteDetailsIdentifier;
	id _expirationDate;
	id _message;
	id _score;
	id _title;
}
@end
STUBGEN_CLASS_IMPL(GEOCommuteNotificationDetails)
@interface GEOCompanionCyclingStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionCyclingStep)
@interface GEOCompanionDriveStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionDriveStep)
@interface GEOCompanionFerryStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionFerryStep)
@interface GEOCompanionGenericStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionGenericStep)
@interface GEOCompanionRouteContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionRouteContext)
@interface GEOCompanionRouteDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionRouteDetails)
@interface GEOCompanionRouteStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionRouteStatus)
@interface GEOCompanionRouteUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionRouteUpdate)
@interface GEOCompanionStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionStep)
@interface GEOCompanionTransitAlightMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionTransitAlightMessage)
@interface GEOCompanionWalkStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionWalkStep)
@interface GEOCompanionWaypoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCompanionWaypoint)
@interface GEOComposedBicycleRouteSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedBicycleRouteSegment)
@interface GEOComposedBicycleRouteStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedBicycleRouteStep)
@interface GEOComposedDrivingRouteSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedDrivingRouteSegment)
@interface GEOComposedDrivingRouteStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedDrivingRouteStep)
@interface GEOComposedETARoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedETARoute)
@interface GEOComposedETARouteLeg : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedETARouteLeg)
@interface GEOComposedETARouteStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedETARouteStep)
@interface GEOComposedEnrouteNotice : NSObject {
	id _enrouteNotice;
	id _guidanceEvents;
	id _routeCoordinate;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedEnrouteNotice)
@interface GEOComposedFerryRouteSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedFerryRouteSegment)
@interface GEOComposedFerryRouteStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedFerryRouteStep)
@interface GEOComposedGeometryRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedGeometryRoute)
@interface GEOComposedGeometryRoutePersistentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedGeometryRoutePersistentData)
@interface GEOComposedGuidanceEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedGuidanceEvent)
@interface GEOComposedRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRoute)
@interface GEOComposedRouteAdvisory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteAdvisory)
@interface GEOComposedRouteAdvisoryItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteAdvisoryItem)
@interface GEOComposedRouteAdvisoryItemDetail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteAdvisoryItemDetail)
@interface GEOComposedRouteAnchorPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteAnchorPoint)
@interface GEOComposedRouteAnchorPointList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteAnchorPointList)
@interface GEOComposedRouteAnnotation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteAnnotation)
@interface GEOComposedRouteCoordinateArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteCoordinateArray)
@interface GEOComposedRouteETAUPosition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteETAUPosition)
@interface GEOComposedRouteEVChargerPlugInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteEVChargerPlugInfo)
@interface GEOComposedRouteEVChargingStationInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteEVChargingStationInfo)
@interface GEOComposedRouteEVStepInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteEVStepInfo)
@interface GEOComposedRouteLaneChangeInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteLaneChangeInfo)
@interface GEOComposedRouteLaneDirectionInfo : NSObject {
	id _angle;
	id _direction;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteLaneDirectionInfo)
@interface GEOComposedRouteLaneInfo : NSObject {
	id _good;
	id _hov;
	id _preferred;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteLaneInfo)
@interface GEOComposedRouteLeg : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteLeg)
@interface GEOComposedRouteLengthMarker : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteLengthMarker)
@interface GEOComposedRouteMutableData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteMutableData)
@interface GEOComposedRouteSection : NSObject {
	id _bounds;
	id _composedRouteSegment;
	id _composedRouteSegmentIndex;
	id _composedRouteStep;
	id _finalStepIndex;
	id _lengthScaleFactor;
	id _overlayBounds;
	id _pointCount;
	id _points;
	id _startDistance;
	id _startPointIndex;
	id _transportType;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteSection)
@interface GEOComposedRouteSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteSegment)
@interface GEOComposedRouteStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteStep)
@interface GEOComposedRouteTraffic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteTraffic)
@interface GEOComposedRouteTrafficColorInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteTrafficColorInfo)
@interface GEOComposedRouteTrafficIncidentInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteTrafficIncidentInfo)
@interface GEOComposedRouteTransitTripSection : NSObject {
	id _fromNodeID;
	id _fromNodeLocation;
	id _lineColor;
	id _lineID;
	id _originalBounds;
	id _toNodeID;
	id _toNodeLocation;
	id _toNodeSignificance;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteTransitTripSection)
@interface GEOComposedRouteVisualInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedRouteVisualInfo)
@interface GEOComposedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedString)
@interface GEOComposedStringArgument : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument)
@interface GEOComposedStringArgument_Artwork : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Artwork)
@interface GEOComposedStringArgument_Countdown : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Countdown)
@interface GEOComposedStringArgument_Distance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Distance)
@interface GEOComposedStringArgument_Duration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Duration)
@interface GEOComposedStringArgument_Frequency : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Frequency)
@interface GEOComposedStringArgument_Maneuver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Maneuver)
@interface GEOComposedStringArgument_Percentage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Percentage)
@interface GEOComposedStringArgument_Power : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Power)
@interface GEOComposedStringArgument_Price : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Price)
@interface GEOComposedStringArgument_String : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_String)
@interface GEOComposedStringArgument_Substitution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Substitution)
@interface GEOComposedStringArgument_Timestamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_Timestamp)
@interface GEOComposedStringArgument_TimestampList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_TimestampList)
@interface GEOComposedStringArgument_URL : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringArgument_URL)
@interface GEOComposedStringOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringOptions)
@interface GEOComposedStringReplacementResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringReplacementResult)
@interface GEOComposedStringStyleReplacementResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringStyleReplacementResult)
@interface GEOComposedStringSubstitutionCandidate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringSubstitutionCandidate)
@interface GEOComposedStringTokenReplacementResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedStringTokenReplacementResult)
@interface GEOComposedTrafficCamera : NSObject {
	id _trafficCamera;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTrafficCamera)
@interface GEOComposedTrafficSignal : NSObject {
	id _trafficSignal;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTrafficSignal)
@interface GEOComposedTransitBaseRouteSegment : NSObject {
	id _transitStepRange;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTransitBaseRouteSegment)
@interface GEOComposedTransitRouteStep : NSObject {
	id _destinationHall;
	id _destinationStop;
	id _duration;
	id _maneuver;
	id _originHall;
	id _originStop;
	id _routeDetailsPrimaryArtwork;
	id _routeDetailsSecondaryArtwork;
	id _startTime;
	id _steppingArtwork;
	id _transitStep;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTransitRouteStep)
@interface GEOComposedTransitStationRouteSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTransitStationRouteSegment)
@interface GEOComposedTransitStationRouteStep : NSObject {
	id _accessPoint;
	id _enterExitInfo;
	id _expectedTime;
	id _isArrivalUncertain;
	id _transitTransfer;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTransitStationRouteStep)
@interface GEOComposedTransitTripRouteSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTransitTripRouteSegment)
@interface GEOComposedTransitTripRouteStep : NSObject {
	id _arrivalTimes;
	id _arrivalTimesAtOrigin;
	id _canPreloadTiles;
	id _departureTimeIntervalMax;
	id _departureTimeIntervalMin;
	id _departureTimes;
	id _isBus;
	id _isRail;
	id _routeLineArtwork;
	id _transitLine;
	id _transitSystem;
	id _transitVehicle;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTransitTripRouteStep)
@interface GEOComposedTransitWalkingRouteStep : NSObject {
	id _endCoordinate;
	id _routeDetailsPrimaryArtwork;
	id _routeDetailsSecondaryArtwork;
	id _startCoordinate;
	id _steppingArtwork;
	id _transitStep;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedTransitWalkingRouteStep)
@interface GEOComposedWalkingRouteSegment : NSObject {
	id _transitIncidentMessageStepIndex;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedWalkingRouteSegment)
@interface GEOComposedWalkingRouteStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedWalkingRouteStep)
@interface GEOComposedWalkingUncertainArrivalRouteStep : NSObject {
	id _aggregatedGEOSteps;
	id _aggregatedStepsDistance;
	id _aggregatedStepsDuration;
}
@end
STUBGEN_CLASS_IMPL(GEOComposedWalkingUncertainArrivalRouteStep)
@interface GEOComposedWaypoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedWaypoint)
@interface GEOComposedWaypointDisplayInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedWaypointDisplayInfo)
@interface GEOComposedWaypointEVStop : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedWaypointEVStop)
@interface GEOComposedWaypointToRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOComposedWaypointToRoute)
@interface GEOCondition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCondition)
@interface GEOConditionalFormattedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConditionalFormattedString)
@interface GEOConfigAddChangeListenerRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigAddChangeListenerRequest)
@interface GEOConfigClearExpiredKeyRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigClearExpiredKeyRequest)
@interface GEOConfigExpiringKey : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigExpiringKey)
@interface GEOConfigGetAllValueInStoreReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigGetAllValueInStoreReply)
@interface GEOConfigGetAllValueInStoreRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigGetAllValueInStoreRequest)
@interface GEOConfigGetCompanionSyncValuesForKeysReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigGetCompanionSyncValuesForKeysReply)
@interface GEOConfigGetCompanionSyncValuesForKeysRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigGetCompanionSyncValuesForKeysRequest)
@interface GEOConfigGetExpiringKeysReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigGetExpiringKeysReply)
@interface GEOConfigGetExpiringKeysRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigGetExpiringKeysRequest)
@interface GEOConfigKeyChangeNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigKeyChangeNotification)
@interface GEOConfigLocalProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigLocalProxy)
@interface GEOConfigMigrateEntitledKeyRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigMigrateEntitledKeyRequest)
@interface GEOConfigPersistence : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigPersistence)
@interface GEOConfigRemoveChangeListenerRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigRemoveChangeListenerRequest)
@interface GEOConfigSetAllValueInStoreRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigSetAllValueInStoreRequest)
@interface GEOConfigSetExpiringKeyRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigSetExpiringKeyRequest)
@interface GEOConfigStorageGetValueForKeyReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigStorageGetValueForKeyReply)
@interface GEOConfigStorageGetValueForKeyRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigStorageGetValueForKeyRequest)
@interface GEOConfigStorageSetValueForKeyReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigStorageSetValueForKeyReply)
@interface GEOConfigStorageSetValueForKeyRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConfigStorageSetValueForKeyRequest)
@interface GEOConnectivityJunction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOConnectivityJunction)
@interface GEOContactlessPaymentsRibbonItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOContactlessPaymentsRibbonItem)
@interface GEOContourLinesSimpleTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOContourLinesSimpleTileRequester)
@interface GEOCoordinateArraySupportPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoordinateArraySupportPoint)
@interface GEOCountdownData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCountdownData)
@interface GEOCountryConfigFetchGeoIPReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCountryConfigFetchGeoIPReply)
@interface GEOCountryConfigFetchGeoIPRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCountryConfigFetchGeoIPRequest)
@interface GEOCountryConfigUpdateReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCountryConfigUpdateReply)
@interface GEOCountryConfigUpdateRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCountryConfigUpdateRequest)
@interface GEOCountryConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCountryConfiguration)
@interface GEOCountryRegionTuple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCountryRegionTuple)
@interface GEOCoverageExtent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCoverageExtent)
@interface GEOCustomEnvironmentInfo : NSObject {
	id _overrideURLs;
	id _uuid;
}
@end
STUBGEN_CLASS_IMPL(GEOCustomEnvironmentInfo)
@interface GEOCyclingOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCyclingOptions)
@interface GEOCyclingUserPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCyclingUserPreferences)
@interface GEOCyclingVehicleSpecifications : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOCyclingVehicleSpecifications)
@interface GEODaemon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODaemon)
@interface GEODailyUseSummaryUseEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODailyUseSummaryUseEvent)
@interface GEODataRequest : NSObject {
	id _options;
}
@end
STUBGEN_CLASS_IMPL(GEODataRequest)
@interface GEODataRequestThrottler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODataRequestThrottler)
@interface GEODataRequestThrottlerToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODataRequestThrottlerToken)
@interface GEODataSetDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODataSetDescription)
@interface GEODataURLSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODataURLSession)
@interface GEODataURLSessionTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODataURLSessionTask)
@interface GEODebugLogMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODebugLogMessage)
@interface GEODeviceSyncData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODeviceSyncData)
@interface GEODirectedRoadSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectedRoadSegment)
@interface GEODirectionIntent : NSObject {
	id _destination;
	id _origin;
	id _transportType;
}
@end
STUBGEN_CLASS_IMPL(GEODirectionIntent)
@interface GEODirectionsAnalyticMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsAnalyticMetadata)
@interface GEODirectionsError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsError)
@interface GEODirectionsFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsFeedback)
@interface GEODirectionsFeedbackCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsFeedbackCollector)
@interface GEODirectionsFeedbackLogMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsFeedbackLogMessage)
@interface GEODirectionsRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsRequest)
@interface GEODirectionsRequestFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsRequestFeedback)
@interface GEODirectionsRequestResponseAnalyticsData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsRequestResponseAnalyticsData)
@interface GEODirectionsRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsRequester)
@interface GEODirectionsResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsResponse)
@interface GEODirectionsService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsService)
@interface GEODirectionsServiceFamiliarRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsServiceFamiliarRoute)
@interface GEODirectionsServiceFamiliarRouteSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsServiceFamiliarRouteSegment)
@interface GEODirectionsServiceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsServiceRequest)
@interface GEODirectionsServiceRequestParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODirectionsServiceRequestParameters)
@interface GEODisplayHeaderSubstitute : NSObject {
	id _displayHeaderSubstitute;
	id _relatedSearchSuggestion;
}
@end
STUBGEN_CLASS_IMPL(GEODisplayHeaderSubstitute)
@interface GEODisplayString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODisplayString)
@interface GEODistanceStringFormattingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODistanceStringFormattingResult)
@interface GEODodgeballDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODodgeballDetails)
@interface GEODotPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODotPlace)
@interface GEODotPlaceMapItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODotPlaceMapItem)
@interface GEODownloadMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODownloadMetadata)
@interface GEODrivingWalkingSpokenInstruction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODrivingWalkingSpokenInstruction)
@interface GEODurationInNavigationMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODurationInNavigationMode)
@interface GEODynamicContextHyperlinkDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEODynamicContextHyperlinkDetails)
@interface GEOETAReplySimple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETAReplySimple)
@interface GEOETAReplyUpdateable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETAReplyUpdateable)
@interface GEOETARequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETARequest)
@interface GEOETARequestSimple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETARequestSimple)
@interface GEOETARequestUpdateable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETARequestUpdateable)
@interface GEOETARequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETARequester)
@interface GEOETAResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETAResponse)
@interface GEOETAResultByType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETAResultByType)
@interface GEOETARoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETARoute)
@interface GEOETARouteIncident : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETARouteIncident)
@interface GEOETAStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETAStep)
@interface GEOETATrafficUpdateErrorInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETATrafficUpdateErrorInfo)
@interface GEOETATrafficUpdateRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETATrafficUpdateRequest)
@interface GEOETATrafficUpdateRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETATrafficUpdateRequester)
@interface GEOETATrafficUpdateResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETATrafficUpdateResponse)
@interface GEOETATrafficUpdateWaypointRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETATrafficUpdateWaypointRoute)
@interface GEOETAUpdateableWillSendReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETAUpdateableWillSendReply)
@interface GEOETAUpdateableWillSendRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOETAUpdateableWillSendRequest)
@interface GEOETAUpdater : NSObject {
	id _allowRequests;
	id _auditToken;
	id _commonOptions;
	id _currentETARequest;
	id _debugTimeWindowDuration;
	id _delegate;
	id _destination;
	id _directionsResponseID;
	id _etaIdleTimer;
	id _etaRoute;
	id _etaState;
	id _lastETARequestTime;
	id _maxAlternateRoutesCount;
	id _requestInterval;
	id _requestingAppIdentifier;
	id _route;
	id _routeAttributes;
	id _routeMatch;
	id _shouldUpdateTrafficOnRoute;
	id _shouldUseConditionalRequest;
	id _userLocation;
}
@end
STUBGEN_CLASS_IMPL(GEOETAUpdater)
@interface GEOEVChargeInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVChargeInfo)
@interface GEOEVCharger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVCharger)
@interface GEOEVChargerAvailability : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVChargerAvailability)
@interface GEOEVChargerPlug : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVChargerPlug)
@interface GEOEVChargingInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVChargingInfo)
@interface GEOEVChargingPreference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVChargingPreference)
@interface GEOEVInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVInfo)
@interface GEOEVStateInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVStateInfo)
@interface GEOEVStepFeedbackInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVStepFeedbackInfo)
@interface GEOEVStepInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEVStepInfo)
@interface GEOElementDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOElementDetails)
@interface GEOElevationProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOElevationProfile)
@interface GEOElevationSegmentDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOElevationSegmentDescription)
@interface GEOEnclosingPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEnclosingPlace)
@interface GEOEnhancedPlacement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEnhancedPlacement)
@interface GEOEnrichmentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEnrichmentData)
@interface GEOEnrichmentDataEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEnrichmentDataEntity)
@interface GEOEnrichmentInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEnrichmentInfo)
@interface GEOEnrouteNotice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEnrouteNotice)
@interface GEOEnrouteNoticesUtil : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEnrouteNoticesUtil)
@interface GEOEntitlements : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEntitlements)
@interface GEOEnvironmentInfo : NSObject {
	id _actualName;
	id _displayName;
	id _lastLoadingError;
	id _manifestData;
	id _name;
	id _originalDictionaryRepresentation;
	id _releaseName;
	id _state;
}
@end
STUBGEN_CLASS_IMPL(GEOEnvironmentInfo)
@interface GEOEnvironmentsController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEnvironmentsController)
@interface GEOEquatorialCelestialBodyData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOEquatorialCelestialBodyData)
@interface GEOEventRecorderInstrumentation : NSObject {
	id _filepath;
	id _geoFilepath;
	id _loggingQueue;
	id _movieFilepath;
	id _startDate;
}
@end
STUBGEN_CLASS_IMPL(GEOEventRecorderInstrumentation)
@interface GEOExperimentConfiguration : NSObject {
	id _experimentsInfo;
	id _experimentsInfoLock;
	id _serverProxy;
}
@end
STUBGEN_CLASS_IMPL(GEOExperimentConfiguration)
@interface GEOExperimentFetchBucketIDReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExperimentFetchBucketIDReply)
@interface GEOExperimentFetchBucketIDRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExperimentFetchBucketIDRequest)
@interface GEOExperimentMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExperimentMetadata)
@interface GEOExperimentServerRemoteProxy : NSObject {
	id _delegate;
	id _experimentsChangedToken;
	id _experimentsInfo;
	id _experimentsInfoLock;
}
@end
STUBGEN_CLASS_IMPL(GEOExperimentServerRemoteProxy)
@interface GEOExploreGuides : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExploreGuides)
@interface GEOExploreGuidesLookupParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExploreGuidesLookupParameters)
@interface GEOExploreGuidesLookupResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExploreGuidesLookupResult)
@interface GEOExternalRequestCounterCountReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExternalRequestCounterCountReply)
@interface GEOExternalRequestCounterCountRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExternalRequestCounterCountRequest)
@interface GEOExternalRequestCounterIncrementRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExternalRequestCounterIncrementRequest)
@interface GEOExternalRequestCounterInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExternalRequestCounterInfo)
@interface GEOExternalRequestCounterTicketBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExternalRequestCounterTicketBase)
@interface GEOExternalTileCacheInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExternalTileCacheInfo)
@interface GEOExternalTileLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExternalTileLoader)
@interface GEOExternalTileRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOExternalTileRequest)
@interface GEOFactoid : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFactoid)
@interface GEOFactoidReference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFactoidReference)
@interface GEOFactoidRibbonItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFactoidRibbonItem)
@interface GEOFamiliarRouteLeg : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFamiliarRouteLeg)
@interface GEOFamiliarRouteLegCandidate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFamiliarRouteLegCandidate)
@interface GEOFamiliarWaypointRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFamiliarWaypointRoute)
@interface GEOFareOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFareOptions)
@interface GEOFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFeature)
@interface GEOFeatureInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFeatureInfo)
@interface GEOFeatureSpecificSimpleTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFeatureSpecificSimpleTileRequester)
@interface GEOFeatureStyleAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFeatureStyleAttributes)
@interface GEOFeaturesController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFeaturesController)
@interface GEOFilePaths : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFilePaths)
@interface GEOFollowUpRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFollowUpRequestMetadata)
@interface GEOFormatArgument : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFormatArgument)
@interface GEOFormatStyle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFormatStyle)
@interface GEOFormattedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFormattedString)
@interface GEOFormattedStringClientCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFormattedStringClientCapabilities)
@interface GEOFormattedStringMetaData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOFormattedStringMetaData)
@interface GEOGenericCombinations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGenericCombinations)
@interface GEOGenericInstruction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGenericInstruction)
@interface GEOGenericStringData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGenericStringData)
@interface GEOGenericSubstitutes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGenericSubstitutes)
@interface GEOGeoServiceTag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGeoServiceTag)
@interface GEOGeographicMetadataRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGeographicMetadataRequester)
@interface GEOGloriaDB : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGloriaDB)
@interface GEOGloriaQuadIDTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGloriaQuadIDTileRequester)
@interface GEOGuidanceEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidanceEvent)
@interface GEOGuidanceEventFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidanceEventFeedback)
@interface GEOGuidanceImportanceMode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidanceImportanceMode)
@interface GEOGuideLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuideLocation)
@interface GEOGuideLocationSuggestionResults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuideLocationSuggestionResults)
@interface GEOGuideSummaryLayoutMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuideSummaryLayoutMetadata)
@interface GEOGuidesHomeFixedSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidesHomeFixedSection)
@interface GEOGuidesHomeRepeatableSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidesHomeRepeatableSection)
@interface GEOGuidesHomeResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidesHomeResult)
@interface GEOGuidesHomeResultFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidesHomeResultFilter)
@interface GEOGuidesHomeResultFilterTypeConcept : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidesHomeResultFilterTypeConcept)
@interface GEOGuidesTestHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOGuidesTestHelper)
@interface GEOHeaderButtonModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOHeaderButtonModuleConfiguration)
@interface GEOHikeSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOHikeSummary)
@interface GEOHorizontalCelestialBodyData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOHorizontalCelestialBodyData)
@interface GEOHoursTestHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOHoursTestHelper)
@interface GEOHyperlinkMetaData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOHyperlinkMetaData)
@interface GEOIdealTransportTypeFinder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOIdealTransportTypeFinder)
@interface GEOIdentifiedMapDataRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOIdentifiedMapDataRequester)
@interface GEOImageServiceCalculateFreeableSizeReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServiceCalculateFreeableSizeReply)
@interface GEOImageServiceCalculateFreeableSizeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServiceCalculateFreeableSizeRequest)
@interface GEOImageServiceImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServiceImage)
@interface GEOImageServicePurgeCacheToSizeReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServicePurgeCacheToSizeReply)
@interface GEOImageServicePurgeCacheToSizeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServicePurgeCacheToSizeRequest)
@interface GEOImageServiceReplySimple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServiceReplySimple)
@interface GEOImageServiceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServiceRequest)
@interface GEOImageServiceRequestSimple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServiceRequestSimple)
@interface GEOImageServiceRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServiceRequester)
@interface GEOImageServiceResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImageServiceResponse)
@interface GEOImpressionObjectId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOImpressionObjectId)
@interface GEOIncidentOnRouteInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOIncidentOnRouteInfo)
@interface GEOIndexAndOffset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOIndexAndOffset)
@interface GEOInlineRapEnablement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOInlineRapEnablement)
@interface GEOInstructionSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOInstructionSet)
@interface GEOInterpolationParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOInterpolationParameters)
@interface GEOJunction : NSObject {
	id _drivingSide;
	id _elementsData;
	id _junctionType;
	id _maneuverType;
}
@end
STUBGEN_CLASS_IMPL(GEOJunction)
@interface GEOJunctionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOJunctionInfo)
@interface GEOJunctionView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOJunctionView)
@interface GEOJunctionViewGuidanceFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOJunctionViewGuidanceFeedback)
@interface GEOKeyBagNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOKeyBagNotification)
@interface GEOLPRBoundingBoxE7 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRBoundingBoxE7)
@interface GEOLPRDefinedPlateCondition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRDefinedPlateCondition)
@interface GEOLPRDefinedPlateType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRDefinedPlateType)
@interface GEOLPRInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRInfo)
@interface GEOLPRLPRConvertRule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLPRConvertRule)
@interface GEOLPRLPRFillRule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLPRFillRule)
@interface GEOLPRLPRMapRule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLPRMapRule)
@interface GEOLPRLPRPickupRule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLPRPickupRule)
@interface GEOLPRLicensePlateInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLicensePlateInfo)
@interface GEOLPRLicensePlateRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLicensePlateRegion)
@interface GEOLPRLicensePlateRestrictionRules : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLicensePlateRestrictionRules)
@interface GEOLPRLicensePlateStructure : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLicensePlateStructure)
@interface GEOLPRLicensePlateValidationRule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRLicensePlateValidationRule)
@interface GEOLPRPlateMatchCondition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRPlateMatchCondition)
@interface GEOLPRPowerType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRPowerType)
@interface GEOLPRRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRRegion)
@interface GEOLPRRegionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRRegionInfo)
@interface GEOLPRRestrictionRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRRestrictionRegion)
@interface GEOLPRRoot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRRoot)
@interface GEOLPRTargetChar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRTargetChar)
@interface GEOLPRTimeCondition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRTimeCondition)
@interface GEOLPRUser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRUser)
@interface GEOLPRValidationRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRValidationRange)
@interface GEOLPRValueMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRValueMapping)
@interface GEOLPRVehicle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRVehicle)
@interface GEOLPRVehicleType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLPRVehicleType)
@interface GEOLabelAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLabelAction)
@interface GEOLabelGeometry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLabelGeometry)
@interface GEOLabelInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLabelInfo)
@interface GEOLaneArrowhead : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLaneArrowhead)
@interface GEOLaneChangeInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLaneChangeInfo)
@interface GEOLaneInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLaneInfo)
@interface GEOLaneWidth : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLaneWidth)
@interface GEOLanguage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLanguage)
@interface GEOLatLng : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLatLng)
@interface GEOLatLngE7 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLatLngE7)
@interface GEOLaunchAndGoCardText : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLaunchAndGoCardText)
@interface GEOLinkValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLinkValue)
@interface GEOLinkedService : NSObject {
	id _businessHours;
	id _cachedBusinessHours;
	id _checkedForBusinessHoursAlready;
	id _linkedService;
	id _localizedCategoryName;
	id _styleAttributes;
	id _timeZone;
}
@end
STUBGEN_CLASS_IMPL(GEOLinkedService)
@interface GEOListResultItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOListResultItem)
@interface GEOLiveTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLiveTileRequester)
@interface GEOLocalTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocalTime)
@interface GEOLocalTimeInterval : NSObject {
	id _endTime;
	id _startTime;
}
@end
STUBGEN_CLASS_IMPL(GEOLocalTimeInterval)
@interface GEOLocalizationCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocalizationCapabilities)
@interface GEOLocalizationRegionsInfo : NSObject {
	id _regions;
	id _regionsLock;
}
@end
STUBGEN_CLASS_IMPL(GEOLocalizationRegionsInfo)
@interface GEOLocalizedBytes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocalizedBytes)
@interface GEOLocalizedName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocalizedName)
@interface GEOLocalizedPublisherAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocalizedPublisherAttribution)
@interface GEOLocalizedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocalizedString)
@interface GEOLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocation)
@interface GEOLocationInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationInfo)
@interface GEOLocationShiftFunctionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftFunctionResponse)
@interface GEOLocationShiftRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftRequest)
@interface GEOLocationShiftResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftResponse)
@interface GEOLocationShifter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShifter)
@interface GEOLocationShiftingCacheItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingCacheItem)
@interface GEOLocationShiftingCachedResponseFetchRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingCachedResponseFetchRequest)
@interface GEOLocationShiftingCachedResponseFetchResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingCachedResponseFetchResponse)
@interface GEOLocationShiftingEnabledRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingEnabledRequest)
@interface GEOLocationShiftingEnabledResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingEnabledResponse)
@interface GEOLocationShiftingFlushCacheRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingFlushCacheRequest)
@interface GEOLocationShiftingFunctionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingFunctionRequest)
@interface GEOLocationShiftingFunctionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingFunctionResponse)
@interface GEOLocationShiftingIsRequiredRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingIsRequiredRequest)
@interface GEOLocationShiftingIsRequiredResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingIsRequiredResponse)
@interface GEOLocationShiftingListCacheRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingListCacheRequest)
@interface GEOLocationShiftingListCacheResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingListCacheResponse)
@interface GEOLocationShiftingPruneCacheRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingPruneCacheRequest)
@interface GEOLocationShiftingVersionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingVersionRequest)
@interface GEOLocationShiftingVersionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLocationShiftingVersionResponse)
@interface GEOLogMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMessage)
@interface GEOLogMessageCollectionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMessageCollectionRequest)
@interface GEOLogMessageCollectionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMessageCollectionResponse)
@interface GEOLogMsgEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEvent)
@interface GEOLogMsgEventARSessionUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventARSessionUsage)
@interface GEOLogMsgEventBatchTrafficProbe : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventBatchTrafficProbe)
@interface GEOLogMsgEventClientACSuggestions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventClientACSuggestions)
@interface GEOLogMsgEventCommuteWindow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventCommuteWindow)
@interface GEOLogMsgEventCuratedCollectionStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventCuratedCollectionStats)
@interface GEOLogMsgEventCuratedCollectionUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventCuratedCollectionUsage)
@interface GEOLogMsgEventDailyUseSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventDailyUseSummary)
@interface GEOLogMsgEventDeviceSyncStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventDeviceSyncStatus)
@interface GEOLogMsgEventDirections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventDirections)
@interface GEOLogMsgEventDirectionsRequestDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventDirectionsRequestDetails)
@interface GEOLogMsgEventDisplayAnalytic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventDisplayAnalytic)
@interface GEOLogMsgEventEVRoutingVehicleDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventEVRoutingVehicleDetails)
@interface GEOLogMsgEventEVTrip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventEVTrip)
@interface GEOLogMsgEventFullNavTrace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventFullNavTrace)
@interface GEOLogMsgEventGridDuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventGridDuration)
@interface GEOLogMsgEventGridDurationEndStateErrorInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventGridDurationEndStateErrorInfo)
@interface GEOLogMsgEventHardStop : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventHardStop)
@interface GEOLogMsgEventId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventId)
@interface GEOLogMsgEventImpressionEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventImpressionEvent)
@interface GEOLogMsgEventListInteractionSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventListInteractionSession)
@interface GEOLogMsgEventLogDiscard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventLogDiscard)
@interface GEOLogMsgEventMapKitCounts : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventMapKitCounts)
@interface GEOLogMsgEventMapLaunch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventMapLaunch)
@interface GEOLogMsgEventMapsDeviceSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventMapsDeviceSettings)
@interface GEOLogMsgEventMapsEngagement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventMapsEngagement)
@interface GEOLogMsgEventMapsInteraction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventMapsInteraction)
@interface GEOLogMsgEventMapsWidgetsInteractionSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventMapsWidgetsInteractionSession)
@interface GEOLogMsgEventMarcoLiteUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventMarcoLiteUsage)
@interface GEOLogMsgEventNetwork : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventNetwork)
@interface GEOLogMsgEventNetworkEventSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventNetworkEventSummary)
@interface GEOLogMsgEventNetworkSelectionHarvest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventNetworkSelectionHarvest)
@interface GEOLogMsgEventPOIBusynessData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventPOIBusynessData)
@interface GEOLogMsgEventPOIPredictionData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventPOIPredictionData)
@interface GEOLogMsgEventParkedCar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventParkedCar)
@interface GEOLogMsgEventPeriodicSettingsSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventPeriodicSettingsSummary)
@interface GEOLogMsgEventPlaceCacheLookup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventPlaceCacheLookup)
@interface GEOLogMsgEventPlaceDataCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventPlaceDataCache)
@interface GEOLogMsgEventPredExTrainingData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventPredExTrainingData)
@interface GEOLogMsgEventPressureData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventPressureData)
@interface GEOLogMsgEventProactiveSuggestionInteractionSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventProactiveSuggestionInteractionSession)
@interface GEOLogMsgEventRealtimeTrafficProbe : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventRealtimeTrafficProbe)
@interface GEOLogMsgEventRefineSearchSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventRefineSearchSession)
@interface GEOLogMsgEventRideBookedSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventRideBookedSession)
@interface GEOLogMsgEventRideBookingSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventRideBookingSession)
@interface GEOLogMsgEventServiceMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventServiceMetadata)
@interface GEOLogMsgEventShowcaseSuppression : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventShowcaseSuppression)
@interface GEOLogMsgEventStateTiming : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventStateTiming)
@interface GEOLogMsgEventTableBookedSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTableBookedSession)
@interface GEOLogMsgEventTableBookingSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTableBookingSession)
@interface GEOLogMsgEventTelemetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTelemetric)
@interface GEOLogMsgEventThermalPressure : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventThermalPressure)
@interface GEOLogMsgEventThrottle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventThrottle)
@interface GEOLogMsgEventTileCacheAnalytic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTileCacheAnalytic)
@interface GEOLogMsgEventTileSetState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTileSetState)
@interface GEOLogMsgEventTimeToLeaveHypothesis : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTimeToLeaveHypothesis)
@interface GEOLogMsgEventTimeToLeaveInitialTravelTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTimeToLeaveInitialTravelTime)
@interface GEOLogMsgEventTransitAppLaunch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTransitAppLaunch)
@interface GEOLogMsgEventTripDepartureFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventTripDepartureFeedback)
@interface GEOLogMsgEventUserAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventUserAction)
@interface GEOLogMsgEventUserActionModuleInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventUserActionModuleInfo)
@interface GEOLogMsgEventVLFUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventVLFUsage)
@interface GEOLogMsgEventWifiConnectionQualityProbe : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgEventWifiConnectionQualityProbe)
@interface GEOLogMsgState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgState)
@interface GEOLogMsgStateARPPhotoSubmission : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateARPPhotoSubmission)
@interface GEOLogMsgStateARPRatingPhotoSubmission : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateARPRatingPhotoSubmission)
@interface GEOLogMsgStateARPRatingSubmission : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateARPRatingSubmission)
@interface GEOLogMsgStateAccount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateAccount)
@interface GEOLogMsgStateActionButtonDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateActionButtonDetails)
@interface GEOLogMsgStateApplicationIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateApplicationIdentifier)
@interface GEOLogMsgStateCarPlay : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateCarPlay)
@interface GEOLogMsgStateCuratedCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateCuratedCollection)
@interface GEOLogMsgStateDetailLookAroundLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateDetailLookAroundLog)
@interface GEOLogMsgStateDetailLookAroundLogRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateDetailLookAroundLogRecord)
@interface GEOLogMsgStateDeviceBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateDeviceBase)
@interface GEOLogMsgStateDeviceConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateDeviceConnection)
@interface GEOLogMsgStateDeviceIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateDeviceIdentifier)
@interface GEOLogMsgStateDeviceLocale : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateDeviceLocale)
@interface GEOLogMsgStateDeviceSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateDeviceSettings)
@interface GEOLogMsgStateDirectionsDetail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateDirectionsDetail)
@interface GEOLogMsgStateElementImpression : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateElementImpression)
@interface GEOLogMsgStateExperiments : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateExperiments)
@interface GEOLogMsgStateExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateExtension)
@interface GEOLogMsgStateFlexCardVersion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateFlexCardVersion)
@interface GEOLogMsgStateImpressionObject : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateImpressionObject)
@interface GEOLogMsgStateLookAroundView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateLookAroundView)
@interface GEOLogMsgStateMapLaunch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapLaunch)
@interface GEOLogMsgStateMapRestore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapRestore)
@interface GEOLogMsgStateMapSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapSettings)
@interface GEOLogMsgStateMapUI : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapUI)
@interface GEOLogMsgStateMapUIShown : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapUIShown)
@interface GEOLogMsgStateMapView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapView)
@interface GEOLogMsgStateMapViewLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapViewLocation)
@interface GEOLogMsgStateMapsFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapsFeatures)
@interface GEOLogMsgStateMapsPlaceIds : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapsPlaceIds)
@interface GEOLogMsgStateMapsServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapsServer)
@interface GEOLogMsgStateMapsUserSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMapsUserSettings)
@interface GEOLogMsgStateMarket : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMarket)
@interface GEOLogMsgStateMuninResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateMuninResource)
@interface GEOLogMsgStateNavigation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateNavigation)
@interface GEOLogMsgStateNearbyTransit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateNearbyTransit)
@interface GEOLogMsgStateOffline : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateOffline)
@interface GEOLogMsgStateOfflineDownload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateOfflineDownload)
@interface GEOLogMsgStatePairedDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStatePairedDevice)
@interface GEOLogMsgStatePlaceCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStatePlaceCard)
@interface GEOLogMsgStatePlaceCardRap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStatePlaceCardRap)
@interface GEOLogMsgStatePlaceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStatePlaceRequest)
@interface GEOLogMsgStatePlaceSummaryLayout : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStatePlaceSummaryLayout)
@interface GEOLogMsgStateRAP : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateRAP)
@interface GEOLogMsgStateRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateRoute)
@interface GEOLogMsgStateRoutingSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateRoutingSettings)
@interface GEOLogMsgStateRoutingWaypoints : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateRoutingWaypoints)
@interface GEOLogMsgStateSearchResults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateSearchResults)
@interface GEOLogMsgStateSuggestions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateSuggestions)
@interface GEOLogMsgStateSummaryLookAroundLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateSummaryLookAroundLog)
@interface GEOLogMsgStateTapEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateTapEvent)
@interface GEOLogMsgStateTileSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateTileSet)
@interface GEOLogMsgStateTransit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateTransit)
@interface GEOLogMsgStateTransitStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateTransitStep)
@interface GEOLogMsgStateUGCPhoto : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateUGCPhoto)
@interface GEOLogMsgStateUser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateUser)
@interface GEOLogMsgStateUserSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLogMsgStateUserSession)
@interface GEOLunarEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLunarEvent)
@interface GEOLunarEventCalculator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOLunarEventCalculator)
@interface GEOMAResourceCalculateFreeableSizeReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMAResourceCalculateFreeableSizeReply)
@interface GEOMAResourceCalculateFreeableSizeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMAResourceCalculateFreeableSizeRequest)
@interface GEOMAResourceFetchReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMAResourceFetchReply)
@interface GEOMAResourceFetchRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMAResourceFetchRequest)
@interface GEOMAResourcePurgeCacheToSizeReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMAResourcePurgeCacheToSizeReply)
@interface GEOMAResourcePurgeCacheToSizeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMAResourcePurgeCacheToSizeRequest)
@interface GEOMAResourceReportCorrupt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMAResourceReportCorrupt)
@interface GEOMIFAutocompleteBaseEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFAutocompleteBaseEntry)
@interface GEOMIFAutocompleteEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFAutocompleteEntry)
@interface GEOMIFAutocompleteEntryClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFAutocompleteEntryClient)
@interface GEOMIFAutocompleteEntryServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFAutocompleteEntryServer)
@interface GEOMIFAutocompleteRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFAutocompleteRequest)
@interface GEOMIFAutocompleteRequestParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFAutocompleteRequestParameters)
@interface GEOMIFAutocompleteResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFAutocompleteResponse)
@interface GEOMIFAutocompleteResultSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFAutocompleteResultSection)
@interface GEOMIFExperimentMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFExperimentMetadata)
@interface GEOMIFModelMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMIFModelMetadata)
@interface GEOManeuverData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOManeuverData)
@interface GEOMapAccess : NSObject {
	id _callbackQueue;
	id _restrictions;
	id _tileErrorHandler;
	id _useMapMatchingTilesetForRoads;
}
@end
STUBGEN_CLASS_IMPL(GEOMapAccess)
@interface GEOMapDataSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapDataSubscription)
@interface GEOMapDataSubscriptionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapDataSubscriptionManager)
@interface GEOMapDataSubscriptionState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapDataSubscriptionState)
@interface GEOMapFeatureAccess : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureAccess)
@interface GEOMapFeatureBuilding : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureBuilding)
@interface GEOMapFeatureBuildingSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureBuildingSection)
@interface GEOMapFeatureJunction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureJunction)
@interface GEOMapFeatureLine : NSObject {
	id _coordinateCount;
	id _coordinates3d;
	id _isFlipped;
	id _length;
	id _tempCoordinates2d;
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureLine)
@interface GEOMapFeatureMultiSegmentRoad : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureMultiSegmentRoad)
@interface GEOMapFeaturePath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeaturePath)
@interface GEOMapFeaturePathFinder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeaturePathFinder)
@interface GEOMapFeaturePathSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeaturePathSegment)
@interface GEOMapFeatureRayTracingTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureRayTracingTile)
@interface GEOMapFeatureRoad : NSObject {
	id _checkedJunctionA;
	id _checkedJunctionB;
	id _feature;
	id _junctionA;
	id _junctionB;
	id _roadKey;
	id _tile;
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureRoad)
@interface GEOMapFeatureRunningTrack : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureRunningTrack)
@interface GEOMapFeatureRunningTrackLane : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureRunningTrackLane)
@interface GEOMapFeatureTransitAccessPoint : NSObject {
	id _coordinate;
	id _feature;
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureTransitAccessPoint)
@interface GEOMapFeatureTransitHall : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureTransitHall)
@interface GEOMapFeatureTransitLink : NSObject {
	id _lineIndex;
	id _transitLink;
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureTransitLink)
@interface GEOMapFeatureTransitPoint : NSObject {
	id _boundingRadius;
	id _boundingRect;
	id _coordinate;
	id _feature;
	id _polygonPoints;
	id _polygonPointsCount;
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureTransitPoint)
@interface GEOMapFeatureTransitStation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureTransitStation)
@interface GEOMapFeatureTransitStop : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapFeatureTransitStop)
@interface GEOMapItemAdditionalPlaceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemAdditionalPlaceInfo)
@interface GEOMapItemAddressBookAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemAddressBookAttributes)
@interface GEOMapItemAssistant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemAssistant)
@interface GEOMapItemAttribution : NSObject {
	id _attributionURLs;
	id _info;
	id _poiID;
	id _yelpID;
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemAttribution)
@interface GEOMapItemBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemBuilder)
@interface GEOMapItemChildAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemChildAction)
@interface GEOMapItemChildActionSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemChildActionSearch)
@interface GEOMapItemChildItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemChildItem)
@interface GEOMapItemChildPlace : NSObject {
	id _childPlace;
	id _identifier;
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemChildPlace)
@interface GEOMapItemClientAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemClientAttributes)
@interface GEOMapItemContainedPlace : NSObject {
	id _children;
	id _containedPlace;
	id _parent;
	id _siblings;
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemContainedPlace)
@interface GEOMapItemCoreRoutineEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemCoreRoutineEvent)
@interface GEOMapItemCorrectedLocationAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemCorrectedLocationAttributes)
@interface GEOMapItemDetourInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemDetourInfo)
@interface GEOMapItemEncyclopedicAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemEncyclopedicAttribution)
@interface GEOMapItemHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemHandle)
@interface GEOMapItemIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemIdentifier)
@interface GEOMapItemInitialRequestData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemInitialRequestData)
@interface GEOMapItemMapsSyncAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemMapsSyncAttributes)
@interface GEOMapItemOpenState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemOpenState)
@interface GEOMapItemParentVenue : NSObject {
	id _businessID;
	id _featureType;
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemParentVenue)
@interface GEOMapItemPhotoOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemPhotoOptions)
@interface GEOMapItemPhotosAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemPhotosAttribution)
@interface GEOMapItemPlaceAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemPlaceAttribution)
@interface GEOMapItemReviewsAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemReviewsAttribution)
@interface GEOMapItemRoutineAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemRoutineAttributes)
@interface GEOMapItemStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemStorage)
@interface GEOMapItemStorageUserValues : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemStorageUserValues)
@interface GEOMapItemTip : NSObject {
	id _geoTip;
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemTip)
@interface GEOMapItemTransitLineResumeResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemTransitLineResumeResult)
@interface GEOMapItemURLExtras : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemURLExtras)
@interface GEOMapItemVenueContents : NSObject {
	id _items;
	id _title;
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemVenueContents)
@interface GEOMapItemVenueInfo : NSObject {
	id _contents;
	id _filters;
	id _parent;
	id _venueFeatureType;
	id _venueIdentifier;
}
@end
STUBGEN_CLASS_IMPL(GEOMapItemVenueInfo)
@interface GEOMapKitCount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapKitCount)
@interface GEOMapLaunchDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapLaunchDetails)
@interface GEOMapRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapRegion)
@interface GEOMapRegionE7 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapRegionE7)
@interface GEOMapRequest : NSObject {
	id _cancellationHandler;
	id _completionHandler;
	id _isFinished;
	id _requestManager;
}
@end
STUBGEN_CLASS_IMPL(GEOMapRequest)
@interface GEOMapRequestManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapRequestManager)
@interface GEOMapService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapService)
@interface GEOMapServiceTraits : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapServiceTraits)
@interface GEOMapSubscriptionAddReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionAddReply)
@interface GEOMapSubscriptionAddRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionAddRequest)
@interface GEOMapSubscriptionCancelDownloadRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionCancelDownloadRequest)
@interface GEOMapSubscriptionForceUpdateRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionForceUpdateRequest)
@interface GEOMapSubscriptionRemoveReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionRemoveReply)
@interface GEOMapSubscriptionRemoveRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionRemoveRequest)
@interface GEOMapSubscriptionSizeEstimationCancelRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionSizeEstimationCancelRequest)
@interface GEOMapSubscriptionSizeEstimationReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionSizeEstimationReply)
@interface GEOMapSubscriptionSizeEstimationRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionSizeEstimationRequest)
@interface GEOMapSubscriptionStartDownloadRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionStartDownloadRequest)
@interface GEOMapSubscriptionStateReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionStateReply)
@interface GEOMapSubscriptionStateRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionStateRequest)
@interface GEOMapSubscriptionStateStartObservingRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionStateStartObservingRequest)
@interface GEOMapSubscriptionStateStopObservingRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionStateStopObservingRequest)
@interface GEOMapSubscriptionsFetchReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionsFetchReply)
@interface GEOMapSubscriptionsFetchRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapSubscriptionsFetchRequest)
@interface GEOMapURLBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapURLBuilder)
@interface GEOMapURLParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapURLParser)
@interface GEOMapsAuthServiceHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsAuthServiceHelper)
@interface GEOMapsDestinationsWidget : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsDestinationsWidget)
@interface GEOMapsHomeResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsHomeResult)
@interface GEOMapsHomeSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsHomeSection)
@interface GEOMapsNearbyWidget : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsNearbyWidget)
@interface GEOMapsSearchHomeResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsSearchHomeResult)
@interface GEOMapsSearchHomeSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsSearchHomeSection)
@interface GEOMapsSearchResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsSearchResult)
@interface GEOMapsServerMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsServerMetadata)
@interface GEOMapsSuggestionsCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsSuggestionsCache)
@interface GEOMapsTransitWidget : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsTransitWidget)
@interface GEOMapsURLShortener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsURLShortener)
@interface GEOMapsURLShortenerReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsURLShortenerReply)
@interface GEOMapsURLShortenerRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMapsURLShortenerRequest)
@interface GEOMarcoLiteUsageState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMarcoLiteUsageState)
@interface GEOMatchedPathSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMatchedPathSegment)
@interface GEOMatchedToken : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMatchedToken)
@interface GEOMeasurementData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMeasurementData)
@interface GEOMediaLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMediaLink)
@interface GEOMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMessage)
@interface GEOMessageLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMessageLink)
@interface GEOMiniBrowseCategories : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMiniBrowseCategories)
@interface GEOMiniCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMiniCard)
@interface GEOMinimumVisibleElevationRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMinimumVisibleElevationRange)
@interface GEOMobileAssetResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMobileAssetResource)
@interface GEOMobileAssetResourceManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMobileAssetResourceManager)
@interface GEOModality : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOModality)
@interface GEOModelMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOModelMetadata)
@interface GEOModule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOModule)
@interface GEOModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOModuleConfiguration)
@interface GEOModuleLayoutEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOModuleLayoutEntry)
@interface GEOMotionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMotionContext)
@interface GEOMultiSectionFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMultiSectionFeature)
@interface GEOMultiTabsState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMultiTabsState)
@interface GEOMuninBucket : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMuninBucket)
@interface GEOMuninHEIFTextureRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMuninHEIFTextureRequester)
@interface GEOMuninMeshRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMuninMeshRequester)
@interface GEOMuninTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMuninTileRequester)
@interface GEOMuninVersion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMuninVersion)
@interface GEOMuninViewState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOMuninViewState)
@interface GEOMutableURLQueryItems : NSObject {
	id _items;
}
@end
STUBGEN_CLASS_IMPL(GEOMutableURLQueryItems)
@interface GEONameInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONameInfo)
@interface GEONameInfoList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONameInfoList)
@interface GEONamedFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONamedFeature)
@interface GEONavCameraState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavCameraState)
@interface GEONavRoutePreloadStrategy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavRoutePreloadStrategy)
@interface GEONavTrayGuidance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavTrayGuidance)
@interface GEONavVoiceGuidanceSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavVoiceGuidanceSettings)
@interface GEONavdAnalyticsManager : NSObject {
	id _analyticsReporter;
}
@end
STUBGEN_CLASS_IMPL(GEONavdAnalyticsManager)
@interface GEONavdClientInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavdClientInfo)
@interface GEONavdDefaults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavdDefaults)
@interface GEONavdManager : NSObject {
	id _openers;
	id _openersLock;
	id _proxy;
}
@end
STUBGEN_CLASS_IMPL(GEONavdManager)
@interface GEONavdPeer : NSObject {
	id _clientInfo;
	id _connection;
	id _entitlementCache;
	id _expectingUpdates;
}
@end
STUBGEN_CLASS_IMPL(GEONavdPeer)
@interface GEONavdPowerLogManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavdPowerLogManager)
@interface GEONavdServer : NSObject {
	id _getNavigationStateListener;
	id _monitorDestinationListener;
	id _navigationServer;
	id _pushNavigationStateListener;
}
@end
STUBGEN_CLASS_IMPL(GEONavdServer)
@interface GEONavdServerProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavdServerProxy)
@interface GEONavigabilityInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigabilityInfo)
@interface GEONavigationBicycleMapMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationBicycleMapMatcher)
@interface GEONavigationDrivingMapMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationDrivingMapMatcher)
@interface GEONavigationGuidanceState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationGuidanceState)
@interface GEONavigationListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationListener)
@interface GEONavigationListenerNoCellCoverageInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationListenerNoCellCoverageInfo)
@interface GEONavigationMapMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationMapMatcher)
@interface GEONavigationMatchInfo : NSObject {
	id courseDelta;
	id courseMatchScore;
	id courseWeight;
	id distanceFromNearestJunction;
	id distanceFromRoad;
	id distanceFromRoute;
	id distanceMatchScore;
	id distanceWeight;
	id maxCourseDelta;
	id maxDistance;
	id roadCourseDelta;
	id roadWidthOnRoute;
	id routeMatchScore;
}
@end
STUBGEN_CLASS_IMPL(GEONavigationMatchInfo)
@interface GEONavigationMatchResult : NSObject {
	id _detailedMatchInfo;
	id _locationUnreliable;
	id _rawLocation;
	id _roadMatch;
	id _routeMatch;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(GEONavigationMatchResult)
@interface GEONavigationProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationProxy)
@interface GEONavigationRouteSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationRouteSummary)
@interface GEONavigationRouteTransitSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationRouteTransitSummary)
@interface GEONavigationScheduledTransitLinkSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationScheduledTransitLinkSummary)
@interface GEONavigationTransitStopSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONavigationTransitStopSummary)
@interface GEONavigationWalkingMapMatcher : NSObject {
	id _numProgressionsOffRoute;
}
@end
STUBGEN_CLASS_IMPL(GEONavigationWalkingMapMatcher)
@interface GEONearbyTransitGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONearbyTransitGroup)
@interface GEONetEventAggregateStats : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetEventAggregateStats)
@interface GEONetEventDimensionalGrouping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetEventDimensionalGrouping)
@interface GEONetworkDataReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetworkDataReader)
@interface GEONetworkDefaults : NSObject {
	id _completionHandlers;
	id _networkDefaults;
	id _networkDefaultsIsolation;
	id _serverProxy;
}
@end
STUBGEN_CLASS_IMPL(GEONetworkDefaults)
@interface GEONetworkEventData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetworkEventData)
@interface GEONetworkEventDataRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetworkEventDataRecorder)
@interface GEONetworkEventFile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetworkEventFile)
@interface GEONetworkEventFileManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetworkEventFileManager)
@interface GEONetworkObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetworkObserver)
@interface GEONetworkServiceRequesterOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetworkServiceRequesterOperation)
@interface GEONetworkSessionTaskTransactionMetrics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONetworkSessionTaskTransactionMetrics)
@interface GEONoMatch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONoMatch)
@interface GEONonTiledAssets : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONonTiledAssets)
@interface GEONonTiledInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONonTiledInfo)
@interface GEONonTiledMaterial : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONonTiledMaterial)
@interface GEONonTiledMaterialMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONonTiledMaterialMap)
@interface GEONonTiledModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONonTiledModel)
@interface GEONotificationPreferenceManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONotificationPreferenceManager)
@interface GEONumberData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEONumberData)
@interface GEOObserverHashTable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOObserverHashTable)
@interface GEOOfflineMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOOfflineMetadata)
@interface GEOOriginalRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOOriginalRoute)
@interface GEOOriginalRouteLeg : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOOriginalRouteLeg)
@interface GEOOriginalWaypointRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOOriginalWaypointRoute)
@interface GEOOutOfMapsAlertsInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOOutOfMapsAlertsInfo)
@interface GEOPBCompanionSubscription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBCompanionSubscription)
@interface GEOPBOfflineRequestMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBOfflineRequestMetadata)
@interface GEOPBOfflineResponseMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBOfflineResponseMetadata)
@interface GEOPBTransitAccessPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitAccessPoint)
@interface GEOPBTransitArtwork : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitArtwork)
@interface GEOPBTransitHall : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitHall)
@interface GEOPBTransitIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitIcon)
@interface GEOPBTransitLine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitLine)
@interface GEOPBTransitLineDisplayHints : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitLineDisplayHints)
@interface GEOPBTransitPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitPaymentMethod)
@interface GEOPBTransitPaymentMethodSuggestion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitPaymentMethodSuggestion)
@interface GEOPBTransitPaymentMethodSuggestionDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitPaymentMethodSuggestionDetails)
@interface GEOPBTransitScheduleLookupParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitScheduleLookupParameters)
@interface GEOPBTransitShield : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitShield)
@interface GEOPBTransitStation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitStation)
@interface GEOPBTransitStop : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitStop)
@interface GEOPBTransitSystem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitSystem)
@interface GEOPBTransitTriggerRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitTriggerRegion)
@interface GEOPBTransitVehiclePosition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitVehiclePosition)
@interface GEOPBTransitZoomRangeString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPBTransitZoomRangeString)
@interface GEOPDABClientDatasetMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDABClientDatasetMetadata)
@interface GEOPDAmenities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAmenities)
@interface GEOPDAmenityValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAmenityValue)
@interface GEOPDAnalyticMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAnalyticMetadata)
@interface GEOPDAutocompleteEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntry)
@interface GEOPDAutocompleteEntryAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryAddress)
@interface GEOPDAutocompleteEntryBrandProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryBrandProfile)
@interface GEOPDAutocompleteEntryBusiness : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryBusiness)
@interface GEOPDAutocompleteEntryCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryCategory)
@interface GEOPDAutocompleteEntryClientResolved : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryClientResolved)
@interface GEOPDAutocompleteEntryCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryCollection)
@interface GEOPDAutocompleteEntryDirectionIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryDirectionIntent)
@interface GEOPDAutocompleteEntryHighlightLine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryHighlightLine)
@interface GEOPDAutocompleteEntryHighlightSpan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryHighlightSpan)
@interface GEOPDAutocompleteEntryOfflineArea : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryOfflineArea)
@interface GEOPDAutocompleteEntryPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryPublisher)
@interface GEOPDAutocompleteEntryQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteEntryQuery)
@interface GEOPDAutocompleteFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteFilter)
@interface GEOPDAutocompleteOriginationInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteOriginationInfo)
@interface GEOPDAutocompleteOriginationRoutePlanningParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteOriginationRoutePlanningParameters)
@interface GEOPDAutocompleteParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParameters)
@interface GEOPDAutocompleteParametersAddressOnly : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersAddressOnly)
@interface GEOPDAutocompleteParametersAllEntries : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersAllEntries)
@interface GEOPDAutocompleteParametersAllEntriesWithBrowse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersAllEntriesWithBrowse)
@interface GEOPDAutocompleteParametersBrandProfileSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersBrandProfileSearch)
@interface GEOPDAutocompleteParametersCollectionOnly : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersCollectionOnly)
@interface GEOPDAutocompleteParametersFullEntriesOnly : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersFullEntriesOnly)
@interface GEOPDAutocompleteParametersLocalitiesAndLandmarks : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersLocalitiesAndLandmarks)
@interface GEOPDAutocompleteParametersOfflineRegionSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersOfflineRegionSearch)
@interface GEOPDAutocompleteParametersPoiAddressOnly : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersPoiAddressOnly)
@interface GEOPDAutocompleteParametersSiriSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersSiriSearch)
@interface GEOPDAutocompleteParametersVenueSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteParametersVenueSearch)
@interface GEOPDAutocompleteSessionData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDAutocompleteSessionData)
@interface GEOPDBusinessClaim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDBusinessClaim)
@interface GEOPDButtonItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDButtonItem)
@interface GEOPDCameraFrame : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDCameraFrame)
@interface GEOPDCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDCategory)
@interface GEOPDCategoryInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDCategoryInformation)
@interface GEOPDClientMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDClientMetadata)
@interface GEOPDDatasetABStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDDatasetABStatus)
@interface GEOPDEmbedding : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDEmbedding)
@interface GEOPDEmbeddingModelMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDEmbeddingModelMetadata)
@interface GEOPDEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDEntity)
@interface GEOPDEvChargingPort : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDEvChargingPort)
@interface GEOPDFlyover : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDFlyover)
@interface GEOPDGeographicCoordinate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDGeographicCoordinate)
@interface GEOPDGroupData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDGroupData)
@interface GEOPDGroupParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDGroupParams)
@interface GEOPDHikeAssociatedInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDHikeAssociatedInfo)
@interface GEOPDHikeGeometry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDHikeGeometry)
@interface GEOPDHikeSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDHikeSummary)
@interface GEOPDHours : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDHours)
@interface GEOPDInlineRapEnablement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDInlineRapEnablement)
@interface GEOPDLabelLocalizations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDLabelLocalizations)
@interface GEOPDLocationInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDLocationInfo)
@interface GEOPDMapsIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDMapsIdentifier)
@interface GEOPDMapsResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDMapsResult)
@interface GEOPDMerchantInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDMerchantInformation)
@interface GEOPDMerchantLookupParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDMerchantLookupParameters)
@interface GEOPDMerchantLookupResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDMerchantLookupResult)
@interface GEOPDModule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDModule)
@interface GEOPDModuleLayoutEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDModuleLayoutEntry)
@interface GEOPDModuleOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDModuleOptions)
@interface GEOPDMuninViewState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDMuninViewState)
@interface GEOPDOrientedBoundingBox : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDOrientedBoundingBox)
@interface GEOPDOrientedPosition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDOrientedPosition)
@interface GEOPDOrientedTilePosition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDOrientedTilePosition)
@interface GEOPDParsecRankingFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDParsecRankingFeatures)
@interface GEOPDPhotoPosition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPhotoPosition)
@interface GEOPDPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlace)
@interface GEOPDPlaceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceRequest)
@interface GEOPDPlaceResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceResponse)
@interface GEOPDPlaceSummaryDynamicContextServerOverride : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryDynamicContextServerOverride)
@interface GEOPDPlaceSummaryFormat : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryFormat)
@interface GEOPDPlaceSummaryLayoutLine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutLine)
@interface GEOPDPlaceSummaryLayoutMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutMetadata)
@interface GEOPDPlaceSummaryLayoutTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutTemplate)
@interface GEOPDPlaceSummaryLayoutTemplateEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutTemplateEntry)
@interface GEOPDPlaceSummaryLayoutUnit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnit)
@interface GEOPDPlaceSummaryLayoutUnitAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitAddress)
@interface GEOPDPlaceSummaryLayoutUnitArpRatings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitArpRatings)
@interface GEOPDPlaceSummaryLayoutUnitCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitCategory)
@interface GEOPDPlaceSummaryLayoutUnitContainment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitContainment)
@interface GEOPDPlaceSummaryLayoutUnitCuratedGuides : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitCuratedGuides)
@interface GEOPDPlaceSummaryLayoutUnitDetourTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitDetourTime)
@interface GEOPDPlaceSummaryLayoutUnitDistance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitDistance)
@interface GEOPDPlaceSummaryLayoutUnitEVChargersNumber : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitEVChargersNumber)
@interface GEOPDPlaceSummaryLayoutUnitFactoid : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitFactoid)
@interface GEOPDPlaceSummaryLayoutUnitHighlightExtra : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHighlightExtra)
@interface GEOPDPlaceSummaryLayoutUnitHighlightMain : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHighlightMain)
@interface GEOPDPlaceSummaryLayoutUnitHikeRouteDuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHikeRouteDuration)
@interface GEOPDPlaceSummaryLayoutUnitHikeRouteFactoidElevationGainLoss : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHikeRouteFactoidElevationGainLoss)
@interface GEOPDPlaceSummaryLayoutUnitHikeRouteLength : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHikeRouteLength)
@interface GEOPDPlaceSummaryLayoutUnitHikeRouteType : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHikeRouteType)
@interface GEOPDPlaceSummaryLayoutUnitHikingDifficulty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHikingDifficulty)
@interface GEOPDPlaceSummaryLayoutUnitHikingTrailLength : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHikingTrailLength)
@interface GEOPDPlaceSummaryLayoutUnitHours : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitHours)
@interface GEOPDPlaceSummaryLayoutUnitInUserLibrary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitInUserLibrary)
@interface GEOPDPlaceSummaryLayoutUnitName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitName)
@interface GEOPDPlaceSummaryLayoutUnitNumPlacesInGuide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitNumPlacesInGuide)
@interface GEOPDPlaceSummaryLayoutUnitPhotoCarousel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitPhotoCarousel)
@interface GEOPDPlaceSummaryLayoutUnitPrice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitPrice)
@interface GEOPDPlaceSummaryLayoutUnitPublisherDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitPublisherDescription)
@interface GEOPDPlaceSummaryLayoutUnitPublisherNameForGuide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitPublisherNameForGuide)
@interface GEOPDPlaceSummaryLayoutUnitRatings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitRatings)
@interface GEOPDPlaceSummaryLayoutUnitRealTimeEVChargerAvailability : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitRealTimeEVChargerAvailability)
@interface GEOPDPlaceSummaryLayoutUnitRecent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitRecent)
@interface GEOPDPlaceSummaryLayoutUnitSecondaryName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitSecondaryName)
@interface GEOPDPlaceSummaryLayoutUnitServerOverride : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitServerOverride)
@interface GEOPDPlaceSummaryLayoutUnitString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitString)
@interface GEOPDPlaceSummaryLayoutUnitTransitShields : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitTransitShields)
@interface GEOPDPlaceSummaryLayoutUnitUGCUserSubmittedRecommendations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitUGCUserSubmittedRecommendations)
@interface GEOPDPlaceSummaryLayoutUnitUserGeneratedGuides : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitUserGeneratedGuides)
@interface GEOPDPlaceSummaryLayoutUnitUserLibUserNoteClientFix : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitUserLibUserNoteClientFix)
@interface GEOPDPlaceSummaryLayoutUnitUserNote : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitUserNote)
@interface GEOPDPlaceSummaryLayoutUnitVisitedPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryLayoutUnitVisitedPlace)
@interface GEOPDPlaceSummaryResultLayoutTemplatePair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlaceSummaryResultLayoutTemplatePair)
@interface GEOPDPlacecardLayoutConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlacecardLayoutConfiguration)
@interface GEOPDPlacesRequestResponseAnalyticsData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDPlacesRequestResponseAnalyticsData)
@interface GEOPDQuickLinkParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDQuickLinkParams)
@interface GEOPDRefinementSessionState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDRefinementSessionState)
@interface GEOPDResultDetourInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDResultDetourInfo)
@interface GEOPDResultRefinement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDResultRefinement)
@interface GEOPDResultRefinementMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDResultRefinementMetadata)
@interface GEOPDResultRefinementMetadataDefault : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDResultRefinementMetadataDefault)
@interface GEOPDResultRefinementMetadataSort : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDResultRefinementMetadataSort)
@interface GEOPDResultRefinementQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDResultRefinementQuery)
@interface GEOPDResultRefinementSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDResultRefinementSection)
@interface GEOPDSSessionUserActionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDSSessionUserActionMetadata)
@interface GEOPDShardedId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDShardedId)
@interface GEOPDStorefrontBundle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDStorefrontBundle)
@interface GEOPDStorefrontFace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDStorefrontFace)
@interface GEOPDStorefrontFeature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDStorefrontFeature)
@interface GEOPDStorefrontPresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDStorefrontPresentation)
@interface GEOPDStorefrontView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDStorefrontView)
@interface GEOPDURLData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDURLData)
@interface GEOPDViewportInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDViewportInfo)
@interface GEOPDVisualEvidenceItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPDVisualEvidenceItem)
@interface GEOPOIBusynessHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPOIBusynessHelper)
@interface GEOPOICategoryFilter : NSObject {
	id _categoriesToExclude;
	id _categoriesToInclude;
}
@end
STUBGEN_CLASS_IMPL(GEOPOICategoryFilter)
@interface GEOPOIClaim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPOIClaim)
@interface GEOPOIEvent : NSObject {
	id _categories;
	id _centerCoordinate;
	id _dateInterval;
	id _expectedAttendance;
	id _hours;
	id _identifier;
	id _invalidationData;
	id _localizedName;
	id _performers;
	id _relatedPOIIdentifiers;
	id _timeZone;
	id _updateRequired;
}
@end
STUBGEN_CLASS_IMPL(GEOPOIEvent)
@interface GEOPOIEventCategory : NSObject {
	id _category;
	id _localizedNames;
}
@end
STUBGEN_CLASS_IMPL(GEOPOIEventCategory)
@interface GEOPOIEventHours : NSObject {
	id _dateInterval;
	id _hours;
}
@end
STUBGEN_CLASS_IMPL(GEOPOIEventHours)
@interface GEOPOIEventPerformer : NSObject {
	id _iTunesIdentifier;
	id _iTunesURL;
	id _localizedName;
}
@end
STUBGEN_CLASS_IMPL(GEOPOIEventPerformer)
@interface GEOPathMapMatcherInstructions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPathMapMatcherInstructions)
@interface GEOPathMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPathMatcher)
@interface GEOPathMatcherInternalInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPathMatcherInternalInfo)
@interface GEOPathStretch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPathStretch)
@interface GEOPeer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPeer)
@interface GEOPerformanceEventLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPerformanceEventLogger)
@interface GEOPhoneNumberResolutionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPhoneNumberResolutionResult)
@interface GEOPhoneNumberResolutionResultSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPhoneNumberResolutionResultSet)
@interface GEOPhoneNumberResolver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPhoneNumberResolver)
@interface GEOPhoto : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPhoto)
@interface GEOPhotoInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPhotoInfo)
@interface GEOPhotoOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPhotoOptions)
@interface GEOPictureItem : NSObject {
	id _photo;
	id _pictureItemPhotoType;
	id _primaryText;
	id _secondaryText;
}
@end
STUBGEN_CLASS_IMPL(GEOPictureItem)
@interface GEOPictureItemContainer : NSObject {
	id _allowFullScreenPhoto;
	id _pictureItems;
}
@end
STUBGEN_CLASS_IMPL(GEOPictureItemContainer)
@interface GEOPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlace)
@interface GEOPlaceActionDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceActionDetails)
@interface GEOPlaceByIdentifiersReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceByIdentifiersReply)
@interface GEOPlaceByIdentifiersRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceByIdentifiersRequest)
@interface GEOPlaceByPhoneNumberReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceByPhoneNumberReply)
@interface GEOPlaceByPhoneNumberRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceByPhoneNumberRequest)
@interface GEOPlaceCachePlaceReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCachePlaceReply)
@interface GEOPlaceCachePlaceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCachePlaceRequest)
@interface GEOPlaceCalculateFreeableSpaceReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCalculateFreeableSpaceReply)
@interface GEOPlaceCalculateFreeableSpaceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCalculateFreeableSpaceRequest)
@interface GEOPlaceCancelRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCancelRequest)
@interface GEOPlaceCardModule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCardModule)
@interface GEOPlaceCardRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCardRequester)
@interface GEOPlaceClearCacheRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceClearCacheRequest)
@interface GEOPlaceCollection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCollection)
@interface GEOPlaceCollectionItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCollectionItem)
@interface GEOPlaceCollectionPullQuote : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceCollectionPullQuote)
@interface GEOPlaceDailyHours : NSObject {
	id _dayOfWeekRange;
	id _openIntervals;
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceDailyHours)
@interface GEOPlaceDailyNormalizedHours : NSObject {
	id _closingSoonThresholdSeconds;
	id _localTimeIntervals;
	id _openFromMidnight;
	id _openToMidnight;
	id _openingSoonThresholdSeconds;
	id _weekday;
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceDailyNormalizedHours)
@interface GEOPlaceDataAmendment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceDataAmendment)
@interface GEOPlaceDataRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceDataRequester)
@interface GEOPlaceDescriptorResolutionParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceDescriptorResolutionParameters)
@interface GEOPlaceDetailsModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceDetailsModuleConfiguration)
@interface GEOPlaceExternalAction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceExternalAction)
@interface GEOPlaceExternalActionLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceExternalActionLink)
@interface GEOPlaceExternalActionLinkAppClipParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceExternalActionLinkAppClipParams)
@interface GEOPlaceExternalActionLinkExtensionParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceExternalActionLinkExtensionParams)
@interface GEOPlaceExternalActionLinkQuickLinkParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceExternalActionLinkQuickLinkParams)
@interface GEOPlaceExternalActionProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceExternalActionProvider)
@interface GEOPlaceExternalActionWebLinkParams : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceExternalActionWebLinkParams)
@interface GEOPlaceFetchCacheReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceFetchCacheReply)
@interface GEOPlaceFetchCacheRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceFetchCacheRequest)
@interface GEOPlaceFetchURLCacheReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceFetchURLCacheReply)
@interface GEOPlaceFetchURLCacheRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceFetchURLCacheRequest)
@interface GEOPlaceFormattedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceFormattedString)
@interface GEOPlaceFreeSpaceReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceFreeSpaceReply)
@interface GEOPlaceFreeSpaceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceFreeSpaceRequest)
@interface GEOPlaceIdDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceIdDetails)
@interface GEOPlaceLineTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceLineTemplate)
@interface GEOPlacePhotoLookupResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlacePhotoLookupResult)
@interface GEOPlacePlaceRequestExtrasRegistered : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlacePlaceRequestExtrasRegistered)
@interface GEOPlaceQuestionnaire : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceQuestionnaire)
@interface GEOPlaceRegisterPlaceRequestExtras : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceRegisterPlaceRequestExtras)
@interface GEOPlaceReplyMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceReplyMessage)
@interface GEOPlaceRequestMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceRequestMessage)
@interface GEOPlaceResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceResult)
@interface GEOPlaceRibbonConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceRibbonConfiguration)
@interface GEOPlaceRibbonItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceRibbonItem)
@interface GEOPlaceSearchRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceSearchRequest)
@interface GEOPlaceSearchResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceSearchResponse)
@interface GEOPlaceTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlaceTemplate)
@interface GEOPlacecardLayoutConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlacecardLayoutConfiguration)
@interface GEOPlacecardLayoutData : NSObject {
	id _placecardLayoutConfiguration;
	id _placecardLayoutData;
}
@end
STUBGEN_CLASS_IMPL(GEOPlacecardLayoutData)
@interface GEOPlannedDestination : NSObject {
	id _arrivalDate;
	id _expirationDate;
	id _handle;
	id _transportType;
}
@end
STUBGEN_CLASS_IMPL(GEOPlannedDestination)
@interface GEOPlatform : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPlatform)
@interface GEOPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPoint)
@interface GEOPointUtility : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPointUtility)
@interface GEOPolyLocationShiftRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPolyLocationShiftRequest)
@interface GEOPolyLocationShiftResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPolyLocationShiftResponse)
@interface GEOPolygonSelectionSimpleTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPolygonSelectionSimpleTileRequester)
@interface GEOPolylineCoordinateArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPolylineCoordinateArray)
@interface GEOPolylineCoordinateIterator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPolylineCoordinateIterator)
@interface GEOPolylineCoordinateRangeArray : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPolylineCoordinateRangeArray)
@interface GEOPowerAssertion : NSObject {
	id _assertion;
	id _identifier;
	id _timeout;
	id _type;
}
@end
STUBGEN_CLASS_IMPL(GEOPowerAssertion)
@interface GEOPredictedCommuteDestination : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPredictedCommuteDestination)
@interface GEOPreferenceEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPreferenceEntity)
@interface GEOPrice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPrice)
@interface GEOPriceDescription : NSObject {
	id _geoPriceDescription;
}
@end
STUBGEN_CLASS_IMPL(GEOPriceDescription)
@interface GEOPrivacyManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPrivacyManager)
@interface GEOPrivacyMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPrivacyMetadata)
@interface GEOProactiveItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOProactiveItem)
@interface GEOProactiveWidgetItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOProactiveWidgetItem)
@interface GEOProbeCrumbs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOProbeCrumbs)
@interface GEOProtobufSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOProtobufSession)
@interface GEOProtobufSessionTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOProtobufSessionTask)
@interface GEOPublisher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisher)
@interface GEOPublisherAttributionManifest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherAttributionManifest)
@interface GEOPublisherAttributionManifestIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherAttributionManifestIndex)
@interface GEOPublisherAttributionSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherAttributionSource)
@interface GEOPublisherDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherDetails)
@interface GEOPublisherResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherResult)
@interface GEOPublisherSuggestionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherSuggestionResult)
@interface GEOPublisherViewResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherViewResult)
@interface GEOPublisherViewResultFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherViewResultFilter)
@interface GEOPublisherViewResultFilterAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherViewResultFilterAddress)
@interface GEOPublisherViewResultFilterKeyword : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOPublisherViewResultFilterKeyword)
@interface GEOQuickETARequest : NSObject {
	id _additionalTransportTypesRequested;
	id _arrivalDate;
	id _automobileOptions;
	id _currentLocation;
	id _cyclingOptions;
	id _departureDate;
	id _destinationWaypoint;
	id _includeDistance;
	id _requestingAppIdentifier;
	id _sourceWaypoint;
	id _transitOptions;
	id _transportType;
	id _walkingOptions;
}
@end
STUBGEN_CLASS_IMPL(GEOQuickETARequest)
@interface GEOQuickETARequester : NSObject {
	id _directionsETARequest;
	id _loggingFacility;
	id _request;
	id _simpleETARequest;
}
@end
STUBGEN_CLASS_IMPL(GEOQuickETARequester)
@interface GEOQuickETAResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOQuickETAResponse)
@interface GEOQuickLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOQuickLink)
@interface GEORPAccessPointCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPAccessPointCorrections)
@interface GEORPAddToMapFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPAddToMapFeedback)
@interface GEORPAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPAddress)
@interface GEORPAddressCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPAddressCorrections)
@interface GEORPAddressFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPAddressFeedback)
@interface GEORPAmenityCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPAmenityCorrections)
@interface GEORPAppAttestInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPAppAttestInfo)
@interface GEORPAuxiliaryControl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPAuxiliaryControl)
@interface GEORPButton : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPButton)
@interface GEORPCarPlayAuxiliaryControl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCarPlayAuxiliaryControl)
@interface GEORPCategoryCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCategoryCorrections)
@interface GEORPCategoryRating : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCategoryRating)
@interface GEORPClientCapabilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPClientCapabilities)
@interface GEORPContainmentCorrection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPContainmentCorrection)
@interface GEORPCorrectedCoordinate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCorrectedCoordinate)
@interface GEORPCorrectedField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCorrectedField)
@interface GEORPCorrectedFlag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCorrectedFlag)
@interface GEORPCorrectedLabel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCorrectedLabel)
@interface GEORPCorrectedSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCorrectedSearch)
@interface GEORPCorrectedString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCorrectedString)
@interface GEORPCuratedCollectionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCuratedCollectionContext)
@interface GEORPCuratedCollectionCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCuratedCollectionCorrections)
@interface GEORPCuratedCollectionFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCuratedCollectionFeedback)
@interface GEORPCurrentEnvironmentManifestURLs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPCurrentEnvironmentManifestURLs)
@interface GEORPDebugSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPDebugSettings)
@interface GEORPDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPDetails)
@interface GEORPDirectionsCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPDirectionsCorrections)
@interface GEORPDirectionsEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPDirectionsEvent)
@interface GEORPDirectionsFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPDirectionsFeedback)
@interface GEORPDirectionsFeedbackContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPDirectionsFeedbackContext)
@interface GEORPDirectionsProblem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPDirectionsProblem)
@interface GEORPDisplayDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPDisplayDetails)
@interface GEORPEditedAccessPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPEditedAccessPoint)
@interface GEORPEnrichmentImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPEnrichmentImage)
@interface GEORPFeatureHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeatureHandle)
@interface GEORPFeedbackAddressFields : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackAddressFields)
@interface GEORPFeedbackBooleanField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackBooleanField)
@interface GEORPFeedbackBusinessHours : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackBusinessHours)
@interface GEORPFeedbackClientImageInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackClientImageInfo)
@interface GEORPFeedbackCommonContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackCommonContext)
@interface GEORPFeedbackCommonCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackCommonCorrections)
@interface GEORPFeedbackComponent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackComponent)
@interface GEORPFeedbackComponentQueryParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackComponentQueryParameters)
@interface GEORPFeedbackComponentValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackComponentValue)
@interface GEORPFeedbackConversation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackConversation)
@interface GEORPFeedbackConversationMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackConversationMessage)
@interface GEORPFeedbackCoordinateField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackCoordinateField)
@interface GEORPFeedbackDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackDetails)
@interface GEORPFeedbackDoubleField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackDoubleField)
@interface GEORPFeedbackDynamicForm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackDynamicForm)
@interface GEORPFeedbackFieldAnnotations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackFieldAnnotations)
@interface GEORPFeedbackFieldOption : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackFieldOption)
@interface GEORPFeedbackFieldOptionAnnotations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackFieldOptionAnnotations)
@interface GEORPFeedbackFieldValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackFieldValue)
@interface GEORPFeedbackFloatField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackFloatField)
@interface GEORPFeedbackFormField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackFormField)
@interface GEORPFeedbackFormFieldAnnotations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackFormFieldAnnotations)
@interface GEORPFeedbackIdLookupParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackIdLookupParameters)
@interface GEORPFeedbackIdLookupResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackIdLookupResult)
@interface GEORPFeedbackImageIdMapEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackImageIdMapEntry)
@interface GEORPFeedbackImageUploadInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackImageUploadInfo)
@interface GEORPFeedbackImageUploadParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackImageUploadParameters)
@interface GEORPFeedbackImageUploadResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackImageUploadResult)
@interface GEORPFeedbackInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackInfo)
@interface GEORPFeedbackIntField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackIntField)
@interface GEORPFeedbackLayoutConfigParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackLayoutConfigParameters)
@interface GEORPFeedbackLayoutConfigResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackLayoutConfigResult)
@interface GEORPFeedbackLayoutFieldName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackLayoutFieldName)
@interface GEORPFeedbackLayoutFormConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackLayoutFormConfig)
@interface GEORPFeedbackLogEventDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackLogEventDetails)
@interface GEORPFeedbackLogEventParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackLogEventParameters)
@interface GEORPFeedbackLogEventResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackLogEventResult)
@interface GEORPFeedbackLongField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackLongField)
@interface GEORPFeedbackMultiSelectField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackMultiSelectField)
@interface GEORPFeedbackNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackNotification)
@interface GEORPFeedbackOverview : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackOverview)
@interface GEORPFeedbackPhotoMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackPhotoMetadata)
@interface GEORPFeedbackQueryParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackQueryParameters)
@interface GEORPFeedbackQueryResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackQueryResult)
@interface GEORPFeedbackRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackRequest)
@interface GEORPFeedbackRequestParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackRequestParameters)
@interface GEORPFeedbackResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackResponse)
@interface GEORPFeedbackResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackResult)
@interface GEORPFeedbackRouteStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackRouteStep)
@interface GEORPFeedbackSingleSelectField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackSingleSelectField)
@interface GEORPFeedbackSubmissionParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackSubmissionParameters)
@interface GEORPFeedbackSubmissionResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackSubmissionResult)
@interface GEORPFeedbackSurveyResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackSurveyResponse)
@interface GEORPFeedbackTdmFraudNotificationResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackTdmFraudNotificationResult)
@interface GEORPFeedbackTextField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackTextField)
@interface GEORPFeedbackTextListField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackTextListField)
@interface GEORPFeedbackTileFeatureInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackTileFeatureInfo)
@interface GEORPFeedbackTimestamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackTimestamp)
@interface GEORPFeedbackTransitLine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackTransitLine)
@interface GEORPFeedbackUIntField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackUIntField)
@interface GEORPFeedbackULongField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackULongField)
@interface GEORPFeedbackULongListField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackULongListField)
@interface GEORPFeedbackUserInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFeedbackUserInfo)
@interface GEORPFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPFilter)
@interface GEORPGroundViewCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPGroundViewCorrections)
@interface GEORPGroundViewFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPGroundViewFeedback)
@interface GEORPGroundViewFeedbackContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPGroundViewFeedbackContext)
@interface GEORPGroundViewImageResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPGroundViewImageResource)
@interface GEORPImageUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPImageUpdate)
@interface GEORPIncidentAnnotationDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPIncidentAnnotationDetails)
@interface GEORPIncidentFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPIncidentFeedback)
@interface GEORPIncidentField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPIncidentField)
@interface GEORPIncidentLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPIncidentLocation)
@interface GEORPIncidentUserPath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPIncidentUserPath)
@interface GEORPInstructionCorrection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPInstructionCorrection)
@interface GEORPLayoutField : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPLayoutField)
@interface GEORPLegacyProblemRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPLegacyProblemRequester)
@interface GEORPLocalityFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPLocalityFeedback)
@interface GEORPManifestURL : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPManifestURL)
@interface GEORPMapLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPMapLocation)
@interface GEORPMerchantLookupContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPMerchantLookupContext)
@interface GEORPMerchantLookupCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPMerchantLookupCorrections)
@interface GEORPMerchantLookupFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPMerchantLookupFeedback)
@interface GEORPNavigationSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPNavigationSettings)
@interface GEORPNewIncidentDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPNewIncidentDetails)
@interface GEORPNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPNotification)
@interface GEORPPersonalizedMaps : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPersonalizedMaps)
@interface GEORPPersonalizedMapsContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPersonalizedMapsContext)
@interface GEORPPhotoAttributionPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPhotoAttributionPreferences)
@interface GEORPPhotoAttributionPreferencesUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPhotoAttributionPreferencesUpdate)
@interface GEORPPhotoAttributionPreferencesUpdateResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPhotoAttributionPreferencesUpdateResult)
@interface GEORPPhotoMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPhotoMetadata)
@interface GEORPPhotoWithMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPhotoWithMetadata)
@interface GEORPPlaceContainmentCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPlaceContainmentCorrections)
@interface GEORPPlaceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPlaceInfo)
@interface GEORPPlaceProblem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPlaceProblem)
@interface GEORPPlaceRequestResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPlaceRequestResponse)
@interface GEORPPoiActivityFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiActivityFeedback)
@interface GEORPPoiCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiCorrections)
@interface GEORPPoiEnrichment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiEnrichment)
@interface GEORPPoiEnrichmentPlaceContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiEnrichmentPlaceContext)
@interface GEORPPoiEnrichmentQueryParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiEnrichmentQueryParameters)
@interface GEORPPoiEnrichmentUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiEnrichmentUpdate)
@interface GEORPPoiFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiFeedback)
@interface GEORPPoiImageFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiImageFeedback)
@interface GEORPPoiImageFeedbackContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiImageFeedbackContext)
@interface GEORPPoiImageFeedbackCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPoiImageFeedbackCorrections)
@interface GEORPPostedBy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPPostedBy)
@interface GEORPProblem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblem)
@interface GEORPProblemCollectionRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemCollectionRequest)
@interface GEORPProblemCollectionResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemCollectionResponse)
@interface GEORPProblemContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemContext)
@interface GEORPProblemCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemCorrections)
@interface GEORPProblemProvider : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemProvider)
@interface GEORPProblemRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemRequest)
@interface GEORPProblemResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemResponse)
@interface GEORPProblemStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemStatus)
@interface GEORPProblemStatusRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemStatusRequest)
@interface GEORPProblemStatusResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPProblemStatusResponse)
@interface GEORPRapInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRapInfo)
@interface GEORPRapNotification : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRapNotification)
@interface GEORPRapNotificationLogEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRapNotificationLogEvent)
@interface GEORPRapProfileInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRapProfileInfo)
@interface GEORPRapQueryParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRapQueryParameters)
@interface GEORPRapResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRapResponse)
@interface GEORPRapUserResponseFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRapUserResponseFeedback)
@interface GEORPRatingValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRatingValue)
@interface GEORPResolution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPResolution)
@interface GEORPRunningTrackFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPRunningTrackFeedback)
@interface GEORPScorecard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPScorecard)
@interface GEORPScorecardUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPScorecardUpdate)
@interface GEORPSearchCommonContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSearchCommonContext)
@interface GEORPSearchFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSearchFeedback)
@interface GEORPSearchFeedbackContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSearchFeedbackContext)
@interface GEORPSearchFeedbackCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSearchFeedbackCorrections)
@interface GEORPSiriContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSiriContext)
@interface GEORPSourceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSourceInfo)
@interface GEORPStreetFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPStreetFeedback)
@interface GEORPSuggestedRouteIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSuggestedRouteIndex)
@interface GEORPSuggestionEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSuggestionEntry)
@interface GEORPSuggestionList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPSuggestionList)
@interface GEORPTdmFraudNotificationParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTdmFraudNotificationParameters)
@interface GEORPTdmFraudRequestInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTdmFraudRequestInfo)
@interface GEORPTdmInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTdmInfo)
@interface GEORPTdmUserMapsStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTdmUserMapsStatus)
@interface GEORPThirdPartyPhotoSharingPreference : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPThirdPartyPhotoSharingPreference)
@interface GEORPThirdPartyPhotoSharingPreferenceUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPThirdPartyPhotoSharingPreferenceUpdate)
@interface GEORPThirdPartyPhotoSharingPreferenceUpdateResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPThirdPartyPhotoSharingPreferenceUpdateResult)
@interface GEORPTileFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTileFeedback)
@interface GEORPTimestamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTimestamp)
@interface GEORPTransitLineTileInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTransitLineTileInfo)
@interface GEORPTransitPoiCorrections : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTransitPoiCorrections)
@interface GEORPTransitPoiFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPTransitPoiFeedback)
@interface GEORPUpdatedLabel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPUpdatedLabel)
@interface GEORPUserCredentials : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPUserCredentials)
@interface GEORPUserFormDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPUserFormDetails)
@interface GEORPUserLocationDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPUserLocationDetails)
@interface GEORPUserPath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPUserPath)
@interface GEORPUserSearchInput : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPUserSearchInput)
@interface GEORPVisibleTileSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPVisibleTileSet)
@interface GEORPWatchAuxiliaryControl : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORPWatchAuxiliaryControl)
@interface GEORRRequestResponseEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORRRequestResponseEvent)
@interface GEORatingSummary : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORatingSummary)
@interface GEORawPathGeometry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORawPathGeometry)
@interface GEORawRouteGeometry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORawRouteGeometry)
@interface GEOReachability : NSObject {
	id _errorCount;
	id _networkReachable;
	id _symptomsAlternateAdviceToken;
}
@end
STUBGEN_CLASS_IMPL(GEOReachability)
@interface GEORecentLocationHistory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORecentLocationHistory)
@interface GEORecentLocations : NSObject {
	id _connection;
}
@end
STUBGEN_CLASS_IMPL(GEORecentLocations)
@interface GEORedactedDirectionsClientMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORedactedDirectionsClientMetadata)
@interface GEOReferenceTimeManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOReferenceTimeManager)
@interface GEORegionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORegionInfo)
@interface GEORegionStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORegionStore)
@interface GEORegionalResourceRegion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORegionalResourceRegion)
@interface GEORegionalResourceSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORegionalResourceSet)
@interface GEORegionalResourceTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORegionalResourceTile)
@interface GEORegionalResourceTileData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORegionalResourceTileData)
@interface GEORegionalResourceTileDecoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORegionalResourceTileDecoder)
@interface GEORegionalResourcesTileRequester : NSObject {
	id _loaders;
	id _loadersIsolater;
	id _signpostIDs;
	id _signpostIDsIsolater;
}
@end
STUBGEN_CLASS_IMPL(GEORegionalResourcesTileRequester)
@interface GEORelatedCollectionSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORelatedCollectionSection)
@interface GEORelatedEntitySection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORelatedEntitySection)
@interface GEORelatedPlaceList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORelatedPlaceList)
@interface GEORelatedPlaceModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORelatedPlaceModuleConfiguration)
@interface GEORelatedSearchSuggestion : NSObject {
	id _relatedSearchSuggestion;
}
@end
STUBGEN_CLASS_IMPL(GEORelatedSearchSuggestion)
@interface GEOReportedProgress : NSObject {
	id _cancellationHandler;
	id _internalProgress;
	id _isolater;
	id _progress;
}
@end
STUBGEN_CLASS_IMPL(GEOReportedProgress)
@interface GEORequestCountPowerLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCountPowerLogger)
@interface GEORequestCounter : NSObject {
	id _proxy;
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounter)
@interface GEORequestCounterCacheAddEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterCacheAddEntry)
@interface GEORequestCounterCacheGetResults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterCacheGetResults)
@interface GEORequestCounterCacheGetResultsReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterCacheGetResultsReply)
@interface GEORequestCounterCacheResults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterCacheResults)
@interface GEORequestCounterInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterInfo)
@interface GEORequestCounterLocalProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterLocalProxy)
@interface GEORequestCounterLogInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterLogInfo)
@interface GEORequestCounterPersistence : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterPersistence)
@interface GEORequestCounterProactiveTileDownloadInfo : NSObject {
	id _identifier;
	id _policies;
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterProactiveTileDownloadInfo)
@interface GEORequestCounterProactiveTileDownloadPolicyInfo : NSObject {
	id _bytesDownloaded;
	id _endTimestamp;
	id _failureCount;
	id _policy;
	id _startTimestamp;
	id _successCount;
	id _tilesConsidered;
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterProactiveTileDownloadPolicyInfo)
@interface GEORequestCounterRemoteProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterRemoteProxy)
@interface GEORequestCounterTicketBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestCounterTicketBase)
@interface GEORequestOption : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestOption)
@interface GEORequestResponseMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestResponseMetadata)
@interface GEORequestResponseMetadataRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestResponseMetadataRecorder)
@interface GEORequestResponsePersistedEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestResponsePersistedEvent)
@interface GEORequestResponsePersister : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestResponsePersister)
@interface GEORequestThrottler : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORequestThrottler)
@interface GEOResolvedItem : NSObject {
	id _resolvedItem;
}
@end
STUBGEN_CLASS_IMPL(GEOResolvedItem)
@interface GEOResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResource)
@interface GEOResourceFetchReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceFetchReply)
@interface GEOResourceFetchRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceFetchRequest)
@interface GEOResourceFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceFilter)
@interface GEOResourceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceInfo)
@interface GEOResourceLoadOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceLoadOperation)
@interface GEOResourceLoader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceLoader)
@interface GEOResourceManager : NSObject {
	id _configuration;
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManager)
@interface GEOResourceManifestActivateFilterRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestActivateFilterRequest)
@interface GEOResourceManifestConfiguration : NSObject {
	id _applicationIdentifier;
	id _applicationVersion;
	id _countryCode;
	id _dataDirectory;
	id _defaultScale;
	id _environment;
	id _hardwareIdentifier;
	id _os;
	id _osBuild;
	id _osVersion;
	id _requiresLegacyFormat;
	id _tileGroupIdentifier;
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestConfiguration)
@interface GEOResourceManifestDeactivateFilterRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestDeactivateFilterRequest)
@interface GEOResourceManifestDownload : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestDownload)
@interface GEOResourceManifestDownloadTask : NSObject {
	id _callback;
	id _callbackQueue;
	id _existingETag;
	id _finished;
	id _queue;
	id _started;
	id _task;
	id _transaction;
	id _url;
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestDownloadTask)
@interface GEOResourceManifestGetMaximumZoom : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestGetMaximumZoom)
@interface GEOResourceManifestGetMinimumZoom : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestGetMinimumZoom)
@interface GEOResourceManifestManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestManager)
@interface GEOResourceManifestServerLocalProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestServerLocalProxy)
@interface GEOResourceManifestServerRemoteProxy : NSObject {
	id _activeTileGroupChangedNotificationToken;
	id _authToken;
	id _authTokenLock;
	id _configuration;
	id _delegate;
	id _hasOpenConnection;
	id _isLoadingResources;
	id _isUpdatingManifest;
	id _serverQueue;
	id _xpcConnection;
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestServerRemoteProxy)
@interface GEOResourceManifestUpdateAssertion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestUpdateAssertion)
@interface GEOResourceManifestUpdateAssertionRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestUpdateAssertionRegistry)
@interface GEOResourceManifestUpdateAssertionXPCCheckinRequest : NSObject {
	id _reason;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestUpdateAssertionXPCCheckinRequest)
@interface GEOResourceManifestZoom : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceManifestZoom)
@interface GEOResourceReportCorrupt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceReportCorrupt)
@interface GEOResourceRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResourceRequester)
@interface GEOResources : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResources)
@interface GEORestaurantFeaturesLink : NSObject {
	id _attributionMap;
	id _restaurantReservationLink;
}
@end
STUBGEN_CLASS_IMPL(GEORestaurantFeaturesLink)
@interface GEORestrictedZoneId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORestrictedZoneId)
@interface GEORestrictionDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORestrictionDetails)
@interface GEORestrictionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORestrictionInfo)
@interface GEORestrictionZoneInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORestrictionZoneInfo)
@interface GEOResultRefinement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinement)
@interface GEOResultRefinementBar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementBar)
@interface GEOResultRefinementGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementGroup)
@interface GEOResultRefinementMultiSelect : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementMultiSelect)
@interface GEOResultRefinementMultiSelectElement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementMultiSelectElement)
@interface GEOResultRefinementOpenOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementOpenOptions)
@interface GEOResultRefinementSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementSection)
@interface GEOResultRefinementSort : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementSort)
@interface GEOResultRefinementSortElement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementSortElement)
@interface GEOResultRefinementTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementTime)
@interface GEOResultRefinementToggle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementToggle)
@interface GEOResultRefinementView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultRefinementView)
@interface GEOResultTypeAutocompleteFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultTypeAutocompleteFilter)
@interface GEOResultTypeSearchFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResultTypeSearchFilter)
@interface GEOResumeRouteHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOResumeRouteHandle)
@interface GEORetainedSearchMetadata : NSObject {
	id _retainedSearchMetadata;
}
@end
STUBGEN_CLASS_IMPL(GEORetainedSearchMetadata)
@interface GEORevealedPlaceCardModule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModule)
@interface GEORevealedPlaceCardModuleButton : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModuleButton)
@interface GEORevealedPlaceCardModuleTypeActionBar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModuleTypeActionBar)
@interface GEORevealedPlaceCardModuleTypeHours : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModuleTypeHours)
@interface GEORevealedPlaceCardModuleTypeInfos : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModuleTypeInfos)
@interface GEORevealedPlaceCardModuleTypePhotos : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModuleTypePhotos)
@interface GEORevealedPlaceCardModuleTypeShowcase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModuleTypeShowcase)
@interface GEORevealedPlaceCardModuleTypeTitle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModuleTypeTitle)
@interface GEORevealedPlaceCardModuleTypeUnifiedActionRow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORevealedPlaceCardModuleTypeUnifiedActionRow)
@interface GEORideBookingIntentResponseFailure : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORideBookingIntentResponseFailure)
@interface GEORoadAccessPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoadAccessPoint)
@interface GEORoadComplexity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoadComplexity)
@interface GEORoadDescription : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoadDescription)
@interface GEORoadEdge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoadEdge)
@interface GEORoadMatch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoadMatch)
@interface GEORoadMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoadMatcher)
@interface GEORoadSelectionSimpleTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoadSelectionSimpleTileRequester)
@interface GEORoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoute)
@interface GEORouteAnnotation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteAnnotation)
@interface GEORouteAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteAttributes)
@interface GEORouteBuilderBase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteBuilderBase)
@interface GEORouteBuilder_ConvertToNavigableRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteBuilder_ConvertToNavigableRoute)
@interface GEORouteBuilder_GeometryRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteBuilder_GeometryRoute)
@interface GEORouteBuilder_PersistentData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteBuilder_PersistentData)
@interface GEORouteBuilder_PlaceDataCuratedHike : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteBuilder_PlaceDataCuratedHike)
@interface GEORouteBuilder_UserCreated : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteBuilder_UserCreated)
@interface GEORouteDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteDetails)
@interface GEORouteDisplayHints : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteDisplayHints)
@interface GEORouteHypothesis : NSObject {
	id _aggressiveDepartureDate;
	id _aggressiveTravelTime;
	id _conservativeDepartureDate;
	id _conservativeTravelTime;
	id _currentTrafficDensity;
	id _error;
	id _estimatedTravelTime;
	id _generationDate;
	id _historicTrafficDensity;
	id _lastLocation;
	id _routeName;
	id _suggestedDepartureDate;
	id _supportsLiveTraffic;
	id _trafficDensityDescription;
	id _transportType;
	id _travelState;
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesis)
@interface GEORouteHypothesisCache : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesisCache)
@interface GEORouteHypothesisKey : NSObject {
	id _request;
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesisKey)
@interface GEORouteHypothesisMonitor : NSObject {
	id _analyticsStore;
	id _arrivalDate;
	id _arrivalMapRegion;
	id _clientInfo;
	id _commonOptions;
	id _destination;
	id _etaUpdaterDispatchGroup;
	id _feedback;
	id _handler;
	id _hasArrived;
	id _hypothesis;
	id _isTraveling;
	id _lastLocation;
	id _lastMatchedLocation;
	id _liveETARoute;
	id _liveETAUpdater;
	id _needReroute;
	id _originLocation;
	id _requestIsolater;
	id _rerouteEntries;
	id _route;
	id _routeAttributes;
	id _routeMatch;
	id _source;
	id _traceName;
	id _traits;
	id _transportType;
	id _travelScore;
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesisMonitor)
@interface GEORouteHypothesisRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesisRequest)
@interface GEORouteHypothesisResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesisResponse)
@interface GEORouteHypothesisTravelSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesisTravelSection)
@interface GEORouteHypothesisValue : NSObject {
	id _arrivalDate;
	id _currentHypothesis;
	id _destination;
	id _expirationDate;
	id _monitor;
	id _origin;
	id _prediction;
	id _routeAttributes;
	id _rowId;
	id _traits;
	id _transportType;
	id _updatedTimeStamp;
	id _valueRefreshTimeStamp;
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesisValue)
@interface GEORouteHypothesizer : NSObject {
	id _currentError;
	id _currentHypothesis;
	id _delayDispatchTimer;
	id _isolater;
	id _plannedDestination;
	id _state;
	id _unableToFindRouteForOriginalTransportType;
	id _updateHandler;
	id _uuid;
	id _wakeForDelay;
}
@end
STUBGEN_CLASS_IMPL(GEORouteHypothesizer)
@interface GEORouteIncident : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteIncident)
@interface GEORouteInitializerData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteInitializerData)
@interface GEORouteLegRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteLegRange)
@interface GEORouteLineStyleInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteLineStyleInfo)
@interface GEORouteMatch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteMatch)
@interface GEORouteMatcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteMatcher)
@interface GEORouteName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteName)
@interface GEORoutePlanningInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoutePlanningInfo)
@interface GEORoutePreloader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoutePreloader)
@interface GEORoutePreloaderStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoutePreloaderStatistics)
@interface GEORouteRestrictionZoneID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteRestrictionZoneID)
@interface GEORouteRestrictionZoneInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteRestrictionZoneInfo)
@interface GEORouteTrafficBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteTrafficBuilder)
@interface GEORouteTrafficDetail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORouteTrafficDetail)
@interface GEORoutingFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoutingFeatures)
@interface GEORoutingFeaturesInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoutingFeaturesInfo)
@interface GEORoutingSettingsCyclingPrefs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoutingSettingsCyclingPrefs)
@interface GEORoutingSettingsDrivingPrefs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoutingSettingsDrivingPrefs)
@interface GEORoutingSettingsVirtualGarageSetttings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEORoutingSettingsVirtualGarageSetttings)
@interface GEOS2MapTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOS2MapTileRequester)
@interface GEOSFSymbol : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSFSymbol)
@interface GEOSPRMetroAvailabilityFetcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSPRMetroAvailabilityFetcher)
@interface GEOSQLiteDB : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSQLiteDB)
@interface GEOScopedBrandInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOScopedBrandInfo)
@interface GEOScoreCategory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOScoreCategory)
@interface GEOScreenDimension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOScreenDimension)
@interface GEOSearchAttribution : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchAttribution)
@interface GEOSearchAttributionManifestManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchAttributionManifestManager)
@interface GEOSearchAttributionManifestVersionMigrator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchAttributionManifestVersionMigrator)
@interface GEOSearchAutoRedoThreshold : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchAutoRedoThreshold)
@interface GEOSearchCategory : NSObject {
	id _autocompleteEntry;
	id _browseCategory;
	id _subcategories;
}
@end
STUBGEN_CLASS_IMPL(GEOSearchCategory)
@interface GEOSearchCategoryStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchCategoryStorage)
@interface GEOSearchFoundationFeedbackListener : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchFoundationFeedbackListener)
@interface GEOSearchImplicitFilterInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchImplicitFilterInfo)
@interface GEOSearchRedoButtonThreshold : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchRedoButtonThreshold)
@interface GEOSearchRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchRequest)
@interface GEOSearchResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchResult)
@interface GEOSearchResultPlacePhotos : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchResultPlacePhotos)
@interface GEOSearchResultSection : NSObject {
	id _cellType;
	id _headerDisplayName;
	id _styleAttributes;
	id _subHeaderDisplayName;
}
@end
STUBGEN_CLASS_IMPL(GEOSearchResultSection)
@interface GEOSearchSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchSection)
@interface GEOSearchSectionGuide : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchSectionGuide)
@interface GEOSearchSectionList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchSectionList)
@interface GEOSearchSectionPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchSectionPlace)
@interface GEOSearchSessionData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchSessionData)
@interface GEOSearchSubstring : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSearchSubstring)
@interface GEOSegmentNameInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSegmentNameInfo)
@interface GEOSentinelTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSentinelTile)
@interface GEOServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOServer)
@interface GEOServerConditionEvaluator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOServerConditionEvaluator)
@interface GEOServerFormatStyleParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOServerFormatStyleParser)
@interface GEOServerResultScoreMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOServerResultScoreMetadata)
@interface GEOServiceRequestDefaultConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOServiceRequestDefaultConfig)
@interface GEOServiceRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOServiceRequester)
@interface GEOServicesState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOServicesState)
@interface GEOSessionUserActionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSessionUserActionMetadata)
@interface GEOSharedNavChargingStationInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSharedNavChargingStationInfo)
@interface GEOSharedNavETAInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSharedNavETAInfo)
@interface GEOSharedNavLocationInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSharedNavLocationInfo)
@interface GEOSharedNavRouteInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSharedNavRouteInfo)
@interface GEOSharedNavSenderInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSharedNavSenderInfo)
@interface GEOSharedNavState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSharedNavState)
@interface GEOSharedNavWaypointInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSharedNavWaypointInfo)
@interface GEOSignGuidance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSignGuidance)
@interface GEOSignGuidanceFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSignGuidanceFeedback)
@interface GEOSignedResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSignedResource)
@interface GEOSignificantLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSignificantLocation)
@interface GEOSimpleTileRequester : NSObject {
	id _activity;
	id _balancer;
	id _cancelled;
	id _dataSession;
	id _didCallDelegate;
	id _didStart;
	id _errors;
	id _hasRemainingTileKeys;
	id _qos;
	id _running;
	id _signpostIDs;
	id _tileLoaderCreateTimes;
}
@end
STUBGEN_CLASS_IMPL(GEOSimpleTileRequester)
@interface GEOSiriSyncHandlerHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSiriSyncHandlerHelper)
@interface GEOSlippyTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSlippyTile)
@interface GEOSnapScorePoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSnapScorePoint)
@interface GEOSnapScoreSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSnapScoreSegment)
@interface GEOSnappedRouteEdge : NSObject {
	id _clippedBack;
	id _clippedFront;
	id _localBounds;
	id _mapEdge;
	id _mapEdgeOffset;
	id _routeOffsets;
}
@end
STUBGEN_CLASS_IMPL(GEOSnappedRouteEdge)
@interface GEOSnappedRoutePath : NSObject {
	id _edgeSearchRequest;
	id _edges;
	id _hasCompletedMapMatching;
	id _mapMatchingSection;
	id _observers;
	id _route;
	id _routeEndIndex;
	id _routeStartIndex;
	id _section;
	id _unsnappedPointCount;
	id _unsnappedPoints;
}
@end
STUBGEN_CLASS_IMPL(GEOSnappedRoutePath)
@interface GEOSolarEclipticCelestialBodyData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSolarEclipticCelestialBodyData)
@interface GEOSolarEventCalculator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSolarEventCalculator)
@interface GEOSortPriorityMapping : NSObject {
	id _entries;
}
@end
STUBGEN_CLASS_IMPL(GEOSortPriorityMapping)
@interface GEOSortPriorityMappingEntry : NSObject {
	id _priority;
	id _resultSubtype;
	id _resultType;
}
@end
STUBGEN_CLASS_IMPL(GEOSortPriorityMappingEntry)
@interface GEOSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSource)
@interface GEOSpatialEventLookupParameters : NSObject {
	id _categories;
	id _coordinate;
	id _dateInterval;
	id _maxResultCount;
	id _radius;
}
@end
STUBGEN_CLASS_IMPL(GEOSpatialEventLookupParameters)
@interface GEOSpatialEventLookupResult : NSObject {
	id _parametersToEventsMap;
}
@end
STUBGEN_CLASS_IMPL(GEOSpatialEventLookupResult)
@interface GEOSpatialLookupParameters : NSObject {
	id _categories;
	id _coordinate;
	id _radius;
}
@end
STUBGEN_CLASS_IMPL(GEOSpatialLookupParameters)
@interface GEOSpatialPlaceLookupParameters : NSObject {
	id _categories;
	id _coordinate;
	id _mapRegion;
	id _maxResultCount;
	id _poiCategoryFilter;
	id _radius;
}
@end
STUBGEN_CLASS_IMPL(GEOSpatialPlaceLookupParameters)
@interface GEOSpatialPlaceLookupResult : NSObject {
	id _parametersToMapItemsMap;
	id _parametersToResultItemMap;
}
@end
STUBGEN_CLASS_IMPL(GEOSpatialPlaceLookupResult)
@interface GEOSpatialPlaceLookupResultItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSpatialPlaceLookupResultItem)
@interface GEOSpeedInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSpeedInfo)
@interface GEOSpokenGuidance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSpokenGuidance)
@interface GEOSpokenGuidanceFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSpokenGuidanceFeedback)
@interface GEOSpotlightSearchPunchIn : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSpotlightSearchPunchIn)
@interface GEOStaleResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStaleResource)
@interface GEOStateTransitionFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStateTransitionFeedback)
@interface GEOStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStep)
@interface GEOStepFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStepFeedback)
@interface GEOStepGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStepGroup)
@interface GEOStopAddedDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStopAddedDetails)
@interface GEOStopStepEVInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStopStepEVInfo)
@interface GEOStopWaypoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStopWaypoint)
@interface GEOStorageCameraView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStorageCameraView)
@interface GEOStorageCompletion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStorageCompletion)
@interface GEOStorageResumeRouteHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStorageResumeRouteHandle)
@interface GEOStorageRouteRequestStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStorageRouteRequestStorage)
@interface GEOStorefrontBundleId : NSObject {
	id _date;
	id _identifier;
}
@end
STUBGEN_CLASS_IMPL(GEOStorefrontBundleId)
@interface GEOStorefrontCamera : NSObject {
	id _cameraNumber;
	id _imageSize;
	id _lensType;
	id _position;
	id _projection;
	id _textureIds;
}
@end
STUBGEN_CLASS_IMPL(GEOStorefrontCamera)
@interface GEOStorefrontImagery : NSObject {
	id _bucketId;
	id _buildId;
	id _cameras;
	id _dataFormatVersion;
	id _groundAltitude;
	id _identifier;
	id _position;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(GEOStorefrontImagery)
@interface GEOStorefrontInfo : NSObject {
	id _bundleIds;
}
@end
STUBGEN_CLASS_IMPL(GEOStorefrontInfo)
@interface GEOStorefrontPresentationInfo : NSObject {
	id _closeUpView;
	id _overlayImageURL;
	id _standOffView;
}
@end
STUBGEN_CLASS_IMPL(GEOStorefrontPresentationInfo)
@interface GEOStorefrontView : NSObject {
	id _identifier;
	id _imageryInfo;
	id _lookAt;
}
@end
STUBGEN_CLASS_IMPL(GEOStorefrontView)
@interface GEOStrictRegionAutocompleteFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStrictRegionAutocompleteFilter)
@interface GEOStrictRegionSearchFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStrictRegionSearchFilter)
@interface GEOStructuredAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStructuredAddress)
@interface GEOStyleAttribute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStyleAttribute)
@interface GEOStyleAttributes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOStyleAttributes)
@interface GEOSubPremise : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSubPremise)
@interface GEOSubactionMetaData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSubactionMetaData)
@interface GEOSuggestionItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSuggestionItem)
@interface GEOSuggestionsUsageLogMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOSuggestionsUsageLogMessage)
@interface GEOTFTrafficSnapshot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTFTrafficSnapshot)
@interface GEOTargetLayout : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTargetLayout)
@interface GEOTaskQueue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTaskQueue)
@interface GEOTelemetricEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTelemetricEntity)
@interface GEOTerritoryRegulatoryInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTerritoryRegulatoryInfo)
@interface GEOTextItem : NSObject {
	id _primaryText;
}
@end
STUBGEN_CLASS_IMPL(GEOTextItem)
@interface GEOTextItemContainer : NSObject {
	id _displayConfig;
	id _textItems;
}
@end
STUBGEN_CLASS_IMPL(GEOTextItemContainer)
@interface GEOTextItemDisplayConfig : NSObject {
	id _maxItemsPerRow;
	id _maxRowCount;
}
@end
STUBGEN_CLASS_IMPL(GEOTextItemDisplayConfig)
@interface GEOTextLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTextLink)
@interface GEOThirdPartyLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOThirdPartyLink)
@interface GEOThrottlerIsSafeReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOThrottlerIsSafeReply)
@interface GEOThrottlerIsSafeRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOThrottlerIsSafeRequest)
@interface GEOThrottlerRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOThrottlerRequester)
@interface GEOTileCache : NSObject {
	id _memoryNotificationEventSource;
	id _reserved;
}
@end
STUBGEN_CLASS_IMPL(GEOTileCache)
@interface GEOTileCoordinate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileCoordinate)
@interface GEOTileDB : NSObject {
	id _countryConfiguration;
	id _db;
	id _devicePostureCountry;
	id _devicePostureLocale;
	id _devicePostureRegion;
	id _editionsMap;
	id _expirationRecords;
	id _expirationRecordsCount;
	id _infrequentlyChangingMetadataIsolater;
	id _manifestManager;
	id _maxDatabaseSize;
	id _preloading;
	id _tileDataSize;
	id _tileDataSizeIsValid;
	id _writeQueue;
}
@end
STUBGEN_CLASS_IMPL(GEOTileDB)
@interface GEOTileDBSubscriptionMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileDBSubscriptionMetadata)
@interface GEOTileData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileData)
@interface GEOTileEditionUpdate : NSObject {
	id _entries;
	id _flushEverything;
	id _invalidateEverything;
}
@end
STUBGEN_CLASS_IMPL(GEOTileEditionUpdate)
@interface GEOTileEnumeration : NSObject {
	id _age;
	id _current;
	id _data;
	id _eTag;
	id _key;
	id _originalLoadReason;
}
@end
STUBGEN_CLASS_IMPL(GEOTileEnumeration)
@interface GEOTileGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileGroup)
@interface GEOTileKeyList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileKeyList)
@interface GEOTileKeyMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileKeyMap)
@interface GEOTileLoader : NSObject {
	id _coalesceTimerEnabled;
	id _config;
	id _internal;
	id _internalDelegate;
	id _internalDelegateQ;
	id _isolater;
	id _loadQ;
	id _openers;
	id _openersIsolater;
	id _proxy;
	id _rollingBatchId;
	id _stateCaptureHandle;
	id _tileDecoders;
	id _tileDecodersIsolater;
}
@end
STUBGEN_CLASS_IMPL(GEOTileLoader)
@interface GEOTileLoaderConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileLoaderConfiguration)
@interface GEOTilePool : NSObject {
	id _memoryNotificationEventSource;
}
@end
STUBGEN_CLASS_IMPL(GEOTilePool)
@interface GEOTileRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileRequest)
@interface GEOTileRequester : NSObject {
	id _context;
	id _delegate;
	id _delegateQueue;
	id _deviceCountry;
	id _deviceRegion;
	id _thread;
	id _tileRequest;
}
@end
STUBGEN_CLASS_IMPL(GEOTileRequester)
@interface GEOTileServerLocalProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileServerLocalProxy)
@interface GEOTileServerProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileServerProxy)
@interface GEOTileServerRemoteProxy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileServerRemoteProxy)
@interface GEOTileSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileSet)
@interface GEOTileSetInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileSetInfo)
@interface GEOTileSetStateUsageLogMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileSetStateUsageLogMessage)
@interface GEOTileSetUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTileSetUsage)
@interface GEOTimeCheckpoints : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTimeCheckpoints)
@interface GEOTimeGap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTimeGap)
@interface GEOTimeToLeaveHypothesisLogMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTimeToLeaveHypothesisLogMessage)
@interface GEOTimeToLeaveInitialTravelTimeLogMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTimeToLeaveInitialTravelTimeLogMessage)
@interface GEOTimeToLeaveMapLaunch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTimeToLeaveMapLaunch)
@interface GEOTimestampData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTimestampData)
@interface GEOTimezoneInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTimezoneInfo)
@interface GEOToolRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOToolRequester)
@interface GEOTooltip : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTooltip)
@interface GEOTouristInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTouristInfo)
@interface GEOTrafficAndETAResult : NSObject {
	id _aggressiveTravelTime;
	id _conservativeTravelTime;
	id _isSuccess;
	id _longTrafficString;
	id _seconds;
	id _shortTrafficString;
	id _spokenRouteName;
	id _writtenRouteName;
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficAndETAResult)
@interface GEOTrafficBannerText : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficBannerText)
@interface GEOTrafficBannerTextButton : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficBannerTextButton)
@interface GEOTrafficCamera : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficCamera)
@interface GEOTrafficCameraInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficCameraInfo)
@interface GEOTrafficCameraInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficCameraInformation)
@interface GEOTrafficColorAndOffset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficColorAndOffset)
@interface GEOTrafficColorInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficColorInfo)
@interface GEOTrafficControlDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficControlDeviceInfo)
@interface GEOTrafficIncident : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficIncident)
@interface GEOTrafficRerouteFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficRerouteFeedback)
@interface GEOTrafficSignal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrafficSignal)
@interface GEOTrail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrail)
@interface GEOTrailHead : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrailHead)
@interface GEOTrailingEntityActionDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTrailingEntityActionDetails)
@interface GEOTraitsPhotoSize : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTraitsPhotoSize)
@interface GEOTraitsTransitScheduleFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTraitsTransitScheduleFilter)
@interface GEOTraitsTransitScheduleModeFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTraitsTransitScheduleModeFilter)
@interface GEOTraitsTransitScheduleTimeRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTraitsTransitScheduleTimeRange)
@interface GEOTransitAdvisory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitAdvisory)
@interface GEOTransitArrivalInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitArrivalInfo)
@interface GEOTransitBanner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitBanner)
@interface GEOTransitBaseFare : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitBaseFare)
@interface GEOTransitBoardingInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitBoardingInfo)
@interface GEOTransitBoardingInfoEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitBoardingInfoEntry)
@interface GEOTransitClusterArtworkItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitClusterArtworkItem)
@interface GEOTransitClusterArtworkSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitClusterArtworkSet)
@interface GEOTransitDecoderData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitDecoderData)
@interface GEOTransitDepartureEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitDepartureEntry)
@interface GEOTransitDepartureSequenceUsage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitDepartureSequenceUsage)
@interface GEOTransitEngineDebugData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitEngineDebugData)
@interface GEOTransitEnterExitInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitEnterExitInfo)
@interface GEOTransitEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitEntry)
@interface GEOTransitExitPlanInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitExitPlanInfo)
@interface GEOTransitIncidentItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitIncidentItem)
@interface GEOTransitLabel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitLabel)
@interface GEOTransitLeg : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitLeg)
@interface GEOTransitLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitLink)
@interface GEOTransitListInstruction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitListInstruction)
@interface GEOTransitListTimeInstruction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitListTimeInstruction)
@interface GEOTransitOccupancyInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitOccupancyInfo)
@interface GEOTransitOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitOptions)
@interface GEOTransitPath : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitPath)
@interface GEOTransitPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitPaymentMethod)
@interface GEOTransitPaymentMethodSuggestion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitPaymentMethodSuggestion)
@interface GEOTransitPlaceCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitPlaceCard)
@interface GEOTransitPrice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitPrice)
@interface GEOTransitRegionAlert : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRegionAlert)
@interface GEOTransitRouteDisplayStrings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteDisplayStrings)
@interface GEOTransitRouteIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteIdentifier)
@interface GEOTransitRouteMatcher : NSObject {
	id _distanceToClosestWalkingSegment;
	id _motionContext;
	id _routeMatchUpdaters;
	id _stationsOnRoute;
	id _stepRanges;
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteMatcher)
@interface GEOTransitRoutePreloadStrategy : NSObject {
	id _endRoutePosition;
	id _indexOfLastStepWithPreparedBatch;
	id _radialDistanceToImplicateTilesMeters;
	id _reserved;
	id _shouldPreloadEntireRoute;
	id _suggestedRoute;
	id _tilesRequested;
	id _traits;
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRoutePreloadStrategy)
@interface GEOTransitRouteUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdate)
@interface GEOTransitRouteUpdateAlert : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdateAlert)
@interface GEOTransitRouteUpdateConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdateConfiguration)
@interface GEOTransitRouteUpdateReplySimple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdateReplySimple)
@interface GEOTransitRouteUpdateRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdateRequest)
@interface GEOTransitRouteUpdateRequestSimple : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdateRequestSimple)
@interface GEOTransitRouteUpdateRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdateRequester)
@interface GEOTransitRouteUpdateResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdateResponse)
@interface GEOTransitRouteUpdater : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitRouteUpdater)
@interface GEOTransitScheduleInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitScheduleInfo)
@interface GEOTransitSection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitSection)
@interface GEOTransitSectionOption : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitSectionOption)
@interface GEOTransitSegmentArtworkSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitSegmentArtworkSet)
@interface GEOTransitServiceGap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitServiceGap)
@interface GEOTransitSignInstruction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitSignInstruction)
@interface GEOTransitStep : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitStep)
@interface GEOTransitStepBadge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitStepBadge)
@interface GEOTransitStepUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitStepUpdate)
@interface GEOTransitSuggestedRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitSuggestedRoute)
@interface GEOTransitSurcharge : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitSurcharge)
@interface GEOTransitSurchargeUnit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitSurchargeUnit)
@interface GEOTransitTicketingSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitTicketingSegment)
@interface GEOTransitTransferInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitTransferInfo)
@interface GEOTransitUpdateRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitUpdateRequester)
@interface GEOTransitVehicleInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitVehicleInfo)
@interface GEOTransitVehiclePositionInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitVehiclePositionInfo)
@interface GEOTransitVehicleTime : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitVehicleTime)
@interface GEOTransitVehicleUpdateRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitVehicleUpdateRequester)
@interface GEOTransitVehicleUpdater : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTransitVehicleUpdater)
@interface GEOTraversalTimes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTraversalTimes)
@interface GEOTriggerPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTriggerPoint)
@interface GEOTriggerPointRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTriggerPointRange)
@interface GEOTripInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOTripInfo)
@interface GEOURLBackedMapItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLBackedMapItem)
@interface GEOURLCamera : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLCamera)
@interface GEOURLCenterSpan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLCenterSpan)
@interface GEOURLCollectionStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLCollectionStorage)
@interface GEOURLComponentsWithHeaders : NSObject {
	id _URLComponents;
	id _headerFields;
}
@end
STUBGEN_CLASS_IMPL(GEOURLComponentsWithHeaders)
@interface GEOURLData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLData)
@interface GEOURLDirectionsOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLDirectionsOptions)
@interface GEOURLExtraStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLExtraStorage)
@interface GEOURLInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLInfo)
@interface GEOURLInfoSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLInfoSet)
@interface GEOURLLocationQueryItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLLocationQueryItem)
@interface GEOURLOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLOptions)
@interface GEOURLRouteHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLRouteHandle)
@interface GEOURLTimePoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOURLTimePoint)
@interface GEOURLWithHeaders : NSObject {
	id _URL;
	id _headerFields;
}
@end
STUBGEN_CLASS_IMPL(GEOURLWithHeaders)
@interface GEOUnarchiver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUnarchiver)
@interface GEOUnifiedActionButtonModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUnifiedActionButtonModuleConfiguration)
@interface GEOUpdateLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUpdateLocation)
@interface GEOUsageManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUsageManager)
@interface GEOUserAccountInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUserAccountInfo)
@interface GEOUserIncidentReport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUserIncidentReport)
@interface GEOUserPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUserPreferences)
@interface GEOUserReportLocationDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUserReportLocationDetails)
@interface GEOUserSession : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUserSession)
@interface GEOUserSessionEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUserSessionEntity)
@interface GEOUtilityService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOUtilityService)
@interface GEOVLBuild : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLBuild)
@interface GEOVLDataTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLDataTile)
@interface GEOVLFARFailureTypes : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFARFailureTypes)
@interface GEOVLFARState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFARState)
@interface GEOVLFCorrection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFCorrection)
@interface GEOVLFDeviceOrientation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFDeviceOrientation)
@interface GEOVLFEntryPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFEntryPoint)
@interface GEOVLFFailureDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFFailureDetails)
@interface GEOVLFFrameDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFFrameDetails)
@interface GEOVLFGravityVector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFGravityVector)
@interface GEOVLFImagePosition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFImagePosition)
@interface GEOVLFInitializationFailureDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFInitializationFailureDetails)
@interface GEOVLFLocalizationAlgorithmDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFLocalizationAlgorithmDetails)
@interface GEOVLFLocalizationDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFLocalizationDetails)
@interface GEOVLFLocalizationResults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFLocalizationResults)
@interface GEOVLFLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFLocation)
@interface GEOVLFPoint3D : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFPoint3D)
@interface GEOVLFSLAMTrack : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFSLAMTrack)
@interface GEOVLFSuccessDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFSuccessDetails)
@interface GEOVLFTileDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFTileDetails)
@interface GEOVLFUsageTileID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLFUsageTileID)
@interface GEOVLMetadataTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLMetadataTile)
@interface GEOVLPrecision : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVLPrecision)
@interface GEOVectorTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVectorTile)
@interface GEOVectorTileDecoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVectorTileDecoder)
@interface GEOVectorTransitLine : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVectorTransitLine)
@interface GEOVehicleInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVehicleInfo)
@interface GEOVehicleSpecifications : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVehicleSpecifications)
@interface GEOVenueComponentIdentifier : NSObject {
	id _buildingID;
	id _fixtureID;
	id _floorInfo;
	id _hasBuildingID;
	id _hasFixtureID;
	id _hasUnitID;
	id _sectionIDs;
	id _unitID;
}
@end
STUBGEN_CLASS_IMPL(GEOVenueComponentIdentifier)
@interface GEOVenueFilterItem : NSObject {
	id _describesParentVenue;
	id _filterID;
	id _label;
}
@end
STUBGEN_CLASS_IMPL(GEOVenueFilterItem)
@interface GEOVenueFloorInfo : NSObject {
	id _levelID;
	id _ordinal;
}
@end
STUBGEN_CLASS_IMPL(GEOVenueFloorInfo)
@interface GEOVenueIdentifier : NSObject {
	id _businessID;
	id _componentIdentifiers;
	id _featureID;
	id _hasBusinessID;
	id _hasFeatureID;
	id _hasVenueID;
	id _originalIdentifiers;
	id _venueID;
}
@end
STUBGEN_CLASS_IMPL(GEOVenueIdentifier)
@interface GEOVenueLabel : NSObject {
	id _detail;
	id _name;
	id _shortName;
}
@end
STUBGEN_CLASS_IMPL(GEOVenueLabel)
@interface GEOVenueSearchFilter : NSObject {
	id _identifier;
}
@end
STUBGEN_CLASS_IMPL(GEOVenueSearchFilter)
@interface GEOVersionManifest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVersionManifest)
@interface GEOViewportFrame : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOViewportFrame)
@interface GEOVisualLaneGuidance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVisualLaneGuidance)
@interface GEOVoltaireAddressCorrectionProvider : NSObject {
	id _initErrorHandler;
	id _initFinishedHandler;
	id _initializationTask;
	id _protobufSession;
	id _updateErrorHandler;
	id _updateFinishedHandler;
	id _updateTask;
}
@end
STUBGEN_CLASS_IMPL(GEOVoltaireAddressCorrectionProvider)
@interface GEOVoltaireSimple3DTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVoltaireSimple3DTileRequester)
@interface GEOVoltaireSputnikMetadataTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVoltaireSputnikMetadataTileRequester)
@interface GEOVoltaireTileRequester : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOVoltaireTileRequester)
@interface GEOWalkingOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWalkingOptions)
@interface GEOWalkingSupportedFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWalkingSupportedFeatures)
@interface GEOWalkingUserPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWalkingUserPreferences)
@interface GEOWalletCategoryMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWalletCategoryMapping)
@interface GEOWalletCategoryStylingMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWalletCategoryStylingMap)
@interface GEOWalletCategoryStylingMapResource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWalletCategoryStylingMapResource)
@interface GEOWaypoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypoint)
@interface GEOWaypointID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypointID)
@interface GEOWaypointInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypointInfo)
@interface GEOWaypointLocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypointLocation)
@interface GEOWaypointNameProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypointNameProperties)
@interface GEOWaypointPlace : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypointPlace)
@interface GEOWaypointRoute : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypointRoute)
@interface GEOWaypointRouteFeatures : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypointRouteFeatures)
@interface GEOWaypointTyped : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWaypointTyped)
@interface GEOWebContentModuleConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWebContentModuleConfiguration)
@interface GEOWiFiAP : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiAP)
@interface GEOWiFiBSS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiBSS)
@interface GEOWiFiBeaconInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiBeaconInfo)
@interface GEOWiFiConnectionQuality : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiConnectionQuality)
@interface GEOWiFiConnectionQualityReporter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiConnectionQualityReporter)
@interface GEOWiFiConnectionRoamState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiConnectionRoamState)
@interface GEOWiFiConnectionSpeedTest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiConnectionSpeedTest)
@interface GEOWiFiESS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiESS)
@interface GEOWiFiESSMatch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiESSMatch)
@interface GEOWiFiHarvestLabel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiHarvestLabel)
@interface GEOWiFiPasspointInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiPasspointInfo)
@interface GEOWiFiQualityFeedback : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityFeedback)
@interface GEOWiFiQualityHours : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityHours)
@interface GEOWiFiQualityIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityIndex)
@interface GEOWiFiQualityLocationSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityLocationSearch)
@interface GEOWiFiQualityLocationSearchResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityLocationSearchResult)
@interface GEOWiFiQualityNetworkSearch : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityNetworkSearch)
@interface GEOWiFiQualityNetworkSearchResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityNetworkSearchResult)
@interface GEOWiFiQualityProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityProfile)
@interface GEOWiFiQualitySearchResultTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualitySearchResultTile)
@interface GEOWiFiQualitySearchTile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualitySearchTile)
@interface GEOWiFiQualityServiceManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityServiceManager)
@interface GEOWiFiQualityServiceRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityServiceRequest)
@interface GEOWiFiQualityServiceResponse : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWiFiQualityServiceResponse)
@interface GEOWifiAccessPoint : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOWifiAccessPoint)
@interface GEOXPCConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOXPCConnection)
@interface GEOXPCDirectionsReply : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOXPCDirectionsReply)
@interface GEOXPCDirectionsRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOXPCDirectionsRequest)
@interface GEOXPCMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOXPCMessage)
@interface GEOXPCReply : NSObject {
	id _error;
	id _flags;
	id _object;
}
@end
STUBGEN_CLASS_IMPL(GEOXPCReply)
@interface GEOXPCReplyError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOXPCReplyError)
@interface GEOXPCRequest : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GEOXPCRequest)
@interface GeoIpLookupResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(GeoIpLookupResult)
@interface _GEOCountryConfigurationInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_GEOCountryConfigurationInfo)
@interface _GEOMapURLBuilder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_GEOMapURLBuilder)
@interface _GEOMapURLParser : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_GEOMapURLParser)
@interface _GEOPlaceDataItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_GEOPlaceDataItem)
@interface _GEOPlaceDataPhoto : NSObject {
	id _captionedPhoto;
	id _photo;
}
@end
STUBGEN_CLASS_IMPL(_GEOPlaceDataPhoto)
@interface _GEOPlaceDataReview : NSObject {
	id _placeData;
	id _review;
}
@end
STUBGEN_CLASS_IMPL(_GEOPlaceDataReview)
@interface _GEOResourceManifestTileSetOverride : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_GEOResourceManifestTileSetOverride)
@interface _TtC11GeoServices10GeoidModel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC11GeoServices10GeoidModel)
@interface _TtC11GeoServices25GEOCategoryTaxonomyMapper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC11GeoServices25GEOCategoryTaxonomyMapper)
@interface _TtC11GeoServices27GEODistanceStringFormatting : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC11GeoServices27GEODistanceStringFormatting)
@interface _TtC11GeoServices28GEONavigationListenerDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC11GeoServices28GEONavigationListenerDetails)
@interface _TtC11GeoServices33GEONavigationListenerRemoteClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtC11GeoServices33GEONavigationListenerRemoteClient)
