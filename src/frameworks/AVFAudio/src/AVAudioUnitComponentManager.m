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
#include <string.h>

static BOOL AVAudioIsAudioUnitComponentType(OSType componentType)
{
    switch (componentType) {
    case kAudioUnitType_Output:
    case kAudioUnitType_MusicDevice:
    case kAudioUnitType_MusicEffect:
    case kAudioUnitType_FormatConverter:
    case kAudioUnitType_Effect:
    case kAudioUnitType_Mixer:
    case kAudioUnitType_Panner:
    case kAudioUnitType_Generator:
    case kAudioUnitType_OfflineEffect:
    case kAudioUnitType_MIDIProcessor:
    case kAudioUnitType_RemoteEffect:
    case kAudioUnitType_RemoteGenerator:
    case kAudioUnitType_RemoteInstrument:
    case kAudioUnitType_RemoteMusicEffect:
        return YES;
    default:
        return NO;
    }
}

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

- (instancetype)init
{
    self = [super init];
    if (self) {
        _componentCache = [[NSMutableDictionary alloc] init];
    }
    return self;
}

- (void)dealloc
{
    [_componentCache release];
    [super dealloc];
}

- (nullable AVAudioUnitComponent *)_componentForAudioComponent:(AudioComponent)comp
{
    if (comp == NULL)
        return nil;

    NSValue *key = [NSValue valueWithPointer:comp];
    @synchronized(self) {
        AVAudioUnitComponent *cached = [_componentCache objectForKey:key];
        if (cached != nil) {
            return [[cached retain] autorelease];
        }
    }

    AVAudioUnitComponent *created = [[AVAudioUnitComponent alloc] _initWithAudioComponent:comp];
    if (created == nil)
        return nil;

    @synchronized(self) {
        AVAudioUnitComponent *existing = [_componentCache objectForKey:key];
        if (existing != nil) {
            [created release];
            return [[existing retain] autorelease];
        }
        [_componentCache setObject:created forKey:key];
        return [created autorelease];
    }
}

- (NSArray<AVAudioUnitComponent *> *)componentsMatchingDescription:(AudioComponentDescription)desc
{
    if (desc.componentType != 0 && !AVAudioIsAudioUnitComponentType(desc.componentType))
        return @[];

    NSMutableArray<AVAudioUnitComponent *> *results = [NSMutableArray array];
    AudioComponent comp = NULL;
    while ((comp = AudioComponentFindNext(comp, &desc)) != NULL) {
        AudioComponentDescription compDesc;
        memset(&compDesc, 0, sizeof(compDesc));
        if (AudioComponentGetDescription(comp, &compDesc) != noErr)
            continue;
        if (!AVAudioIsAudioUnitComponentType(compDesc.componentType))
            continue;
        if (desc.componentFlagsMask != 0 &&
            (compDesc.componentFlags & desc.componentFlagsMask) != (desc.componentFlags & desc.componentFlagsMask)) {
            continue;
        }
        AVAudioUnitComponent *unitComp = [self _componentForAudioComponent:comp];
        if (unitComp != nil) {
            [results addObject:unitComp];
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
    return [super methodSignatureForSelector:aSelector] ?: AVAudioStubSignature(aSelector);
}

- (void)forwardInvocation:(NSInvocation *)anInvocation
{
    NSLog(@"Stub called: %@ in %@", NSStringFromSelector([anInvocation selector]), [self class]);
}

@end
