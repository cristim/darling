/*
 This file is part of Darling.

 Copyright (C) 2025-2026 Darling Developers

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

#import <AVFAudio/AVAudioUnitComponentManager.h>
#import "AVAudioUnitComponentInternal.h"
#import "AVFAudioStub.h"
#include <dispatch/dispatch.h>

@implementation AVAudioUnitComponentManager

+ (instancetype)sharedAudioUnitComponentManager
{
    static AVAudioUnitComponentManager *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[self alloc] init];
    });
    return sharedInstance;
}

- (NSArray<AVAudioUnitComponent *> *)componentsMatchingDescription:(AudioComponentDescription)desc
{
    NSMutableArray<AVAudioUnitComponent *> *results = [NSMutableArray array];
    AudioComponent comp = NULL;
    while ((comp = AudioComponentFindNext(comp, &desc)) != NULL) {
        AVAudioUnitComponent *unitComp = [[AVAudioUnitComponent alloc] _initWithAudioComponent:comp];
        if (unitComp != nil) {
            [results addObject:unitComp];
            [unitComp release];
        }
    }
    return [[results copy] autorelease];
}

- (NSArray<AVAudioUnitComponent *> *)componentsPassingTest:(BOOL (^)(AVAudioUnitComponent *comp, BOOL *stop))testHandler
{
    if (!testHandler)
        return @[];

    AudioComponentDescription allDesc = { 0, 0, 0, 0, 0 };
    NSArray<AVAudioUnitComponent *> *allComponents = [self componentsMatchingDescription:allDesc];
    NSMutableArray<AVAudioUnitComponent *> *results = [NSMutableArray array];
    BOOL stop = NO;
    for (AVAudioUnitComponent *comp in allComponents) {
        if (testHandler(comp, &stop)) {
            [results addObject:comp];
        }
        if (stop)
            break;
    }
    return [[results copy] autorelease];
}

- (NSArray<AVAudioUnitComponent *> *)componentsMatchingPredicate:(NSPredicate *)predicate
{
    if (!predicate)
        return @[];

    AudioComponentDescription allDesc = { 0, 0, 0, 0, 0 };
    NSArray<AVAudioUnitComponent *> *allComponents = [self componentsMatchingDescription:allDesc];
    return [allComponents filteredArrayUsingPredicate:predicate];
}

- (NSArray<NSString *> *)standardLocalizedTagNames
{
    return @[
        AVAudioUnitTypeOutput,
        AVAudioUnitTypeMusicDevice,
        AVAudioUnitTypeMusicEffect,
        AVAudioUnitTypeFormatConverter,
        AVAudioUnitTypeEffect,
        AVAudioUnitTypeMixer,
        AVAudioUnitTypePanner,
        AVAudioUnitTypeGenerator,
        AVAudioUnitTypeOfflineEffect,
        AVAudioUnitTypeMIDIProcessor,
    ];
}

- (NSArray<NSString *> *)tagNames
{
    NSMutableArray<NSString *> *tags = [NSMutableArray arrayWithArray:[self standardLocalizedTagNames]];
    AudioComponentDescription allDesc = { 0, 0, 0, 0, 0 };
    NSArray<AVAudioUnitComponent *> *allComponents = [self componentsMatchingDescription:allDesc];
    for (AVAudioUnitComponent *comp in allComponents) {
        for (NSString *tag in [comp allTagNames]) {
            if ([tag length] > 0 && ![tags containsObject:tag]) {
                [tags addObject:tag];
            }
        }
    }
    return [[tags copy] autorelease];
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
    return AVAudioStubSignature(aSelector);
}

- (void)forwardInvocation:(NSInvocation *)anInvocation
{
    NSLog(@"Stub called: %@ in %@", NSStringFromSelector([anInvocation selector]), [self class]);
}

@end
