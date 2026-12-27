// Every name that the stock applications import from the libraries of these branches, looked up by dlsym in the
// library at its install path. Exits 1 when any is missing.
#include <dlfcn.h>
#include <stdio.h>
struct lib { const char *label, *path, *second; const char *const *names; int count; };
static const char *const n0[] = {
	"$s8AppState06DeviceA5QueryO12allStoreAppsyA2CmFWC",
	"$s8AppState06DeviceA5QueryO8betaAppsyA2CmFWC",
	"$s8AppState06DeviceA5QueryOMa",
	"$s8AppState06DeviceaB10DataSourceC5query7fetcher14updateRegistry5storeAcA0cA5QueryO_AA0cA7Fetcher_pAA06UpdateI0_pSgAA0A9StoreTypeOtcfC",
	"$s8AppState06DeviceaB10DataSourceCAA0abdE0AAWP",
	"$s8AppState06DeviceaB10DataSourceCMa",
	"$s8AppState07DefaultaB10DataSourceCAA0abdE0AAWP",
	"$s8AppState07DefaultaB10DataSourceCACycfc",
	"$s8AppState07DefaultaB10DataSourceCMa",
	"$s8AppState07WaitingaB10DataSourceCAA0abdE0AAWP",
	"$s8AppState07WaitingaB10DataSourceCACycfc",
	"$s8AppState07WaitingaB10DataSourceCMa",
	"$s8AppState09ASDDeviceA7FetcherV16regulatoryLoggerAcA010RegulatoryF0_pSg_tcfC",
	"$s8AppState09ASDDeviceA7FetcherVAA06DeviceaD0AAWP",
	"$s8AppState09ASDDeviceA7FetcherVMa",
	"$s8AppState0A0V4KindO5storeyA2EmFWC",
	"$s8AppState0A0V4KindOMa",
	"$s8AppState0A0V4KindOMn",
	"$s8AppState0A9StoreTypeO3macyA2CmFWC",
	"$s8AppState0A9StoreTypeO7defaultyA2CmFWC",
	"$s8AppState0A9StoreTypeOMa",
	"$s8AppState0aB10DataSourceMp",
	"$s8AppState20DeviceUpdateRegistryCAA0dE0AAWP",
	"$s8AppState20DeviceUpdateRegistryCACycfC",
	"$s8AppState20DeviceUpdateRegistryCMa",
};
static const char *const n1[] = {
	"$s16AppSubscriptions13PlacementDataVMa",
	"$s16AppSubscriptions13PlacementDataVMn",
	"$s16AppSubscriptions13PlacementDataVSEAAMc",
	"$s16AppSubscriptions13PlacementDataVSeAAMc",
	"$s16AppSubscriptions18PlacementClickDataVMa",
	"$s16AppSubscriptions18PlacementClickDataVMn",
	"$s16AppSubscriptions18PlacementClickDataVSEAAMc",
	"$s16AppSubscriptions18PlacementClickDataVSeAAMc",
	"$s16AppSubscriptions23PlacementImpressionDataVMa",
	"$s16AppSubscriptions23PlacementImpressionDataVMn",
	"$s16AppSubscriptions23PlacementImpressionDataVSEAAMc",
	"$s16AppSubscriptions23PlacementImpressionDataVSeAAMc",
	"$s16AppSubscriptions27UserSubscriptionContextDataV0A9Analytics0F9EventTypeAAMc",
	"$s16AppSubscriptions27UserSubscriptionContextDataVMa",
	"$s16AppSubscriptions27UserSubscriptionContextDataVMn",
	"$s16AppSubscriptions27UserSubscriptionContextDataVSEAAMc",
	"$s16AppSubscriptions27UserSubscriptionContextDataVSeAAMc",
};
static const char *const n2[] = {
	"OBJC_CLASS_$_BTMItem",
	"OBJC_CLASS_$_BTMManager",
};
static const char *const n3[] = {
	"OBJC_CLASS_$_BluetoothManager",
};
static const char *const n4[] = {
	"OBJC_CLASS_$_BTAudioSession",
};
static const char *const n5[] = {
	"BRCloudDocsErrorDomain",
	"BRLoggedInUserHasManagedAppleID",
};
static const char *const n6[] = {
	"OBJC_CLASS_$_CSCloudSharing",
};
static const char *const n7[] = {
	"OBJC_CLASS_$_CBDeviceCollectionView",
};
static const char *const n8[] = {
	"$sSo28NSPersistentStoreCoordinatorC8CoreDataE013addPersistentB04type13configuration2at7optionsSo0aB0CAjCE0B4TypeV_SSSg10Foundation3URLVSDys11AnyHashableVypGSgtKF",
	"$sSo31NSCoreDataCoreSpotlightDelegateC0cB0E26indexDidUpdateNotificationSo18NSNotificationNameavgZ",
};
static const char *const n9[] = {
	"kMSASModelErrorDomain",
};
static const char *const n10[] = {
	"$s19ExtensionFoundation04_AppA5QueryV24extensionPointIdentifierACSS_tcfC",
	"$s19ExtensionFoundation04_AppA5QueryV7ResultsV13AsyncIteratorVMa",
	"$s19ExtensionFoundation04_AppA5QueryV7ResultsV13AsyncIteratorVScIAAMc",
	"$s19ExtensionFoundation04_AppA5QueryV7ResultsV17makeAsyncIteratorAE0gH0VyF",
	"$s19ExtensionFoundation04_AppA5QueryV7ResultsVMa",
	"$s19ExtensionFoundation04_AppA5QueryV7resultsAC7ResultsVvg",
	"$s19ExtensionFoundation04_AppA5QueryVMa",
	"$s19ExtensionFoundation04_AppA7ProcessV10invalidateyyF",
	"$s19ExtensionFoundation04_AppA7ProcessV13ConfigurationV03appA014onInterruptionAeA01_cA8IdentityV_yyctcfC",
	"$s19ExtensionFoundation04_AppA7ProcessV13ConfigurationVMa",
	"$s19ExtensionFoundation04_AppA7ProcessV13configurationA2C13ConfigurationV_tYaKcfC",
	"$s19ExtensionFoundation04_AppA7ProcessV13configurationA2C13ConfigurationV_tYaKcfCTu",
	"$s19ExtensionFoundation04_AppA7ProcessV17makeXPCConnectionSo15NSXPCConnectionCyKF",
	"$s19ExtensionFoundation04_AppA7ProcessVMa",
	"$s19ExtensionFoundation04_AppA7ProcessVMn",
	"$s19ExtensionFoundation04_AppA8IdentityV16bundleIdentifierSSvg",
	"$s19ExtensionFoundation04_AppA8IdentityVMa",
	"$s19ExtensionFoundation04_AppA8IdentityVMn",
};
static const char *const n11[] = {
	"OBJC_CLASS_$_FMPreferencesUtil",
};
static const char *const n12[] = {
	"OBJC_CLASS_$_FMFFence",
};
static const char *const n13[] = {
	"$s21FaceTimeMacHelperCore0cD0Mp",
	"$s21FaceTimeMacHelperCore0cD0P16soundEventPlayerSo05SoundgH8Protocol_pvgTj",
	"$s21FaceTimeMacHelperCore0cD0P25showContactPreviewPopover15sceneIdentifier3url4rectySS_10Foundation3URLVSo6CGRectVtFTj",
	"$s21FaceTimeMacHelperCore0cD0P42setPreventsApplicationTerminationWhenModal15sceneIdentifierySS_tFTj",
	"$s21FaceTimeMacHelperCore0cD0P8openHelp_6inBookySS_SSSgtFTj",
};
static const char *const n14[] = {
	"OBJC_CLASS_$_FAProfilePictureStore",
};
static const char *const n15[] = {
	"$s8Feedback23FBKEvaluationControllerC11userDidLike7subject04showA4Formy0A7Service14FBKSEvaluationC7SubjectO_SbtFTj",
	"$s8Feedback23FBKEvaluationControllerC14userDidDislike7subject04showA4Formy0A7Service14FBKSEvaluationC7SubjectO_SbtFTj",
	"$s8Feedback23FBKEvaluationControllerC15systemImageName3for11hasResponseSS0A7Service14FBKSEvaluationC6ActionO_SbtFZ",
	"$s8Feedback23FBKEvaluationControllerC21userDidReportAConcern7subject04showA4Formy0A7Service14FBKSEvaluationC7SubjectO_SbtFTj",
	"$s8Feedback23FBKEvaluationControllerC5resetyyFTj",
	"$s8Feedback23FBKEvaluationControllerC8delegateAcA0bC8Delegate_p_tcfC",
	"$s8Feedback23FBKEvaluationControllerCMa",
	"$s8Feedback23FBKEvaluationControllerCMn",
	"$s8Feedback31FBKEvaluationControllerDelegateMp",
	"$s8Feedback31FBKEvaluationControllerDelegatePAA0bcD4BaseTb",
	"$s8Feedback31FBKEvaluationControllerDelegatePAAE21evaluationDidComplete10controller8responseyAA0bC0C_AA0B0V8ResponseVtF",
	"$s8Feedback35FBKEvaluationControllerDelegateBaseMp",
	"$s8Feedback35FBKEvaluationControllerDelegateBaseP17evaluationDidFail10controller5erroryAA0bC0C_s5Error_ptFTq",
	"$s8Feedback35FBKEvaluationControllerDelegateBaseP21evaluationDidComplete10controller0F0yAA0bC0C_0A7Service14FBKSEvaluationCtFTq",
	"$s8Feedback35FBKEvaluationControllerDelegateBaseP21evaluationDidComplete10controller8responseyAA0bC0C_AA0B0V8ResponseVtFTq",
};
static const char *const n16[] = {
	"$s15FeedbackService14FBKSEvaluationC12FormResponseVMa",
	"$s15FeedbackService14FBKSEvaluationC12FormResponseVMn",
	"$s15FeedbackService14FBKSEvaluationC12FormResponseVSQAAMc",
	"$s15FeedbackService14FBKSEvaluationC12formResponseAC04FormE0VSgvg",
	"$s15FeedbackService14FBKSEvaluationC6ActionO13reportConcernyA2EmFWC",
	"$s15FeedbackService14FBKSEvaluationC6ActionOMa",
};
static const char *const n17[] = {
	"OBJC_CLASS_$_FMDSharedConfiguration",
};
static const char *const n18[] = {
	"$s10Foundation26MeasurementFormatUnitUsageVAASo12NSUnitEnergyCRszrlE7workoutACyAEGvgZ",
	"$s10Foundation26MeasurementFormatUnitUsageVAASo12NSUnitLengthCRszrlE4roadACyAEGvgZ",
	"$s10Foundation8IndexSetV10integersInACSgs05RangeC0VySiG_tcfC",
	"$sSS10FoundationE19LocalizationOptionsV13_localizationSSSgvs",
	"$sSo13NSUndoManagerC10FoundationE20DidRedoChangeMessageVMa",
	"$sSo13NSUndoManagerC10FoundationE20DidRedoChangeMessageVMn",
	"$sSo13NSUndoManagerC10FoundationE20DidRedoChangeMessageVSo20NSNotificationCenterCACE09MainActorG0ACWP",
	"$sSo13NSUndoManagerC10FoundationE20DidUndoChangeMessageVMa",
	"$sSo13NSUndoManagerC10FoundationE20DidUndoChangeMessageVMn",
	"$sSo13NSUndoManagerC10FoundationE20DidUndoChangeMessageVSo20NSNotificationCenterCACE09MainActorG0ACWP",
	"$sSo13NSUndoManagerC10FoundationE23DidOpenUndoGroupMessageVMa",
	"$sSo13NSUndoManagerC10FoundationE23DidOpenUndoGroupMessageVMn",
	"$sSo13NSUndoManagerC10FoundationE23DidOpenUndoGroupMessageVSo20NSNotificationCenterCACE09MainActorH0ACWP",
	"$sSo13NSUndoManagerC10FoundationE24DidCloseUndoGroupMessageVMa",
	"$sSo13NSUndoManagerC10FoundationE24DidCloseUndoGroupMessageVMn",
	"$sSo13NSUndoManagerC10FoundationE24DidCloseUndoGroupMessageVSo20NSNotificationCenterCACE09MainActorH0ACWP",
	"$sSo13NSUndoManagerC10FoundationE25WillCloseUndoGroupMessageVMa",
	"$sSo13NSUndoManagerC10FoundationE25WillCloseUndoGroupMessageVMn",
	"$sSo13NSUndoManagerC10FoundationE25WillCloseUndoGroupMessageVSo20NSNotificationCenterCACE09MainActorH0ACWP",
	"$sSo14NSItemProviderC10FoundationE10loadObject7ofClass17completionHandlerSo10NSProgressCxm_yxSg_s5Error_pSgtcts21_ObjectiveCBridgeableRzSo0aB7Reading01_L5CTypeRpzlF",
	"$sSo14NSItemProviderC10FoundationE13canLoadObject7ofClassSbxm_ts21_ObjectiveCBridgeableRzSo0aB7Reading01_I5CTypeRpzlF",
};
static const char *const n19[] = {
	"$s7Combine9PublisherP8SPSharedE7oneshotyyys6ResultOy6OutputQz7FailureQzGcF",
};
static const char *const n20[] = {
	"$s24ScreenContinuityServices0B13LaunchRequestV4typeSSvg",
	"$s24ScreenContinuityServices0B13LaunchRequestVMa",
	"$s24ScreenContinuityServices0B13LaunchRequestVMn",
};
static const char *const n21[] = {
	"$s5TeaDB10ExpressionOMa",
	"$s5TeaDB2eeoiyAA10ExpressionOSS_AA14QueryValueType_ptF",
	"$s5TeaDB4JSONV5valuexvg",
	"$s5TeaDB4JSONVMn",
	"$s5TeaDB5QueryC3allSayxGyKFTj",
	"$s5TeaDB5QueryC5first_7orderByxSgAA10ExpressionO_AA05OrderF0OSgtKFTj",
	"$s5TeaDB5QueryC5where_7orderBy5limitSayxGAA10ExpressionO_AA05OrderF0OSgSiSgtKFTj",
	"$s5TeaDB5TableC5queryAA5QueryCyxGvgTj",
	"$s5TeaDB5TableC6deleteAA6DeleteCyxGvgTj",
	"$s5TeaDB6ColumnC5valuexSgvgTj",
	"$s5TeaDB6ColumnC5valuexSgvgTq",
	"$s5TeaDB6ColumnC5valuexSgvpMV",
	"$s5TeaDB6ColumnC5valuexSgvsTj",
	"$s5TeaDB6ColumnCMn",
	"$s5TeaDB6ColumnCyxGs23CustomStringConvertibleAAMc",
	"$s5TeaDB6DeleteC3allyyKFTj",
	"$s5TeaDB7OrderByO10descendingyACSS_tcACmFWC",
	"$s5TeaDB7OrderByOMa",
	"$s5TeaDB7OrderByOMn",
	"$s5TeaDB8DatabaseC8LocationOMa",
	"$s5TeaDB8DatabaseC9CacheSizeOMa",
	"$sSS5TeaDB10ColumnTypeAAWP",
	"$sSS5TeaDB14QueryValueTypeAAWP",
	"$sSb5TeaDB14QueryValueTypeAAWP",
};
static const char *const n22[] = {
	"$s11TelephonyUI9TaskQueueC5async8priority_ScTyyts5NeverOGScP_yyYaYbctFTj",
	"$s11TelephonyUI9TaskQueueCMn",
};
static const char *const n23[] = {
	"$s22UniformTypeIdentifiers6UTTypeV11_passBundleACvgZ",
	"$s22UniformTypeIdentifiers6UTTypeV11_passesDataACvgZ",
	"$s22UniformTypeIdentifiers6UTTypeV9_passDataACvgZ",
};
static const struct lib libs[] = {
	{"AppState", "/System/Library/PrivateFrameworks/AppState.framework/Versions/A/AppState", 0, n0, 25},
	{"AppSubscriptions", "/System/Library/PrivateFrameworks/AppSubscriptions.framework/Versions/A/AppSubscriptions", 0, n1, 17},
	{"BackgroundTaskManagement", "/System/Library/PrivateFrameworks/BackgroundTaskManagement.framework/Versions/A/BackgroundTaskManagement", 0, n2, 2},
	{"BluetoothManager", "/System/Library/PrivateFrameworks/BluetoothManager.framework/Versions/A/BluetoothManager", 0, n3, 1},
	{"BluetoothServices", "/System/Library/PrivateFrameworks/BluetoothServices.framework/Versions/A/BluetoothServices", 0, n4, 1},
	{"CloudDocs", "/System/Library/PrivateFrameworks/CloudDocs.framework/Versions/A/CloudDocs", 0, n5, 2},
	{"CloudSharing", "/System/Library/PrivateFrameworks/CloudSharing.framework/Versions/A/CloudSharing", 0, n6, 1},
	{"CoreBluetoothUI", "/System/Library/PrivateFrameworks/CoreBluetoothUI.framework/Versions/A/CoreBluetoothUI", 0, n7, 1},
	{"CoreData", "/System/Library/Frameworks/CoreData.framework/Versions/A/CoreData", "/usr/lib/swift/libswiftCoreData.dylib", n8, 2},
	{"CoreMediaStream", "/System/Library/PrivateFrameworks/CoreMediaStream.framework/Versions/A/CoreMediaStream", 0, n9, 1},
	{"ExtensionFoundation", "/System/Library/Frameworks/ExtensionFoundation.framework/Versions/A/ExtensionFoundation", 0, n10, 18},
	{"FMCoreLite", "/System/Library/PrivateFrameworks/FMCoreLite.framework/Versions/A/FMCoreLite", 0, n11, 1},
	{"FMF", "/System/Library/PrivateFrameworks/FMF.framework/Versions/A/FMF", 0, n12, 1},
	{"FaceTimeMacHelperCore", "/System/Library/PrivateFrameworks/FaceTimeMacHelperCore.framework/Versions/A/FaceTimeMacHelperCore", 0, n13, 5},
	{"FamilyCircleUI", "/System/Library/PrivateFrameworks/FamilyCircleUI.framework/Versions/A/FamilyCircleUI", 0, n14, 1},
	{"Feedback", "/System/Library/PrivateFrameworks/Feedback.framework/Versions/A/Feedback", 0, n15, 15},
	{"FeedbackService", "/System/Library/PrivateFrameworks/FeedbackService.framework/Versions/A/FeedbackService", 0, n16, 6},
	{"FindMyDevice", "/System/Library/PrivateFrameworks/FindMyDevice.framework/Versions/A/FindMyDevice", 0, n17, 1},
	{"Foundation", "/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation", "/usr/lib/swift/libswiftFoundation.dylib", n18, 21},
	{"SPShared", "/System/Library/PrivateFrameworks/SPShared.framework/Versions/A/SPShared", 0, n19, 1},
	{"ScreenContinuityServices", "/System/Library/PrivateFrameworks/ScreenContinuityServices.framework/Versions/A/ScreenContinuityServices", 0, n20, 3},
	{"TeaDB", "/System/Library/PrivateFrameworks/TeaDB.framework/Versions/A/TeaDB", 0, n21, 24},
	{"TelephonyUI", "/System/iOSSupport/System/Library/PrivateFrameworks/TelephonyUI.framework/Versions/A/TelephonyUI", 0, n22, 2},
	{"libswiftUniformTypeIdentifiers", "/usr/lib/swift/libswiftUniformTypeIdentifiers.dylib", 0, n23, 3},
};
int main(void)
{
	int total = 0, missing = 0;
	setvbuf(stdout, NULL, _IONBF, 0);
	for (unsigned i = 0; i < sizeof libs / sizeof *libs; i++) {
		const struct lib *l = &libs[i];
		void *first = dlopen(l->path, RTLD_NOW), *second = l->second ? dlopen(l->second, RTLD_NOW) : NULL;
		if (!first)
			printf("%s: not loaded: %s\n", l->label, dlerror());
		int gone = 0, fromSecond = 0;
		for (int k = 0; k < l->count; k++) {
			if (first && dlsym(first, l->names[k]))
				continue;
			if (second && dlsym(second, l->names[k])) {
				fromSecond++;
				continue;
			}
			printf("%s: missing %s\n", l->label, l->names[k]);
			gone++;
		}
		printf("%s: %d of %d missing", l->label, gone, l->count);
		if (fromSecond)
			printf(" (%d only in %s)", fromSecond, l->second);
		printf("\n");
		total += l->count;
		missing += gone;
	}
	printf("%d of %d missing\n%s\n", missing, total, missing ? "FAIL" : "PASS");
	return missing != 0;
}
