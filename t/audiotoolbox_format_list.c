// CFLAGS: -DDARLING=1 -framework AudioToolbox -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// kAudioFormatProperty_FormatList and FirstPlayableFormatFromList. The cookies are AudioSpecificConfigs in ES
// descriptors, written out by hand from ISO/IEC 14496-3 and 14496-1. What is expected outside of DARLING is what a
// program of public calls printed on macOS 26.7.3 (25G342). Under DARLING are the deliberate differences from that,
// and what was not measured there.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int g_failures = 0;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

#define ITEMS 8
// The size macOS states, for six entries
#define STATED_SIZE (6 * sizeof(AudioFormatListItem))

static AudioFormatInfo format_info(UInt32 formatID, double rate, UInt32 channels, const void* cookie,
	UInt32 cookieSize)
{
	AudioFormatInfo info;
	memset(&info, 0, sizeof(info));
	info.mASBD.mFormatID = formatID;
	info.mASBD.mSampleRate = rate;
	info.mASBD.mChannelsPerFrame = channels;
	info.mMagicCookie = cookie;
	info.mMagicCookieSize = cookieSize;
	return info;
}

// The status of getting the list, and the number of entries if that is noErr
static OSStatus format_list(AudioFormatInfo info, AudioFormatListItem list[ITEMS], UInt32* count)
{
	UInt32 size = 0;
	*count = 0;
	CHECK(AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, sizeof(info), &info, &size) == noErr);
	CHECK(size == STATED_SIZE);
	size = ITEMS * sizeof(list[0]);
	const OSStatus status = AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list);
	if (status == noErr)
		*count = size / sizeof(list[0]);
	else
		CHECK(size == ITEMS * sizeof(list[0]));
	return status;
}

// The ES descriptor of an AudioSpecificConfig of fewer than 100 bytes; returns its size
static UInt32 descriptor(unsigned char cookie[128], const unsigned char* config, UInt32 size)
{
	const unsigned char head[] = { 0x03, (unsigned char) (size + 23), 0x00, 0x00, 0x00, 0x04,
		(unsigned char) (size + 15), 0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x05, (unsigned char) size };
	memcpy(cookie, head, sizeof(head));
	memcpy(cookie + sizeof(head), config, size);
	memcpy(cookie + sizeof(head) + size, "\x06\x01\x02", 3);
	return sizeof(head) + size + 3;
}

struct entry {
	UInt32 formatID;
	double rate;
	UInt32 channels;
};

// The list of the stream with this configuration, and the first playable entry of it
static void check_list(int line, const unsigned char* config, UInt32 configSize, double rate, const struct entry* entries,
	UInt32 expected)
{
	unsigned char cookie[128];
	const UInt32 cookieSize = descriptor(cookie, config, configSize);
	AudioFormatListItem list[ITEMS];
	UInt32 count;

	const OSStatus status = format_list(format_info(kAudioFormatMPEG4AAC, rate, rate ? 2 : 0, cookie, cookieSize),
		list, &count);
	if (status != noErr || count != expected)
	{
		printf("FAIL %d: status %d, %u entries\n", line, (int) status, (unsigned) count);
		g_failures++;
		return;
	}
	for (UInt32 i = 0; i < count; i++)
	{
		const AudioStreamBasicDescription* f = &list[i].mASBD;
		const UInt32 frames = entries[i].formatID == kAudioFormatMPEG4AAC ? 1024 : 2048;
		const AudioChannelLayoutTag layout = entries[i].channels == 1 ? kAudioChannelLayoutTag_Mono
			: entries[i].channels == 2 ? kAudioChannelLayoutTag_Stereo : kAudioChannelLayoutTag_AAC_5_1;
		if (f->mFormatID != entries[i].formatID || f->mSampleRate != entries[i].rate
			|| f->mChannelsPerFrame != entries[i].channels || f->mFramesPerPacket != frames || f->mFormatFlags != 0
			|| f->mBytesPerPacket != 0 || list[i].mChannelLayoutTag != layout)
		{
			printf("FAIL %d: entry %u is %08x, %g Hz, %u channels, %u frames, flags %u, layout %08x\n", line,
				(unsigned) i, (unsigned) f->mFormatID, f->mSampleRate, (unsigned) f->mChannelsPerFrame,
				(unsigned) f->mFramesPerPacket, (unsigned) f->mFormatFlags, (unsigned) list[i].mChannelLayoutTag);
			g_failures++;
		}
	}

	UInt32 index = 99, size = sizeof(index);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, count * sizeof(list[0]), list,
		&size, &index) == noErr);
	CHECK(index == 0);
}

#define LIST(config, rate, entries) \
	check_list(__LINE__, config, sizeof(config), rate, entries, sizeof(entries) / sizeof(entries[0]))

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);

	static const unsigned char lc[] = { 0x12, 0x10 }, surround[] = { 0x11, 0xb0 };
	static const struct entry lcList[] = { { kAudioFormatMPEG4AAC, 44100, 2 } };
	static const struct entry surroundList[] = { { kAudioFormatMPEG4AAC, 48000, 6 } };
	LIST(lc, 0, lcList);
	LIST(surround, 0, surroundList);

	// HE-AAC, a 22050 Hz core: SBR as the object type, then in the sync extension, stereo and mono
	static const unsigned char heExplicit[] = { 0x2b, 0x92, 0x08, 0x00 };
	static const unsigned char heCompatible[] = { 0x13, 0x90, 0x56, 0xe5, 0xa0 };
	static const unsigned char heMono[] = { 0x2b, 0x8a, 0x08, 0x00 };
	static const struct entry heList[] =
		{ { kAudioFormatMPEG4AAC_HE, 44100, 2 }, { kAudioFormatMPEG4AAC, 22050, 2 } };
	static const struct entry heMonoList[] =
		{ { kAudioFormatMPEG4AAC_HE, 44100, 1 }, { kAudioFormatMPEG4AAC, 22050, 1 } };
	LIST(heExplicit, 0, heList);
	LIST(heCompatible, 0, heList);
	LIST(heMono, 0, heMonoList);

	// HE-AAC v2, a mono core that PS makes stereo, both ways
	static const unsigned char ps[] = { 0xeb, 0x8a, 0x08, 0x00 };
	static const unsigned char psCompatible[] = { 0x13, 0x88, 0x56, 0xe5, 0xa5, 0x48, 0x80 };
	static const struct entry psList[] = { { kAudioFormatMPEG4AAC_HE_V2, 44100, 2 },
		{ kAudioFormatMPEG4AAC_HE, 44100, 1 }, { kAudioFormatMPEG4AAC, 22050, 1 } };
	LIST(ps, 0, psList);
	LIST(psCompatible, 0, psList);

	// No SBR: the sync extension says so or is cut off, or there is none, whatever rate the description states
	static const unsigned char noSBR[] = { 0x13, 0x90, 0x56, 0xe5, 0x00 };
	static const unsigned char cutExtension[] = { 0x13, 0x90, 0x56 };
	static const unsigned char lc22[] = { 0x13, 0x90 };
	static const struct entry coreList[] = { { kAudioFormatMPEG4AAC, 22050, 2 } };
	LIST(noSBR, 0, coreList);
	LIST(cutExtension, 0, coreList);
	LIST(lc22, 0, coreList);
	LIST(lc22, 44100, coreList);

	// Cookies that give no list: cut off, a reserved or written out rate, no channel configuration, AAC Main,
	// packets of 960 frames
	static const unsigned char cut[] = { 0x12 }, reserved[] = { 0x16, 0x90 },
		written[] = { 0x17, 0x80, 0x00, 0x00, 0x10 }, element[] = { 0x12, 0x00 }, main_[] = { 0x0a, 0x10 },
		shortFrames[] = { 0x12, 0x14 };
	const struct { const unsigned char* data; UInt32 size; } bad[] = { { cut, sizeof(cut) },
		{ reserved, sizeof(reserved) }, { written, sizeof(written) }, { element, sizeof(element) },
		{ main_, sizeof(main_) }, { shortFrames, sizeof(shortFrames) } };
	AudioFormatListItem list[ITEMS];
	UInt32 count;
	unsigned char cookie[128];
	for (int i = 0; i < 6; i++)
	{
		const UInt32 size = descriptor(cookie, bad[i].data, bad[i].size);
		CHECK(format_list(format_info(kAudioFormatMPEG4AAC, 0, 0, cookie, size), list, &count) == '!dat');
	}

	// Without a cookie the list is empty, and an empty list has no first playable entry
	const AudioFormatInfo none[] = {
		format_info(kAudioFormatMPEG4AAC, 0, 0, NULL, 0),
		format_info(kAudioFormatMPEG4AAC, 32000, 2, NULL, 0),
		format_info(kAudioFormatMPEG4AAC, 48000, 7, NULL, 0),
		format_info(kAudioFormatMPEG4AAC_HE, 44100, 2, NULL, 0),
		format_info(kAudioFormatMPEG4AAC_HE_V2, 44100, 2, NULL, 0),
	};
	UInt32 index, size;
	for (int i = 0; i < 5; i++)
	{
		CHECK(format_list(none[i], list, &count) == noErr && count == 0);
		index = 99;
		size = sizeof(index);
		CHECK(AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, 0, list, &size, &index)
			== kAudioFormatBadSpecifierSizeError);
		CHECK(index == 99);
	}

	// MP3 has no list
	const UInt32 psSize = descriptor(cookie, ps, sizeof(ps));
	AudioFormatInfo info = format_info(kAudioFormatMPEGLayer3, 0, 0, cookie, psSize);
	size = 12345;
	CHECK(AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, sizeof(info), &info, &size) == 'who?');
	CHECK(size == 0);
	size = STATED_SIZE;
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list) == 'who?');
	CHECK(size == STATED_SIZE);

	// Without a cookie: no room at all is too small, room for one entry is not
	size = 0;
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(none[0]), &none[0], &size, list)
		== kAudioFormatBadPropertySizeError);
	CHECK(size == 0);
	size = STATED_SIZE;
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(none[0]), &none[0], &size, list) == noErr);
	CHECK(size == 0);
	size = sizeof(list[0]);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(none[0]), &none[0], &size, list) == noErr);

	// Nothing playable, and less than one entry
	memset(list, 0, sizeof(list));
	list[0].mASBD.mFormatID = 'none';
	index = 99;
	size = sizeof(index);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, sizeof(list[0]), list, &size,
		&index) == kAudioFormatUnsupportedDataFormatError);
	CHECK(index == 0xffffffff);
	size = sizeof(index);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, sizeof(list[0]) - 1, list, &size,
		&index) == kAudioFormatUnsupportedDataFormatError);

	// Room for one entry gets the first; less than that, or less than the stated size otherwise, is an error
	info = format_info(kAudioFormatMPEG4AAC, 0, 0, cookie, psSize);
	size = sizeof(list[0]);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list) == noErr);
	CHECK(size == sizeof(list[0]) && list[0].mASBD.mFormatID == kAudioFormatMPEG4AAC_HE_V2);
	static const UInt32 rooms[] = { 0, 47, 49, 95, 96, 143, 144, 287 };
	for (int i = 0; i < 8; i++)
	{
		size = rooms[i];
		CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list)
			== kAudioFormatBadPropertySizeError);
		CHECK(size == rooms[i]);
	}
	for (UInt32 room = STATED_SIZE; room <= STATED_SIZE + 1; room++)
	{
		size = room;
		CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list) == noErr);
		CHECK(size == 3 * sizeof(list[0]));
	}

	// The index of the first playable entry takes 4 bytes, no fewer and no more
	static const UInt32 indexRooms[] = { 0, 3, 5, 8, 16 };
	for (int i = 0; i < 5; i++)
	{
		UInt32 indices[4] = { 99, 99, 99, 99 };
		size = indexRooms[i];
		CHECK(AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, 3 * sizeof(list[0]), list,
			&size, indices) == kAudioFormatBadPropertySizeError);
		CHECK(size == indexRooms[i] && indices[0] == 99);
	}

	// There has to be a specifier
	size = STATED_SIZE;
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), NULL, &size, list)
		== kAudioFormatUnspecifiedError);
	CHECK(size == STATED_SIZE);

	// The size of the list does not depend on the specifier, but there has to be one
	CHECK(AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, 4, &info, &size) == noErr);
	CHECK(AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, 0, NULL, &size)
		== kAudioFormatUnspecifiedError);

#ifdef DARLING
	// The difference: macOS refuses a bare AudioSpecificConfig, which AudioFile here hands out as the cookie
	CHECK(format_list(format_info(kAudioFormatMPEG4AAC, 0, 0, lc, sizeof(lc)), list, &count) == noErr && count == 1);
	CHECK(list[0].mASBD.mSampleRate == 44100);

	// Nor does anything read past a short specifier here, and the size of an empty list is what was written
	info = format_info(kAudioFormatMPEG4AAC, 0, 0, cookie, psSize);
	size = STATED_SIZE;
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, 4, &info, &size, list)
		== kAudioFormatBadSpecifierSizeError);
	info = format_info(kAudioFormatMPEGLayer3, 0, 0, NULL, 0);
	CHECK(AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, 4, &info, &size) == noErr);
	size = sizeof(list[0]);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(none[0]), &none[0], &size, list) == noErr);
	CHECK(size == 0);

	// Not tried on macOS: the version and flags of the esds box in front, the size asked for without a buffer, a
	// descriptor longer than the cookie, and every length of a good cookie, each in a buffer of its own size
	unsigned char esds[132] = { 0 };
	const UInt32 esdsSize = 4 + descriptor(esds + 4, lc, sizeof(lc));
	CHECK(format_list(format_info(kAudioFormatMPEG4AAC, 0, 0, esds, esdsSize), list, &count) == noErr && count == 1);
	info = format_info(kAudioFormatMPEG4AAC, 0, 0, esds, esdsSize);
	size = 0;
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, NULL) == noErr);
	CHECK(size == sizeof(list[0]));

	static const unsigned char overlong[] = { 0x03, 0xff, 0xff, 0xff, 0x7f, 0x00, 0x00, 0x00 };
	CHECK(format_list(format_info(kAudioFormatMPEG4AAC, 0, 0, overlong, sizeof(overlong)), list, &count) == '!dat');

	for (UInt32 length = 1; length < esdsSize; length++)
	{
		unsigned char* copy = malloc(length);
		memcpy(copy, esds, length);
		format_list(format_info(kAudioFormatMPEG4AAC, 0, 0, copy, length), list, &count);
		free(copy);
	}
#endif

	printf("%s (%d failures)\n", g_failures ? "FAIL" : "PASS", g_failures);
	return g_failures != 0;
}
