// CFLAGS: -framework Foundation
/* SPDX-License-Identifier: GPL-3.0-only */
/* The names of ModelCatalog that Xcode imports are exported, and its type accessors return real types. */
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void)
{
	int failures = 0;
	void *image = dlopen("/System/Library/PrivateFrameworks/ModelCatalog.framework/ModelCatalog", RTLD_NOW);
	if (!image) { printf("FAIL: %s\n", dlerror()); return 1; }
	static const char *const names[] = {
		/* CatalogResource inherits Hashable and Identifiable. */
		"$s12ModelCatalog0B8ResourcePSHTb",
		"$s12ModelCatalog0B8ResourcePs12IdentifiableTb",
		"$s12ModelCatalog0B0O14monitorUpdates3for2onScSySayAA19AssetBackedResource_pGGAH_So17OS_dispatch_queueCSgtKFZ",
		"$s12ModelCatalog0B0O15releaseResource10identifierAA0bD6ResultOSS_tKFZ",
		"$s12ModelCatalog0B0O15requestDownload3for2onScSyAA07RequestD19ProgressInformationVGSayAA19AssetBackedResource_pG_So17OS_dispatch_queueCSgtKFZ",
		"$s12ModelCatalog0B0O15requestResource10identifierAA0bD6ResultOSS_tKFZ",
		"$s12ModelCatalog0B0O8ResourceO18TokenInputDenyListO020CodeIntelligenceBaseefG0AA011AssetBackeddefG0_pyFZ",
		"$s12ModelCatalog0B0O8ResourceO19TokenOutputDenyListO020CodeIntelligenceBaseefG0AA011AssetBackeddefG0_pyFZ",
		"$s12ModelCatalog0B13AssetProtocolP20reportedDownloadSizes5Int64VvgTj",
		"$s12ModelCatalog0B13AssetProtocolP7versionAA0C7VersionVvgTj",
		"$s12ModelCatalog0B14ResourceResultO7successyACSScACmFWC",
		"$s12ModelCatalog0B14ResourceResultOMa",
		"$s12ModelCatalog0B6ClientC14resourceBundle3forAA08ResourceE0_pSgSS_tKFTj",
		"$s12ModelCatalog0B6ClientC16releaseResources3foryAA07RequestE3KeyO_tKFTj",
		"$s12ModelCatalog0B6ClientC16requestResources3foryAA07RequestE3KeyO_tKFTj",
		"$s12ModelCatalog0B6ClientC8resource3forAA0B8Resource_pSgSS_tKFTj",
		"$s12ModelCatalog0B6ClientCACycfc",
		"$s12ModelCatalog0B6ClientCMa",
		"$s12ModelCatalog0B6ErrorsO05AssetC0O012failedToFindD0yAESScAEmFWC",
		"$s12ModelCatalog0B6ErrorsO05AssetC0OMa",
		"$s12ModelCatalog0B8ResourceMp",
		"$s12ModelCatalog0B8ResourceP2idSSvgTj",
		"$s12ModelCatalog12AssetVersionV6numberSSvg",
		"$s12ModelCatalog12AssetVersionVMa",
		"$s12ModelCatalog14ResourceBundleMp",
		"$s12ModelCatalog14ResourceBundleP9resourcesSayAA0bC0_pGvgTj",
		"$s12ModelCatalog17AssetSubscriptionV6statusAA0cD6StatusOyF",
		"$s12ModelCatalog17AssetSubscriptionVMa",
		"$s12ModelCatalog19AssetBackedResourceMp",
		"$s12ModelCatalog19AssetBackedResourceP05fetchC00bC4TypeQzyKFTj",
		"$s12ModelCatalog19AssetBackedResourceP0bC4TypeAC_AA0bC8ProtocolTn",
		"$s12ModelCatalog19AssetBackedResourceP12subscriptionAA0C12SubscriptionVvgTj",
		"$s12ModelCatalog19AssetBackedResourceTL",
		"$s12ModelCatalog19RequestResourcesKeyO8rawValueACSgSS_tcfC",
		"$s12ModelCatalog19RequestResourcesKeyOMa",
		"$s12ModelCatalog19RequestResourcesKeyOMn",
		"$s12ModelCatalog20AssetBackedLLMBundleV04baseA0AA0cD8LLMModel_pvg",
		"$s12ModelCatalog20AssetBackedLLMBundleVMa",
		"$s12ModelCatalog20AssetBackedLLMBundleVMn",
		"$s12ModelCatalog23AssetSubscriptionStatusO12networkErroryA2CmFWC",
		"$s12ModelCatalog23AssetSubscriptionStatusO15nonNetworkErroryA2CmFWC",
		"$s12ModelCatalog23AssetSubscriptionStatusO7pendingyAcA0cdE13PendingReasonOcACmFWC",
		"$s12ModelCatalog23AssetSubscriptionStatusO7unknownyA2CmFWC",
		"$s12ModelCatalog23AssetSubscriptionStatusO8completeyA2CmFWC",
		"$s12ModelCatalog23AssetSubscriptionStatusO9unmanagedyA2CmFWC",
		"$s12ModelCatalog23AssetSubscriptionStatusOMa",
		"$s12ModelCatalog34RequestDownloadProgressInformationV10totalBytesSivg",
		"$s12ModelCatalog34RequestDownloadProgressInformationV10totalBytesSivpMV",
		"$s12ModelCatalog34RequestDownloadProgressInformationV11resourceIDsSaySSGvg",
		"$s12ModelCatalog34RequestDownloadProgressInformationV14bytesCompletedSivg",
		"$s12ModelCatalog34RequestDownloadProgressInformationV6statusAA23AssetSubscriptionStatusOvg",
		"$s12ModelCatalog34RequestDownloadProgressInformationV8progressSdvg",
		"$s12ModelCatalog34RequestDownloadProgressInformationVMa",
		"$s12ModelCatalog34RequestDownloadProgressInformationVMn",
		"$s12ModelCatalog36AssetSubscriptionStatusPendingReasonO10outOfSpaceyA2CmFWC",
		"$s12ModelCatalog36AssetSubscriptionStatusPendingReasonO11downloadingyA2CmFWC",
		"$s12ModelCatalog36AssetSubscriptionStatusPendingReasonO14notDownloadingyA2CmFWC",
		"$s12ModelCatalog36AssetSubscriptionStatusPendingReasonO7stalledyA2CmFWC",
		"$s12ModelCatalog36AssetSubscriptionStatusPendingReasonOMa",
		"$s16CatalogAssetType05ModelA00B14BackedResourcePTl",
	};
	for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
		void *found = dlsym(image, names[i]);
		size_t length = strlen(names[i]);
		/* A type accessor: Swift calling convention, request 0, the type comes back in the first result register. */
		if (found && strcmp(names[i] + length - 2, "Ma") == 0)
			found = ((void *(*)(size_t))found)(0);
		if (!found) { printf("FAIL: %s\n", names[i]); failures++; }
	}
	printf("%s\n", failures ? "FAIL" : "PASS");
	return failures != 0;
}
