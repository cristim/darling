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

// AUAudioUnit, its busses, bus arrays and presets (macOS 10.11 and later).

#ifndef AudioToolbox_AUAudioUnit_h
#define AudioToolbox_AUAudioUnit_h

#ifdef __OBJC2__

#import <AudioToolbox/AUParameters.h>

NS_ASSUME_NONNULL_BEGIN

// AVAudioFormat belongs to AVFAudio, which links this framework.
@class AVAudioFormat, AUAudioUnit, AUAudioUnitBus, AUAudioUnitBusArray, AUAudioUnitPreset;

typedef uint32_t AUAudioFrameCount;
typedef uint32_t AUAudioChannelCount;

// Time of a scheduled event in the sample time of the render time stamps.
typedef int64_t AUEventSampleTime;
// "Now"; add up to 2^32-1 for a frame offset into the next render cycle.
static const AUEventSampleTime AUEventSampleTimeImmediate = (AUEventSampleTime) 0xffffffff00000000LL;

typedef void (^AURenderObserver)(AudioUnitRenderActionFlags actionFlags, const AudioTimeStamp *timestamp, AUAudioFrameCount frameCount, NSInteger outputBusNumber);

typedef void (^AUScheduleParameterBlock)(AUEventSampleTime eventSampleTime, AUAudioFrameCount rampDurationSampleFrames, AUParameterAddress parameterAddress, AUValue value);

// One or more complete MIDI messages, each with its status byte; system exclusive comes alone.
typedef void (^AUScheduleMIDIEventBlock)(AUEventSampleTime eventSampleTime, uint8_t cable, NSInteger length, const uint8_t *midiBytes);

typedef OSStatus (^AURenderPullInputBlock)(AudioUnitRenderActionFlags *actionFlags, const AudioTimeStamp *timestamp, AUAudioFrameCount frameCount, NSInteger inputBusNumber, AudioBufferList *inputData);

typedef OSStatus (^AURenderBlock)(AudioUnitRenderActionFlags *actionFlags, const AudioTimeStamp *timestamp, AUAudioFrameCount frameCount, NSInteger outputBusNumber, AudioBufferList *outputData, AURenderPullInputBlock _Nullable pullInputBlock);

typedef BOOL (^AUHostMusicalContextBlock)(double *_Nullable currentTempo, double *_Nullable timeSignatureNumerator, NSInteger *_Nullable timeSignatureDenominator, double *_Nullable currentBeatPosition, NSInteger *_Nullable sampleOffsetToNextBeat, double *_Nullable currentMeasureDownbeatPosition);

typedef NS_OPTIONS(NSUInteger, AUHostTransportStateFlags) {
	AUHostTransportStateChanged = 1,
	AUHostTransportStateMoving = 2,
	AUHostTransportStateRecording = 4,
	AUHostTransportStateCycling = 8
};

typedef BOOL (^AUHostTransportStateBlock)(AUHostTransportStateFlags *_Nullable transportStateFlags, double *_Nullable currentSamplePosition, double *_Nullable cycleStartBeatPosition, double *_Nullable cycleEndBeatPosition);

typedef NS_ENUM(NSInteger, AUAudioUnitBusType) {
	AUAudioUnitBusTypeInput = 1,
	AUAudioUnitBusTypeOutput = 2
};

// An audio unit: a subclass in this process, or a version 2 component.
@interface AUAudioUnit : NSObject {
@private
	id _impl;
}

// The options are accepted; every unit runs in this process.
- (instancetype _Nullable)initWithComponentDescription:(AudioComponentDescription)componentDescription options:(AudioComponentInstantiationOptions)options error:(NSError **)outError;
- (instancetype _Nullable)initWithComponentDescription:(AudioComponentDescription)componentDescription error:(NSError **)outError;

// Calls the handler on an arbitrary queue.
+ (void)instantiateWithComponentDescription:(AudioComponentDescription)componentDescription options:(AudioComponentInstantiationOptions)options completionHandler:(void (^)(AUAudioUnit *_Nullable audioUnit, NSError *_Nullable error))completionHandler;

@property (nonatomic, readonly) AudioComponentDescription componentDescription;
@property (nonatomic, readonly) AudioComponent component;
@property (nonatomic, readonly, copy, nullable) NSString *componentName;
@property (nonatomic, readonly, copy, nullable) NSString *audioUnitName;
@property (nonatomic, readonly, copy, nullable) NSString *manufacturerName;
@property (nonatomic, readonly) uint32_t componentVersion;

- (BOOL)allocateRenderResourcesAndReturnError:(NSError **)outError;
- (void)deallocateRenderResources;
@property (nonatomic, readonly) BOOL renderResourcesAllocated;
- (void)reset;

@property (nonatomic, readonly) AUAudioUnitBusArray *inputBusses;
@property (nonatomic, readonly) AUAudioUnitBusArray *outputBusses;

// Renders through the unit. Fetch it from a control thread.
@property (nonatomic, readonly) AURenderBlock renderBlock;
// Queues parameter changes for the next render; safe on the render thread.
@property (nonatomic, readonly) AUScheduleParameterBlock scheduleParameterBlock;
// Queues MIDI messages like the above; nil unless the unit is a music device, music effect or MIDI processor.
@property (nonatomic, readonly, nullable) AUScheduleMIDIEventBlock scheduleMIDIEventBlock;
// Ignored while render resources are allocated.
@property (nonatomic) AUAudioFrameCount maximumFramesToRender;

- (NSInteger)tokenByAddingRenderObserver:(AURenderObserver)observer;
- (void)removeRenderObserver:(NSInteger)token;

@property (nonatomic, retain, nullable) AUParameterTree *parameterTree;
- (NSArray<NSNumber *> *)parametersForOverviewWithCount:(NSInteger)count;
// Observed to learn that any parameter value may have changed.
@property (nonatomic, readonly) BOOL allParameterValues;

@property (nonatomic, readonly, getter=isMusicDeviceOrEffect) BOOL musicDeviceOrEffect;
@property (nonatomic, readonly) NSInteger virtualMIDICableCount;

@property (nonatomic, copy, nullable) NSDictionary<NSString *, id> *fullState;
@property (nonatomic, copy, nullable) NSDictionary<NSString *, id> *fullStateForDocument;
@property (nonatomic, readonly, copy, nullable) NSArray<AUAudioUnitPreset *> *factoryPresets;
@property (nonatomic, retain, nullable) AUAudioUnitPreset *currentPreset;

@property (nonatomic, readonly) NSTimeInterval latency;
@property (nonatomic, readonly) NSTimeInterval tailTime;
@property (nonatomic) NSInteger renderQuality;
@property (nonatomic) BOOL shouldBypassEffect;
@property (nonatomic, readonly) BOOL canProcessInPlace;
@property (nonatomic, getter=isRenderingOffline) BOOL renderingOffline;
// Pairs of input and output channel counts.
@property (nonatomic, readonly, copy, nullable) NSArray<NSNumber *> *channelCapabilities;
@property (nonatomic, copy, nullable) NSString *contextName;

// Set by the host, called by the unit while rendering.
@property (nonatomic, copy, nullable) AUHostMusicalContextBlock musicalContextBlock;
@property (nonatomic, copy, nullable) AUHostTransportStateBlock transportStateBlock;

@end

// A version 2 audio unit as an AUAudioUnit. A subclass initializes with the
// description of a version 2 component.
@interface AUAudioUnitV2Bridge : AUAudioUnit

@property (nonatomic, readonly) AudioUnit audioUnit;

@end

// One input or output of an audio unit.
@interface AUAudioUnitBus : NSObject {
@private
	id _impl;
}

- (instancetype _Nullable)initWithFormat:(AVAudioFormat *)format error:(NSError **)outError;

@property (nonatomic, readonly) AVAudioFormat *format;
- (BOOL)setFormat:(AVAudioFormat *)format error:(NSError **)outError;

@property (nonatomic, getter=isEnabled) BOOL enabled;
@property (nonatomic, copy, nullable) NSString *name;
@property (nonatomic, readonly) NSUInteger index;
@property (nonatomic, readonly) AUAudioUnitBusType busType;
@property (nonatomic, readonly, assign) AUAudioUnit *ownerAudioUnit;
@property (nonatomic, copy, nullable) NSArray<NSNumber *> *supportedChannelCounts;
@property (nonatomic) AUAudioChannelCount maximumChannelCount;
@property (nonatomic, copy, nullable) NSArray<NSNumber *> *supportedChannelLayoutTags;
@property (nonatomic) NSTimeInterval contextPresentationLatency;

@end

// The busses of one direction of an audio unit.
@interface AUAudioUnitBusArray : NSObject <NSFastEnumeration> {
@private
	id _impl;
}

- (instancetype)initWithAudioUnit:(AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType busses:(NSArray<AUAudioUnitBus *> *)busArray;
- (instancetype)initWithAudioUnit:(AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType;

@property (nonatomic, readonly) NSUInteger count;
- (AUAudioUnitBus *)objectAtIndexedSubscript:(NSUInteger)index;
@property (nonatomic, readonly, getter=isCountChangeable) BOOL countChangeable;
- (BOOL)setBusCount:(NSUInteger)count error:(NSError **)outError;

// Observes a property of every bus, including busses added later.
- (void)addObserverToAllBusses:(NSObject *)observer forKeyPath:(NSString *)keyPath options:(NSKeyValueObservingOptions)options context:(void *_Nullable)context;
- (void)removeObserver:(NSObject *)observer fromAllBussesForKeyPath:(NSString *)keyPath context:(void *_Nullable)context;

@property (nonatomic, readonly, assign) AUAudioUnit *ownerAudioUnit;
@property (nonatomic, readonly) AUAudioUnitBusType busType;

@end

@interface AUAudioUnitPreset : NSObject <NSSecureCoding> {
@private
	NSInteger _number;
	NSString *_name;
}

@property (nonatomic) NSInteger number;
@property (nonatomic, copy) NSString *name;

@end

NS_ASSUME_NONNULL_END

#endif // __OBJC2__

#endif // AudioToolbox_AUAudioUnit_h
