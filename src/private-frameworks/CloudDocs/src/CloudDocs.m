// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>

#define EXPORT extern __attribute__((visibility("default")))
#pragma clang diagnostic ignored "-Wextern-initializer"

EXPORT NSString *const BRCloudDocsErrorDomain = @"BRCloudDocsErrorDomain";

// Stub: the arguments are not known. If one is a pointer for a result, nothing is written there. NULL also reads as NO.
EXPORT void *BRLoggedInUserHasManagedAppleID(void)
{
	NSLog(@"STUB: BRLoggedInUserHasManagedAppleID does nothing");
	return NULL;
}
