/*
 This file is part of Darling.

 Copyright (C) 2026 Darling developers

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/


#import <Foundation/Foundation.h>
#include <dispatch/dispatch.h>

// Workflow documents cannot be read or written: the workflow format is not implemented.
static inline NSError *AMWorkflowFormatUnsupportedError(void)
{
    return [NSError errorWithDomain: NSCocoaErrorDomain code: NSFeatureUnsupportedError
                           userInfo: @{ NSLocalizedDescriptionKey: @"Automator workflow documents are not supported yet." }];
}

// A lazily created shared instance for the registries that are reached through class methods.
#define AM_STUB_SHARED_INSTANCE(name) \
+ (instancetype)name \
{ \
    static id shared; \
    static dispatch_once_t once; \
    dispatch_once(&once, ^{ \
        shared = [[self alloc] init]; \
    }); \
    return shared; \
}
