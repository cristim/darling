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

// AUAudioUnitBus, AUAudioUnitBusArray and AUAudioUnitPreset (AUAudioUnit.h).

#ifdef __OBJC2__

#import "AUAudioUnitInternal.h"
#import <objc/objc-internal.h>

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

__attribute__((visibility("hidden")))
@interface AUAudioUnitBusState : NSObject {
@public
	AVAudioFormat *format;
	NSString *name;
	NSArray *supportedChannelCounts;
	NSArray *supportedChannelLayoutTags;
	id owner; // zeroing weak: a host may keep the bus longer than the unit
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
	objc_destroyWeak(&owner);
	[(id) format release];
	[name release];
	[supportedChannelCounts release];
	[supportedChannelLayoutTags release];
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
	objc_storeWeakOrNil(&BUS->owner, owner);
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
	AUAudioUnit *owner = [self ownerAudioUnit];

	if ([owner renderResourcesAllocated])
		return AUAudioUnitSetError(outError, kAudioUnitErr_Initialized);
	if (owner && ![owner shouldChangeToFormat: format forBus: self])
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
	return objc_loadWeak(&BUS->owner);
}

- (NSArray *) supportedChannelCounts {
	return BUS->supportedChannelCounts;
}

- (void) setSupportedChannelCounts: (NSArray *) counts {
	NSArray *copy = [counts copy];

	[BUS->supportedChannelCounts release];
	BUS->supportedChannelCounts = copy;
}

- (NSArray *) supportedChannelLayoutTags {
	return BUS->supportedChannelLayoutTags;
}

- (void) setSupportedChannelLayoutTags: (NSArray *) tags {
	NSArray *copy = [tags copy];

	[BUS->supportedChannelLayoutTags release];
	BUS->supportedChannelLayoutTags = copy;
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

// A KVO registration that applies to every bus of an array.
__attribute__((visibility("hidden")))
@interface AUAudioUnitBusObservation : NSObject {
@public
	NSObject *observer; // not retained, as in key-value observing
	NSString *keyPath;
	NSKeyValueObservingOptions options;
	void *context;
}
@end

@implementation AUAudioUnitBusObservation
- (void) dealloc {
	[keyPath release];
	[super dealloc];
}
@end

__attribute__((visibility("hidden")))
@interface AUAudioUnitBusArrayState : NSObject {
@public
	NSArray *busses;
	NSMutableArray *observations;
	id owner; // zeroing weak: a host may keep the array longer than the unit
	AUAudioUnitBusType busType;
}
@end

@implementation AUAudioUnitBusArrayState
- (void) dealloc {
	objc_destroyWeak(&owner);
	[busses release];
	[observations release];
	[super dealloc];
}
@end

#define ARRAY ((AUAudioUnitBusArrayState *) _impl)

@implementation AUAudioUnitBusArray

- (instancetype) initWithAudioUnit: (AUAudioUnit *) owner busType: (AUAudioUnitBusType) busType busses: (NSArray *) busArray {
	self = [super init];
	if (self) {
		_impl = [[AUAudioUnitBusArrayState alloc] init];
		objc_storeWeakOrNil(&ARRAY->owner, owner);
		ARRAY->busType = busType;
		ARRAY->busses = [[NSArray alloc] init];
		ARRAY->observations = [[NSMutableArray alloc] init];
		[self replaceBusses: busArray];
	}
	return self;
}

- (instancetype) initWithAudioUnit: (AUAudioUnit *) owner busType: (AUAudioUnitBusType) busType {
	return [self initWithAudioUnit: owner busType: busType busses: [NSArray array]];
}

- (void) dealloc {
	for (AUAudioUnitBusObservation *o in ARRAY->observations) {
		for (AUAudioUnitBus *bus in ARRAY->busses)
			[bus removeObserver: o->observer forKeyPath: o->keyPath context: o->context];
	}
	[_impl release];
	[super dealloc];
}

- (void) replaceBusses: (NSArray *) busArray {
	NSArray *old = ARRAY->busses;
	NSArray *replacement = [busArray copy];

	[self willChangeValueForKey: @"count"];
	for (AUAudioUnitBusObservation *o in ARRAY->observations) {
		for (AUAudioUnitBus *bus in old)
			[bus removeObserver: o->observer forKeyPath: o->keyPath context: o->context];
		for (AUAudioUnitBus *bus in replacement)
			[bus addObserver: o->observer forKeyPath: o->keyPath options: o->options context: o->context];
	}
	for (AUAudioUnitBus *bus in old)
		[bus attachToAudioUnit: nil busType: ARRAY->busType index: [bus index]];
	for (NSUInteger i = 0; i < [replacement count]; i++)
		[[replacement objectAtIndex: i] attachToAudioUnit: [self ownerAudioUnit] busType: ARRAY->busType index: i];
	ARRAY->busses = replacement;
	[old release];
	[self didChangeValueForKey: @"count"];
}

- (NSUInteger) count {
	return [ARRAY->busses count];
}

- (AUAudioUnitBus *) objectAtIndexedSubscript: (NSUInteger) index {
	return [ARRAY->busses objectAtIndex: index];
}

- (NSUInteger) countByEnumeratingWithState: (NSFastEnumerationState *) state objects: (id __unsafe_unretained []) buffer count: (NSUInteger) length {
	return [ARRAY->busses countByEnumeratingWithState: state objects: buffer count: length];
}

- (BOOL) isCountChangeable {
	return NO;
}

// New busses take the format of the first one (GUESS).
- (BOOL) setBusCount: (NSUInteger) count error: (NSError **) outError {
	if (count == [self count])
		return AUAudioUnitSetError(outError, noErr);
	if (![self isCountChangeable])
		return AUAudioUnitSetError(outError, kAudioUnitErr_PropertyNotWritable);
	if ([[self ownerAudioUnit] renderResourcesAllocated])
		return AUAudioUnitSetError(outError, kAudioUnitErr_Initialized);

	NSMutableArray *busses = [NSMutableArray arrayWithArray: ARRAY->busses];

	while ([busses count] > count)
		[busses removeLastObject];
	while ([busses count] < count) {
		AUAudioUnitBus *first = [ARRAY->busses count] ? [ARRAY->busses objectAtIndex: 0] : nil;
		AUAudioUnitBus *bus = [[AUAudioUnitBus alloc] initWithFormat: [first format] error: outError];

		if (!bus)
			return NO;
		[busses addObject: bus];
		[bus release];
	}
	[self replaceBusses: busses];
	return AUAudioUnitSetError(outError, noErr);
}

- (void) addObserverToAllBusses: (NSObject *) observer forKeyPath: (NSString *) keyPath options: (NSKeyValueObservingOptions) options context: (void *) context {
	AUAudioUnitBusObservation *o = [[AUAudioUnitBusObservation alloc] init];

	o->observer = observer;
	o->keyPath = [keyPath copy];
	o->options = options;
	o->context = context;
	[ARRAY->observations addObject: o];
	[o release];
	for (AUAudioUnitBus *bus in ARRAY->busses)
		[bus addObserver: observer forKeyPath: keyPath options: options context: context];
}

- (void) removeObserver: (NSObject *) observer fromAllBussesForKeyPath: (NSString *) keyPath context: (void *) context {
	for (NSUInteger i = 0; i < [ARRAY->observations count]; i++) {
		AUAudioUnitBusObservation *o = [ARRAY->observations objectAtIndex: i];

		if (o->observer == observer && o->context == context && [o->keyPath isEqualToString: keyPath]) {
			for (AUAudioUnitBus *bus in ARRAY->busses)
				[bus removeObserver: observer forKeyPath: keyPath context: context];
			[ARRAY->observations removeObjectAtIndex: i];
			return;
		}
	}
}

- (AUAudioUnit *) ownerAudioUnit {
	return objc_loadWeak(&ARRAY->owner);
}

- (AUAudioUnitBusType) busType {
	return ARRAY->busType;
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
