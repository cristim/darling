// CFLAGS: -framework AudioToolbox -framework CoreFoundation
// What AudioFormat does with a format list buffer of each size, for cookies it can read (ES descriptors).
// Exported API only; every buffer lies in a larger one filled with a guard byte.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define GUARD 0xa5
#define SPACE 1024

static union {
	double align;
	unsigned char bytes[SPACE];
	AudioFormatListItem items[SPACE / sizeof(AudioFormatListItem)];
} g_buffer;

static void fill_guard(void)
{
	memset(g_buffer.bytes, GUARD, SPACE);
}

// Bytes that are no longer the guard, and where the last of them is
static void print_touched(void)
{
	unsigned count = 0, end = 0;
	for (unsigned i = 0; i < SPACE; i++)
	{
		if (g_buffer.bytes[i] != GUARD)
		{
			count++;
			end = i + 1;
		}
	}
	printf("touched %u bytes, up to offset %u\n", count, end);
}

// The ES descriptor of an AudioSpecificConfig
static UInt32 descriptor(unsigned char cookie[64], const unsigned char* config, UInt32 size)
{
	const unsigned char head[] = { 0x03, (unsigned char) (size + 23), 0x00, 0x00, 0x00, 0x04,
		(unsigned char) (size + 15), 0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x05, (unsigned char) size };
	memcpy(cookie, head, sizeof(head));
	memcpy(cookie + sizeof(head), config, size);
	memcpy(cookie + sizeof(head) + size, "\x06\x01\x02", 3);
	return sizeof(head) + size + 3;
}

static AudioFormatInfo format_info(const unsigned char* cookie, UInt32 size, double rate, UInt32 channels)
{
	AudioFormatInfo info;
	memset(&info, 0, sizeof(info));
	info.mASBD.mFormatID = kAudioFormatMPEG4AAC;
	info.mASBD.mSampleRate = rate;
	info.mASBD.mChannelsPerFrame = channels;
	info.mMagicCookie = cookie;
	info.mMagicCookieSize = size;
	return info;
}

// The list with room for so many bytes; returns the size given back, or 0 on an error
static UInt32 get_list(const char* name, AudioFormatInfo info, UInt32 room)
{
	fill_guard();
	UInt32 size = room;
	const OSStatus status = AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size,
		g_buffer.bytes);
	printf("%s, room %u: status %d, size %u, ", name, (unsigned) room, (int) status, (unsigned) size);
	print_touched();
	if (status != noErr || size > SPACE)
		return 0;
	for (UInt32 i = 0; i < size / sizeof(AudioFormatListItem); i++)
	{
		const AudioStreamBasicDescription* f = &g_buffer.items[i].mASBD;
		printf("    %08x %g Hz %u ch, frames %u, layout %08x\n", (unsigned) f->mFormatID, f->mSampleRate,
			(unsigned) f->mChannelsPerFrame, (unsigned) f->mFramesPerPacket,
			(unsigned) g_buffer.items[i].mChannelLayoutTag);
	}
	return size;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(60);

	static const unsigned char lcConfig[] = { 0x12, 0x10 }, psConfig[] = { 0xeb, 0x8a, 0x08, 0x00 },
		lc22Config[] = { 0x13, 0x90 };
	unsigned char lc[64], ps[64], lc22[64];
	const UInt32 lcSize = descriptor(lc, lcConfig, sizeof(lcConfig));
	const UInt32 psSize = descriptor(ps, psConfig, sizeof(psConfig));
	const UInt32 lc22Size = descriptor(lc22, lc22Config, sizeof(lc22Config));

	get_list("LC 22050, description rate 0 and 0 channels", format_info(lc22, lc22Size, 0, 0), 336);

	// the size of the index after success, with more room than it needs
	const UInt32 size = get_list("HE v2 for the first playable format", format_info(ps, psSize, 0, 0), 336);
	if (size)
	{
		AudioFormatListItem list[8];
		memcpy(list, g_buffer.bytes, size < sizeof(list) ? size : sizeof(list));
		fill_guard();
		UInt32 indexSize = 16;
		const OSStatus status = AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList,
			size < sizeof(list) ? size : sizeof(list), list, &indexSize, g_buffer.bytes);
		printf("first playable, room 16: status %d, size %u, ", (int) status, (unsigned) indexSize);
		print_touched();
	}

	// from the roomiest to the smallest
	static const UInt32 rooms[] = { 336, 288, 287, 144, 143, 96, 48, 47, 0 };
	for (int i = 0; i < 9; i++)
	{
		get_list("LC", format_info(lc, lcSize, 0, 0), rooms[i]);
		get_list("HE v2", format_info(ps, psSize, 0, 0), rooms[i]);
	}
	return 0;
}
