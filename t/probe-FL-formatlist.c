// CFLAGS: -framework AudioToolbox -framework CoreFoundation
// Prints the AAC format list and the statuses that Darling's AudioFormat.cpp guesses. Exported API only.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define ITEMS 8

static void print_item(const AudioFormatListItem* item)
{
	const AudioStreamBasicDescription* f = &item->mASBD;
	const UInt32 id = f->mFormatID;
	printf("    %c%c%c%c %g Hz %u ch, flags %u, frames %u, bytes/packet %u, layout %08x\n", id >> 24, id >> 16,
		id >> 8, id, f->mSampleRate, (unsigned) f->mChannelsPerFrame, (unsigned) f->mFormatFlags,
		(unsigned) f->mFramesPerPacket, (unsigned) f->mBytesPerPacket, (unsigned) item->mChannelLayoutTag);
}

static void print_list(const char* name, UInt32 formatID, double rate, UInt32 channels, const void* cookie,
	UInt32 cookieSize)
{
	AudioFormatInfo info;
	memset(&info, 0, sizeof(info));
	info.mASBD.mFormatID = formatID;
	info.mASBD.mSampleRate = rate;
	info.mASBD.mChannelsPerFrame = channels;
	info.mMagicCookie = cookie;
	info.mMagicCookieSize = cookieSize;

	AudioFormatListItem list[ITEMS];
	UInt32 size = 0;
	OSStatus status = AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, sizeof(info), &info, &size);
	printf("%s: info %d, size %u", name, (int) status, (unsigned) size);
	if (status != noErr || size > sizeof(list))
	{
		printf("\n");
		return;
	}
	size = sizeof(list);
	status = AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list);
	printf("; get %d, size %u\n", (int) status, (unsigned) size);
	if (status != noErr)
		return;
	for (UInt32 i = 0; i < size / sizeof(list[0]); i++)
		print_item(&list[i]);

	UInt32 index = 99, indexSize = sizeof(index);
	status = AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, size, list, &indexSize, &index);
	printf("    first playable: %d, %u\n", (int) status, (unsigned) index);
}

static void print_cookie(const char* name, const unsigned char* config, UInt32 size)
{
	unsigned char es[64] = { 0x03, (unsigned char) (size + 23), 0x00, 0x00, 0x00, 0x04, (unsigned char) (size + 15),
		0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x05, (unsigned char) size };
	memcpy(es + 22, config, size);
	memcpy(es + 22 + size, "\x06\x01\x02", 3);

	printf("-- %s\n", name);
	print_list("  ES descriptor", kAudioFormatMPEG4AAC, 0, 0, es, size + 25);
	print_list("  bare config", kAudioFormatMPEG4AAC, 0, 0, config, size);

	AudioStreamBasicDescription f;
	memset(&f, 0, sizeof(f));
	f.mFormatID = kAudioFormatMPEG4AAC;
	UInt32 asbdSize = sizeof(f);
	OSStatus status = AudioFormatGetProperty(kAudioFormatProperty_FormatInfo, size + 25, es, &asbdSize, &f);
	printf("  FormatInfo: %d, %g Hz %u ch, frames %u\n", (int) status, f.mSampleRate,
		(unsigned) f.mChannelsPerFrame, (unsigned) f.mFramesPerPacket);
}

#define COOKIE(name, ...) do { static const unsigned char c[] = { __VA_ARGS__ }; print_cookie(name, c, sizeof(c)); } while (0)

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(60);

	COOKIE("LC 44100 stereo", 0x12, 0x10);
	COOKIE("LC 48000 5.1", 0x11, 0xb0);
	COOKIE("LC 960 frames", 0x12, 0x14);
	COOKIE("HE explicit", 0x2b, 0x92, 0x08, 0x00);
	COOKIE("HE sync extension", 0x13, 0x90, 0x56, 0xe5, 0xa0);
	COOKIE("HE mono, no word on PS", 0x2b, 0x8a, 0x08, 0x00);
	COOKIE("HE v2 explicit", 0xeb, 0x8a, 0x08, 0x00);
	COOKIE("HE v2 sync extension", 0x13, 0x88, 0x56, 0xe5, 0xa5, 0x48, 0x80);
	COOKIE("sync extension without SBR", 0x13, 0x90, 0x56, 0xe5, 0x00);
	COOKIE("sync extension cut off", 0x13, 0x90, 0x56);
	COOKIE("cut off", 0x12);
	COOKIE("reserved rate index", 0x16, 0x90);
	COOKIE("written out rate", 0x17, 0x80, 0x00, 0x00, 0x10);
	COOKIE("channel configuration 0", 0x12, 0x00);
	COOKIE("AAC Main", 0x0a, 0x10);

	// does a cookie without SBR signalling list LC only when the description states the doubled rate?
	static const unsigned char lc22[] = { 0x03, 0x19, 0x00, 0x00, 0x00, 0x04, 0x11, 0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0,
		0, 0, 0, 0x05, 0x02, 0x13, 0x90, 0x06, 0x01, 0x02 };
	print_list("LC 22050 cookie, description rate 0", kAudioFormatMPEG4AAC, 0, 2, lc22, sizeof(lc22));
	print_list("LC 22050 cookie, description rate 44100", kAudioFormatMPEG4AAC, 44100, 2, lc22, sizeof(lc22));

	print_list("HE ID without a cookie", kAudioFormatMPEG4AAC_HE, 44100, 2, NULL, 0);
	print_list("HE v2 ID without a cookie", kAudioFormatMPEG4AAC_HE_V2, 44100, 2, NULL, 0);
	print_list("no cookie, nothing else", kAudioFormatMPEG4AAC, 0, 0, NULL, 0);
	print_list("no cookie, 32000 Hz stereo", kAudioFormatMPEG4AAC, 32000, 2, NULL, 0);
	print_list("no cookie, 48000 Hz 7 channels", kAudioFormatMPEG4AAC, 48000, 7, NULL, 0);
	print_list("MP3 44100 Hz stereo", kAudioFormatMPEGLayer3, 44100, 2, NULL, 0);

	// sizes and unusual arguments
	static const unsigned char ps[] = { 0xeb, 0x8a, 0x08, 0x00 };
	AudioFormatInfo info;
	memset(&info, 0, sizeof(info));
	info.mASBD.mFormatID = kAudioFormatMPEG4AAC;
	info.mMagicCookie = ps;
	info.mMagicCookieSize = sizeof(ps);
	AudioFormatListItem list[ITEMS];
	memset(list, 0, sizeof(list));
	UInt32 size = sizeof(list[0]), index = 99;
	OSStatus status = AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, list);
	printf("buffer of one item for a longer list: %d, size %u\n", (int) status, (unsigned) size);
	print_item(&list[0]);
	list[0].mASBD.mFormatID = 'none';
	size = sizeof(index);
	status = AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, sizeof(list[0]), list, &size,
		&index);
	printf("nothing playable: %d, index %u\n", (int) status, (unsigned) index);
	size = sizeof(index);
	status = AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, sizeof(list[0]) - 1, list,
		&size, &index);
	printf("specifier shorter than an item: %d\n", (int) status);
	size = 0;
	status = AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, 4, &info, &size);
	printf("short specifier: %d\n", (int) status);
	status = AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, 0, NULL, &size);
	printf("NULL specifier: %d\n", (int) status);
	return 0;
}
