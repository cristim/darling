// Copyright (C) 2026 Darling developers
//
// Guest test for AVAudioUnitComponent and AVAudioUnitComponentManager:
//   guest-cc.sh -o avfaudio-component-manager tests/avfaudio-component-manager.m \
//     -framework Foundation -framework AVFAudio -framework AudioToolbox

#import <AVFAudio/AVFAudio.h>
#import <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <unistd.h>

static int g_failures = 0;

#define CHECK(cond) do { \
	if (!(cond)) { \
		printf("FAIL %d: %s\n", __LINE__, #cond); \
		g_failures++; \
	} \
} while (0)

static AudioComponentPlugInInterface *dummyFactory(const AudioComponentDescription *inDesc)
{
	(void)inDesc;
	return NULL;
}

static void testSingleton(void)
{
	AVAudioUnitComponentManager *mgr1 = [AVAudioUnitComponentManager sharedAudioUnitComponentManager];
	AVAudioUnitComponentManager *mgr2 = [AVAudioUnitComponentManager sharedAudioUnitComponentManager];
	CHECK(mgr1 != nil);
	CHECK(mgr1 == mgr2);
}

static void testWildcardAndBuiltinOutput(void)
{
	AVAudioUnitComponentManager *mgr = [AVAudioUnitComponentManager sharedAudioUnitComponentManager];

	AudioComponentDescription allDesc = { 0, 0, 0, 0, 0 };
	NSArray<AVAudioUnitComponent *> *all = [mgr componentsMatchingDescription:allDesc];
	CHECK(all != nil);
	CHECK([all count] > 0);
	for (AVAudioUnitComponent *comp in all) {
		CHECK([comp isKindOfClass:[AVAudioUnitComponent class]]);
		CHECK(comp.audioComponent != NULL);
		CHECK(comp.name != nil);
		CHECK(comp.manufacturerName != nil);
		CHECK(comp.typeName != nil);
		CHECK(comp.versionString != nil);
	}

	AudioComponentDescription outDesc = { kAudioUnitType_Output, 0, 0, 0, 0 };
	NSArray<AVAudioUnitComponent *> *outputs = [mgr componentsMatchingDescription:outDesc];
	CHECK(outputs != nil);
	CHECK([outputs count] > 0);
	for (AVAudioUnitComponent *comp in outputs) {
		CHECK(comp.audioComponentDescription.componentType == kAudioUnitType_Output);
		CHECK([comp.typeName isEqualToString:AVAudioUnitTypeOutput]);
		CHECK([comp.localizedTypeName isEqualToString:AVAudioUnitTypeOutput]);
		CHECK([comp.name length] > 0);
		CHECK([comp.manufacturerName length] > 0);
		CHECK([[comp.versionString componentsSeparatedByString:@"."] count] == 3);
		CHECK(comp.passesAUVal == YES);
		CHECK(comp.hasCustomView == NO);
		CHECK(comp.hasMIDIInput == NO);
		CHECK(comp.hasMIDIOutput == NO);
		CHECK(comp.configurationDictionary != nil);
		CHECK([comp supportsNumberInputChannels:0 outputChannels:2] == YES);
		CHECK([comp supportsNumberInputChannels:-1 outputChannels:2] == NO);
	}

	AudioComponentDescription noneDesc = { 'xxxx', 'yyyy', 'zzzz', 0, 0 };
	NSArray<AVAudioUnitComponent *> *none = [mgr componentsMatchingDescription:noneDesc];
	CHECK(none != nil);
	CHECK([none count] == 0);
}

static void testRegisteredComponentProperties(void)
{
	AVAudioUnitComponentManager *mgr = [AVAudioUnitComponentManager sharedAudioUnitComponentManager];

	AudioComponentDescription synthDesc = {
		kAudioUnitType_MusicDevice,
		'tsyn',
		'tvnd',
		kAudioComponentFlag_SandboxSafe,
		0
	};
	AudioComponent synthRef = AudioComponentRegister(&synthDesc, CFSTR("TestVendor: TestSynth"), 0x00010203, dummyFactory);
	CHECK(synthRef != NULL);

	AudioComponentDescription midiDesc = {
		kAudioUnitType_MIDIProcessor,
		'tmid',
		kAudioUnitManufacturer_Apple,
		0,
		0
	};
	AudioComponent midiRef = AudioComponentRegister(&midiDesc, CFSTR("PlainMIDI"), 0x00020001, dummyFactory);
	CHECK(midiRef != NULL);

	AudioComponentDescription synthQuery = { kAudioUnitType_MusicDevice, 'tsyn', 'tvnd', 0, 0 };
	NSArray<AVAudioUnitComponent *> *synths = [mgr componentsMatchingDescription:synthQuery];
	CHECK([synths count] == 1);
	if ([synths count] == 1) {
		AVAudioUnitComponent *c = synths[0];
		CHECK([c.name isEqualToString:@"TestSynth"]);
		CHECK([c.manufacturerName isEqualToString:@"TestVendor"]);
		CHECK([c.typeName isEqualToString:AVAudioUnitTypeMusicDevice]);
		CHECK(c.version == 0x00010203);
		CHECK([c.versionString isEqualToString:@"1.2.3"]);
		CHECK(c.hasMIDIInput == YES);
		CHECK(c.hasMIDIOutput == NO);
		CHECK(c.isSandboxSafe == YES);
		CHECK([c supportsNumberInputChannels:0 outputChannels:2] == YES);
		CHECK([c supportsNumberInputChannels:2 outputChannels:2] == NO);
	}

	AudioComponentDescription midiQuery = { kAudioUnitType_MIDIProcessor, 'tmid', kAudioUnitManufacturer_Apple, 0, 0 };
	NSArray<AVAudioUnitComponent *> *midis = [mgr componentsMatchingDescription:midiQuery];
	CHECK([midis count] == 1);
	if ([midis count] == 1) {
		AVAudioUnitComponent *c = midis[0];
		CHECK([c.name isEqualToString:@"PlainMIDI"]);
		CHECK([c.manufacturerName isEqualToString:AVAudioUnitManufacturerNameApple]);
		CHECK([c.typeName isEqualToString:AVAudioUnitTypeMIDIProcessor]);
		CHECK(c.version == 0x00020001);
		CHECK([c.versionString isEqualToString:@"2.0.1"]);
		CHECK(c.hasMIDIInput == YES);
		CHECK(c.hasMIDIOutput == YES);
		CHECK(c.isSandboxSafe == NO);
		CHECK([c supportsNumberInputChannels:0 outputChannels:0] == YES);
		CHECK([c supportsNumberInputChannels:1 outputChannels:0] == NO);
	}
}

static void testPassingTestAndPredicates(void)
{
	AVAudioUnitComponentManager *mgr = [AVAudioUnitComponentManager sharedAudioUnitComponentManager];

	NSArray<AVAudioUnitComponent *> *outByTest = [mgr componentsPassingTest:^BOOL(AVAudioUnitComponent *comp, BOOL *stop) {
		(void)stop;
		return [comp.typeName isEqualToString:AVAudioUnitTypeOutput];
	}];
	CHECK([outByTest count] > 0);
	for (AVAudioUnitComponent *c in outByTest) {
		CHECK([c.typeName isEqualToString:AVAudioUnitTypeOutput]);
	}

	__block NSUInteger visited = 0;
	NSArray<AVAudioUnitComponent *> *stopped = [mgr componentsPassingTest:^BOOL(AVAudioUnitComponent *comp, BOOL *stop) {
		(void)comp;
		visited++;
		*stop = YES;
		return YES;
	}];
	CHECK(visited == 1);
	CHECK([stopped count] == 1);

	BOOL (^nilBlock)(AVAudioUnitComponent *, BOOL *) = nil;
	NSArray<AVAudioUnitComponent *> *nilTest = [mgr componentsPassingTest:nilBlock];
	CHECK(nilTest != nil && [nilTest count] == 0);

	NSPredicate *typePred = [NSPredicate predicateWithFormat:@"typeName == %@", AVAudioUnitTypeOutput];
	NSArray<AVAudioUnitComponent *> *outByPred = [mgr componentsMatchingPredicate:typePred];
	CHECK([outByPred count] == [outByTest count]);
	for (AVAudioUnitComponent *c in outByPred) {
		CHECK([c.typeName isEqualToString:AVAudioUnitTypeOutput]);
	}

	NSPredicate *mfrPred = [NSPredicate predicateWithFormat:@"manufacturerName == %@", @"TestVendor"];
	NSArray<AVAudioUnitComponent *> *vendorByPred = [mgr componentsMatchingPredicate:mfrPred];
	CHECK([vendorByPred count] == 1);
	if ([vendorByPred count] == 1) {
		CHECK([vendorByPred[0].name isEqualToString:@"TestSynth"]);
	}

	NSPredicate *nilPredicate = nil;
	NSArray<AVAudioUnitComponent *> *nilPred = [mgr componentsMatchingPredicate:nilPredicate];
	CHECK(nilPred != nil && [nilPred count] == 0);
}

static void testTags(void)
{
	AVAudioUnitComponentManager *mgr = [AVAudioUnitComponentManager sharedAudioUnitComponentManager];

	NSArray<NSString *> *stdTags = mgr.standardLocalizedTagNames;
	CHECK(stdTags != nil && [stdTags count] > 0);
	CHECK([stdTags containsObject:AVAudioUnitTypeOutput]);
	CHECK([stdTags containsObject:AVAudioUnitTypeFormatConverter]);
	CHECK([stdTags containsObject:AVAudioUnitTypeMixer]);
	CHECK([stdTags containsObject:AVAudioUnitTypeEffect]);

	NSArray<NSString *> *allMgrTags = mgr.tagNames;
	CHECK(allMgrTags != nil && [allMgrTags count] >= [stdTags count]);
	CHECK([allMgrTags containsObject:AVAudioUnitTypeOutput]);

	AudioComponentDescription outDesc = { kAudioUnitType_Output, 0, 0, 0, 0 };
	NSArray<AVAudioUnitComponent *> *outputs = [mgr componentsMatchingDescription:outDesc];
	CHECK([outputs count] > 0);
	if ([outputs count] > 0) {
		AVAudioUnitComponent *c = outputs[0];
		CHECK([c.userTagNames count] == 0);
		CHECK([c.allTagNames containsObject:AVAudioUnitTypeOutput]);

		c.userTagNames = @[ @"Favorites", @"CustomTag" ];
		CHECK([c.userTagNames count] == 2);
		CHECK([c.userTagNames containsObject:@"Favorites"]);
		CHECK([c.userTagNames containsObject:@"CustomTag"]);
		CHECK([c.allTagNames containsObject:AVAudioUnitTypeOutput]);
		CHECK([c.allTagNames containsObject:@"Favorites"]);
		CHECK([c.allTagNames containsObject:@"CustomTag"]);
	}
}

int main(void)
{
	alarm(30);
	@autoreleasepool {
		testSingleton();
		testWildcardAndBuiltinOutput();
		testRegisteredComponentProperties();
		testPassingTestAndPredicates();
		testTags();
	}
	if (g_failures == 0)
		printf("PASS\n");
	return g_failures ? 1 : 0;
}
