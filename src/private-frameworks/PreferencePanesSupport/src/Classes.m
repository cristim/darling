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

@interface AccountsPrefFormatter : NSObject {
	id _characterSet;
	id _maxLength;
}
@end
STUBGEN_CLASS_IMPL(AccountsPrefFormatter)
@interface InputDeviceController : NSObject {
	id mEnableLogs;
	id mHelpAnchorName;
	id mLowBatteryHelpAnchorName;
	id mLowBatteryWindow;
}
@end
STUBGEN_CLASS_IMPL(InputDeviceController)
@interface BTPointingDevicePairController : InputDeviceController {
	id mBTAlertIconImage;
	id mBTIsAvailable;
	id mBTKeyboardList;
	id mBTPowerIsOn;
	id mBTWarningView;
	id mBTWarningViewLabel;
	id mBackButton;
	id mDeviceInquiry;
	id mDevicePair;
	id mDevicePairAttemptsCount;
	id mDeviceTable;
	id mIsPairing;
	id mNoDevicesTableLabel;
	id mPairButton;
	id mProgressIndicator;
	id mProgressIndicatorLabel;
	id mSelectedDevice;
	id mTopLabel;
	id mTopLabelDescription;
}
@end
STUBGEN_CLASS_IMPL(BTPointingDevicePairController)
@interface IOServiceObserver : NSObject {
	id mIOConnectIterator;
	id mIOTerminateIterator;
	id mSelector;
	id mTarget;
}
@end
STUBGEN_CLASS_IMPL(IOServiceObserver)
@interface IndicatorImageView : NSObject {
	id mParent;
	id mSavedOrigin;
}
@end
STUBGEN_CLASS_IMPL(IndicatorImageView)
@interface IndicatorSecureTextField : NSObject {
	id mIdicatorImageView;
	id mNoteField;
	id mShowIndicator;
}
@end
STUBGEN_CLASS_IMPL(IndicatorSecureTextField)
@interface IndicatorTextField : NSObject {
	id mIdicatorImageView;
	id mNoteField;
	id mShowIndicator;
}
@end
STUBGEN_CLASS_IMPL(IndicatorTextField)
@interface InputDeviceNibController : NSObject {
	id mContentView;
	id mController;
	id mSetupBTBackButton;
	id mSetupBTButton;
}
@end
STUBGEN_CLASS_IMPL(InputDeviceNibController)
@interface InputDeviceUtil : NSObject {
}
@end
STUBGEN_CLASS_IMPL(InputDeviceUtil)
@interface MTMouseGesturesBackEnd : NSObject {
	id _csManager;
	id _shouldSyncChangesToCloud;
	id _updateBSBlock;
	id _updateBSCounter;
	id _updateDelay;
}
@end
STUBGEN_CLASS_IMPL(MTMouseGesturesBackEnd)
@interface MTTGestureBackEnd : NSObject {
	id _allowToCoalesce;
	id _cachedTrackpadType;
	id _csManager;
	id _enableMTLogging;
	id _mtLogCounter;
	id _shouldSyncChangesToCloud;
	id _updateAppKitBlock;
	id _updateAppKitCounter;
	id _updateBSBlock;
	id _updateBSCounter;
	id _updateDelay;
}
@end
STUBGEN_CLASS_IMPL(MTTGestureBackEnd)
@interface MultitouchDeviceObserver : NSObject {
}
@end
STUBGEN_CLASS_IMPL(MultitouchDeviceObserver)
@interface NSTickLabelsView : NSObject {
	id fSlider;
	id fTickLabelFontAttributes;
	id fTickLabels;
}
@end
STUBGEN_CLASS_IMPL(NSTickLabelsView)
@interface NSUpActionSlider : NSObject {
	id fTickLabels;
	id fTickLabelsView;
	id fUpAction;
	id fUpTarget;
}
@end
STUBGEN_CLASS_IMPL(NSUpActionSlider)
@interface PPFTableRowView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPFTableRowView)
@interface PPFlexibleSpaceSpecifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPFlexibleSpaceSpecifier)
@interface PPGesture : NSObject {
	id mChoicePopupAlignment;
	id mChoicesArray;
	id mEnabled;
	id mHasCheckbox;
	id mHasChoices;
	id mHasOptions;
	id mIsGroup;
	id mLabel;
	id mMovieChapterName;
	id mMovieName;
	id mName;
	id mNibFileName;
	id mNote;
	id mState;
	id mSupportsMixedState;
}
@end
STUBGEN_CLASS_IMPL(PPGesture)
@interface PPGestureChoicesPopupCell : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPGestureChoicesPopupCell)
@interface PPGestureMovieView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPGestureMovieView)
@interface PPGestureRow : NSObject {
	id mEnableGestureButton;
	id mGesture;
	id mGestureChoices;
	id mGestureLabel;
	id mGestureName;
	id mGestureOptions;
	id mGestureRowView;
	id mGroupRowView;
	id mGroupTitle;
	id mMovieView;
	id mUIEnabled;
}
@end
STUBGEN_CLASS_IMPL(PPGestureRow)
@interface PPGestureView : NSObject {
	id mAnimatingRect;
	id mAnimationPercent;
	id mAnimationStartRect;
	id mAnimationStartTime;
	id mAnimationTimer;
	id mAnimationTotalTime;
	id mGradient;
	id mSelectedRect;
	id mSelectionType;
}
@end
STUBGEN_CLASS_IMPL(PPGestureView)
@interface PPGestureViewController : NSObject {
	id mAVAsset;
	id mAVPlayer;
	id mAVPlayerObserverDict;
	id mChapterPlaybackCompleteBlock;
	id mChapters;
	id mDidRegisterForFirstResponder;
	id mGestureTableTrackingArea;
	id mGestureTableView;
	id mGesturesArray;
	id mMoviewNotes;
	id mMoviewView;
	id mMoviewViewPlaceholder;
	id mPlayMovieWhenReady;
	id mPlayingChapterIndex;
	id mPlayingChapters;
	id mSelectedGestureRow;
	id mUseNewUI;
	id mUserDidSelectGestureBlock;
}
@end
STUBGEN_CLASS_IMPL(PPGestureViewController)
@interface PPProgressSpecifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPProgressSpecifier)
@interface PPSGestureRow : PPGestureRow {
	id _prepareChoicePopupOnce;
}
@end
STUBGEN_CLASS_IMPL(PPSGestureRow)
@interface PPSGestureRowView : NSObject {
	id _checkbox;
	id _label;
}
@end
STUBGEN_CLASS_IMPL(PPSGestureRowView)
@interface PPSecPrivacyExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSecPrivacyExtension)
@interface PPSecPrivacyExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSecPrivacyExtensionContext)
@interface PPSecPrivacyExtensionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSecPrivacyExtensionManager)
@interface PPSecPrivacyHostExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSecPrivacyHostExtensionContext)
@interface PPSecPrivacyViewController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSecPrivacyViewController)
@interface PPSharingServiceExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSharingServiceExtension)
@interface PPSharingServiceExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSharingServiceExtensionContext)
@interface PPSharingServiceExtensionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSharingServiceExtensionManager)
@interface PPSharingServiceHostExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSharingServiceHostExtensionContext)
@interface PPSharingServiceViewController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSharingServiceViewController)
@interface PPSpecifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifier)
@interface PPSpecifierExtension : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierExtension)
@interface PPSpecifierExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierExtensionContext)
@interface PPSpecifierExtensionHostManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierExtensionHostManager)
@interface PPSpecifierExtensionItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierExtensionItem)
@interface PPSpecifierExtensionManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierExtensionManager)
@interface PPSpecifierHostExtensionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierHostExtensionContext)
@interface PPSpecifierScrollView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierScrollView)
@interface PPSpecifierTableCellView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierTableCellView)
@interface PPSpecifierTableViewController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierTableViewController)
@interface PPSpecifierViewController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(PPSpecifierViewController)
@interface ValidSubrangeSlider : NSUpActionSlider {
}
@end
STUBGEN_CLASS_IMPL(ValidSubrangeSlider)
@interface ValidSubrangeSliderCell : NSObject {
	id _maxValidValue;
	id _minValidValue;
	id _validRangeBarColor;
}
@end
STUBGEN_CLASS_IMPL(ValidSubrangeSliderCell)
@interface WallpaperUtils : NSObject {
}
@end
STUBGEN_CLASS_IMPL(WallpaperUtils)
