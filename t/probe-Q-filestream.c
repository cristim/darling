// CFLAGS: -framework AudioToolbox -framework CoreFoundation
// Round 2: values asked with the exact size the property info states (round 1 passed 512 bytes and got '!siz'),
// the constants (cut off in round 1: a probe's output is kept from the end, 30000 bytes), and split tags.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static const char *cc(UInt32 v)
{
	static char s[4][16];
	static int n;
	char *o = s[n = (n + 1) % 4];
	int printable = 1;
	for (int i = 0; i < 4; i++) { o[i] = (char)(v >> (24 - 8 * i)); if (o[i] < 32 || o[i] > 126) printable = 0; }
	o[4] = 0;
	if (!printable) snprintf(o, 16, "%d", (int)v);
	return o;
}

/* the values as the SDK has them, to compare with those Darling takes from the reference */
static const struct { const char *name; UInt32 value; } constants[] = {
	{ "kAudioFileStreamProperty_ReadyToProducePackets", (UInt32)kAudioFileStreamProperty_ReadyToProducePackets },
	{ "kAudioFileStreamProperty_FileFormat", (UInt32)kAudioFileStreamProperty_FileFormat },
	{ "kAudioFileStreamProperty_DataFormat", (UInt32)kAudioFileStreamProperty_DataFormat },
	{ "kAudioFileStreamProperty_FormatList", (UInt32)kAudioFileStreamProperty_FormatList },
	{ "kAudioFileStreamProperty_MagicCookieData", (UInt32)kAudioFileStreamProperty_MagicCookieData },
	{ "kAudioFileStreamProperty_AudioDataByteCount", (UInt32)kAudioFileStreamProperty_AudioDataByteCount },
	{ "kAudioFileStreamProperty_AudioDataPacketCount", (UInt32)kAudioFileStreamProperty_AudioDataPacketCount },
	{ "kAudioFileStreamProperty_MaximumPacketSize", (UInt32)kAudioFileStreamProperty_MaximumPacketSize },
	{ "kAudioFileStreamProperty_DataOffset", (UInt32)kAudioFileStreamProperty_DataOffset },
	{ "kAudioFileStreamProperty_ChannelLayout", (UInt32)kAudioFileStreamProperty_ChannelLayout },
	{ "kAudioFileStreamProperty_PacketToFrame", (UInt32)kAudioFileStreamProperty_PacketToFrame },
	{ "kAudioFileStreamProperty_FrameToPacket", (UInt32)kAudioFileStreamProperty_FrameToPacket },
	{ "kAudioFileStreamProperty_PacketTableInfo", (UInt32)kAudioFileStreamProperty_PacketTableInfo },
	{ "kAudioFileStreamProperty_PacketSizeUpperBound", (UInt32)kAudioFileStreamProperty_PacketSizeUpperBound },
	{ "kAudioFileStreamProperty_BitRate", (UInt32)kAudioFileStreamProperty_BitRate },
	{ "kAudioFileStreamError_UnsupportedFileType", (UInt32)kAudioFileStreamError_UnsupportedFileType },
	{ "kAudioFileStreamError_UnsupportedDataFormat", (UInt32)kAudioFileStreamError_UnsupportedDataFormat },
	{ "kAudioFileStreamError_UnsupportedProperty", (UInt32)kAudioFileStreamError_UnsupportedProperty },
	{ "kAudioFileStreamError_BadPropertySize", (UInt32)kAudioFileStreamError_BadPropertySize },
	{ "kAudioFileStreamError_NotOptimized", (UInt32)kAudioFileStreamError_NotOptimized },
	{ "kAudioFileStreamError_InvalidPacketOffset", (UInt32)kAudioFileStreamError_InvalidPacketOffset },
	{ "kAudioFileStreamError_InvalidFile", (UInt32)kAudioFileStreamError_InvalidFile },
	{ "kAudioFileStreamError_ValueUnknown", (UInt32)kAudioFileStreamError_ValueUnknown },
	{ "kAudioFileStreamError_DataUnavailable", (UInt32)kAudioFileStreamError_DataUnavailable },
	{ "kAudioFileStreamError_IllegalOperation", (UInt32)kAudioFileStreamError_IllegalOperation },
	{ "kAudioFileStreamError_UnspecifiedError", (UInt32)kAudioFileStreamError_UnspecifiedError },
	{ "kAudioFileStreamError_DiscontinuityCantRecover", (UInt32)kAudioFileStreamError_DiscontinuityCantRecover },
	{ "kAudioFileStreamPropertyFlag_PropertyIsCached", (UInt32)kAudioFileStreamPropertyFlag_PropertyIsCached },
	{ "kAudioFileStreamPropertyFlag_CacheProperty", (UInt32)kAudioFileStreamPropertyFlag_CacheProperty },
	{ "kAudioFileStreamParseFlag_Discontinuity", (UInt32)kAudioFileStreamParseFlag_Discontinuity },
	{ "kAudioFileStreamSeekFlag_OffsetIsEstimated", (UInt32)kAudioFileStreamSeekFlag_OffsetIsEstimated },
};

static const char *tag = "";
static int quiet, packetCount, ready;
static SInt64 dataOffset;

static void value(AudioFileStreamID s, AudioFileStreamPropertyID p)
{
	UInt32 size = 0; Boolean writable = 0; unsigned char b[512] = {0};
	/* input of the packet/frame translations: mFrame = 5000, mPacket = 3 */
	if (p == 'pkfr' || p == 'frpk') { SInt64 in[2] = { 5000, 3 }; memcpy(b, in, sizeof(in)); }
	OSStatus info = AudioFileStreamGetPropertyInfo(s, p, &size, &writable);
	UInt32 got = info || size > 500 ? 4 : size;
	OSStatus st = AudioFileStreamGetProperty(s, p, &got, b);
	printf("Q: %s %s info %s %u get %s %u", tag, cc(p), cc(info), (unsigned)size, cc(st), (unsigned)got);
	for (UInt32 i = 0; !st && i < got && i < 64; i++) printf("%s%02x", i % 4 ? "" : " ", b[i]);
	if (!st && got < 500) {
		UInt32 more = got + 1;
		printf(" | one more byte: %s", cc(AudioFileStreamGetProperty(s, p, &more, b)));
	}
	printf("\n");
}

static const AudioFileStreamPropertyID all[] = { 'redy', 'ffmt', 'dfmt', 'flst', 'mgic', 'bcnt', 'pcnt', 'psze', 'doff', 'cmap', 'pkfr', 'frpk', 'pnfo', 'pkub', 'brat' };
static void values(AudioFileStreamID s) { for (size_t i = 0; i < sizeof(all) / sizeof(all[0]); i++) value(s, all[i]); }

static void onProperty(void *u, AudioFileStreamID s, AudioFileStreamPropertyID p, AudioFileStreamPropertyFlags *flags)
{
	if (!quiet) printf("Q: %s callback %s\n", tag, cc(p));
	if (p == 'redy') {
		UInt32 size = sizeof(dataOffset);
		ready++;
		AudioFileStreamGetProperty(s, 'doff', &size, &dataOffset);
	}
}

static void onPackets(void *u, UInt32 bytes, UInt32 count, const void *data, AudioStreamPacketDescription *d) { packetCount += count; }

static AudioFileStreamID openAs(const char *what, AudioFileTypeID type)
{
	AudioFileStreamID s = NULL;
	tag = what;
	packetCount = ready = 0;
	dataOffset = -1;
	OSStatus st = AudioFileStreamOpen(NULL, onProperty, onPackets, type, &s);
	if (st) printf("Q: %s open = %s\n", what, cc(st));
	return st ? NULL : s;
}

static void seek(AudioFileStreamID s, SInt64 packet)
{
	SInt64 offset = -999; AudioFileStreamSeekFlags flags = 99;
	OSStatus st = AudioFileStreamSeek(s, packet, &offset, &flags);
	printf("Q: %s seek %lld = %s, offset %lld, flags %u\n", tag, (long long)packet, cc(st), (long long)offset, (unsigned)flags);
}

static size_t mp3(unsigned char *p, int index)
{
	memset(p, index + 1, 417);
	memcpy(p, "\xff\xfb\x90\x00", 4);
	return 417;
}

/* AAC LC 44.1 kHz stereo; the payload is a silent frame that decodes, or filler */
static size_t adts(unsigned char *p, int index, int real)
{
	static const unsigned char silence[] = { 0x21, 0x00, 0x49, 0x90, 0x02, 0x19, 0x00, 0x23, 0x80 };
	size_t n = real ? 7 + sizeof(silence) : 207;
	unsigned char h[7] = { 0xff, 0xf1, 0x50, 0x80, (unsigned char)(n >> 3), (unsigned char)((n & 7) << 5 | 0x1f), 0xfc };
	memset(p, index + 1, n);
	memcpy(p, h, 7);
	if (real) memcpy(p + 7, silence, sizeof(silence));
	return n;
}

static unsigned char cbr[8192], tagged[8192], xing[8192], aac[8192], silent[8192];

static void whole(const char *what, AudioFileTypeID type, const unsigned char *d, size_t size)
{
	AudioFileStreamID s = openAs(what, type);
	if (!s) return;
	printf("Q: %s before data\n", tag);
	values(s);
	seek(s, 1);
	printf("Q: %s parse = %s, %d packets\n", tag, cc(AudioFileStreamParseBytes(s, (UInt32)size, d, 0)), packetCount);
	values(s);
	seek(s, 4); seek(s, 8); seek(s, 100);
	AudioFileStreamClose(s);
}

int main(void)
{
	alarm(50);
	setvbuf(stdout, NULL, _IONBF, 0);

	size_t cbrN = 0, taggedN = 310, xingN, aacN = 0, silentN = 0;
	for (int i = 0; i < 8; i++) cbrN += mp3(cbr + cbrN, i);
	memcpy(tagged, "ID3\3\0\0\0\0\2\54", 10); /* 300 bytes of tag */
	for (int i = 0; i < 8; i++) taggedN += mp3(tagged + taggedN, i);
	xingN = mp3(xing, 0);
	memset(xing + 4, 0, xingN - 4);
	memcpy(xing + 36, "Xing\0\0\0\7\0\0\0\10\0\0\x0e\xa9", 16);
	for (int i = 0; i < 100; i++) xing[52 + i] = (unsigned char)(i * 256 / 100);
	for (int i = 0; i < 8; i++) xingN += mp3(xing + xingN, i);
	for (int i = 0; i < 8; i++) aacN += adts(aac + aacN, i, 0);
	for (int i = 0; i < 8; i++) silentN += adts(silent + silentN, i, 1);

	AudioFileTypeID types[] = { 0, 'MPG1', 'MPG2', 'MPG3', 'adts', 'WAVE', 'AIFF', 'm4af', 'mp4f', 'caff', 'flac', 'zzzz' };
	for (size_t i = 0; i < sizeof(types) / sizeof(types[0]); i++) {
		AudioFileStreamID s = NULL;
		OSStatus st = AudioFileStreamOpen(NULL, onProperty, onPackets, types[i], &s);
		printf("Q: open %s = %s\n", types[i] ? cc(types[i]) : "0", cc(st));
		if (!st) AudioFileStreamClose(s);
	}

	/* a tag, and frames, split over calls */
	const size_t pieces[] = { 1, 7, 100, 301, 417 };
	for (size_t i = 0; i < 5; i++)
		for (int which = 0; which < 3; which++) {
			const unsigned char *d = which == 0 ? tagged : which == 1 ? cbr : aac;
			size_t size = which == 0 ? taggedN : which == 1 ? cbrN : aacN;
			quiet = 1;
			AudioFileStreamID s = openAs("split", 0);
			OSStatus st = 0;
			for (size_t at = 0; s && !st && at < size; at += pieces[i])
				st = AudioFileStreamParseBytes(s, (UInt32)(size - at < pieces[i] ? size - at : pieces[i]), d + at, 0);
			printf("Q: split %s piece %zu: %s ready %d doff %lld packets %d\n", which == 0 ? "tagged" : which == 1 ? "mp3" : "adts",
				pieces[i], cc(st), ready, (long long)dataOffset, packetCount);
			if (s) AudioFileStreamClose(s);
		}

	quiet = 0;
	whole("xing", 'MPG3', xing, xingN);
	whole("tagged", 'MPG3', tagged, taggedN);
	whole("adts-silent", 'adts', silent, silentN);
	whole("adts", 'adts', aac, aacN);
	whole("mp3", 'MPG3', cbr, cbrN);

	for (size_t i = 0; i < sizeof(constants) / sizeof(constants[0]); i++)
		printf("Q: constant %s = %s (%u)\n", constants[i].name, cc(constants[i].value), (unsigned)constants[i].value);
	return 0;
}
