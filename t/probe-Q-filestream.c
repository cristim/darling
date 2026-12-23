// CFLAGS: -framework AudioToolbox -framework CoreFoundation
// What does AudioFileStream answer for MP3 and ADTS streams where the documentation is silent?
#include <AudioToolbox/AudioToolbox.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static sigjmp_buf env;
static void fault(int s) { siglongjmp(env, s); }
#define SAFE(what, expr) do { int s_ = sigsetjmp(env, 1); if (s_ == 0) printf("Q: %s = %ld\n", what, (long)(expr)); else printf("Q: %s = signal %d\n", what, s_); } while (0)

/* no jump target of its own: a fault here unwinds to the SAFE around the outer call */
#define NESTED(what, expr) do { printf("Q: %s ...\n", what); printf("Q: %s = %ld\n", what, (long)(expr)); } while (0)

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
static int action, quiet;
static AudioFileStreamID current;

static void value(AudioFileStreamID s, AudioFileStreamPropertyID p, const char *when)
{
	UInt32 size = 0xdead; Boolean writable = 9; unsigned char b[512] = {0};
	OSStatus info = AudioFileStreamGetPropertyInfo(s, p, &size, &writable);
	UInt32 got = sizeof(b);
	OSStatus st = AudioFileStreamGetProperty(s, p, &got, b);
	printf("Q: %s %s %s: info %s size %u writable %d, get %s size %u:", tag, when, cc(p), cc(info), (unsigned)size, writable, cc(st), (unsigned)got);
	if (st == 0 && p == kAudioFileStreamProperty_DataFormat) {
		AudioStreamBasicDescription *f = (void *)b;
		printf(" rate %g id %s flags %u bpp %u fpp %u bpf %u ch %u bits %u", f->mSampleRate, cc(f->mFormatID), (unsigned)f->mFormatFlags,
			(unsigned)f->mBytesPerPacket, (unsigned)f->mFramesPerPacket, (unsigned)f->mBytesPerFrame, (unsigned)f->mChannelsPerFrame, (unsigned)f->mBitsPerChannel);
	} else if (st == 0) {
		for (UInt32 i = 0; i < got && i < 160; i++) printf(" %02x", b[i]);
		/* an audio data format ID ('.mp3') or a file type ('MPG3')? */
		if (p == kAudioFileStreamProperty_FileFormat && got == 4) { UInt32 v; memcpy(&v, b, 4); printf(" = '%s'", cc(v)); }
	}
	printf("\n");
}

static const AudioFileStreamPropertyID all[] = { 'redy', 'ffmt', 'dfmt', 'flst', 'mgic', 'bcnt', 'pcnt', 'psze', 'doff', 'cmap', 'pkfr', 'frpk', 'pnfo', 'pkub', 'brat', 'zzzz' };
static void values(AudioFileStreamID s, const char *when)
{
	for (size_t i = 0; i < sizeof(all) / sizeof(all[0]); i++) value(s, all[i], when);
}

static void onProperty(void *u, AudioFileStreamID s, AudioFileStreamPropertyID p, AudioFileStreamPropertyFlags *flags)
{
	printf("Q: %s callback %s flags %u\n", tag, cc(p), (unsigned)*flags);
	if (!quiet) value(s, p, "in callback");
	if (action == 1) { action = 0; NESTED("close in property callback", AudioFileStreamClose(s)); }
}

static void onPackets(void *u, UInt32 bytes, UInt32 count, const void *data, AudioStreamPacketDescription *d)
{
	printf("Q: %s packets: bytes %u count %u descriptions %s", tag, (unsigned)bytes, (unsigned)count, d ? "set" : "NULL");
	for (UInt32 i = 0; d && i < count && i < 12; i++) {
		const unsigned char *p = (const unsigned char *)data + d[i].mStartOffset;
		printf(" [%lld %u %u %02x%02x]", (long long)d[i].mStartOffset, (unsigned)d[i].mDataByteSize, (unsigned)d[i].mVariableFramesInPacket, p[0], p[1]);
	}
	printf("\n");
	if (action == 2) { action = 0; NESTED("parse in packets callback", AudioFileStreamParseBytes(current, 4, "abcd", 0)); }
	if (action == 3) { action = 0; SInt64 o; AudioFileStreamSeekFlags f = 0; NESTED("seek in packets callback", AudioFileStreamSeek(current, 0, &o, &f)); }
	if (action == 4) { action = 0; NESTED("close in packets callback", AudioFileStreamClose(current)); }
}

static AudioFileStreamID openAs(const char *what, AudioFileTypeID type)
{
	AudioFileStreamID s = NULL;
	tag = what;
	OSStatus st = AudioFileStreamOpen(NULL, onProperty, onPackets, type, &s);
	printf("Q: %s open %s = %s\n", what, type ? cc(type) : "0", cc(st));
	return current = st ? NULL : s;
}

static void parse(AudioFileStreamID s, const unsigned char *d, size_t size, size_t piece, UInt32 flags)
{
	if (!s) return;
	for (size_t at = 0; at < size; at += piece) {
		OSStatus st = AudioFileStreamParseBytes(s, (UInt32)(size - at < piece ? size - at : piece), d + at, flags);
		if (st || piece >= 100) printf("Q: %s parse at %zu = %s\n", tag, at, cc(st));
		if (st) return;
	}
}

static size_t mp3(unsigned char *p, int index, int rate)
{
	static const int kbps[16] = { 0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0 };
	size_t n = 144 * kbps[rate] * 1000 / 44100;
	memset(p, index + 1, n);
	p[0] = 0xff; p[1] = 0xfb; p[2] = (unsigned char)(rate << 4); p[3] = 0;
	return n;
}

static size_t adts(unsigned char *p, int index, int channels)
{
	size_t n = 207;
	unsigned char h[7] = { 0xff, 0xf1, (unsigned char)(0x50 | channels >> 2), (unsigned char)((channels & 3) << 6), 207 >> 3, (207 & 7) << 5 | 0x1f, 0xfc };
	memset(p, index + 1, n);
	memcpy(p, h, 7);
	return n;
}

static unsigned char cbr[65536], vbr[65536], tagged[65536], xing[65536], aac[65536], multi[8192], junk[400000];

static void seek(AudioFileStreamID s, SInt64 packet)
{
	SInt64 offset = -999; AudioFileStreamSeekFlags flags = 99;
	OSStatus st = AudioFileStreamSeek(s, packet, &offset, &flags);
	printf("Q: %s seek %lld = %s, offset %lld, flags %u\n", tag, (long long)packet, cc(st), (long long)offset, (unsigned)flags);
}

static void whole(const char *what, AudioFileTypeID type, const unsigned char *d, size_t size, size_t piece)
{
	AudioFileStreamID s = openAs(what, type);
	if (!s) return;
	values(s, "before data");
	parse(s, d, size, piece, 0);
	values(s, "after data");
	seek(s, 0); seek(s, 1); seek(s, 10); seek(s, 100000); seek(s, -1);
	UInt32 v = 1;
	printf("Q: %s set brat = %s\n", tag, cc(AudioFileStreamSetProperty(s, 'brat', 4, &v)));
	UInt32 small = 1; unsigned char b[64];
	OSStatus st = AudioFileStreamGetProperty(s, 'dfmt', &small, b);
	printf("Q: %s get dfmt into 1 byte = %s, size %u\n", tag, cc(st), (unsigned)small);
	printf("Q: %s close = %s\n", tag, cc(AudioFileStreamClose(s)));
}

int main(void)
{
	static char alternate[65536];
	alarm(50);
	stack_t stack = { .ss_sp = alternate, .ss_size = sizeof(alternate) };
	struct sigaction act = { .sa_handler = fault, .sa_flags = SA_ONSTACK };
	setvbuf(stdout, NULL, _IONBF, 0);
	sigaltstack(&stack, NULL);
	sigaction(SIGSEGV, &act, NULL); sigaction(SIGBUS, &act, NULL); sigaction(SIGABRT, &act, NULL); sigaction(SIGTRAP, &act, NULL);

	for (size_t i = 0; i < sizeof(constants) / sizeof(constants[0]); i++)
		printf("Q: constant %s = %s (%u)\n", constants[i].name, cc(constants[i].value), (unsigned)constants[i].value);

	size_t cbrN = 0, vbrN = 0, taggedN = 310, xingN, aacN = 0;
	for (int i = 0; i < 8; i++) cbrN += mp3(cbr + cbrN, i, 9);
	for (int i = 0; i < 8; i++) vbrN += mp3(vbr + vbrN, i, i % 2 ? 9 : 5);
	memcpy(tagged, "ID3\3\0\0\0\0\2\54", 10); /* 300 bytes of tag */
	for (int i = 0; i < 8; i++) taggedN += mp3(tagged + taggedN, i, 9);
	xingN = mp3(xing, 0, 9);
	memset(xing + 4, 0, xingN - 4);
	memcpy(xing + 36, "Xing\0\0\0\7\0\0\0\10\0\0\x0e\xa9", 16);
	for (int i = 0; i < 100; i++) xing[52 + i] = (unsigned char)(i * 256 / 100);
	for (int i = 0; i < 8; i++) xingN += mp3(xing + xingN, i, 9);
	for (int i = 0; i < 8; i++) aacN += adts(aac + aacN, i, 2);

	AudioFileTypeID types[] = { 0, 'MPG1', 'MPG2', 'MPG3', 'adts', 'WAVE', 'AIFF', 'm4af', 'mp4f', 'caff', 'flac', 'zzzz' };
	for (size_t i = 0; i < sizeof(types) / sizeof(types[0]); i++) {
		AudioFileStreamID s = openAs("types", types[i]);
		if (s) AudioFileStreamClose(s);
	}

	whole("cbr", 'MPG3', cbr, cbrN, cbrN);
	quiet = 1;
	whole("vbr", 'MPG3', vbr, vbrN, vbrN);
	whole("id3", 'MPG3', tagged, taggedN, taggedN);
	whole("xing", 'MPG3', xing, xingN, xingN);
	quiet = 0;
	whole("adts", 'adts', aac, aacN, aacN);
	quiet = 1;

	/* one frame in one call, as Firefox does */
	AudioFileStreamID s = openAs("adts one frame", 'adts');
	parse(s, aac, 207, 207, 0);
	if (s) AudioFileStreamClose(s);
	whole("adts under MPG1", 'MPG1', aac, aacN, aacN);
	whole("adts under MPG3", 'MPG3', aac, aacN, aacN);
	whole("mp3 under adts", 'adts', cbr, cbrN, cbrN);
	whole("mp3 under 0", 0, cbr, cbrN, cbrN);
	size_t six = 0;
	for (int i = 0; i < 4; i++) six += adts(multi + six, i, 6);
	s = openAs("adts six channels", 'adts');
	parse(s, multi, six, six, 0);
	if (s) { value(s, 'cmap', "after"); value(s, 'dfmt', "after"); value(s, 'flst', "after"); value(s, 'mgic', "after"); AudioFileStreamClose(s); }

	/* packets per callback and when a packet is delivered */
	s = openAs("pieces of 100", 'MPG3'); parse(s, cbr, cbrN, 100, 0); if (s) AudioFileStreamClose(s);
	s = openAs("pieces of 1", 'MPG3'); parse(s, cbr, 3 * 417 + 5, 1, 0); if (s) AudioFileStreamClose(s);
	s = openAs("one mp3 frame", 'MPG3'); parse(s, cbr, 417, 417, 0); if (s) AudioFileStreamClose(s);
	s = openAs("partial last", 'MPG3'); parse(s, cbr, 3 * 417 + 200, 3 * 417 + 200, 0);
	if (s) { printf("Q: partial last: empty call = %s\n", cc(AudioFileStreamParseBytes(s, 0, cbr, 0))); AudioFileStreamClose(s); }

	s = openAs("discontinuity", 'MPG3');
	parse(s, cbr, 2 * 417 + 200, 2 * 417 + 200, 0);
	parse(s, cbr + 4 * 417, cbrN - 4 * 417, 4096, kAudioFileStreamParseFlag_Discontinuity);
	if (s) { seek(s, 2); AudioFileStreamClose(s); }
	s = openAs("flag on every piece", 'MPG3'); parse(s, cbr, cbrN, 500, kAudioFileStreamParseFlag_Discontinuity); if (s) AudioFileStreamClose(s);
	s = openAs("seek then other data", 'MPG3');
	parse(s, cbr, cbrN, cbrN, 0);
	if (s) { seek(s, 3); parse(s, cbr + 3 * 417 + 50, cbrN - 3 * 417 - 50, 4096, 0); AudioFileStreamClose(s); }

	/* how much junk is accepted */
	const size_t amounts[] = { 100, 5000, 40000, 140000, 300000 };
	for (size_t i = 0; i < 5; i++) {
		memset(junk, 0x55, amounts[i]);
		memcpy(junk + amounts[i], cbr, cbrN);
		char name[32];
		snprintf(name, sizeof(name), "junk %zu", amounts[i]);
		s = openAs(name, 'MPG3'); parse(s, junk, amounts[i] + cbrN, 4096, 0); if (s) { value(s, 'doff', "after"); AudioFileStreamClose(s); }
	}
	memset(junk, 0, sizeof(junk));
	s = openAs("zeros", 'MPG3'); parse(s, junk, sizeof(junk), 8192, 0);
	if (s) { parse(s, cbr, cbrN, cbrN, 0); AudioFileStreamClose(s); }

	/* WAVE, for a later change: are there packet descriptions? */
	static unsigned char wave[4044] = "RIFF\xc4\x0f\0\0WAVEfmt \x10\0\0\0\1\0\2\0\x44\xac\0\0\x10\xb1\2\0\4\0\x10\0data\xa0\x0f\0\0";
	s = openAs("wave", 'WAVE'); parse(s, wave, sizeof(wave), sizeof(wave), 0); if (s) { values(s, "after data"); AudioFileStreamClose(s); }

	/* risky cases last */
	s = openAs("reentry parse", 'MPG3'); action = 2; if (s) SAFE("outer parse", AudioFileStreamParseBytes(s, (UInt32)cbrN, cbr, 0));
	s = openAs("reentry seek", 'MPG3'); action = 3; if (s) SAFE("outer parse", AudioFileStreamParseBytes(s, (UInt32)cbrN, cbr, 0));
	s = openAs("close in property", 'MPG3'); action = 1; if (s) SAFE("outer parse", AudioFileStreamParseBytes(s, (UInt32)cbrN, cbr, 0));
	s = openAs("close in packets", 'MPG3'); action = 4; if (s) SAFE("outer parse", AudioFileStreamParseBytes(s, (UInt32)cbrN, cbr, 0));
	action = 0;
	AudioFileStreamID none = NULL;
	SAFE("open, NULL output", AudioFileStreamOpen(NULL, onProperty, onPackets, 0, NULL));
	SAFE("open, NULL callbacks", AudioFileStreamOpen(NULL, NULL, NULL, 'MPG3', &none));
	if (none) SAFE("parse, NULL callbacks", AudioFileStreamParseBytes(none, (UInt32)cbrN, cbr, 0));
	if (none) SAFE("parse NULL data", AudioFileStreamParseBytes(none, 10, NULL, 0));
	SAFE("parse NULL stream", AudioFileStreamParseBytes(NULL, 1, cbr, 0));
	SAFE("close NULL", AudioFileStreamClose(NULL));
	return 0;
}
