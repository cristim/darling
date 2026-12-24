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
// not handled here.

#ifdef __OBJC2__

#import "AUAudioUnitInternal.h"
#import <dispatch/dispatch.h>
#import <objc/runtime.h>
#import <stdatomic.h>

// The state of a unit.
@interface AUAudioUnitState : NSObject {
@public
	atomic_bool allocated;
	AUAudioFrameCount renderFrames;
	NSInteger outputBusCount;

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
		AUAudioUnitSetError(outError, -3000); // invalidComponentID
		return nil;
	}

	self = [super init];
	if (self) {
		_impl = [[AUAudioUnitState alloc] init];
		UNIT->description = description;
		UNIT->component = component;
		UNIT->maximumFrames = 1156; // GUESS: the default of the version 2 units here
		UNIT->renderQuality = 127; // GUESS: kRenderQuality_Max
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
		[UNIT->inputBusses detachOwner];
		[UNIT->outputBusses detachOwner];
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
}

- (BOOL) renderResourcesAllocated {
	return atomic_load(&UNIT->allocated);
}

- (void) reset {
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

- (AUAudioFrameCount) maximumFramesToRender {
	return UNIT->maximumFrames;
}

- (void) setMaximumFramesToRender: (AUAudioFrameCount) frames {
	if (!atomic_load(&UNIT->allocated))
		UNIT->maximumFrames = frames;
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
