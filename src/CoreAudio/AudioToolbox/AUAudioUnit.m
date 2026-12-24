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

// AUAudioUnit for units implemented by a subclass in this process
// (AUAudioUnit.h, AUAudioUnitImplementation.h). Version 2 components are
// bridged in AUAudioUnitV2.m.

#ifdef __OBJC2__

#import "AUAudioUnitInternal.h"
#import <dispatch/dispatch.h>
#import <objc/runtime.h>
#import <stdatomic.h>
#import <stddef.h>
#import <string.h>

#define EVENT_SLOTS 256
#define OBSERVER_SLOTS 32

enum { EventFree, EventWriting, EventReady, EventTaken };

typedef struct {
	atomic_int state;
	uint64_t order;
	AURenderEvent event;
} AUEventSlot;

// Everything a render block needs, so that it keeps no reference to the unit.
__attribute__((visibility("hidden")))
@interface AUAudioUnitState : NSObject {
@public
	atomic_bool allocated;
	AUAudioFrameCount renderFrames;
	NSInteger outputBusCount;
	AUEventSlot events[EVENT_SLOTS];
	atomic_uint_fast64_t eventOrder;
	_Atomic(void *) observers[OBSERVER_SLOTS];
	NSInteger observerTokens[OBSERVER_SLOTS];
	NSInteger lastToken;
	// A render may still be calling a removed observer; released with the render resources.
	NSMutableArray *removedObservers;

	AudioComponentDescription description;
	AudioComponent component;
	AUAudioFrameCount maximumFrames;
	AUAudioUnitBusArray *inputBusses;
	AUAudioUnitBusArray *outputBusses;
	AUParameterTree *parameterTree;
	AUAudioUnitPreset *currentPreset;
	NSString *contextName;
	AUHostMusicalContextBlock musicalContextBlock;
	AUHostTransportStateBlock transportStateBlock;
	NSInteger renderQuality;
	BOOL bypass;
	BOOL offline;
}
@end

@implementation AUAudioUnitState

- (void) dealloc {
	for (int i = 0; i < OBSERVER_SLOTS; i++)
		[(id) atomic_load(&observers[i]) release];
	[removedObservers release];
	[inputBusses release];
	[outputBusses release];
	[parameterTree release];
	[currentPreset release];
	[contextName release];
	[musicalContextBlock release];
	[transportStateBlock release];
	[super dealloc];
}

@end

#define UNIT ((AUAudioUnitState *) _impl)

// A place for the caller to fill and then mark EventReady, or NULL.
static AUEventSlot *AUClaimSlot(AUAudioUnitState *state) {
	for (int i = 0; i < EVENT_SLOTS; i++) {
		AUEventSlot *slot = &state->events[i];
		int expected = EventFree;

		if (!atomic_compare_exchange_strong(&slot->state, &expected, EventWriting))
			continue;
		slot->order = atomic_fetch_add(&state->eventOrder, 1);
		return slot;
	}
	// GUESS: an event that does not fit the queue is dropped; the render thread may be the caller.
	return NULL;
}

static void AUScheduleEvent(AUAudioUnitState *state, AUEventSampleTime time, AUAudioFrameCount ramp, AUParameterAddress address, AUValue value) {
	AUEventSlot *slot = AUClaimSlot(state);

	if (!slot)
		return;
	slot->event.parameter = (AUParameterEvent) {
		.eventSampleTime = time,
		.eventType = ramp ? AURenderEventParameterRamp : AURenderEventParameter,
		.rampDurationSampleFrames = ramp,
		.parameterAddress = address,
		.value = value,
	};
	atomic_store(&slot->state, EventReady);
}

static AUEventSlot *AUSlotOfEvent(AURenderEvent *event) {
	return (AUEventSlot *) ((char *) event - offsetof(AUEventSlot, event));
}

// 0 for a data byte and for system exclusive, which are not queued.
static NSInteger AUMIDIMessageLength(uint8_t status) {
	if (status < 0x80 || status == 0xf0 || status == 0xf7)
		return 0;
	if (status < 0xf0)
		return (status & 0xe0) == 0xc0 ? 2 : 3;
	if (status == 0xf2)
		return 3;
	return status == 0xf1 || status == 0xf3 ? 2 : 1;
}

// One event for each message; stops at what is no complete message.
static void AUScheduleMIDI(AUAudioUnitState *state, AUEventSampleTime time, uint8_t cable, NSInteger length, const uint8_t *bytes) {
	NSInteger count;

	for (NSInteger offset = 0; offset < length; offset += count) {
		count = AUMIDIMessageLength(bytes[offset]);
		if (!count || count > length - offset)
			return;
		for (NSInteger i = 1; i < count; i++) {
			if (bytes[offset + i] & 0x80)
				return;
		}

		AUEventSlot *slot = AUClaimSlot(state);

		if (!slot)
			return;
		slot->event.MIDI = (AUMIDIEvent) {
			.eventSampleTime = time,
			.eventType = AURenderEventMIDI,
			.length = count,
			.cable = cable,
		};
		memcpy(slot->event.MIDI.data, bytes + offset, count);
		atomic_store(&slot->state, EventReady);
	}
}

// Links the events due before the end of this render cycle, ordered by time, then by scheduling order.
static const AURenderEvent *AUTakeEvents(AUAudioUnitState *state, AUEventSampleTime start, AUAudioFrameCount frames) {
	AURenderEvent *head = NULL;

	for (int i = 0; i < EVENT_SLOTS; i++) {
		AUEventSlot *slot = &state->events[i];
		int expected = EventReady;

		if (!atomic_compare_exchange_strong(&slot->state, &expected, EventTaken))
			continue;

		AUEventSampleTime time = slot->event.head.eventSampleTime;

		// The 2^32 values from AUEventSampleTimeImmediate on are offsets into this cycle.
		if (time < 0 && time >= AUEventSampleTimeImmediate)
			slot->event.head.eventSampleTime = time = start + (time - AUEventSampleTimeImmediate);
		if (time >= start + (AUEventSampleTime) frames) {
			atomic_store(&slot->state, EventReady);
			continue;
		}

		AURenderEvent **link = &head;

		while (*link && ((*link)->head.eventSampleTime < time
				|| ((*link)->head.eventSampleTime == time && AUSlotOfEvent(*link)->order < slot->order)))
			link = &(*link)->head.next;
		slot->event.head.next = *link;
		*link = &slot->event;
	}
	return head;
}

static void AUReleaseEvents(AUAudioUnitState *state, int from) {
	for (int i = 0; i < EVENT_SLOTS; i++) {
		int expected = from;

		atomic_compare_exchange_strong(&state->events[i].state, &expected, EventFree);
	}
}

static void AUNotifyObservers(AUAudioUnitState *state, AudioUnitRenderActionFlags flags, const AudioTimeStamp *timestamp, AUAudioFrameCount frames, NSInteger bus) {
	for (int i = 0; i < OBSERVER_SLOTS; i++) {
		AURenderObserver observer = (AURenderObserver) atomic_load(&state->observers[i]);

		if (observer)
			observer(flags, timestamp, frames, bus);
	}
}

// Version 3 components by AudioComponent; guarded by @synchronized of the dictionary.
static NSMutableDictionary *AURegisteredClasses(void) {
	static NSMutableDictionary *classes;
	static dispatch_once_t once;

	dispatch_once(&once, ^{
		classes = [[NSMutableDictionary alloc] init];
	});
	return classes;
}

// The components exist only to be found; AUAudioUnit instantiates the class itself.
static AudioComponentPlugInInterface *AUNoPlugIn(const AudioComponentDescription *description) {
	return NULL;
}

@implementation AUAudioUnit

+ (void) registerSubclass: (Class) cls asComponentDescription: (AudioComponentDescription) description name: (NSString *) name version: (uint32_t) version {
	if (cls == [AUAudioUnit class] || ![cls isSubclassOfClass: [AUAudioUnit class]] || !name)
		[NSException raise: NSInvalidArgumentException format: @"+registerSubclass: needs a subclass of AUAudioUnit and a name"];

	AudioComponent component = AudioComponentRegister(&description, (CFStringRef) name, version, AUNoPlugIn);
	NSMutableDictionary *classes = AURegisteredClasses();

	if (component) {
		@synchronized (classes) {
			[classes setObject: cls forKey: [NSValue valueWithPointer: component]];
		}
	} else {
		NSLog(@"AUAudioUnit: could not register %@ as \"%@\"", cls, name);
	}
}

- (instancetype) initWithComponentDescription: (AudioComponentDescription) description options: (AudioComponentInstantiationOptions) options error: (NSError **) outError {
	AudioComponent component = AudioComponentFindNext(NULL, &description);
	NSMutableDictionary *classes = AURegisteredClasses();
	Class registered = Nil;

	if (component) {
		@synchronized (classes) {
			registered = [classes objectForKey: [NSValue valueWithPointer: component]];
		}
	}
	// AUAudioUnit itself stands for whatever implements the component.
	if (object_getClass(self) == [AUAudioUnit class]) {
		[self release];
		if (registered)
			return [[registered alloc] initWithComponentDescription: description options: options error: outError];
		if (!component) {
			AUAudioUnitSetError(outError, -3000); // invalidComponentID
			return nil;
		}
		return (id) [[AUAudioUnitV2Bridge alloc] initWithComponentDescription: description options: options error: outError];
	}

	self = [super init];
	if (self) {
		_impl = [[AUAudioUnitState alloc] init];
		UNIT->description = description;
		UNIT->component = component;
		UNIT->maximumFrames = 1156; // GUESS: the default of the version 2 units here
		UNIT->renderQuality = 127; // GUESS: kRenderQuality_Max
		UNIT->removedObservers = [[NSMutableArray alloc] init];
		AUAudioUnitSetError(outError, noErr);
	}
	return self;
}

- (instancetype) initWithComponentDescription: (AudioComponentDescription) description error: (NSError **) outError {
	return [self initWithComponentDescription: description options: 0 error: outError];
}

+ (void) instantiateWithComponentDescription: (AudioComponentDescription) description options: (AudioComponentInstantiationOptions) options completionHandler: (void (^)(AUAudioUnit *, NSError *)) handler {
	Class cls = self;

	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
		@autoreleasepool {
			NSError *error = nil;
			AUAudioUnit *unit = [[cls alloc] initWithComponentDescription: description options: options error: &error];

			handler([unit autorelease], unit ? nil : error);
		}
	});
}

- (void) dealloc {
	if (_impl) {
		atomic_store(&UNIT->allocated, false);
		[_impl release];
	}
	[super dealloc];
}

- (AudioComponentDescription) componentDescription {
	return UNIT->description;
}

- (AudioComponent) component {
	return UNIT->component;
}

- (NSString *) componentName {
	CFStringRef name = NULL;

	if (!UNIT->component || AudioComponentCopyName(UNIT->component, &name) != noErr)
		return nil;
	return [(NSString *) name autorelease];
}

// Component names have the form "Manufacturer: Unit".
- (NSString *) audioUnitName {
	NSString *name = [self componentName];
	NSRange colon = [name rangeOfString: @": "];

	return colon.length ? [name substringFromIndex: NSMaxRange(colon)] : name;
}

- (NSString *) manufacturerName {
	NSString *name = [self componentName];
	NSRange colon = [name rangeOfString: @": "];

	return colon.length ? [name substringToIndex: colon.location] : nil;
}

- (uint32_t) componentVersion {
	UInt32 version = 0;

	if (UNIT->component)
		AudioComponentGetVersion(UNIT->component, &version);
	return version;
}

- (BOOL) allocateRenderResourcesAndReturnError: (NSError **) outError {
	if (!atomic_load(&UNIT->allocated)) {
		UNIT->renderFrames = [self maximumFramesToRender];
		UNIT->outputBusCount = [[self outputBusses] count];
		atomic_store(&UNIT->allocated, true);
	}
	return AUAudioUnitSetError(outError, noErr);
}

- (void) deallocateRenderResources {
	atomic_store(&UNIT->allocated, false);
	AUReleaseEvents(UNIT, EventReady);
	@synchronized (_impl) {
		[UNIT->removedObservers removeAllObjects];
	}
}

- (BOOL) renderResourcesAllocated {
	return atomic_load(&UNIT->allocated);
}

- (void) setRenderResourcesAllocated: (BOOL) flag {
	atomic_store(&UNIT->allocated, flag);
}

- (void) reset {
	AUReleaseEvents(UNIT, EventReady);
}

- (AUAudioUnitBusArray *) inputBusses {
	@synchronized (self) {
		if (!UNIT->inputBusses)
			UNIT->inputBusses = [[AUAudioUnitBusArray alloc] initWithAudioUnit: self busType: AUAudioUnitBusTypeInput];
	}
	return UNIT->inputBusses;
}

- (AUAudioUnitBusArray *) outputBusses {
	@synchronized (self) {
		if (!UNIT->outputBusses)
			UNIT->outputBusses = [[AUAudioUnitBusArray alloc] initWithAudioUnit: self busType: AUAudioUnitBusTypeOutput];
	}
	return UNIT->outputBusses;
}

- (BOOL) shouldChangeToFormat: (AVAudioFormat *) format forBus: (AUAudioUnitBus *) bus {
	return YES;
}

// A subclass provides this; without it rendering reports an uninitialized unit.
- (AUInternalRenderBlock) internalRenderBlock {
	return nil;
}

- (AURenderBlock) renderBlock {
	AUAudioUnitState *state = UNIT;
	AUInternalRenderBlock render = [self internalRenderBlock];
	AURenderBlock block = ^OSStatus(AudioUnitRenderActionFlags *actionFlags, const AudioTimeStamp *timestamp, AUAudioFrameCount frames, NSInteger bus, AudioBufferList *data, AURenderPullInputBlock pullInput) {
		AudioUnitRenderActionFlags flags = actionFlags ? *actionFlags : 0;

		if (!render || !atomic_load(&state->allocated))
			return kAudioUnitErr_Uninitialized;
		if (frames > state->renderFrames)
			return kAudioUnitErr_TooManyFramesToProcess;
		if (bus < 0 || (state->outputBusCount && bus >= state->outputBusCount))
			return kAudioUnitErr_InvalidElement;

		const AURenderEvent *events = AUTakeEvents(state, (AUEventSampleTime) timestamp->mSampleTime, frames);

		AUNotifyObservers(state, flags | kAudioUnitRenderAction_PreRender, timestamp, frames, bus);
		OSStatus status = render(&flags, timestamp, frames, bus, data, events, pullInput);
		AUReleaseEvents(state, EventTaken);
		if (status != noErr)
			flags |= kAudioUnitRenderAction_PostRenderError;
		AUNotifyObservers(state, flags | kAudioUnitRenderAction_PostRender, timestamp, frames, bus);
		if (actionFlags)
			*actionFlags = flags;
		return status;
	};

	return [[block copy] autorelease];
}

- (AUScheduleParameterBlock) scheduleParameterBlock {
	AUAudioUnitState *state = UNIT;
	AUScheduleParameterBlock block = ^(AUEventSampleTime time, AUAudioFrameCount ramp, AUParameterAddress address, AUValue value) {
		AUScheduleEvent(state, time, ramp, address, value);
	};

	return [[block copy] autorelease];
}

- (AUScheduleMIDIEventBlock) scheduleMIDIEventBlock {
	AUAudioUnitState *state = UNIT;

	if (![self isMusicDeviceOrEffect] && state->description.componentType != kAudioUnitType_MIDIProcessor)
		return nil;

	AUScheduleMIDIEventBlock block = ^(AUEventSampleTime time, uint8_t cable, NSInteger length, const uint8_t *bytes) {
		// GUESS: system exclusive does not fit the three data bytes of an event and is dropped.
		AUScheduleMIDI(state, time, cable, length, bytes);
	};

	return [[block copy] autorelease];
}

- (AUAudioFrameCount) maximumFramesToRender {
	return UNIT->maximumFrames;
}

- (void) setMaximumFramesToRender: (AUAudioFrameCount) frames {
	if (!atomic_load(&UNIT->allocated))
		UNIT->maximumFrames = frames;
}

// Returns 0, which names no observer, when all places are taken.
- (NSInteger) tokenByAddingRenderObserver: (AURenderObserver) observer {
	@synchronized (_impl) {
		for (int i = 0; i < OBSERVER_SLOTS; i++) {
			if (!UNIT->observerTokens[i]) {
				UNIT->observerTokens[i] = ++UNIT->lastToken;
				atomic_store(&UNIT->observers[i], (void *) [observer copy]);
				return UNIT->observerTokens[i];
			}
		}
	}
	NSLog(@"AUAudioUnit: more than %d render observers", OBSERVER_SLOTS);
	return 0;
}

- (void) removeRenderObserver: (NSInteger) token {
	@synchronized (_impl) {
		for (int i = 0; token && i < OBSERVER_SLOTS; i++) {
			if (UNIT->observerTokens[i] == token) {
				id observer = (id) atomic_exchange(&UNIT->observers[i], NULL);

				if (atomic_load(&UNIT->allocated))
					[UNIT->removedObservers addObject: observer];
				[observer release];
				UNIT->observerTokens[i] = 0;
			}
		}
	}
}

- (AUParameterTree *) parameterTree {
	return UNIT->parameterTree;
}

- (void) setParameterTree: (AUParameterTree *) tree {
	[tree retain];
	[UNIT->parameterTree release];
	UNIT->parameterTree = tree;
}

// GUESS: a unit that does not say has no parameters for an overview.
- (NSArray *) parametersForOverviewWithCount: (NSInteger) count {
	return [NSArray array];
}

// Only its change notifications carry meaning.
- (BOOL) allParameterValues {
	return NO;
}

- (BOOL) isMusicDeviceOrEffect {
	OSType type = UNIT->description.componentType;

	return type == kAudioUnitType_MusicDevice || type == kAudioUnitType_MusicEffect;
}

- (NSInteger) virtualMIDICableCount {
	return 0;
}

- (NSDictionary *) fullState {
	AudioComponentDescription description = UNIT->description;
	NSMutableData *data = [NSMutableData data];

	for (AUParameter *parameter in [[self parameterTree] allParameters]) {
		uint64_t address = [parameter address];
		AUValue value = [parameter value];

		[data appendBytes: &address length: sizeof(address)];
		[data appendBytes: &value length: sizeof(value)];
	}
	// GUESS: "data" holds address and value pairs; its real layout is private.
	return [NSDictionary dictionaryWithObjectsAndKeys:
		[NSNumber numberWithUnsignedInt: description.componentType], @"type",
		[NSNumber numberWithUnsignedInt: description.componentSubType], @"subtype",
		[NSNumber numberWithUnsignedInt: description.componentManufacturer], @"manufacturer",
		[NSNumber numberWithUnsignedInt: [self componentVersion]], @"version",
		[[self currentPreset] name] ?: @"", @"name",
		data, @"data", nil];
}

- (void) setFullState: (NSDictionary *) fullState {
	NSData *data = [fullState objectForKey: @"data"];
	const size_t entry = sizeof(uint64_t) + sizeof(AUValue);

	AudioComponentDescription description = UNIT->description;

	// The state of another unit is ignored.
	if (![data isKindOfClass: [NSData class]]
			|| ![[fullState objectForKey: @"type"] isEqual: [NSNumber numberWithUnsignedInt: description.componentType]]
			|| ![[fullState objectForKey: @"subtype"] isEqual: [NSNumber numberWithUnsignedInt: description.componentSubType]]
			|| ![[fullState objectForKey: @"manufacturer"] isEqual: [NSNumber numberWithUnsignedInt: description.componentManufacturer]])
		return;
	[self willChangeValueForKey: @"allParameterValues"];
	for (size_t offset = 0; offset + entry <= [data length]; offset += entry) {
		uint64_t address;
		AUValue value;

		[data getBytes: &address range: NSMakeRange(offset, sizeof(address))];
		[data getBytes: &value range: NSMakeRange(offset + sizeof(address), sizeof(value))];
		[[[self parameterTree] parameterWithAddress: address] setValue: value];
	}
	[self didChangeValueForKey: @"allParameterValues"];
}

- (NSDictionary *) fullStateForDocument {
	return [self fullState];
}

- (void) setFullStateForDocument: (NSDictionary *) fullState {
	[self setFullState: fullState];
}

- (NSArray *) factoryPresets {
	return nil;
}

- (AUAudioUnitPreset *) currentPreset {
	return UNIT->currentPreset;
}

- (void) setCurrentPreset: (AUAudioUnitPreset *) preset {
	[preset retain];
	[UNIT->currentPreset release];
	UNIT->currentPreset = preset;
}

- (NSTimeInterval) latency {
	return 0;
}

- (NSTimeInterval) tailTime {
	return 0;
}

- (NSInteger) renderQuality {
	return UNIT->renderQuality;
}

- (void) setRenderQuality: (NSInteger) quality {
	UNIT->renderQuality = quality;
}

- (BOOL) shouldBypassEffect {
	return UNIT->bypass;
}

- (void) setShouldBypassEffect: (BOOL) bypass {
	UNIT->bypass = bypass;
}

- (BOOL) canProcessInPlace {
	return NO;
}

- (BOOL) isRenderingOffline {
	return UNIT->offline;
}

- (void) setRenderingOffline: (BOOL) offline {
	UNIT->offline = offline;
}

- (NSArray *) channelCapabilities {
	return nil;
}

- (NSString *) contextName {
	return UNIT->contextName;
}

- (void) setContextName: (NSString *) name {
	NSString *copy = [name copy];

	[UNIT->contextName release];
	UNIT->contextName = copy;
}

- (AUHostMusicalContextBlock) musicalContextBlock {
	return UNIT->musicalContextBlock;
}

- (void) setMusicalContextBlock: (AUHostMusicalContextBlock) block {
	AUHostMusicalContextBlock copy = [block copy];

	[UNIT->musicalContextBlock release];
	UNIT->musicalContextBlock = copy;
}

- (AUHostTransportStateBlock) transportStateBlock {
	return UNIT->transportStateBlock;
}

- (void) setTransportStateBlock: (AUHostTransportStateBlock) block {
	AUHostTransportStateBlock copy = [block copy];

	[UNIT->transportStateBlock release];
	UNIT->transportStateBlock = copy;
}

@end

#endif // __OBJC2__
