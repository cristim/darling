// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-class.h>

// Stub: the other methods of this class are not known.
DARLING_STUB_CLASS_OF(AccountsPrefFormatter, NSFormatter)

@implementation AccountsPrefFormatter (Strings)

// A string is given back, anything else has no text.
- (NSString *)stringForObjectValue:(id)object
{
	return [object isKindOfClass:[NSString class]] ? object : nil;
}

@end
