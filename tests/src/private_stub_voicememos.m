// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// Names of a private framework that Voice Memos imports, with the results of macOS 26.7.3. It exists only for Mac Catalyst.
// Build on a Mac: clang -fno-objc-arc
// -target x86_64-apple-ios26.0-macabi -isysroot "$(xcrun --show-sdk-path)" private_stub_voicememos.m -framework CoreMedia
// -framework Foundation -framework QuartzCore

#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>
#import <QuartzCore/QuartzCore.h>
#include <dlfcn.h>
#include <float.h>
#include <objc/runtime.h>
#include <math.h>
#include <stdio.h>

#ifndef ROOT
#define ROOT ""
#endif
#define CALL(type, name, ...) ((type (*)(__VA_ARGS__))find(#name))

// A framework, its classes with their superclasses, and its other names
static const char *const frameworks[][3] = {
	{ "/System/iOSSupport/System/Library/PrivateFrameworks/VoiceMemos.framework/VoiceMemos",
		"FragmentConsolidator:NSObject PlaybackVoiceMemoIntent:INIntent RCAnalyticsUtilities:NSObject "
		"RCAppGroupStorage:NSObject RCAssetWriter:AVAssetWriter RCBuiltinRecordingsFolder:NSObject "
		"RCCaptureFormat:NSObject RCCaptureInputWaveformDataSource:RCWaveformDataSource "
		"RCCloudRecording:NSManagedObject RCCloudSyncAccessManager:NSObject RCComposition:NSObject "
		"RCCompositionFragment:NSObject RCCompositionWaveformDataSource:RCWaveformDataSource "
		"RCManagedConfigurationHelper:NSObject RCPersistentContainer:NSObject RCQueryManager:NSObject "
		"RCRegulatoryLogger:NSObject RCSavedRecordingsModel:NSObject RCSpatialAsset:NSObject "
		"RCSSavedRecordingService:NSObject RCVoiceMemoMetadata:NSObject RCWaveform:NSObject "
		"RCWaveformDataSource:NSObject RCWaveformGenerator:NSObject RecordVoiceMemoIntent:INIntent ",
		"RCVoiceMemosAppGroupID RCVoiceMemosBundleID RCVoiceMemosErrorDomain "
		"RCSavedRecordingsModelDidFailToCreateDatabaseNotification RCCloudRecording_EntityName "
		"RCAudioFileExtensionM4A RCAudioFileExtensionQT RCAudioFileExtensionQTA kRCBackgroundContextName "
		"kVMLogCategoryDefault kVMLogCategoryPointsOfInterest kVMLogCategoryRoute kVMLogCategoryService "
		"RCRecordingShareMetadataKeyEnhanceEnabled RCRecordingShareMetadataKeyLayerMix "
		"RCRecordingShareMetadataKeyPlaybackRate RCRecordingShareMetadataKeySkipSilenceEnabled "
		"RCRecordingShareMetadataKeySpeechIsolatorValue kDefaultFetchBatchSize kDefaultSpeechIsolatorValue "
		"NSStringFromRCTimeRange OSLogForCategory RCCaptureDirectoryURL RCCatchTranscriptionDecodingError "
		"RCCloudRecordingsStoreURL RCCurrentMediaTime RCDeviceUnlockedSinceBoot RCDispatchNoSoonerThan "
		"RCGenericError RCGenericErrorWithUnderlyingError RCGetAudioConfiguration RCIsBeingUnitTested "
		"RCIsInternalInstall RCLocalizationNotNeeded RCLocalizedDuration RCLocalizedDurationWithHiddenComponents "
		"RCLocalizedFrameworkString RCLocalizedPlaybackTime RCLocalizedPlaybackTimeWithMinimumComponents "
		"RCNormalizedDecibelValue RCObserveChangesToKeyPath RCObserveChangesToKeyPaths RCOverdubRecordingIsEnabled "
		"RCRecordingsDirectoryURL RCSpatialAudioCaptureAvailable RCSpatialEffectsAreAvailable "
		"RCSpatialFeatureFlagIsEnabled RCStereoRecordingIsAvailable RCTimeRangeConstrainTime "
		"RCTimeRangeContainsRange RCTimeRangeContainsTime RCTimeRangeDelta RCTimeRangeDeltaWithExactPrecision "
		"RCTimeRangeDeltaWithUIPrecision RCTimeRangeEqualToTimeRange RCTimeRangeEverything "
		"RCTimeRangeFromCMTimeRange RCTimeRangeGetMidTime RCTimeRangeIntersectsRange RCTimeRangeIntersectTimeRange "
		"RCTimeRangeInvalid RCTimeRangeMake RCTimeRangeZero RCTranscribeAllAudioTracks "
		"RCTranscriptionFeatureFlagIsEnabled VMAudioWriteDelay " },
};
enum { frameworkCount = sizeof(frameworks) / sizeof(frameworks[0]) };

@interface Watched : NSObject
@property int number;
@end

@implementation Watched
@end

static void *handles[frameworkCount];
static int failures;

static void expect(BOOL right, const char *what)
{
	if (right) return;
	printf("FAIL: %s\n", what);
	failures++;
}

static void *find(const char *name)
{
	for (int i = 0; i < frameworkCount; i++) {
		char wanted[128];
		snprintf(wanted, sizeof(wanted), "%s ", name);
		if (strstr(frameworks[i][2], wanted)) return dlsym(handles[i], name);
	}
	return NULL;
}

static NSArray *words(const char *text)
{
	return [[[NSString stringWithUTF8String:text] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsSeparatedByString:@" "];
}

static void testNames(int i)
{
	for (NSString *each in words(frameworks[i][1])) {
		if (![each length]) continue;
		NSArray *names = [each componentsSeparatedByString:@":"];
		Class class = (Class)dlsym(handles[i], [[@"OBJC_CLASS_$_" stringByAppendingString:[names objectAtIndex:0]] UTF8String]);
		expect(class && [NSStringFromClass(class_getSuperclass(class)) isEqualToString:[names objectAtIndex:1]], [each UTF8String]);
#ifdef DARLING
		// The classes are stubs here: a message that nobody implements gives nil.
		expect(class && ![class performSelector:@selector(darlingTestMessage)], [each UTF8String]);
#endif
	}
	for (NSString *each in words(frameworks[i][2])) expect(![each length] || dlsym(handles[i], [each UTF8String]), [each UTF8String]);
}

typedef struct { double begin, end; } Range;

static void testConstants(void)
{
	static const char *const texts[][2] = {
		{ "RCVoiceMemosAppGroupID", "group.com.apple.VoiceMemos.shared" },
		{ "RCVoiceMemosBundleID", "com.apple.VoiceMemos" },
		{ "RCVoiceMemosErrorDomain", "com.apple.VoiceMemos.ErrorDomain" },
		{ "RCSavedRecordingsModelDidFailToCreateDatabaseNotification", "RCSavedRecordingsModelDidFailToCreateDatabaseNotification" },
		{ "RCCloudRecording_EntityName", "CloudRecording" },
		{ "RCAudioFileExtensionM4A", "m4a" },
		{ "RCAudioFileExtensionQT", "qt" },
		{ "RCAudioFileExtensionQTA", "qta" },
		{ "kRCBackgroundContextName", "background" },
		{ "kVMLogCategoryDefault", "Default" },
		{ "kVMLogCategoryPointsOfInterest", "PointsOfInterest" },
		{ "kVMLogCategoryRoute", "Route" },
		{ "kVMLogCategoryService", "Service" },
	};
	for (int i = 0; i < 13; i++) {
		NSString **text = find(texts[i][0]);
		expect([*text isEqualToString:[NSString stringWithUTF8String:texts[i][1]]], texts[i][0]);
	}
	expect(*(const NSInteger *)find("kDefaultFetchBatchSize") == 100 && *(const float *)find("kDefaultSpeechIsolatorValue") == 0.5, "numbers");
}

static BOOL same(Range a, Range b)
{
	return a.begin == b.begin && a.end == b.end;
}

static void testRanges(void)
{
	const Range zero = *(const Range *)find("RCTimeRangeZero"), all = *(const Range *)find("RCTimeRangeEverything"), invalid = *(const Range *)find("RCTimeRangeInvalid"), range = { 10, 25 };
	expect(same(zero, (Range){ 0, 0 }) && same(all, (Range){ -DBL_MAX, DBL_MAX }) && same(invalid, (Range){ DBL_MAX, -DBL_MAX }), "constant ranges");
	expect(same(CALL(Range, RCTimeRangeMake, double, double)(8, 3), (Range){ 8, 3 }), "make a range");
	expect(same(CALL(Range, RCTimeRangeFromCMTimeRange, CMTimeRange)(CMTimeRangeMake(CMTimeMake(1200, 600), CMTimeMake(1800, 600))), (Range){ 2, 5 }), "range of CoreMedia");

	double (*delta)(Range) = CALL(double, RCTimeRangeDelta, Range), (*shown)(Range) = CALL(double, RCTimeRangeDeltaWithUIPrecision, Range), (*exact)(Range) = CALL(double, RCTimeRangeDeltaWithExactPrecision, Range);
	const Range fine = { 0, 1.23456789 };
	expect(delta(fine) == 1.2346 && shown(fine) == 1.2346 && exact(fine) == 1.23456789 && delta((Range){ 25, 10 }) == -15, "length of a range");
	expect(CALL(double, RCTimeRangeGetMidTime, Range)(range) == 17.5, "middle of a range");

	// Another range, then: equal, intersects, contained, and the intersection with 10 to 25
	const struct { Range other; BOOL equal, meets, inside; Range common; } pairs[] = {
		{ { 10, 25 }, YES, YES, YES, { 10, 25 } }, { { 25, 10 }, NO, YES, YES, invalid }, { { 12, 14 }, NO, YES, YES, { 12, 14 } }, { { 20, 30 }, NO, YES, NO, { 20, 25 } },
		{ { 25, 30 }, NO, YES, NO, { 25, 25 } }, { { 30, 40 }, NO, NO, NO, invalid }, { { -5, 5 }, NO, NO, NO, invalid }, { { 10, 25 + 1e-7 }, YES, YES, NO, { 10, 25 } }, { { 10, 25 + 2e-7 }, NO, YES, NO, { 10, 25 } },
	};
	for (int i = 0; i < 9; i++) {
		char what[64];
		snprintf(what, sizeof(what), "10 to 25 with %g to %g", pairs[i].other.begin, pairs[i].other.end);
		expect(CALL(BOOL, RCTimeRangeEqualToTimeRange, Range, Range)(range, pairs[i].other) == pairs[i].equal && CALL(BOOL, RCTimeRangeIntersectsRange, Range, Range)(range, pairs[i].other) == pairs[i].meets
			&& CALL(BOOL, RCTimeRangeContainsRange, Range, Range)(range, pairs[i].other) == pairs[i].inside && same(CALL(Range, RCTimeRangeIntersectTimeRange, Range, Range)(range, pairs[i].other), pairs[i].common), what);
	}
	BOOL (*contains)(Range, double) = CALL(BOOL, RCTimeRangeContainsTime, Range, double);
	double (*constrain)(Range, double) = CALL(double, RCTimeRangeConstrainTime, Range, double);
	expect(contains(range, 10) && contains(range, 25) && !contains(range, 9.9) && !contains(range, 25.1) && !contains(range, NAN), "time in a range");
	expect(constrain(range, 9.9) == 10 && constrain(range, 17) == 17 && constrain(range, 25.1) == 25 && constrain(range, NAN) == 10, "nearest time of a range");
	NSString *(*text)(Range) = CALL(NSString *, NSStringFromRCTimeRange, Range);
	expect([text(range) isEqualToString:@"[10 - 25]"] && [text((Range){ 1.5, 2.25 }) isEqualToString:@"[1.5 - 2.25]"], "text of a range");
}

static void testTexts(void)
{
	enum { duration, shown, hidden, minimum, playback, hiddenPlayback }; // Functions
	static const struct { double time, longest; int function; NSInteger number; BOOL padded; const char *text; } texts[] = {
		{ 0, 0, duration, 0, NO, "0:00" }, { 5.256, 0, duration, 0, NO, "0:05" }, { 59.6, 0, duration, 0, NO, "0:59" }, { 754.5, 0, duration, 0, NO, "12:34" }, { 3725.75, 0, duration, 0, NO, "1:02:05" }, { 45296.1, 0, duration, 0, NO, "12:34:56" },
		{ 5.256, 0, shown, 0, YES, "00:05" }, { 5.256, 0, shown, 0, NO, "0:05" }, { 61.25, 0, shown, 0, YES, "01:01" }, { 3725.75, 0, shown, 0, YES, "1:02:05" },
		{ 5.256, 0, hidden, 1, YES, "00:05" }, { 61.25, 0, hidden, 1, NO, "1:\u2212\u2212" }, { 754.5, 0, hidden, 1, YES, "12:\u2212\u2212" }, { 3725.75, 0, hidden, 1, NO, "1:02:\u2212\u2212" },
		{ 0, 0, minimum, 2, NO, "00.00" }, { 5.256, 0, minimum, 2, YES, "05.25" }, { 5.256, 0, minimum, 3, YES, "00:05.25" }, { 5.256, 0, minimum, 3, NO, "0:05.25" }, { 3725.75, 0, minimum, 3, NO, "62:05.75" },
		{ 5.256, 0, minimum, 4, YES, "0:00:05.25" }, { 5.256, 0, minimum, 4, NO, "0:0:05.25" }, { 1234.57, 0, minimum, 4, YES, "0:20:34.57" }, { 3725.75, 0, minimum, 4, NO, "1:02:05.75" }, { 45296.1, 0, minimum, 4, YES, "12:34:56.10" },
		{ 5.256, 0, playback, 0, YES, "00:05.25" }, { 5.256, 0, playback, 0, NO, "0:05.25" }, { 3725.75, 0, playback, 0, YES, "62:05.75" },
		{ 5.256, 0, hiddenPlayback, 0, YES, "00:05.\u2212\u2212" }, { 5.256, 0, hiddenPlayback, 0, NO, "0:05.\u2212\u2212" }, { 61.25, 0, hiddenPlayback, 0, NO, "1:\u2212\u2212.\u2212\u2212" }, { 754.5, 0, hiddenPlayback, 0, YES, "12:\u2212\u2212.\u2212\u2212" },
		{ 5.256, 59.9, minimum, 2, NO, "05.25" }, { 5.256, 60, minimum, 2, NO, "0:05.25" }, { 5.256, 3600, minimum, 2, NO, "0:0:05.25" }, { 5.256, 3600, minimum, 3, YES, "0:00:05.25" }, { 3725.75, 4000, minimum, 3, NO, "1:02:05.75" },
		{ 5.256, 4000, playback, 0, YES, "0:00:05.25" }, { 5.256, NAN, playback, 0, YES, "0:00:05.25" }, { 5.256, 4000, hiddenPlayback, 0, YES, "0:00:05.\u2212\u2212" }, { 754.5, 4000, hiddenPlayback, 0, YES, "0:12:\u2212\u2212.\u2212\u2212" }, { 3725.75, 4000, hiddenPlayback, 0, NO, "1:02:\u2212\u2212.\u2212\u2212" },
	};
	for (int i = 0; i < (int)(sizeof(texts) / sizeof(texts[0])); i++) {
		double time = texts[i].time;
		BOOL padded = texts[i].padded;
		NSString *text = nil;
		switch (texts[i].function) {
		case duration: text = CALL(NSString *, RCLocalizedDuration, double)(time); break;
		case shown:
		case hidden: text = CALL(NSString *, RCLocalizedDurationWithHiddenComponents, double, NSInteger, BOOL)(time, texts[i].number, padded); break;
		case minimum: text = CALL(NSString *, RCLocalizedPlaybackTimeWithMinimumComponents, double, double, NSInteger, BOOL)(time, texts[i].longest, texts[i].number, padded); break;
		default: text = CALL(NSString *, RCLocalizedPlaybackTime, double, double, BOOL, BOOL)(time, texts[i].longest, texts[i].function == hiddenPlayback, padded);
		}
		expect([text isEqualToString:[NSString stringWithUTF8String:texts[i].text]], texts[i].text);
	}
	NSString *key = @"private_stub_voicememos";
	expect(CALL(NSString *, RCLocalizationNotNeeded, NSString *)(key) == key && [CALL(NSString *, RCLocalizedFrameworkString, NSString *)(key) isEqualToString:key], "text without a translation");
}

static void testRest(void)
{
	double (*decibels)(float) = CALL(double, RCNormalizedDecibelValue, float);
	expect(decibels(0) == 1 && fabs(decibels(-12) - 0.1) < 1e-7 && fabs(decibels(-60) - 1e-5) < 1e-11, "decibels");
	expect(fabs(CALL(double, RCCurrentMediaTime, void)() - CACurrentMediaTime()) < 1 && CALL(double, VMAudioWriteDelay, void)() == 0, "media time");

	NSString *folder = [CALL(NSURL *, RCRecordingsDirectoryURL, void)() path];
	expect([folder hasSuffix:@"/Library/Group Containers/group.com.apple.VoiceMemos.shared/Recordings"], "folder of the recordings");
	expect([[CALL(NSURL *, RCCaptureDirectoryURL, void)() path] isEqualToString:[folder stringByAppendingPathComponent:@"Capture"]]
		&& [[CALL(NSURL *, RCCloudRecordingsStoreURL, void)() path] isEqualToString:[folder stringByAppendingPathComponent:@"CloudRecordings.db"]], "files in this folder");

	NSError *error = CALL(NSError *, RCGenericError, void)(), *outer = CALL(NSError *, RCGenericErrorWithUnderlyingError, NSError *)(error);
	expect([error code] == -1 && [[error domain] isEqualToString:@"com.apple.VoiceMemos.ErrorDomain"] && ![[error userInfo] count], "error");
	expect([outer code] == -1 && [[outer userInfo] objectForKey:NSUnderlyingErrorKey] == error, "error with a reason");

	id (*log)(NSString *) = CALL(id, OSLogForCategory, NSString *);
	expect(log(@"Default") && log(@"Default") == log(@"Default") && log(@"Default") != log(@"Route"), "logs");
	expect(CALL(BOOL, RCDeviceUnlockedSinceBoot, void)() && !CALL(BOOL, RCIsBeingUnitTested, void)() && !CALL(BOOL, RCIsInternalInstall, void)(), "answers");

	__block int early = 0, late = 0, never = 0;
	void (*dispatch)(NSDate *, dispatch_queue_t, dispatch_block_t) = CALL(void, RCDispatchNoSoonerThan, NSDate *, dispatch_queue_t, dispatch_block_t);
	dispatch([NSDate dateWithTimeIntervalSinceNow:-5], dispatch_get_main_queue(), ^{ early++; });
	dispatch([NSDate dateWithTimeIntervalSinceNow:1], dispatch_get_main_queue(), ^{ late++; });
#ifdef DARLING
	// macOS (x86_64) does not wait for this date.
	dispatch([NSDate distantFuture], dispatch_get_main_queue(), ^{ never++; });
#endif
	expect(!early && !late, "nothing runs at once");
	[[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.5]];
	expect(early == 1 && !late, "block for a past date");
	for (int i = 0; i < 50 && !late; i++) [[NSRunLoop mainRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.1]];
	expect(late == 1 && !never, "blocks for later dates");

	__block int changes = 0;
	Watched *watched = [[Watched alloc] init];
	@autoreleasepool {
		expect(CALL(id, RCObserveChangesToKeyPath, id, NSString *, dispatch_block_t)(watched, @"number", ^{ changes++; }) != nil, "observer");
	}
	expect(!changes, "no change yet");
	[watched setNumber:1];
	[watched setNumber:1];
	expect(changes == 2, "two changes");
	[watched release];

	// The result may live longer than the observed object.
	watched = [[Watched alloc] init];
	id result = nil;
	@autoreleasepool {
		result = [CALL(id, RCObserveChangesToKeyPath, id, NSString *, dispatch_block_t)(watched, @"number", ^{ changes++; }) retain];
	}
	[watched setNumber:2];
	[watched release];
	[result release];
	expect(changes == 3, "observer that outlives the object");
}

int main(void)
{
	@autoreleasepool {
		for (int i = 0; i < frameworkCount; i++) {
			char path[1024];
			snprintf(path, sizeof(path), ROOT "%s", frameworks[i][0]);
			handles[i] = dlopen(path, RTLD_NOW);
			if (!handles[i]) {
				printf("FAIL: %s\nFAILED\n", dlerror());
				return 1;
			}
			testNames(i);
		}
		// The functions are only called if all names are there.
		if (!failures) testConstants();
		if (!failures) testRanges();
		if (!failures) testTexts();
		if (!failures) testRest();
	}
	puts(failures ? "FAILED" : "PASS");
	return failures != 0;
}
