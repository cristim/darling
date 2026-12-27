// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-class.h>

#define EXPORT extern __attribute__((visibility("default")))
#pragma clang diagnostic ignored "-Wextern-initializer"

// Stubs: the methods of these classes are not known, so no route is suggested.
DARLING_STUB_CLASS(IRCandidate)
DARLING_STUB_CLASS(IRConfiguration)
DARLING_STUB_CLASS(IREvent)
DARLING_STUB_SUBCLASS(IRMediaEvent, IREvent)
DARLING_STUB_CLASS(IRNode)
DARLING_STUB_CLASS(IRServiceParameters)
DARLING_STUB_CLASS(IRServiceToken)
DARLING_STUB_CLASS(IRSession)

EXPORT NSString *const IRContextMediaRouteKey = @"IRContextMediaRouteKey";
