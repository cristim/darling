/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

#ifndef SWATTRIBUTIONVIEW_H
#define SWATTRIBUTIONVIEW_H

#import <AppKit/AppKit.h>
#import <SharedWithYou/SWHighlight.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, SWAttributionViewDisplayContext) {
	SWAttributionViewDisplayContextSummary = 0,
	SWAttributionViewDisplayContextDetail,
} API_AVAILABLE(macos(13.0));

typedef NS_ENUM(NSInteger, SWAttributionViewHorizontalAlignment) {
	SWAttributionViewHorizontalAlignmentDefault = 0,
	SWAttributionViewHorizontalAlignmentLeading,
	SWAttributionViewHorizontalAlignmentCenter,
	SWAttributionViewHorizontalAlignmentTrailing,
} API_AVAILABLE(macos(13.0));

typedef NS_ENUM(NSInteger, SWAttributionViewBackgroundStyle) {
	SWAttributionViewBackgroundStyleDefault = 0,
	SWAttributionViewBackgroundStyleColor,
	SWAttributionViewBackgroundStyleMaterial,
} API_AVAILABLE(macos(13.0));

API_AVAILABLE(macos(13.0))
__attribute__((visibility("default")))
@interface SWAttributionView : NSView

@property (nonatomic, strong, nullable) SWHighlight *highlight;
@property (nonatomic) SWAttributionViewDisplayContext displayContext;
@property (nonatomic) SWAttributionViewHorizontalAlignment horizontalAlignment;
@property (nonatomic) SWAttributionViewBackgroundStyle backgroundStyle;
@property (nonatomic) CGFloat preferredMaxLayoutWidth;
@property (nonatomic, readonly, strong) NSMenu *highlightMenu;
@property (nonatomic, copy, nullable) NSString *menuTitleForHideAction;
@property (nonatomic, strong, nullable) NSMenuItem *supplementalMenu;

@end

NS_ASSUME_NONNULL_END

#endif
