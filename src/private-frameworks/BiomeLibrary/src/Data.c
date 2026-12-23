// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const double stub_n0000 __asm__("_BiomeLibraryVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_BiomeLibraryVersionString") = "";
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s12BiomeLibrary011_BMIPBridgeB0CMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s12BiomeLibrary011_BMIPBridgeB0CMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s12BiomeLibrary011_BMIPBridgeB0CN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s12BiomeLibrary018_BMIPBridgeToolKitB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s12BiomeLibrary018_BMIPBridgeToolKitB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s12BiomeLibrary018_BMIPBridgeToolKitB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s12BiomeLibrary018_BMIPBridgeZeoliteB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s12BiomeLibrary018_BMIPBridgeZeoliteB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s12BiomeLibrary018_BMIPBridgeZeoliteB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s12BiomeLibrary019_BMIPBridgeLLMCacheB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s12BiomeLibrary019_BMIPBridgeLLMCacheB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s12BiomeLibrary019_BMIPBridgeLLMCacheB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s12BiomeLibrary020_BMIPBridgeShortcutsB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s12BiomeLibrary020_BMIPBridgeShortcutsB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s12BiomeLibrary020_BMIPBridgeShortcutsB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s12BiomeLibrary023_BMIPBridgeModelCatalogB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s12BiomeLibrary023_BMIPBridgeModelCatalogB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("_$s12BiomeLibrary023_BMIPBridgeModelCatalogB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$s12BiomeLibrary024_BMIPBridgeZeoliteLedgerB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("_$s12BiomeLibrary024_BMIPBridgeZeoliteLedgerB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("_$s12BiomeLibrary024_BMIPBridgeZeoliteLedgerB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("_$s12BiomeLibrary025_BMIPBridgeOasisAnalyticsB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("_$s12BiomeLibrary025_BMIPBridgeOasisAnalyticsB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("_$s12BiomeLibrary025_BMIPBridgeOasisAnalyticsB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeAdAttributionKitB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeAdAttributionKitB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeAdAttributionKitB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeGenerativeModelsB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeGenerativeModelsB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeGenerativeModelsB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeGenerativeModelsd9FunctionsB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeGenerativeModelsd9FunctionsB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeGenerativeModelsd9FunctionsB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0033[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeIntelligenceFlowB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeIntelligenceFlowB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("_$s12BiomeLibrary027_BMIPBridgeIntelligenceFlowB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0036[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeAppleIntelligenceB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0037[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeAppleIntelligenceB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0038[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeAppleIntelligenceB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0039[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeShortcutsUseModelB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0040[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeShortcutsUseModelB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0041[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeShortcutsUseModelB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0042[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeTextUnderstandingB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0043[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeTextUnderstandingB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0044[64] __asm__("_$s12BiomeLibrary028_BMIPBridgeTextUnderstandingB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0045[64] __asm__("_$s12BiomeLibrary030_BMIPBridgeOasisAnalyticsHandsB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0046[64] __asm__("_$s12BiomeLibrary030_BMIPBridgeOasisAnalyticsHandsB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0047[64] __asm__("_$s12BiomeLibrary030_BMIPBridgeOasisAnalyticsHandsB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0048[64] __asm__("_$s12BiomeLibrary032_BMIPBridgeGenerativeExperiencesB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0049[64] __asm__("_$s12BiomeLibrary032_BMIPBridgeGenerativeExperiencesB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0050[64] __asm__("_$s12BiomeLibrary032_BMIPBridgeGenerativeExperiencesB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0051[64] __asm__("_$s12BiomeLibrary034_BMIPBridgeTextUnderstandingOutputB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0052[64] __asm__("_$s12BiomeLibrary034_BMIPBridgeTextUnderstandingOutputB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0053[64] __asm__("_$s12BiomeLibrary034_BMIPBridgeTextUnderstandingOutputB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0054[64] __asm__("_$s12BiomeLibrary035_BMIPBridgeSensitiveContentAnalysisB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0055[64] __asm__("_$s12BiomeLibrary035_BMIPBridgeSensitiveContentAnalysisB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0056[64] __asm__("_$s12BiomeLibrary035_BMIPBridgeSensitiveContentAnalysisB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0057[64] __asm__("_$s12BiomeLibrary036_BMIPBridgeModelCatalogSubscriptionsB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0058[64] __asm__("_$s12BiomeLibrary036_BMIPBridgeModelCatalogSubscriptionsB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0059[64] __asm__("_$s12BiomeLibrary036_BMIPBridgeModelCatalogSubscriptionsB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0060[64] __asm__("_$s12BiomeLibrary037_BMIPBridgeAppleIntelligenceReportingB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0061[64] __asm__("_$s12BiomeLibrary037_BMIPBridgeAppleIntelligenceReportingB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0062[64] __asm__("_$s12BiomeLibrary037_BMIPBridgeAppleIntelligenceReportingB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0063[64] __asm__("_$s12BiomeLibrary037_BMIPBridgeTextUnderstandingDeletionsB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0064[64] __asm__("_$s12BiomeLibrary037_BMIPBridgeTextUnderstandingDeletionsB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0065[64] __asm__("_$s12BiomeLibrary037_BMIPBridgeTextUnderstandingDeletionsB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0066[64] __asm__("_$s12BiomeLibrary041_BMIPBridgeGenerativeExperiencesProactiveB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0067[64] __asm__("_$s12BiomeLibrary041_BMIPBridgeGenerativeExperiencesProactiveB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0068[64] __asm__("_$s12BiomeLibrary041_BMIPBridgeGenerativeExperiencesProactiveB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0069[64] __asm__("_$s12BiomeLibrary046_BMIPBridgeAdAttributionKitAggregatedReportingB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0070[64] __asm__("_$s12BiomeLibrary046_BMIPBridgeAdAttributionKitAggregatedReportingB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0071[64] __asm__("_$s12BiomeLibrary046_BMIPBridgeAdAttributionKitAggregatedReportingB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0072[64] __asm__("_$s12BiomeLibrary047_BMIPBridgeAppleIntelligenceReportingInvocationB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0073[64] __asm__("_$s12BiomeLibrary047_BMIPBridgeAppleIntelligenceReportingInvocationB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0074[64] __asm__("_$s12BiomeLibrary047_BMIPBridgeAppleIntelligenceReportingInvocationB4NodeCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0075[64] __asm__("_$s12BiomeLibrary053_BMIPBridgeAppleIntelligenceReportingAssetDeliveryLogB4NodeCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0076[64] __asm__("_$s12BiomeLibrary053_BMIPBridgeAppleIntelligenceReportingAssetDeliveryLogB4NodeCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0077[64] __asm__("_$s12BiomeLibrary053_BMIPBridgeAppleIntelligenceReportingAssetDeliveryLogB4NodeCN") __attribute__((aligned(16))) = {0};
