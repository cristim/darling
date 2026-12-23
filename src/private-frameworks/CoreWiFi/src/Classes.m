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

@interface CWFANQPParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFANQPParameters)
@interface CWFAWDLPeerAssistedDiscoveryParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAWDLPeerAssistedDiscoveryParameters)
@interface CWFAWDLPeerContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAWDLPeerContext)
@interface CWFAWDLPeerTrafficRegistration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAWDLPeerTrafficRegistration)
@interface CWFActivity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFActivity)
@interface CWFAssetCreatorFromRoot : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAssetCreatorFromRoot)
@interface CWFAssetLocal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAssetLocal)
@interface CWFAssetPowerTable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAssetPowerTable)
@interface CWFAssetPowerTableTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAssetPowerTableTelemetry)
@interface CWFAssetRootMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAssetRootMonitor)
@interface CWFAssetSetManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAssetSetManager)
@interface CWFAssocParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAssocParameters)
@interface CWFAsyncBlockOperation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAsyncBlockOperation)
@interface CWFAutoJoinManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAutoJoinManager)
@interface CWFAutoJoinMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAutoJoinMetric)
@interface CWFAutoJoinParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAutoJoinParameters)
@interface CWFAutoJoinStatistics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAutoJoinStatistics)
@interface CWFAutoJoinStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFAutoJoinStatus)
@interface CWFBSS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFBSS)
@interface CWFBackgroundScanConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFBackgroundScanConfiguration)
@interface CWFBackgroundScanNetwork : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFBackgroundScanNetwork)
@interface CWFBonjourServiceRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFBonjourServiceRecord)
@interface CWFChannel : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFChannel)
@interface CWFDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFDevice)
@interface CWFDeviceDiscoveryManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFDeviceDiscoveryManager)
@interface CWFDiagnosticReporter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFDiagnosticReporter)
@interface CWFDriverAvailabilityMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFDriverAvailabilityMessage)
@interface CWFEAPCredentials : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFEAPCredentials)
@interface CWFEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFEvent)
@interface CWFEventID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFEventID)
@interface CWFHomeManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFHomeManager)
@interface CWFHostAPConfiguration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFHostAPConfiguration)
@interface CWFHostAPStation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFHostAPStation)
@interface CWFHotspotClientManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFHotspotClientManager)
@interface CWFInterface : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFInterface)
@interface CWFJITTDImpactEstimator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFJITTDImpactEstimator)
@interface CWFJoinStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFJoinStatus)
@interface CWFKeyValueStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFKeyValueStore)
@interface CWFLinkChangeStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFLinkChangeStatus)
@interface CWFLinkQualityMetric : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFLinkQualityMetric)
@interface CWFLocalDeviceDiscovery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFLocalDeviceDiscovery)
@interface CWFLocalNetworkDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFLocalNetworkDevice)
@interface CWFLocalNetworkFilteredName : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFLocalNetworkFilteredName)
@interface CWFMLOLink : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFMLOLink)
@interface CWFNearbyDeviceDiscoveryFilter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNearbyDeviceDiscoveryFilter)
@interface CWFNearbyDeviceDiscoveryManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNearbyDeviceDiscoveryManager)
@interface CWFNearbyDeviceDiscoveryParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNearbyDeviceDiscoveryParameter)
@interface CWFNearbyDeviceDiscoveryReport : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNearbyDeviceDiscoveryReport)
@interface CWFNetworkDenyList : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNetworkDenyList)
@interface CWFNetworkDenyListInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNetworkDenyListInfo)
@interface CWFNetworkOfInterestManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNetworkOfInterestManager)
@interface CWFNetworkProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNetworkProfile)
@interface CWFNetworkSignature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFNetworkSignature)
@interface CWFPowerTableElectionTelemetry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFPowerTableElectionTelemetry)
@interface CWFPrivateMACManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFPrivateMACManager)
@interface CWFRNRBSS : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFRNRBSS)
@interface CWFRangingMeasurement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFRangingMeasurement)
@interface CWFRangingPeer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFRangingPeer)
@interface CWFRangingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFRangingResult)
@interface CWFRemoteInterfaceManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFRemoteInterfaceManager)
@interface CWFRemoteInterfaceNetworkInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFRemoteInterfaceNetworkInfo)
@interface CWFRequestParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFRequestParameters)
@interface CWFRoamStatus : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFRoamStatus)
@interface CWFScanParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFScanParameters)
@interface CWFScanResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFScanResult)
@interface CWFSensingAutoDataCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFSensingAutoDataCollector)
@interface CWFSensingHMADataCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFSensingHMADataCollector)
@interface CWFSensingParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFSensingParameters)
@interface CWFSensingResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFSensingResult)
@interface CWFUserSettings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFUserSettings)
@interface CWFWiFiNetworkSharingAskToShareNetwork : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiNetworkSharingAskToShareNetwork)
@interface CWFWiFiNetworkSharingAskToShareScanResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiNetworkSharingAskToShareScanResult)
@interface CWFWiFiNetworkSharingClientID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiNetworkSharingClientID)
@interface CWFWiFiNetworkSharingManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiNetworkSharingManager)
@interface CWFWiFiNetworkSharingNetwork : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiNetworkSharingNetwork)
@interface CWFWiFiNetworkSharingNetworkID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiNetworkSharingNetworkID)
@interface CWFWiFiNetworkSharingNetworkListUpdate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiNetworkSharingNetworkListUpdate)
@interface CWFWiFiNetworkSharingUtil : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiNetworkSharingUtil)
@interface CWFWiFiUserAgent : CWFInterface {
}
@end
STUBGEN_CLASS_IMPL(CWFWiFiUserAgent)
@interface CWFXPCClient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFXPCClient)
@interface CWFXPCConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFXPCConnection)
@interface CWFXPCEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFXPCEvent)
@interface CWFXPCManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFXPCManager)
@interface CWFXPCProxyConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CWFXPCProxyConnection)
@interface CWFXPCRequest : CWFAsyncBlockOperation {
}
@end
STUBGEN_CLASS_IMPL(CWFXPCRequest)
