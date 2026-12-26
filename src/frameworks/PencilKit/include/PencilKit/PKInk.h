/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

#ifndef PENCILKIT_PKINK_H
#define PENCILKIT_PKINK_H

#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NSString *PKInkType NS_TYPED_ENUM;
FOUNDATION_EXPORT PKInkType const PKInkTypePen;
FOUNDATION_EXPORT PKInkType const PKInkTypePencil;
FOUNDATION_EXPORT PKInkType const PKInkTypeMarker;
FOUNDATION_EXPORT PKInkType const PKInkTypeMonoline;
FOUNDATION_EXPORT PKInkType const PKInkTypeFountainPen;
FOUNDATION_EXPORT PKInkType const PKInkTypeWatercolor;
FOUNDATION_EXPORT PKInkType const PKInkTypeCrayon;
FOUNDATION_EXPORT PKInkType const PKInkTypeReed;

NS_SWIFT_NAME(PKInkReference)
@interface PKInk : NSObject <NSCopying, NSSecureCoding>
- (instancetype)initWithInkType:(PKInkType)type color:(NSColor *)color;
@property (nonatomic, readonly) PKInkType inkType;
@property (nonatomic, readonly) NSColor *color;
@end

NS_ASSUME_NONNULL_END

#endif
