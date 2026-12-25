#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <stdio.h>
#include <string.h>
static const char *names[] = {
	"kUINSUserActivityInternalType",
	"_NSStringFromUIRectEdge",
	"UIAccessibilityButtonShapesEnabled",
	"_UIAccessibilityFullKeyboardAccessEnabled",
	"UIAccessibilityIsBoldTextEnabled",
	"UIAccessibilityIsOnOffSwitchLabelsEnabled",
	"UIAccessibilityIsVideoAutoplayEnabled",
	"UIAccessibilityPrefersCrossFadeTransitions",
	"_UIActivityItemsConfigurationInteractionServicesMenu",
	"_UIActivityItemsConfigurationInteractionShare",
	"UIAnimationDragCoefficient",
	"UIApp",
	"_UIApplicationDeactivationReasonUserInfoKey",
	"_UIApplicationDidRemoveDeactivationReasonNotification",
	"_UIApplicationIsExtension",
	"UIApplicationSuspendedNotification",
	"_UIApplicationWillAddDeactivationReasonNotification",
	"_UIApplicationWillReopenNotification",
	"_UIAXAssignFocusToItem",
	"UICeilToScale",
	"UICeilToViewScale",
	"UICellAccessoryStandardDimensionDisclosure",
	"_UICollectionListLayoutUnavailable",
	"_UICollectionViewListLayoutElementKindSectionFooter",
	"_UICollectionViewListLayoutElementKindSectionHeader",
	"_UICollectionViewListLayoutSectionAutomaticDimension",
	"_UICollectionViewListSectionSeparatorInsetHidden",
	"_UIContentSizeCategoryCompareToContentSizeCategory",
	"_UIContentSizeCategoryIsAccessibilityContentSizeCategory",
	"_UICreateScreenUIImage",
	"UIDistanceBetweenPoints",
	"UIEdgeInsetsAdd",
	"UIEdgeInsetsMakeWithEdges",
	"UIEdgeInsetsNull",
	"UIEdgeInsetsReplace",
	"UIEdgeInsetsSubtract",
	"_UIEnhancedMainMenuEnabled",
	"UIFloorToViewScale",
	"UIFontDescriptorTextStyleCaption1",
	"UIFontDescriptorTextStyleSubheadline",
	"UIFontTextStyleFootnote1",
	"UIFontTextStyleFootnote2",
	"UIFontTextStyleHeadline1",
	"UIFontTextStyleSection1",
	"UIFontTextStyleSection2",
	"UIFontTextStyleSection3",
	"UIFontTextStyleSubhead",
	"UIFontTextStyleSubheadline1",
	"UIFontTextStyleSubheadline2",
	"UIFontTextStyleSubtitle",
	"UIFontTextStyleSubtitle1",
	"UIFontTextStyleSubtitle2",
	"UIFontTextStyleSubtitle3",
	"UIFontTextStyleTitle0",
	"UIFontTextStyleTitle4",
	"UIFontTextStyleTitle5",
	"UIHUDWindowLevel",
	"UIImageDataWriteToSavedPhotosAlbum",
	"_UIImagePickerControllerUserDidRejectItemNotification",
	"UIImageSymbolSizeMedium",
	"UIInterfaceGetContentDisabledAlpha",
	"UIITunesStoreResolvedURLForHTTPURL",
	"UIKeyboardForceOrderOutAutomaticAnimated",
	"UIKeyboardInputModeGetBaseLanguage",
	"UIKeyboardPrivateWillHideNotification",
	"UIKeyboardPrivateWillShowNotification",
	"UIKeyboardRenderDidFinishNotification",
	"UINavigationItemSearchBarPlacementInlineCenterPreferred",
	"UIPointRoundToViewScale",
	"UIPresentationControllerDismissalTransitionDidEndCompletedKey",
	"UIPresentationControllerDismissalTransitionDidEndNotification",
	"UIPresentationControllerDismissalTransitionWillBeginNotification",
	"UIPresentationControllerPresentationTransitionDidEndCompletedKey",
	"UIPresentationControllerPresentationTransitionDidEndNotification",
	"UIPresentationControllerPresentationTransitionWillBeginNotification",
	"UIRectCenteredIntegralRect",
	"UIRectCenteredIntegralRectScale",
	"UIRectCenteredXInRectScale",
	"UIRectCenteredYInRect",
	"UIRectCenteredYInRectScale",
	"UIRectCornerRadiiZero",
	"UIRectFillUsingOperation",
	"UIRectGetCenter",
	"UIRectInset",
	"UIRectRoundToViewScale",
	"UIRoundToScale",
	"UIRoundToScreenScale",
	"UIRoundToViewScale",
	"_UISBHSMainHostWindowDidEndLiveResizeNotification",
	"_UISBHSMainHostWindowDidStartLiveResizeNotification",
	"_UIScaleTransformForAspectFitOfSizeInTargetSize",
	"_UISceneConnectionOptionsSourceApplicationKey",
	"_UISceneDidCompleteSystemSnapshotSequence",
	"_UISceneWillBeginSystemSnapshotSequence",
	"UIScrollTestParametersLengthAutomatic",
	"_UIScrollViewDidEndDeceleratingNotification",
	"_UISheetCornerRadius",
	"_UISheetFormSize",
	"_UISheetMinimumTopInset",
	"_UIShowContextMenuByBuildingFromView",
	"_UISolariumEnabled",
	"UISystemRootDirectory",
	"UITableViewDefaultRowHeight",
	"_UITableViewDefaultSectionCornerRadiusForTraitCollection",
	"UITextFormattingViewControllerBlockquoteComponentKey",
	"UITextFormattingViewControllerFontAttributesComponentKey",
	"UITextFormattingViewControllerListStylesComponentKey",
	"UITextFormattingViewControllerTextColorComponentKey",
	"_UITextViewportLayoutControllerDidLayoutNotification",
	"_UIUHASMainHostWindowDidBecomeFrontmostNotification",
	"_UIUHASMainHostWindowDidBecomeOccludedNotification",
	"_UIUHASMainHostWindowDidBecomeVisibleNotification",
	"_UIUHASMainHostWindowDidLoseFrontmostNotification",
	"UIWindowDidRotateNotification",
	"_UIWindowSceneDidBecomeVisibleNotification",
	"_UIWindowSceneDidBeginLiveResizeNotification",
	"_UIWindowSceneDidEndLiveResizeNotification",
	"_UIWindowSceneSessionRoleCarPlay",
	"_UIWindowSceneSessionTypeCoverSheet",
};
static int looksLikeString(const char *n)
{
	return strstr(n, "Notification") || strstr(n, "Key") || strstr(n, "TextStyle") || strstr(n, "ElementKind")
	       || strstr(n, "SessionRole") || strstr(n, "SessionType") || strstr(n, "InteractionS") || strstr(n, "ActivityInternalType");
}
int main(void)
{
	@autoreleasepool {
		if (!dlopen("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit", RTLD_NOW | RTLD_GLOBAL)) {
			printf("dlopen: %s\n", dlerror());
			return 1;
		}
		for (size_t i = 0; i < sizeof(names) / sizeof(*names); i++) {
			void *p = dlsym(RTLD_DEFAULT, names[i]);
			if (!p) { printf("absent %s\n", names[i]); continue; }
			mach_vm_address_t a = (mach_vm_address_t)p; mach_vm_size_t size = 0;
			vm_region_submap_info_data_64_t info; mach_msg_type_number_t count = VM_REGION_SUBMAP_INFO_COUNT_64;
			natural_t depth = 16;
			kern_return_t kr = mach_vm_region_recurse(mach_task_self(), &a, &size, &depth, (vm_region_recurse_info_t)&info, &count);
			if (kr != KERN_SUCCESS) { printf("unknown %s\n", names[i]); continue; }
			if (info.protection & VM_PROT_EXECUTE) { printf("function %s\n", names[i]); continue; }
			if (looksLikeString(names[i])) {
				printf("string %s = %s\n", names[i], [[*(id const __unsafe_unretained *)p description] UTF8String]);
			} else {
				const double *d = p; const long long *q = p;
				printf("data %s = %g %g %g %g / %lld\n", names[i], d[0], d[1], d[2], d[3], q[0]);
			}
			fflush(stdout);
		}
	}
	return 0;
}
