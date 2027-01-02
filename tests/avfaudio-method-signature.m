// Copyright (C) 2026 Darling developers
//
// Verifies that AVFAudio classes delegate methodSignatureForSelector: to super before
// falling back to AVAudioStubSignature, so implemented and NSObject methods keep their
// real return encodings for NSPredicate and NSInvocation while unknown selectors still
// forward without throwing.
//   guest-cc.sh -o avfaudio-method-signature tests/avfaudio-method-signature.m -framework Foundation -framework AVFAudio -framework CoreAudio
#import <AVFAudio/AVFAudio.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>

static int g_failures = 0;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static BOOL checkReturnType(id obj, SEL sel, const char *expectedChars, const char *label)
{
	NSMethodSignature *sig = [obj methodSignatureForSelector:sel];
	const char *ret = sig ? [sig methodReturnType] : NULL;
	BOOL ok = (ret != NULL && ret[0] != '\0' && ret[0] != 'v' && strchr(expectedChars, ret[0]) != NULL);
	if (!ok)
	{
		printf("FAIL %s (%s): return type was '%s', expected one of '%s'\n",
			label, [NSStringFromSelector(sel) UTF8String], ret ? ret : "(nil)", expectedChars);
		g_failures++;
	}
	return ok;
}

static NSArray *filterObjects(NSArray *items, NSPredicate *pred, const char *label)
{
	@try
	{
		return [items filteredArrayUsingPredicate:pred];
	}
	@catch (NSException *ex)
	{
		printf("FAIL %s predicate (%s) threw: %s\n",
			label, [[pred predicateFormat] UTF8String], [[ex description] UTF8String]);
		g_failures++;
		return nil;
	}
}

static void checkUnknownSelector(id obj, const char *label)
{
	SEL unknownSel = NSSelectorFromString(@"nonExistentDarlingStubMethod:");
	NSMethodSignature *stubSig = [obj methodSignatureForSelector:unknownSel];
	const char *ret = stubSig ? [stubSig methodReturnType] : NULL;
	CHECK(ret != NULL && ret[0] == 'v');
	CHECK(stubSig != nil && [stubSig numberOfArguments] == 3);
	@try
	{
		[obj performSelector:unknownSel withObject:nil];
	}
	@catch (NSException *ex)
	{
		printf("FAIL %s unknown selector threw: %s\n", label, [[ex description] UTF8String]);
		g_failures++;
	}
}

static void checkValueForKeyBoolFalse(id obj, NSString *key, const char *label)
{
	if (!checkReturnType(obj, @selector(valueForKey:), "@", label))
		return;
	NSMethodSignature *sig = [obj methodSignatureForSelector:@selector(valueForKey:)];
	NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
	id result = nil;
	[inv setTarget:obj];
	[inv setSelector:@selector(valueForKey:)];
	[inv setArgument:&key atIndex:2];
	@try
	{
		[inv invoke];
		[inv getReturnValue:&result];
		CHECK([result isKindOfClass:[NSNumber class]] && ![result boolValue]);
	}
	@catch (NSException *ex)
	{
		printf("FAIL %s valueForKey:@\"%s\" threw: %s\n", label, [key UTF8String], [[ex description] UTF8String]);
		g_failures++;
	}
}

static void testAVAudioFormat(void)
{
	AVAudioFormat *fmt48 = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2];
	AVAudioFormat *fmt44 = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:44100.0 channels:2];
	CHECK(fmt48 != nil && fmt44 != nil);
	if (!fmt48 || !fmt44)
	{
		[fmt48 release];
		[fmt44 release];
		return;
	}

	checkReturnType(fmt48, @selector(valueForKey:), "@", "AVAudioFormat");
	checkReturnType(fmt48, @selector(sampleRate), "d", "AVAudioFormat");

	NSPredicate *pred = [NSPredicate predicateWithFormat:@"sampleRate == %f", 48000.0];
	NSArray *matched = filterObjects(@[fmt48, fmt44], pred, "AVAudioFormat");
	CHECK(matched != nil && [matched count] == 1 && [matched containsObject:fmt48] && ![matched containsObject:fmt44]);

	checkUnknownSelector(fmt48, "AVAudioFormat");

	[fmt48 release];
	[fmt44 release];
}

static void testAVAudioPCMBuffer(void)
{
	AVAudioFormat *fmt = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000.0 channels:2];
	AVAudioPCMBuffer *buf512 = fmt ? [[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:512] : nil;
	AVAudioPCMBuffer *buf256 = fmt ? [[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:256] : nil;
	CHECK(buf512 != nil && buf256 != nil);
	if (buf512 && buf256)
	{
		checkReturnType(buf512, @selector(frameCapacity), "I", "AVAudioPCMBuffer");

		NSPredicate *pred = [NSPredicate predicateWithFormat:@"frameCapacity == 512"];
		NSArray *matched = filterObjects(@[buf512, buf256], pred, "AVAudioPCMBuffer");
		CHECK(matched != nil && [matched count] == 1 && [matched containsObject:buf512] && ![matched containsObject:buf256]);
	}

	[buf512 release];
	[buf256 release];
	[fmt release];
}

static void testAVAudioTime(void)
{
	AVAudioTime *t48 = [[AVAudioTime alloc] initWithSampleTime:0 atRate:48000.0];
	AVAudioTime *t44 = [[AVAudioTime alloc] initWithSampleTime:0 atRate:44100.0];
	CHECK(t48 != nil && t44 != nil);
	if (t48 && t44)
	{
		checkReturnType(t48, @selector(sampleRate), "d", "AVAudioTime");

		NSPredicate *pred = [NSPredicate predicateWithFormat:@"sampleRate == 48000"];
		NSArray *matched = filterObjects(@[t48, t44], pred, "AVAudioTime");
		CHECK(matched != nil && [matched count] == 1 && [matched containsObject:t48] && ![matched containsObject:t44]);
	}

	[t48 release];
	[t44 release];
}

static void testAVAudioChannelLayout(void)
{
	AVAudioChannelLayout *stereo = [[AVAudioChannelLayout alloc] initWithLayoutTag:kAudioChannelLayoutTag_Stereo];
	AVAudioChannelLayout *mono = [[AVAudioChannelLayout alloc] initWithLayoutTag:kAudioChannelLayoutTag_Mono];
	CHECK(stereo != nil && mono != nil);
	if (stereo && mono)
	{
		checkReturnType(stereo, @selector(channelCount), "I", "AVAudioChannelLayout");

		NSPredicate *pred = [NSPredicate predicateWithFormat:@"channelCount == 2"];
		NSArray *matched = filterObjects(@[stereo, mono], pred, "AVAudioChannelLayout");
		CHECK(matched != nil && [matched count] == 1 && [matched containsObject:stereo] && ![matched containsObject:mono]);
	}

	[stereo release];
	[mono release];
}

static void testAVAudioPlayerNode(void)
{
	AVAudioPlayerNode *node = [[AVAudioPlayerNode alloc] init];
	CHECK(node != nil);
	if (!node)
		return;

	checkReturnType(node, @selector(isPlaying), "Bc", "AVAudioPlayerNode");
	checkValueForKeyBoolFalse(node, @"playing", "AVAudioPlayerNode");
	checkUnknownSelector(node, "AVAudioPlayerNode");

	[node release];
}

static void testAVAudioEngine(void)
{
	AVAudioEngine *engine = [[AVAudioEngine alloc] init];
	CHECK(engine != nil);
	if (!engine)
		return;

	checkReturnType(engine, @selector(isRunning), "Bc", "AVAudioEngine");
	checkValueForKeyBoolFalse(engine, @"running", "AVAudioEngine");
	checkUnknownSelector(engine, "AVAudioEngine");

	[engine release];
}

int main(void)
{
	@autoreleasepool
	{
		testAVAudioFormat();
		testAVAudioPCMBuffer();
		testAVAudioTime();
		testAVAudioChannelLayout();
		testAVAudioPlayerNode();
		testAVAudioEngine();
	}

	if (g_failures != 0)
	{
		printf("FAILED (%d failure(s))\n", g_failures);
		return 1;
	}
	printf("PASS\n");
	return 0;
}
