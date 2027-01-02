/*
 * Tests AudioComponent flag preservation and componentFlagsMask filtering:
 *   - AudioComponentGetDescription returns componentFlags and componentFlagsMask == 0
 *     for registered components (including normalizing a non-zero registration mask).
 *   - AudioComponentFindNext and AudioComponentCount honor componentFlagsMask and
 *     mask both the component's flags and the query's flags.
 *   - kAudioComponentFlag_Unsearchable excludes a component from wildcard queries
 *     while keeping it discoverable by exact type/subtype/manufacturer match.
 *   - Any installed .component bundle plist entry declaring sandboxSafe=true reports
 *     kAudioComponentFlag_SandboxSafe in AudioComponentGetDescription.
 *
 *   guest-cc.sh -a x86_64 -o audiocomponent-flags tests/audiocomponent-flags.c -framework AudioToolbox -framework CoreFoundation
 *
 * Copyright (C) 2027 Darling Developers
 */
#include <AudioToolbox/AudioComponent.h>
#include <CoreFoundation/CoreFoundation.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int g_failures = 0;
static int g_plist_checked = 0;

#define CHECK(cond) do { \
	if (!(cond)) { \
		printf("FAIL %d: %s\n", __LINE__, #cond); \
		g_failures++; \
	} \
} while (0)

static void finish(int status)
{
	fflush(stdout);
	_exit(status);
}

static void on_alarm(int sig)
{
	static const char msg[] = "FAIL: timed out\n";
	ssize_t ignored = write(STDERR_FILENO, msg, sizeof(msg) - 1);
	(void) sig;
	(void) ignored;
	_exit(1);
}

// Never instantiated.
static AudioComponentPlugInInterface* factory(const AudioComponentDescription* desc)
{
	(void) desc;
	return NULL;
}

static int is_string(CFTypeRef value)
{
	return value != NULL && CFGetTypeID(value) == CFStringGetTypeID();
}

static OSType string_to_fourcc(CFStringRef str)
{
	char chars[5];
	if (CFStringGetLength(str) != 4)
		return 0;
	if (!CFStringGetCString(str, chars, sizeof(chars), kCFStringEncodingUTF8))
		return 0;
	return ((OSType)(uint8_t)chars[0] << 24)
		| ((OSType)(uint8_t)chars[1] << 16)
		| ((OSType)(uint8_t)chars[2] << 8)
		| (OSType)(uint8_t)chars[3];
}

static int count_matching(const AudioComponentDescription* query,
	AudioComponent a, int* seen_a,
	AudioComponent b, int* seen_b,
	AudioComponent c, int* seen_c)
{
	int count = 0;
	if (seen_a)
		*seen_a = 0;
	if (seen_b)
		*seen_b = 0;
	if (seen_c)
		*seen_c = 0;

	for (AudioComponent comp = AudioComponentFindNext(NULL, query);
		comp != NULL && count < 10000;
		comp = AudioComponentFindNext(comp, query))
	{
		if (seen_a && comp == a)
			*seen_a = 1;
		if (seen_b && comp == b)
			*seen_b = 1;
		if (seen_c && comp == c)
			*seen_c = 1;
		count++;
	}
	return count;
}

static void check_plist_sandbox_safe_dir(const char* dir)
{
	CFStringRef strDir = CFStringCreateWithCString(NULL, dir, kCFStringEncodingUTF8);
	if (!strDir)
		return;
	CFURLRef urlDir = CFURLCreateWithFileSystemPath(NULL, strDir, kCFURLPOSIXPathStyle, true);
	CFRelease(strDir);
	if (!urlDir)
		return;

	CFArrayRef bundles = CFBundleCreateBundlesFromDirectory(NULL, urlDir, CFSTR("component"));
	CFRelease(urlDir);
	if (!bundles)
		return;

	for (CFIndex i = 0; i < CFArrayGetCount(bundles); i++)
	{
		CFBundleRef bundle = (CFBundleRef) CFArrayGetValueAtIndex(bundles, i);
		CFDictionaryRef dict = CFBundleGetInfoDictionary(bundle);
		if (!dict)
		{
			CFRelease(bundle);
			continue;
		}
		CFArrayRef components = (CFArrayRef) CFDictionaryGetValue(dict, CFSTR("AudioComponents"));
		if (!components || CFGetTypeID(components) != CFArrayGetTypeID())
		{
			CFRelease(bundle);
			continue;
		}

		for (CFIndex j = 0; j < CFArrayGetCount(components); j++)
		{
			CFDictionaryRef props = (CFDictionaryRef) CFArrayGetValueAtIndex(components, j);
			if (!props || CFGetTypeID(props) != CFDictionaryGetTypeID())
				continue;

			CFTypeRef name = CFDictionaryGetValue(props, CFSTR("name"));
			CFTypeRef mfr = CFDictionaryGetValue(props, CFSTR("manufacturer"));
			CFTypeRef type = CFDictionaryGetValue(props, CFSTR("type"));
			CFTypeRef subtype = CFDictionaryGetValue(props, CFSTR("subtype"));
			CFTypeRef entry = CFDictionaryGetValue(props, CFSTR("factoryFunction"));
			CFTypeRef safe = CFDictionaryGetValue(props, CFSTR("sandboxSafe"));

			if (!is_string(name) || !is_string(mfr) || !is_string(type) || !is_string(subtype) || !is_string(entry))
				continue;
			if (!safe || CFGetTypeID(safe) != CFBooleanGetTypeID() || !CFBooleanGetValue((CFBooleanRef) safe))
				continue;

			AudioComponentDescription query = {
				string_to_fourcc((CFStringRef) type),
				string_to_fourcc((CFStringRef) subtype),
				string_to_fourcc((CFStringRef) mfr),
				0,
				0,
			};
			if (!query.componentType || !query.componentSubType || !query.componentManufacturer)
				continue;

			for (AudioComponent comp = AudioComponentFindNext(NULL, &query);
				comp != NULL;
				comp = AudioComponentFindNext(comp, &query))
			{
				CFStringRef gotName = NULL;
				if (AudioComponentCopyName(comp, &gotName) != noErr || !gotName)
					continue;
				int match = CFEqual(gotName, name);
				CFRelease(gotName);
				if (!match)
					continue;

				AudioComponentDescription got = { 0, 0, 0, 0, 0 };
				CHECK(AudioComponentGetDescription(comp, &got) == noErr);
				CHECK((got.componentFlags & kAudioComponentFlag_SandboxSafe) != 0);
				CHECK(got.componentFlagsMask == 0);
				g_plist_checked++;
				break;
			}
		}
		CFRelease(bundle);
	}

	CFRelease(bundles);
}

int main(void)
{
	signal(SIGALRM, on_alarm);
	alarm(30);

	const OSType kType = 'Dtst';
	const OSType kMfr = 'Dtst';

	// Register with a non-zero componentFlagsMask to verify it is stored as 0.
	AudioComponentDescription safeDesc = {
		kType, 'flss', kMfr, kAudioComponentFlag_SandboxSafe, 0xff
	};
	AudioComponentDescription unsafeDesc = {
		kType, 'flns', kMfr, 0, 0
	};
	AudioComponentDescription unsearchDesc = {
		kType, 'flus', kMfr,
		kAudioComponentFlag_Unsearchable | kAudioComponentFlag_SandboxSafe, 0
	};

	AudioComponent safeComp = AudioComponentRegister(&safeDesc, CFSTR("Darling test: flags sandbox-safe"), 0x00010000, factory);
	AudioComponent unsafeComp = AudioComponentRegister(&unsafeDesc, CFSTR("Darling test: flags non-sandbox-safe"), 0x00010000, factory);
	AudioComponent unsearchComp = AudioComponentRegister(&unsearchDesc, CFSTR("Darling test: flags unsearchable"), 0x00010000, factory);
	CHECK(safeComp != NULL && unsafeComp != NULL && unsearchComp != NULL);

	AudioComponentDescription got = { 0, 0, 0, 0, 0 };
	CHECK(AudioComponentGetDescription(safeComp, &got) == noErr);
	CHECK(got.componentFlags == kAudioComponentFlag_SandboxSafe);
	CHECK(got.componentFlagsMask == 0);

	CHECK(AudioComponentGetDescription(unsafeComp, &got) == noErr);
	CHECK(got.componentFlags == 0);
	CHECK(got.componentFlagsMask == 0);

	CHECK(AudioComponentGetDescription(unsearchComp, &got) == noErr);
	CHECK(got.componentFlags == (kAudioComponentFlag_Unsearchable | kAudioComponentFlag_SandboxSafe));
	CHECK(got.componentFlagsMask == 0);

	int seenSafe = 0, seenUnsafe = 0, seenUnsearch = 0;

	// Mask selects only sandbox-safe component (unsearchable stays excluded on wildcard).
	AudioComponentDescription onlySafe = {
		kType, 0, 0, kAudioComponentFlag_SandboxSafe, kAudioComponentFlag_SandboxSafe
	};
	CHECK(count_matching(&onlySafe, safeComp, &seenSafe, unsafeComp, &seenUnsafe, unsearchComp, &seenUnsearch) == 1);
	CHECK(seenSafe && !seenUnsafe && !seenUnsearch);
	CHECK(AudioComponentCount(&onlySafe) == 1);

	// Unmasked bits in query componentFlags are ignored.
	AudioComponentDescription onlySafeExtraBit = {
		kType, 0, 0,
		kAudioComponentFlag_SandboxSafe | kAudioComponentFlag_CanLoadInProcess,
		kAudioComponentFlag_SandboxSafe
	};
	CHECK(count_matching(&onlySafeExtraBit, safeComp, &seenSafe, unsafeComp, &seenUnsafe, unsearchComp, &seenUnsearch) == 1);
	CHECK(seenSafe && !seenUnsafe && !seenUnsearch);
	CHECK(AudioComponentCount(&onlySafeExtraBit) == 1);

	// Mask selects only non-sandbox-safe component.
	AudioComponentDescription onlyUnsafe = {
		kType, 0, 0, 0, kAudioComponentFlag_SandboxSafe
	};
	CHECK(count_matching(&onlyUnsafe, safeComp, &seenSafe, unsafeComp, &seenUnsafe, unsearchComp, &seenUnsearch) == 1);
	CHECK(!seenSafe && seenUnsafe && !seenUnsearch);
	CHECK(AudioComponentCount(&onlyUnsafe) == 1);

	// Zero mask ignores query componentFlags and still excludes unsearchable.
	AudioComponentDescription zeroMask = {
		kType, 0, 0, kAudioComponentFlag_SandboxSafe, 0
	};
	CHECK(count_matching(&zeroMask, safeComp, &seenSafe, unsafeComp, &seenUnsafe, unsearchComp, &seenUnsearch) == 2);
	CHECK(seenSafe && seenUnsafe && !seenUnsearch);
	CHECK(AudioComponentCount(&zeroMask) == 2);

	// Full wildcard excludes unsearchable and includes the two searchable components.
	AudioComponentDescription allWild = { 0, 0, 0, 0, 0 };
	count_matching(&allWild, safeComp, &seenSafe, unsafeComp, &seenUnsafe, unsearchComp, &seenUnsearch);
	CHECK(seenSafe && seenUnsafe && !seenUnsearch);

	// Partial wildcard (missing manufacturer) still excludes unsearchable.
	AudioComponentDescription partialWild = { kType, 'flus', 0, 0, 0 };
	CHECK(count_matching(&partialWild, safeComp, &seenSafe, unsafeComp, &seenUnsafe, unsearchComp, &seenUnsearch) == 0);
	CHECK(!seenUnsearch);
	CHECK(AudioComponentCount(&partialWild) == 0);

	// Exact match finds unsearchable and still applies componentFlagsMask.
	AudioComponentDescription exactUnsearch = { kType, 'flus', kMfr, 0, 0 };
	CHECK(AudioComponentFindNext(NULL, &exactUnsearch) == unsearchComp);
	CHECK(AudioComponentCount(&exactUnsearch) == 1);

	AudioComponentDescription exactUnsearchMatch = {
		kType, 'flus', kMfr, kAudioComponentFlag_SandboxSafe, kAudioComponentFlag_SandboxSafe
	};
	CHECK(AudioComponentFindNext(NULL, &exactUnsearchMatch) == unsearchComp);

	AudioComponentDescription exactUnsearchMiss = {
		kType, 'flus', kMfr, 0, kAudioComponentFlag_SandboxSafe
	};
	CHECK(AudioComponentFindNext(NULL, &exactUnsearchMiss) == NULL);
	CHECK(AudioComponentCount(&exactUnsearchMiss) == 0);

	// Multi-bit mask checks exact equality across all masked bits, not just overlap.
	const AudioComponentFlags kTwoBits = kAudioComponentFlag_SandboxSafe | kAudioComponentFlag_IsV3AudioUnit;
	AudioComponentDescription bothDesc = { kType, 'flbt', kMfr, kTwoBits, 0 };
	AudioComponent bothComp = AudioComponentRegister(&bothDesc, CFSTR("Darling test: flags multi-bit"), 0x00010000, factory);
	CHECK(bothComp != NULL);

	AudioComponentDescription wantBoth = { kType, 0, 0, kTwoBits, kTwoBits };
	int seenBoth = 0;
	CHECK(count_matching(&wantBoth, bothComp, &seenBoth, safeComp, &seenSafe, unsafeComp, &seenUnsafe) == 1);
	CHECK(seenBoth && !seenSafe && !seenUnsafe);
	CHECK(AudioComponentCount(&wantBoth) == 1);

	AudioComponentDescription wantOnlySafe = { kType, 0, 0, kAudioComponentFlag_SandboxSafe, kTwoBits };
	CHECK(count_matching(&wantOnlySafe, bothComp, &seenBoth, safeComp, &seenSafe, unsafeComp, &seenUnsafe) == 1);
	CHECK(!seenBoth && seenSafe && !seenUnsafe);
	CHECK(AudioComponentCount(&wantOnlySafe) == 1);

	// Check any installed plist-registered component declaring sandboxSafe=true.
	check_plist_sandbox_safe_dir("/System/Library/Components");
	check_plist_sandbox_safe_dir("/Library/Components");
	const char* home = getenv("HOME");
	if (home != NULL)
	{
		static const char suffix[] = "/Library/Audio/Plug-Ins/Components";
		size_t len = strlen(home) + sizeof(suffix);
		char* userPath = malloc(len);
		if (userPath != NULL)
		{
			memcpy(userPath, home, strlen(home));
			memcpy(userPath + strlen(home), suffix, sizeof(suffix));
			check_plist_sandbox_safe_dir(userPath);
			free(userPath);
		}
	}
	printf("INFO: checked %d plist sandboxSafe component(s)\n", g_plist_checked);

	if (g_failures)
		printf("FAIL: %d check(s) failed\n", g_failures);
	else
		printf("PASS\n");
	finish(g_failures ? 1 : 0);
}
