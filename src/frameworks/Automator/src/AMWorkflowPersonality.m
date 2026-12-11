/*
 This file is part of Darling.

 Copyright (C) 2019 Lubos Dolezel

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

#import <Automator/AMWorkflowPersonality.h>
#import <darling-stub-forwarding.h>
#import <Automator/AMGeneralWorkflowPersonality.h>
#import <Automator/AMApplicationWorkflowPersonality.h>
#import <Automator/Automator.h>
#include <dispatch/dispatch.h>
#import "AMSupport.h"

@implementation AMWorkflowPersonality

// Only the general (plain workflow) and application personalities exist so far.
+ (id)generalWorkflowPersonality
{
    static id general;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        general = [[AMGeneralWorkflowPersonality alloc] init];
    });
    return general;
}

+ (id)applicationWorkflowPersonality
{
    static id application;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        application = [[AMApplicationWorkflowPersonality alloc] init];
    });
    return application;
}

+ (NSArray *)workflowPersonalities
{
    return @[ [self generalWorkflowPersonality], [self applicationWorkflowPersonality] ];
}

+ (id)workflowPersonalityForTypeIdentifier:(NSString *)typeIdentifier
{
    if ([typeIdentifier isEqualToString: AMWorkflowTypeIdentifierApplication])
        return [self applicationWorkflowPersonality];
    if ([typeIdentifier isEqualToString: AMWorkflowTypeIdentifierWorkflow])
        return [self generalWorkflowPersonality];
    return nil;
}

- (BOOL)canSaveWorkflow:(id)workflow atURL:(NSURL *)url forInstallation:(BOOL)install error:(NSError **)error
{
    if (error != NULL)
        *error = AMWorkflowFormatUnsupportedError();
    return NO;
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
    return [super methodSignatureForSelector: aSelector] ?: DarlingStubMethodSignature(aSelector);
}

- (void)forwardInvocation:(NSInvocation *)anInvocation
{
    DarlingStubForwardInvocation(self, anInvocation);
}

+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
    return [super methodSignatureForSelector: aSelector] ?: DarlingStubMethodSignature(aSelector);
}

+ (void)forwardInvocation:(NSInvocation *)anInvocation
{
    DarlingStubForwardInvocation(self, anInvocation);
}

@end
