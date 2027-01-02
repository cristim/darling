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

#import <AVFAudio/AVAudioUnitComponent.h>
#import "AVAudioUnitComponentInternal.h"
#import "AVFAudioStub.h"
#include <string.h>

// The values are those observed on macOS 26.7.3.
NSString *const AVAudioUnitManufacturerNameApple = @"Apple";
NSString *const AVAudioUnitTypeOutput = @"Output";
NSString *const AVAudioUnitTypeMusicDevice = @"Music Device";
NSString *const AVAudioUnitTypeMusicEffect = @"Music Effect";
NSString *const AVAudioUnitTypeFormatConverter = @"Format Converter";
NSString *const AVAudioUnitTypeEffect = @"Effect";
NSString *const AVAudioUnitTypeMixer = @"Mixer";
NSString *const AVAudioUnitTypePanner = @"Panner";
NSString *const AVAudioUnitTypeGenerator = @"Generator";
NSString *const AVAudioUnitTypeOfflineEffect = @"Offline Effect";
NSString *const AVAudioUnitTypeMIDIProcessor = @"MIDI Processor";

static NSString *AVAudioFourCharCodeString(OSType code)
{
    if (code == 0)
        return @"";
    unsigned char bytes[4];
    bytes[0] = (unsigned char)((code >> 24) & 0xFF);
    bytes[1] = (unsigned char)((code >> 16) & 0xFF);
    bytes[2] = (unsigned char)((code >> 8) & 0xFF);
    bytes[3] = (unsigned char)(code & 0xFF);
    for (int i = 0; i < 4; i++) {
        if (bytes[i] < 0x20 || bytes[i] > 0x7E) {
            return [NSString stringWithFormat:@"0x%08X", (unsigned int)code];
        }
    }
    return [[[NSString alloc] initWithBytes:bytes length:4 encoding:NSASCIIStringEncoding] autorelease] ?: @"";
}

static NSString *AVAudioTypeNameForComponentType(OSType componentType)
{
    switch (componentType) {
    case kAudioUnitType_Output:
        return AVAudioUnitTypeOutput;
    case kAudioUnitType_MusicDevice:
        return AVAudioUnitTypeMusicDevice;
    case kAudioUnitType_MusicEffect:
        return AVAudioUnitTypeMusicEffect;
    case kAudioUnitType_FormatConverter:
        return AVAudioUnitTypeFormatConverter;
    case kAudioUnitType_Effect:
        return AVAudioUnitTypeEffect;
    case kAudioUnitType_Mixer:
        return AVAudioUnitTypeMixer;
    case kAudioUnitType_Panner:
        return AVAudioUnitTypePanner;
    case kAudioUnitType_Generator:
        return AVAudioUnitTypeGenerator;
    case kAudioUnitType_OfflineEffect:
        return AVAudioUnitTypeOfflineEffect;
    case kAudioUnitType_MIDIProcessor:
        return AVAudioUnitTypeMIDIProcessor;
    default:
        return AVAudioFourCharCodeString(componentType);
    }
}

static NSString *AVAudioManufacturerNameForCode(OSType manufacturer)
{
    if (manufacturer == kAudioUnitManufacturer_Apple)
        return AVAudioUnitManufacturerNameApple;
    return AVAudioFourCharCodeString(manufacturer);
}

@implementation AVAudioUnitComponent

- (nullable instancetype)_initWithAudioComponent:(AudioComponent)component
{
    if (component == NULL) {
        [self release];
        return nil;
    }

    self = [super init];
    if (!self)
        return nil;

    AudioComponentDescription desc;
    memset(&desc, 0, sizeof(desc));
    if (AudioComponentGetDescription(component, &desc) != noErr) {
        [self release];
        return nil;
    }

    _audioComponent = component;
    _audioComponentDescription = desc;

    UInt32 ver = 0;
    if (AudioComponentGetVersion(component, &ver) == noErr) {
        _version = (NSUInteger)ver;
    } else {
        _version = 0;
    }
    unsigned int major = (unsigned int)((_version >> 16) & 0xFFFF);
    unsigned int minor = (unsigned int)((_version >> 8) & 0xFF);
    unsigned int patch = (unsigned int)(_version & 0xFF);
    _versionString = [[NSString alloc] initWithFormat:@"%u.%u.%u", major, minor, patch];

    CFStringRef cfName = NULL;
    NSString *fullName = nil;
    if (AudioComponentCopyName(component, &cfName) == noErr && cfName != NULL) {
        fullName = [(NSString *)cfName copy];
        CFRelease(cfName);
    }

    if (fullName != nil) {
        NSCharacterSet *ws = [NSCharacterSet whitespaceAndNewlineCharacterSet];
        NSRange sep = [fullName rangeOfString:@":"];
        if (sep.location != NSNotFound) {
            NSString *rawMfr = [[fullName substringToIndex:sep.location] stringByTrimmingCharactersInSet:ws];
            NSString *rawName = [[fullName substringFromIndex:NSMaxRange(sep)] stringByTrimmingCharactersInSet:ws];
            if ([rawMfr length] > 0) {
                _manufacturerName = [rawMfr copy];
            } else {
                _manufacturerName = [AVAudioManufacturerNameForCode(desc.componentManufacturer) copy];
            }
            _name = [rawName copy];
        } else {
            _name = [[fullName stringByTrimmingCharactersInSet:ws] copy];
            _manufacturerName = [AVAudioManufacturerNameForCode(desc.componentManufacturer) copy];
        }
        [fullName release];
    } else {
        _name = [@"" copy];
        _manufacturerName = [AVAudioManufacturerNameForCode(desc.componentManufacturer) copy];
    }

    _typeName = [AVAudioTypeNameForComponentType(desc.componentType) copy];
    _localizedTypeName = [_typeName copy];
    _userTagNames = [[NSArray alloc] init];

    return self;
}

- (void)dealloc
{
    [_name release];
    [_typeName release];
    [_localizedTypeName release];
    [_manufacturerName release];
    [_versionString release];
    [_userTagNames release];
    [super dealloc];
}

- (NSString *)name
{
    return _name ?: @"";
}

- (NSString *)typeName
{
    return _typeName ?: @"";
}

- (NSString *)localizedTypeName
{
    return _localizedTypeName ?: @"";
}

- (NSString *)manufacturerName
{
    return _manufacturerName ?: @"";
}

- (NSUInteger)version
{
    return _version;
}

- (NSString *)versionString
{
    return _versionString ?: @"0.0.0";
}

- (AudioComponent)audioComponent
{
    return _audioComponent;
}

- (AudioComponentDescription)audioComponentDescription
{
    return _audioComponentDescription;
}

- (BOOL)hasCustomView
{
    return NO;
}

- (BOOL)hasMIDIInput
{
    OSType t = _audioComponentDescription.componentType;
    return (t == kAudioUnitType_MusicDevice ||
            t == kAudioUnitType_MusicEffect ||
            t == kAudioUnitType_MIDIProcessor);
}

- (BOOL)hasMIDIOutput
{
    return (_audioComponentDescription.componentType == kAudioUnitType_MIDIProcessor);
}

- (BOOL)passesAUVal
{
    return YES;
}

- (BOOL)isSandboxSafe
{
    return (_audioComponentDescription.componentFlags & kAudioComponentFlag_SandboxSafe) != 0;
}

- (NSArray<NSString *> *)userTagNames
{
    @synchronized(self) {
        return [[_userTagNames retain] autorelease] ?: @[];
    }
}

- (void)setUserTagNames:(NSArray<NSString *> *)userTagNames
{
    NSMutableArray<NSString *> *sanitized = [[NSMutableArray alloc] init];
    if ([userTagNames isKindOfClass:[NSArray class]]) {
        for (id elem in userTagNames) {
            if (![elem isKindOfClass:[NSString class]])
                continue;
            NSString *str = (NSString *)elem;
            if ([str length] == 0)
                continue;
            NSString *immutable = [str copy];
            if (![sanitized containsObject:immutable]) {
                [sanitized addObject:immutable];
            }
            [immutable release];
        }
    }
    NSArray<NSString *> *finalCopy = [sanitized copy];
    [sanitized release];
    @synchronized(self) {
        [_userTagNames release];
        _userTagNames = finalCopy;
    }
}

- (NSArray<NSString *> *)allTagNames
{
    NSMutableArray<NSString *> *tags = [NSMutableArray array];
    NSString *typeName = [self typeName];
    if ([typeName length] > 0) {
        [tags addObject:typeName];
    }
    NSArray<NSString *> *userTags = [self userTagNames];
    for (NSString *tag in userTags) {
        if (![tags containsObject:tag]) {
            [tags addObject:tag];
        }
    }
    return [[tags copy] autorelease];
}

- (nullable NSURL *)componentURL
{
    return nil;
}

- (nullable NSURL *)iconURL
{
    return nil;
}

- (NSDictionary<NSString *, id> *)configurationDictionary
{
    return @{};
}

- (BOOL)supportsNumberInputChannels:(NSInteger)numInputChannels outputChannels:(NSInteger)numOutputChannels
{
    if (numInputChannels < 0 || numOutputChannels < 0)
        return NO;
    OSType t = _audioComponentDescription.componentType;
    if ((t == kAudioUnitType_Generator || t == kAudioUnitType_MusicDevice) && numInputChannels > 0)
        return NO;
    if (t == kAudioUnitType_MIDIProcessor && (numInputChannels > 0 || numOutputChannels > 0))
        return NO;
    return YES;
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
