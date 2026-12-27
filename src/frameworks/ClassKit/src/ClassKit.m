// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-class.h>

#define EXPORT extern __attribute__((visibility("default")))
#pragma clang diagnostic ignored "-Wextern-initializer"

// Stubs: the methods of these classes are not implemented, so no context is found and nothing is saved.
DARLING_STUB_CLASS(CLSObject)
DARLING_STUB_SUBCLASS(CLSContext, CLSObject)
DARLING_STUB_CLASS(CLSDataObserver)
DARLING_STUB_CLASS(CLSDataStore)
DARLING_STUB_SUBCLASS(CLSQuery, CLSDataObserver)

EXPORT NSString *const CLSPredicateKeyPathParent = @"parent";

EXPORT const NSInteger CLSContextThumbnailMaximumAllowedDimension = 330;
