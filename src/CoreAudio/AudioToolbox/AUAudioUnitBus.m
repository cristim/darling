/*
 This file is part of Darling.

 Copyright (C) 2026 Lubos Dolezel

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

// AUAudioUnitBus and AUAudioUnitPreset (AUAudioUnit.h).

#ifdef __OBJC2__

#import "AUAudioUnitInternal.h"

// The one message sent to an AVAudioFormat here.
@interface NSObject (AUAudioUnitFormat)
- (uint32_t)channelCount;
@end

NSError *AUAudioUnitMakeError(OSStatus status) {
	return [NSError errorWithDomain: NSOSStatusErrorDomain code: status userInfo: nil];
}

BOOL AUAudioUnitSetError(NSError **outError, OSStatus status) {
	if (outError)
		*outError = status == noErr ? nil : AUAudioUnitMakeError(status);
	return status == noErr;
}

@interface AUAudioUnitBusState : NSObject {
@public
	AVAudioFormat *format;
	NSString *name;
	NSArray *supportedChannelCounts;
	AUAudioUnit *owner; // not retained; the unit owns its busses
	AUAudioUnitBusType busType;
	NSUInteger index;
	AUAudioChannelCount maximumChannelCount;
	NSTimeInterval contextPresentationLatency;
	BOOL enabled;
	BOOL shouldAllocateBuffer;
}
@end

@implementation AUAudioUnitBusState
- (void) dealloc {
	[(id) format release];
	[name release];
	[supportedChannelCounts release];
	[super dealloc];
}
@end

#define BUS ((AUAudioUnitBusState *) _impl)

@implementation AUAudioUnitBus

- (instancetype) init {
	self = [super init];
	if (self) {
		_impl = [[AUAudioUnitBusState alloc] init];
		BUS->enabled = YES; // GUESS: a new bus is enabled
		BUS->shouldAllocateBuffer = YES;
		BUS->maximumChannelCount = UINT32_MAX; // GUESS: no limit until one is set
	}
	return self;
}

- (instancetype) initWithFormat: (AVAudioFormat *) format error: (NSError **) outError {
	if (!format) {
		AUAudioUnitSetError(outError, kAudioUnitErr_FormatNotSupported);
		[self release];
		return nil;
	}
	self = [self init];
	if (self)
		[self storeFormat: format];
	return self;
}

- (void) dealloc {
	[_impl release];
	[super dealloc];
}

- (void) attachToAudioUnit: (AUAudioUnit *) owner busType: (AUAudioUnitBusType) busType index: (NSUInteger) index {
	BUS->owner = owner;
	BUS->busType = busType;
	BUS->index = index;
}

- (void) storeFormat: (AVAudioFormat *) format {
	[self willChangeValueForKey: @"format"];
	[(id) format retain];
	[(id) BUS->format release];
	BUS->format = format;
	[self didChangeValueForKey: @"format"];
}

- (AVAudioFormat *) format {
	return BUS->format;
}

- (BOOL) setFormat: (AVAudioFormat *) format error: (NSError **) outError {
	AUAudioChannelCount channels = [(id) format channelCount];
	BOOL supported = format != nil && channels <= BUS->maximumChannelCount;

	if (supported && [BUS->supportedChannelCounts count] > 0)
		supported = [BUS->supportedChannelCounts containsObject: [NSNumber numberWithUnsignedInt: channels]];
	if (!supported)
		return AUAudioUnitSetError(outError, kAudioUnitErr_FormatNotSupported);
	if ([BUS->owner renderResourcesAllocated])
		return AUAudioUnitSetError(outError, kAudioUnitErr_Initialized);
	if (BUS->owner && ![BUS->owner shouldChangeToFormat: format forBus: self])
		return AUAudioUnitSetError(outError, kAudioUnitErr_FormatNotSupported);
	[self storeFormat: format];
	return AUAudioUnitSetError(outError, noErr);
}

- (BOOL) isEnabled {
	return BUS->enabled;
}

- (void) setEnabled: (BOOL) enabled {
	BUS->enabled = enabled;
}

- (NSString *) name {
	return BUS->name;
}

- (void) setName: (NSString *) name {
	NSString *copy = [name copy];

	[BUS->name release];
	BUS->name = copy;
}

- (NSUInteger) index {
	return BUS->index;
}

- (AUAudioUnitBusType) busType {
	return BUS->busType;
}

- (AUAudioUnit *) ownerAudioUnit {
	return BUS->owner;
}

- (NSArray *) supportedChannelCounts {
	return BUS->supportedChannelCounts;
}

- (void) setSupportedChannelCounts: (NSArray *) counts {
	NSArray *copy = [counts copy];

	[BUS->supportedChannelCounts release];
	BUS->supportedChannelCounts = copy;
}

- (AUAudioChannelCount) maximumChannelCount {
	return BUS->maximumChannelCount;
}

- (void) setMaximumChannelCount: (AUAudioChannelCount) count {
	BUS->maximumChannelCount = count;
}

- (NSTimeInterval) contextPresentationLatency {
	return BUS->contextPresentationLatency;
}

- (void) setContextPresentationLatency: (NSTimeInterval) latency {
	BUS->contextPresentationLatency = latency;
}

// NO when the audio unit renders into the host's buffers only.
- (BOOL) shouldAllocateBuffer {
	return BUS->shouldAllocateBuffer;
}

- (void) setShouldAllocateBuffer: (BOOL) flag {
	BUS->shouldAllocateBuffer = flag;
}

@end

@implementation AUAudioUnitPreset

+ (BOOL) supportsSecureCoding {
	return YES;
}

- (instancetype) initWithCoder: (NSCoder *) coder {
	self = [super init];
	if (self) {
		_number = [coder decodeIntegerForKey: @"number"];
		_name = [[coder decodeObjectOfClass: [NSString class] forKey: @"name"] copy];
	}
	return self;
}

- (void) encodeWithCoder: (NSCoder *) coder {
	[coder encodeInteger: _number forKey: @"number"];
	[coder encodeObject: _name forKey: @"name"];
}

- (void) dealloc {
	[_name release];
	[super dealloc];
}

- (NSInteger) number {
	return _number;
}

- (void) setNumber: (NSInteger) number {
	_number = number;
}

- (NSString *) name {
	return _name;
}

- (void) setName: (NSString *) name {
	NSString *copy = [name copy];

	[_name release];
	_name = copy;
}

@end

#endif // __OBJC2__
