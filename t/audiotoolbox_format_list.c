// CFLAGS: -DDARLING=1 -framework AudioToolbox -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// kAudioFormatProperty_FormatList and FirstPlayableFormatFromList for AAC. The cookies are AudioSpecificConfigs and ES
// descriptors written out by hand from ISO/IEC 14496-3 and 14496-1. Apple documents the order of the list (more
// channels first, then a higher sample rate); what goes beyond that is only checked on Darling.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int g_failures = 0;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

static OSStatus format_list(UInt32 formatID, const void* cookie, UInt32 cookieSize, AudioFormatListItem list[4],
	UInt32* count)
{
	AudioFormatInfo info;
	memset(&info, 0, sizeof(info));
	info.mASBD.mFormatID = formatID;
	info.mMagicCookie = cookie;
	info.mMagicCookieSize = cookieSize;

	UInt32 size = 0;
	*count = 0;
	OSStatus status = AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, sizeof(info), &info, &size);
	if (status != noErr)
		return status;
	CHECK(size > 0 && size % sizeof(list[0]) == 0);
	if (size > 4 * sizeof(list[0]))
		return -1;
	const UInt32 needed = size;
	size = 4 * sizeof(list[0]);
	status = AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list);
	CHECK(size == needed);
	*count = size / sizeof(list[0]);
	return status;
}

// The same for an AudioSpecificConfig of fewer than 100 bytes, put into an ES descriptor
static OSStatus format_list_es(const unsigned char* config, UInt32 size, AudioFormatListItem list[4], UInt32* count)
{
	unsigned char cookie[128] = { 0x03, (unsigned char) (size + 23), 0x00, 0x00, 0x00, 0x04, (unsigned char) (size + 15),
		0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x05, (unsigned char) size };
	memcpy(cookie + 22, config, size);
	memcpy(cookie + 22 + size, "\x06\x01\x02", 3);
	return format_list(kAudioFormatMPEG4AAC, cookie, size + 25, list, count);
}

static int is_format(const AudioFormatListItem* item, UInt32 formatID, double rate, UInt32 channels)
{
	const AudioStreamBasicDescription* f = &item->mASBD;
	if (f->mFormatID == formatID && f->mSampleRate == rate && f->mChannelsPerFrame == channels)
		return 1;
	printf("got format %08x, %g Hz, %u channels\n", (unsigned) f->mFormatID, f->mSampleRate,
		(unsigned) f->mChannelsPerFrame);
	return 0;
}

static void check_first_playable(const AudioFormatListItem* list, UInt32 count)
{
	UInt32 index = 99, size = sizeof(index);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, count * sizeof(list[0]), list,
		&size, &index) == noErr);
	CHECK(index == 0 && size == sizeof(index));
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);

	AudioFormatListItem list[4];
	UInt32 count;

	// AAC LC, 44100 Hz stereo
	static const unsigned char lc[] = { 0x12, 0x10 };
	CHECK(format_list_es(lc, sizeof(lc), list, &count) == noErr);
	CHECK(count == 1 && is_format(&list[0], kAudioFormatMPEG4AAC, 44100, 2));
	CHECK(list[0].mASBD.mFramesPerPacket == 1024);
	check_first_playable(list, count);

	// HE-AAC, a 22050 Hz core: SBR as the object type, then in the sync extension
	static const unsigned char heExplicit[] = { 0x2b, 0x92, 0x08, 0x00 };
	static const unsigned char heCompatible[] = { 0x13, 0x90, 0x56, 0xe5, 0xa0 };
	const struct { const unsigned char* data; UInt32 size; } he[] =
		{ { heExplicit, sizeof(heExplicit) }, { heCompatible, sizeof(heCompatible) } };
	for (int i = 0; i < 2; i++)
	{
		CHECK(format_list_es(he[i].data, he[i].size, list, &count) == noErr);
		CHECK(count >= 2 && is_format(&list[0], kAudioFormatMPEG4AAC_HE, 44100, 2));
		CHECK(count >= 2 && is_format(&list[count - 1], kAudioFormatMPEG4AAC, 22050, 2));
		CHECK(list[0].mASBD.mFramesPerPacket == 2048);
		check_first_playable(list, count);
	}

	// HE-AAC v2, a mono core of 22050 Hz that PS makes stereo, both ways
	static const unsigned char ps[] = { 0xeb, 0x8a, 0x08, 0x00 };
	static const unsigned char psCompatible[] = { 0x13, 0x88, 0x56, 0xe5, 0xa5, 0x48, 0x80 };
	const struct { const unsigned char* data; UInt32 size; } v2[] =
		{ { ps, sizeof(ps) }, { psCompatible, sizeof(psCompatible) } };
	for (int i = 0; i < 2; i++)
	{
		CHECK(format_list_es(v2[i].data, v2[i].size, list, &count) == noErr);
		CHECK(count >= 2 && is_format(&list[0], kAudioFormatMPEG4AAC_HE_V2, 44100, 2));
		CHECK(count >= 2 && is_format(&list[count - 1], kAudioFormatMPEG4AAC, 22050, 1));
		check_first_playable(list, count);
	}

#ifdef DARLING
	// The bare AudioSpecificConfig, and an ES descriptor behind the version and flags of the esds box
	static const unsigned char esds[] = { 0x00, 0x00, 0x00, 0x00,
		0x03, 0x19, 0x00, 0x00, 0x00, 0x04, 0x11, 0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
		0x05, 0x02, 0x12, 0x10, 0x06, 0x01, 0x02 };
	const struct { const void* data; UInt32 size; } plain[] = { { lc, sizeof(lc) }, { esds, sizeof(esds) } };
	for (int i = 0; i < 2; i++)
	{
		CHECK(format_list(kAudioFormatMPEG4AAC, plain[i].data, plain[i].size, list, &count) == noErr);
		CHECK(count == 1 && is_format(&list[0], kAudioFormatMPEG4AAC, 44100, 2));
	}

	// The layers between, and the layouts
	CHECK(format_list(kAudioFormatMPEG4AAC, ps, sizeof(ps), list, &count) == noErr && count == 3);
	CHECK(is_format(&list[1], kAudioFormatMPEG4AAC_HE, 44100, 1));
	CHECK(list[0].mChannelLayoutTag == kAudioChannelLayoutTag_Stereo);
	CHECK(list[2].mChannelLayoutTag == kAudioChannelLayoutTag_Mono);

	// HE-AAC with a mono core and no word about PS
	static const unsigned char heMono[] = { 0x2b, 0x8a, 0x08, 0x00 };
	CHECK(format_list(kAudioFormatMPEG4AAC, heMono, sizeof(heMono), list, &count) == noErr && count == 2);
	CHECK(is_format(&list[0], kAudioFormatMPEG4AAC_HE, 44100, 1));

	// 5.1, and packets of 960 frames
	static const unsigned char surround[] = { 0x11, 0xb0 }, shortFrames[] = { 0x12, 0x14 };
	CHECK(format_list(kAudioFormatMPEG4AAC, surround, sizeof(surround), list, &count) == noErr && count == 1);
	CHECK(is_format(&list[0], kAudioFormatMPEG4AAC, 48000, 6));
	CHECK(list[0].mChannelLayoutTag == kAudioChannelLayoutTag_AAC_5_1);
	CHECK(format_list(kAudioFormatMPEG4AAC, shortFrames, sizeof(shortFrames), list, &count) == noErr && count == 1);
	CHECK(list[0].mASBD.mFramesPerPacket == 960);

	// A sync extension that says there is no SBR, and one that is cut off, leave the core
	static const unsigned char noSBR[] = { 0x13, 0x90, 0x56, 0xe5, 0x00 };
	CHECK(format_list(kAudioFormatMPEG4AAC, noSBR, sizeof(noSBR), list, &count) == noErr && count == 1);
	CHECK(format_list(kAudioFormatMPEG4AAC, heCompatible, 3, list, &count) == noErr && count == 1);

	// Cookies that describe nothing: cut off, a reserved or written out core rate, no channel configuration,
	// another object type, a descriptor longer than the cookie
	static const unsigned char reserved[] = { 0x16, 0x90 }, written[] = { 0x17, 0x80, 0x00, 0x00, 0x10 };
	static const unsigned char element[] = { 0x12, 0x00 }, main_[] = { 0x0a, 0x10 };
	static const unsigned char overlong[] = { 0x03, 0xff, 0xff, 0xff, 0x7f, 0x00, 0x00, 0x00 };
	const struct { const void* data; UInt32 size; } bad[] = { { lc, 1 }, { heExplicit, 2 }, { reserved, 2 },
		{ written, sizeof(written) }, { element, 2 }, { main_, 2 }, { overlong, sizeof(overlong) },
		{ esds, 12 } };
	for (int i = 0; i < 8; i++)
		CHECK(format_list(kAudioFormatMPEG4AAC, bad[i].data, bad[i].size, list, &count)
			== kAudioFormatUnsupportedDataFormatError);

	// Every length of the good cookies, each in a buffer of its own size
	for (UInt32 size = 1; size < sizeof(esds); size++)
	{
		unsigned char* copy = malloc(size);
		memcpy(copy, esds, size);
		format_list(kAudioFormatMPEG4AAC, copy, size, list, &count);
		free(copy);
	}

	// Without a cookie the description is all there is
	AudioFormatInfo info;
	memset(&info, 0, sizeof(info));
	info.mASBD.mFormatID = kAudioFormatMPEG4AAC;
	UInt32 size = sizeof(list);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list)
		== kAudioFormatUnsupportedDataFormatError);
	info.mASBD.mSampleRate = 32000;
	info.mASBD.mChannelsPerFrame = 2;
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list) == noErr);
	CHECK(size == sizeof(list[0]) && is_format(&list[0], kAudioFormatMPEG4AAC, 32000, 2));
	CHECK(list[0].mASBD.mFramesPerPacket == 1024);

	// Sizes and specifiers
	info.mMagicCookie = ps;
	info.mMagicCookieSize = sizeof(ps);
	size = 0;
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, NULL) == noErr);
	CHECK(size == 3 * sizeof(list[0]));
	size = sizeof(list[0]);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list)
		== kAudioFormatBadPropertySizeError);
	CHECK(AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, 0, NULL, &size)
		== kAudioFormatBadSpecifierSizeError);
	UInt32 index;
	size = sizeof(index);
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, sizeof(list[0]) - 1, list,
		&size, &index) == kAudioFormatBadSpecifierSizeError);
	list[0].mASBD.mFormatID = 'none';
	CHECK(AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, sizeof(list[0]), list,
		&size, &index) == kAudioFormatUnsupportedDataFormatError);
#endif

	printf("%s (%d failures)\n", g_failures ? "FAIL" : "PASS", g_failures);
	return g_failures != 0;
}
