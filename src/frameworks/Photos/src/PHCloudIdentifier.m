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

#import <Photos/PHCloudIdentifier.h>
#import <darling-stub-forwarding.h>

@implementation PHCloudIdentifier

+ (BOOL)supportsSecureCoding
{
    return YES;
}

+ (PHCloudIdentifier *)notFoundIdentifier
{
    static PHCloudIdentifier *notFound;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        notFound = [[self alloc] initWithStringValue: @""];
    });
    return notFound;
}

- (instancetype)initWithStringValue:(NSString *)stringValue
{
    if ((self = [super init]))
        _stringValue = [stringValue copy];
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder
{
    return [self initWithStringValue: [coder decodeObjectOfClass: [NSString class] forKey: @"stringValue"]];
}

- (void)encodeWithCoder:(NSCoder *)coder
{
    [coder encodeObject: _stringValue forKey: @"stringValue"];
}

- (id)copyWithZone:(NSZone *)zone
{
    return [self retain];
}

- (void)dealloc
{
    [_stringValue release];
    [super dealloc];
}

- (NSString *)stringValue
{
    return _stringValue;
}

- (BOOL)isEqual:(id)object
{
    return object == self || ([object isKindOfClass: [PHCloudIdentifier class]]
        && [[object stringValue] isEqual: _stringValue]);
}

- (NSUInteger)hash
{
    return [_stringValue hash];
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
