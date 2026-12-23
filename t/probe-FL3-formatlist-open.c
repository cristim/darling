// CFLAGS: -framework AudioToolbox -framework CoreFoundation
// Questions about the AAC format list still open. Each line changes one argument of a call shown to succeed.
// Exported API only; buffers and specifiers lie in larger ones.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static AudioFormatListItem g_list[16];

static AudioFormatInfo format_info(UInt32 formatID, const unsigned char* cookie, UInt32 size)
{
	AudioFormatInfo info;
	memset(&info, 0, sizeof(info));
	info.mASBD.mFormatID = formatID;
	info.mMagicCookie = cookie;
	info.mMagicCookieSize = size;
	return info;
}

static void get_list(const char* name, AudioFormatInfo info, UInt32 room)
{
	UInt32 size = room;
	const OSStatus status = AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(info), &info, &size, g_list);
	printf("%s, room %u: status %d, size %u\n", name, (unsigned) room, (int) status, (unsigned) size);
}

static void get_size(const char* name, AudioFormatInfo info, UInt32 specifierSize)
{
	UInt32 size = 12345;
	const OSStatus status = AudioFormatGetPropertyInfo(kAudioFormatProperty_FormatList, specifierSize, &info, &size);
	printf("size query, %s, specifier %u: status %d, size %u\n", name, (unsigned) specifierSize, (int) status,
		(unsigned) size);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(60);

	// HE-AAC v2 in an ES descriptor: three entries
	static const unsigned char ps[] = { 0x03, 0x1b, 0x00, 0x00, 0x00, 0x04, 0x13, 0x40, 0x15, 0, 0, 0, 0, 0, 0, 0, 0,
		0, 0, 0, 0x05, 0x04, 0xeb, 0x8a, 0x08, 0x00, 0x06, 0x01, 0x02 };
	const AudioFormatInfo aac = format_info(kAudioFormatMPEG4AAC, ps, sizeof(ps));
	const AudioFormatInfo mp3 = format_info(kAudioFormatMPEGLayer3, ps, sizeof(ps));
	const AudioFormatInfo empty = format_info(kAudioFormatMPEG4AAC, NULL, 0);

	get_list("HE v2", aac, 288);
	get_list("HE v2", aac, 49);
	get_list("HE v2", aac, 95);
	get_list("HE v2", aac, 289);
	get_list("no cookie", empty, 288);
	get_list("no cookie", empty, 48);
	get_list("no cookie", empty, 0);
	get_list("MP3 instead of AAC", mp3, 288);

	get_size("AAC", aac, sizeof(aac));
	get_size("MP3", mp3, sizeof(mp3));
	get_size("AAC", aac, 4);
	get_size("MP3", mp3, 4);

	// the first playable entry of the list of three, with each room for the index
	UInt32 listSize = 288;
	if (AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(aac), &aac, &listSize, g_list) == noErr)
	{
		static const UInt32 rooms[] = { 4, 5, 8, 3, 0 };
		for (int i = 0; i < 5; i++)
		{
			UInt32 indices[4] = { 99, 99, 99, 99 };
			UInt32 size = rooms[i];
			const OSStatus status = AudioFormatGetProperty(kAudioFormatProperty_FirstPlayableFormatFromList, listSize,
				g_list, &size, indices);
			printf("first playable, room %u: status %d, size %u, index %u\n", (unsigned) rooms[i], (int) status,
				(unsigned) size, (unsigned) indices[0]);
		}
	}
	// AudioFormatGetProperty with a specifier that is not all there, then with none: the riskiest last
	UInt32 size = 288;
	OSStatus status = AudioFormatGetProperty(kAudioFormatProperty_FormatList, 4, &aac, &size, g_list);
	printf("HE v2, specifier 4: status %d, size %u\n", (int) status, (unsigned) size);
	size = 288;
	status = AudioFormatGetProperty(kAudioFormatProperty_FormatList, sizeof(aac), NULL, &size, g_list);
	printf("no specifier: status %d, size %u\n", (int) status, (unsigned) size);
	return 0;
}
