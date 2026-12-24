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

@interface _DPAlgorithmParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPAlgorithmParameters)
@interface _DPAppleIntelligenceReportParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPAppleIntelligenceReportParameters)
@interface _DPAppleIntelligenceReportShim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPAppleIntelligenceReportShim)
@interface _DPAppleIntelligenceTransparencyLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPAppleIntelligenceTransparencyLog)
@interface _DPApproximateDP : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPApproximateDP)
@interface _DPBSSFPRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBSSFPRecord)
@interface _DPBSSFPRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBSSFPRecordMO)
@interface _DPBSSFPRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBSSFPRecordMOConverter)
@interface _DPBiasedCoin : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBiasedCoin)
@interface _DPBigEndianDataEncoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBigEndianDataEncoder)
@interface _DPBitValueDataRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBitValueDataRecordMOConverter)
@interface _DPBitValueMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBitValueMap)
@interface _DPBitValueRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBitValueRandomizer)
@interface _DPBitValueRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBitValueRecord)
@interface _DPBitValueRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBitValueRecordMO)
@interface _DPBitValueRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBitValueRecorder)
@interface _DPBlacklist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBlacklist)
@interface _DPBlacklistManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBlacklistManager)
@interface _DPBlacklistServerStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBlacklistServerStorage)
@interface _DPBudgetAuditor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPBudgetAuditor)
@interface _DPCMSRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPCMSRecord)
@interface _DPCMSRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPCMSRecordMO)
@interface _DPCMSRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPCMSRecordMOConverter)
@interface _DPCMSSequenceMO : _DPCMSRecordMO {
}
@end
STUBGEN_CLASS_IMPL(_DPCMSSequenceMO)
@interface _DPCMSSequenceRecord : _DPCMSRecord {
}
@end
STUBGEN_CLASS_IMPL(_DPCMSSequenceRecord)
@interface _DPCMSWordMO : _DPCMSSequenceMO {
}
@end
STUBGEN_CLASS_IMPL(_DPCMSWordMO)
@interface _DPCMSWordRecord : _DPCMSSequenceRecord {
}
@end
STUBGEN_CLASS_IMPL(_DPCMSWordRecord)
@interface _DPCoreAnalyticsCollector : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPCoreAnalyticsCollector)
@interface _DPCoreDataStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPCoreDataStorage)
@interface _DPDPGaussianMechanismParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDPGaussianMechanismParameter)
@interface _DPDaemonConnection : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDaemonConnection)
@interface _DPDataProtectionStateMonitor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDataProtectionStateMonitor)
@interface _DPDataRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDataRecorder)
@interface _DPDataTypeParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDataTypeParameters)
@interface _DPDatabaseRecorder : _DPDataRecorder {
}
@end
STUBGEN_CLASS_IMPL(_DPDatabaseRecorder)
@interface _DPDatabaseRecorderError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDatabaseRecorderError)
@interface _DPDediscoDonation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDediscoDonation)
@interface _DPDediscoError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDediscoError)
@interface _DPDediscoPrioPiRapporShare : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDediscoPrioPiRapporShare)
@interface _DPReportGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPReportGenerator)
@interface _DPDediscoReporter : _DPReportGenerator {
}
@end
STUBGEN_CLASS_IMPL(_DPDediscoReporter)
@interface _DPDediscoReporterError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDediscoReporterError)
@interface _DPDeviceInfo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDeviceInfo)
@interface _DPDiagnosticsAndUsageTransparencyLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPDiagnosticsAndUsageTransparencyLog)
@interface _DPEnhancedPrivacyAlgorithm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPEnhancedPrivacyAlgorithm)
@interface _DPErrorUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPErrorUtilities)
@interface _DPFloatValueRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPFloatValueRecorder)
@interface _DPGaussianPRNG : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPGaussianPRNG)
@interface _DPHCMSSequenceMO : _DPCMSSequenceMO {
}
@end
STUBGEN_CLASS_IMPL(_DPHCMSSequenceMO)
@interface _DPHCMSSequenceRecord : _DPCMSSequenceRecord {
}
@end
STUBGEN_CLASS_IMPL(_DPHCMSSequenceRecord)
@interface _DPHCMSWordMO : _DPCMSWordMO {
}
@end
STUBGEN_CLASS_IMPL(_DPHCMSWordMO)
@interface _DPHCMSWordRecord : _DPCMSWordRecord {
}
@end
STUBGEN_CLASS_IMPL(_DPHCMSWordRecord)
@interface _DPHistogramWithAggregatorDiscreteGaussian : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPHistogramWithAggregatorDiscreteGaussian)
@interface _DPHistogramWithAggregatorDiscreteGaussianBudgetAuditor : _DPBudgetAuditor {
}
@end
STUBGEN_CLASS_IMPL(_DPHistogramWithAggregatorDiscreteGaussianBudgetAuditor)
@interface _DPHuffmanEncoder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPHuffmanEncoder)
@interface _DPInputHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPInputHelper)
@interface _DPJSONOutputHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPJSONOutputHelper)
@interface _DPJSONSegment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPJSONSegment)
@interface _DPKeyNames : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPKeyNames)
@interface _DPKeyProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPKeyProperties)
@interface _DPLHBitacoraLogger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPLHBitacoraLogger)
@interface _DPLaplaceNoiseGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPLaplaceNoiseGenerator)
@interface _DPLog : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPLog)
@interface _DPModelInfoRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPModelInfoRecord)
@interface _DPModelInfoRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPModelInfoRecordMO)
@interface _DPModelInfoRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPModelInfoRecordMOConverter)
@interface _DPNamespaceParameters : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPNamespaceParameters)
@interface _DPNoneDPBudgetAuditor : _DPBudgetAuditor {
}
@end
STUBGEN_CLASS_IMPL(_DPNoneDPBudgetAuditor)
@interface _DPNumberRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPNumberRandomizer)
@interface _DPNumericDataRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPNumericDataRecord)
@interface _DPNumericDataRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPNumericDataRecordMO)
@interface _DPNumericDataRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPNumericDataRecordMOConverter)
@interface _DPNumericDataRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPNumericDataRecorder)
@interface _DPOBHRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPOBHRandomizer)
@interface _DPOBHRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPOBHRecord)
@interface _DPOBHRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPOBHRecordMO)
@interface _DPOBHRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPOBHRecordMOConverter)
@interface _DPOBHSequenceMO : _DPOBHRecordMO {
}
@end
STUBGEN_CLASS_IMPL(_DPOBHSequenceMO)
@interface _DPOBHSequenceRecord : _DPOBHRecord {
}
@end
STUBGEN_CLASS_IMPL(_DPOBHSequenceRecord)
@interface _DPOHEBitValueRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPOHEBitValueRandomizer)
@interface _DPPINEParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPINEParameter)
@interface _DPPINERandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPINERandomizer)
@interface _DPPINEShardResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPINEShardResult)
@interface _DPPINEShim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPINEShim)
@interface _DPPListHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPListHelper)
@interface _DPPTRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPTRecord)
@interface _DPPTRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPTRecordMO)
@interface _DPPTRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPTRecordMOConverter)
@interface _DPPeriodicTask : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPeriodicTask)
@interface _DPPeriodicTaskManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPeriodicTaskManager)
@interface _DPPiRapporAlgorithm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPiRapporAlgorithm)
@interface _DPPiRapporEncoderResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPiRapporEncoderResult)
@interface _DPPreambleRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPreambleRandomizer)
@interface _DPPreambleShardResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPreambleShardResult)
@interface _DPPreambleShim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPreambleShim)
@interface _DPPrio3SumVectorParameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrio3SumVectorParameter)
@interface _DPPrio3SumVectorRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrio3SumVectorRandomizer)
@interface _DPPrio3SumVectorShim : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrio3SumVectorShim)
@interface _DPPrioAlgorithm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioAlgorithm)
@interface _DPPrioPiRapporValueRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioPiRapporValueRandomizer)
@interface _DPPrioPlusPlusAlgorithm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioPlusPlusAlgorithm)
@interface _DPPrioPlusPlusMetadataAlgorithm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioPlusPlusMetadataAlgorithm)
@interface _DPPrioPlusPlusMetadataValueRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioPlusPlusMetadataValueRandomizer)
@interface _DPPrioPlusPlusMetricsAlgorithm : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioPlusPlusMetricsAlgorithm)
@interface _DPPrioPlusPlusMetricsValueRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioPlusPlusMetricsValueRandomizer)
@interface _DPPrioPlusPlusNoiseGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioPlusPlusNoiseGenerator)
@interface _DPPrioPlusPlusValueRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioPlusPlusValueRandomizer)
@interface _DPPrioRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioRecord)
@interface _DPPrioRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioRecordMO)
@interface _DPPrioRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioRecordMOConverter)
@interface _DPPrioSeedablePRNG : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioSeedablePRNG)
@interface _DPPrioValueRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrioValueRandomizer)
@interface _DPPrivacyBudget : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrivacyBudget)
@interface _DPPrivacyBudgetManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrivacyBudgetManager)
@interface _DPPrivacyBudgetProperties : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrivacyBudgetProperties)
@interface _DPPrivacyBudgetRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrivacyBudgetRecord)
@interface _DPPrivacyBudgetRecordMO : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrivacyBudgetRecordMO)
@interface _DPPrivacyBudgetRecordMOConverter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPPrivacyBudgetRecordMOConverter)
@interface _DPRandomBitPositionGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPRandomBitPositionGenerator)
@interface _DPRandomizedBit : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPRandomizedBit)
@interface _DPRandomizerUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPRandomizerUtils)
@interface _DPRecordQueryPredicates : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPRecordQueryPredicates)
@interface _DPRenyiDP : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPRenyiDP)
@interface _DPReportFileManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPReportFileManager)
@interface _DPReportFilesMaintainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPReportFilesMaintainer)
@interface _DPSemanticVersion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPSemanticVersion)
@interface _DPServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPServer)
@interface _DPServerError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPServerError)
@interface _DPStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPStorage)
@interface _DPStringRandomizer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPStringRandomizer)
@interface _DPStringRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPStringRecorder)
@interface _DPStrings : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPStrings)
@interface _DPSubmissionRateLimiter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPSubmissionRateLimiter)
@interface _DPSymmetricRAPPORBudgetAuditor : _DPBudgetAuditor {
}
@end
STUBGEN_CLASS_IMPL(_DPSymmetricRAPPORBudgetAuditor)
@interface _DPSymmetricRAPPORInternalBuildBudgetAuditor : _DPBudgetAuditor {
}
@end
STUBGEN_CLASS_IMPL(_DPSymmetricRAPPORInternalBuildBudgetAuditor)
@interface _DPSymmetricRAPPORLegacyBudgetAuditor : _DPBudgetAuditor {
}
@end
STUBGEN_CLASS_IMPL(_DPSymmetricRAPPORLegacyBudgetAuditor)
@interface _DPSymmetricRAPPORWithOHE : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPSymmetricRAPPORWithOHE)
@interface _DPTokenFetcher : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPTokenFetcher)
@interface _DPToolArguments : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPToolArguments)
@interface _DPToolCommand : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPToolCommand)
@interface _DPTransparencyLogError : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPTransparencyLogError)
@interface _DPTransparencyLogMaintainer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPTransparencyLogMaintainer)
@interface _DPUniformNoiseGenerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPUniformNoiseGenerator)
@interface _DPUploadHelper : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPUploadHelper)
@interface _DPVDAFShardResult : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPVDAFShardResult)
@interface _DPValueRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPValueRange)
@interface _DPWordRecord : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPWordRecord)
@interface _DPWordRecorder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPWordRecorder)
@interface _DPXPCRecorder : _DPDataRecorder {
}
@end
STUBGEN_CLASS_IMPL(_DPXPCRecorder)
@interface _DPZeroConcentratedDP : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_DPZeroConcentratedDP)
