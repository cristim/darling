// CFLAGS: -framework AudioToolbox -framework CoreFoundation
// What does macOS do with Standard MIDI files where the documentation is silent?
#include <AudioToolbox/AudioToolbox.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

static sigjmp_buf env;
static void fault(int s) { siglongjmp(env, s); }

static void events(const char* what, MusicTrack track)
{
	MusicEventIterator it = NULL;
	Boolean has = false;
	SInt16 resolution = 0;
	MusicTimeStamp length = -1;
	UInt32 size = sizeof(length);
	MusicTrackGetProperty(track, kSequenceTrackProperty_TrackLength, &length, &size);
	size = sizeof(resolution);
	OSStatus r = MusicTrackGetProperty(track, kSequenceTrackProperty_TimeResolution, &resolution, &size);
	printf("W: %s: length %g resolution %d (%d)\n", what, length, resolution, (int) r);
	NewMusicEventIterator(track, &it);
	for (int n = 0; n < 20 && MusicEventIteratorHasCurrentEvent(it, &has) == noErr && has; n++)
	{
		MusicTimeStamp time = 0;
		MusicEventType type = 0;
		const void* data = NULL;
		UInt32 bytes = 0;
		MusicEventIteratorGetEventInfo(it, &time, &type, &data, &bytes);
		printf("W: %s:   %g type %u:", what, time, (unsigned) type);
		for (UInt32 i = 0; i < bytes && i < 24; i++)
			printf(" %02x", ((const UInt8*) data)[i]);
		printf("\n");
		MusicEventIteratorNextEvent(it);
	}
	DisposeMusicEventIterator(it);
}

static void dump(const char* what, MusicSequence sequence)
{
	UInt32 count = 0;
	MusicSequenceType type = 0;
	MusicTrack track = NULL;
	MusicSequenceGetTrackCount(sequence, &count);
	MusicSequenceGetSequenceType(sequence, &type);
	printf("W: %s: %u tracks, type %08x\n", what, (unsigned) count, (unsigned) type);
	MusicSequenceGetTempoTrack(sequence, &track);
	events(what, track);
	for (UInt32 i = 0; i < count && i < 6; i++)
	{
		MusicSequenceGetIndTrack(sequence, i, &track);
		events(what, track);
	}
}

static OSStatus load(const char* what, MusicSequence sequence, const UInt8* bytes, size_t size,
	MusicSequenceFileTypeID hint, MusicSequenceLoadFlags flags)
{
	CFDataRef data = CFDataCreate(NULL, bytes, (CFIndex) size);
	OSStatus r = MusicSequenceFileLoadData(sequence, data, hint, flags);
	CFRelease(data);
	printf("W: %s: load = %d\n", what, (int) r);
	return r;
}

static void one(const char* what, const UInt8* bytes, size_t size, MusicSequenceLoadFlags flags)
{
	MusicSequence sequence = NULL;
	int s = sigsetjmp(env, 1);
	if (s != 0)
	{
		printf("W: %s: signal %d\n", what, s);
		return;
	}
	NewMusicSequence(&sequence);
	load(what, sequence, bytes, size, kMusicSequenceFile_AnyType, flags);
	dump(what, sequence);
	DisposeMusicSequence(sequence);
}

static void create(const char* what, MusicSequence sequence, MusicSequenceFileTypeID type, SInt16 resolution)
{
	CFDataRef data = NULL;
	int s = sigsetjmp(env, 1);
	if (s != 0)
	{
		printf("W: %s: signal %d\n", what, s);
		return;
	}
	OSStatus r = MusicSequenceFileCreateData(sequence, type, 0, resolution, &data);
	printf("W: %s: create = %d", what, (int) r);
	if (r == noErr && data != NULL)
	{
		printf(", %ld bytes:", (long) CFDataGetLength(data));
		for (CFIndex i = 0; i < CFDataGetLength(data) && i < 120; i++)
			printf(" %02x", CFDataGetBytePtr(data)[i]);
		CFRelease(data);
	}
	printf("\n");
}

// The file being built; the lengths are counted, not typed.
static UInt8 g_file[512];
static size_t g_size;

static void start(int format, int tracks, int divisionHigh, int divisionLow)
{
	const UInt8 header[] = { 'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, format, 0, tracks, divisionHigh, divisionLow };
	memcpy(g_file, header, sizeof(header));
	g_size = sizeof(header);
}

static void chunk(const UInt8* events, size_t length)
{
	const UInt8 header[] = { 'M', 'T', 'r', 'k', 0, 0, length >> 8, length & 0xFF };
	memcpy(g_file + g_size, header, sizeof(header));
	memcpy(g_file + g_size + sizeof(header), events, length);
	g_size += sizeof(header) + length;
}

#define TRACK(...) do { static const UInt8 e[] = { __VA_ARGS__ }; chunk(e, sizeof(e)); } while (0)
#define END 0, 0xFF, 0x2F, 0
#define TEMPO 0, 0xFF, 0x51, 3, 7, 0xA1, 0x20
#define NOTE 0, 0x90, 60, 100, 96, 60, 0

// A sequence of the given type, with a track or a tempo event when asked for.
static MusicSequence sequenceOf(MusicSequenceType type, int withTrack, int withTempo)
{
	MusicSequence sequence = NULL;
	MusicTrack track = NULL;
	NewMusicSequence(&sequence);
	MusicSequenceSetSequenceType(sequence, type);
	if (withTrack)
		MusicSequenceNewTrack(sequence, &track);
	if (withTempo)
	{
		MusicSequenceGetTempoTrack(sequence, &track);
		MusicTrackNewExtendedTempoEvent(track, 0, 60);
	}
	return sequence;
}

static void into(const char* what, MusicSequence sequence)
{
	load(what, sequence, g_file, g_size, kMusicSequenceFile_AnyType, 0);
	dump(what, sequence);
	DisposeMusicSequence(sequence);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(50);
	signal(SIGSEGV, fault);
	signal(SIGBUS, fault);
	signal(SIGABRT, fault);

	// Where tempo, time signature, SMPTE offset and names go, in the first chunk and in a later
	// one; how notes pair; release velocity of a velocity 0 note-on.
	start(1, 2, 0, 96);
	TRACK(0, 0xFF, 0x03, 1, 't', TEMPO, 0, 0xFF, 0x58, 4, 4, 2, 24, 8, 0x60, 0xFF, 0x06, 0, END);
	TRACK(0, 0xFF, 0x03, 1, 'n', 0, 0x90, 60, 100, 48, 60, 90, 48, 60, 0, 48, 60, 0, 0, 0x80, 61, 9,
		0, 0x90, 62, 1, 0x81, 0x40, 0xFF, 0x2F, 0);
	static UInt8 song[512];
	const size_t songSize = g_size;
	memcpy(song, g_file, songSize);
	one("song", song, songSize, 0);
	start(1, 2, 0, 96);
	TRACK(0, 0x90, 60, 100, 96, 60, 0, END);
	TRACK(TEMPO, 0, 0xFF, 0x58, 4, 3, 2, 24, 8, 0, 0xFF, 0x54, 5, 1, 2, 3, 4, 5, NOTE, END);
	one("tempo in chunk 2", g_file, g_size, 0);
	start(0, 1, 0, 96);
	TRACK(0, 0xFF, 0x54, 5, 1, 2, 3, 4, 5, NOTE, END);
	one("smpte offset", g_file, g_size, 0);

	start(0, 1, 0, 96);
	TRACK(0, 0x91, 60, 100, 0, 0x90, 62, 100, 0, 0xF0, 1, 0xF7, 96, 0x81, 60, 0, 0, 0x80, 62, 0, END);
	one("channels", g_file, g_size, kMusicSequenceLoadSMF_ChannelsToTracks);
	start(0, 1, 0, 96);
	TRACK(0, 0x91, 60, 100, 0, 0x90, 62, 100, 96, 0x81, 60, 0, 0, 0x80, 62, 0, END);
	one("channels only", g_file, g_size, kMusicSequenceLoadSMF_ChannelsToTracks);
	start(0, 1, 0, 96);
	TRACK(TEMPO, END);
	one("format0 tempo only", g_file, g_size, 0);
	start(2, 2, 0, 96);
	TRACK(NOTE, END);
	TRACK(NOTE, END);
	one("format2", g_file, g_size, 0);
	// Note at tick 1000, 500 ticks long, at 25 and at 29.97 frames a second.
	start(0, 1, 0xE7, 40);
	TRACK(0x87, 0x68, 0x90, 60, 100, 0x83, 0x74, 60, 0, END);
	one("smpte 25", g_file, g_size, 0);
	start(0, 1, 0xE3, 40);
	TRACK(0x87, 0x68, 0x90, 60, 100, 0x83, 0x74, 60, 0, END);
	one("smpte 29", g_file, g_size, 0);

	// Damaged files.
	start(0, 1, 0, 96);
	TRACK(0, 0x90, 60, 1);
	one("no end of track", g_file, g_size, 0);
	start(1, 2, 0, 96);
	TRACK(NOTE, END);
	one("track missing", g_file, g_size, 0);
	start(0, 1, 0, 96);
	TRACK(NOTE, END);
	g_file[14 + 7] = 40; // the chunk now states more than it has
	one("chunk cut short", g_file, g_size, 0);
	start(0, 1, 0, 96);
	TRACK(0, 0x90, 60, 1, 0, 0xFF, 0x06, 0, 96, 60, 0, END);
	one("running status after meta", g_file, g_size, 0);
	start(0, 1, 0, 96);
	TRACK(0, 0x90, 0x80, 1, END);
	one("data byte 80", g_file, g_size, 0);
	static const UInt8 riff[] = { 'R', 'I', 'F', 'F', 0, 0, 0, 0 };
	one("not midi", riff, sizeof(riff), 0);

	// A file of beats (48 a beat, two tempos) and an SMPTE file into sequences of each type.
	start(1, 2, 0, 48);
	TRACK(TEMPO, 48, 0xFF, 0x51, 3, 3, 0xD0, 0x90, END);
	TRACK(NOTE, END);
	into("beats into empty seconds", sequenceOf(kMusicSequenceType_Seconds, 0, 0));
	into("beats into empty samples", sequenceOf(kMusicSequenceType_Samples, 0, 0));
	into("beats into seconds with track", sequenceOf(kMusicSequenceType_Seconds, 1, 0));
	into("beats into seconds with tempo", sequenceOf(kMusicSequenceType_Seconds, 0, 1));
	into("beats into samples with track", sequenceOf(kMusicSequenceType_Samples, 1, 0));
	into("beats into beats with track", sequenceOf(kMusicSequenceType_Beats, 1, 0));
	start(0, 1, 0xE7, 40);
	TRACK(0x87, 0x68, 0x90, 60, 100, 0x83, 0x74, 60, 0, END);
	into("smpte into beats with track", sequenceOf(kMusicSequenceType_Beats, 1, 0));

	// Error codes, and what a second load does.
	MusicSequence sequence = NULL;
	NewMusicSequence(&sequence);
	load("imelody hint", sequence, song, songSize, kMusicSequenceFile_iMelodyType, 0);
	load("first", sequence, song, songSize, kMusicSequenceFile_MIDIType, 0);
	load("second", sequence, song, songSize, kMusicSequenceFile_MIDIType, 0);
	dump("twice", sequence);
	create("resolution 0", sequence, kMusicSequenceFile_MIDIType, 0);
	create("any type", sequence, kMusicSequenceFile_AnyType, 0);
	create("imelody", sequence, kMusicSequenceFile_iMelodyType, 0);
	create("smpte resolution for beats", sequence, kMusicSequenceFile_MIDIType, -6360);

	MusicSequence seconds = NULL;
	MusicTrack track = NULL;
	const MIDINoteMessage note = { 0, 60, 100, 0, 1 };
	NewMusicSequence(&seconds);
	MusicSequenceSetSequenceType(seconds, kMusicSequenceType_Seconds);
	MusicSequenceNewTrack(seconds, &track);
	MusicTrackNewMIDINoteEvent(track, 2, &note);
	create("seconds, resolution 0", seconds, kMusicSequenceFile_MIDIType, 0);
	create("seconds, resolution 480", seconds, kMusicSequenceFile_MIDIType, 480);
	MusicSequence silent = sequenceOf(kMusicSequenceType_Beats, 1, 0);
	const MIDINoteMessage velocityZero = { 0, 60, 0, 0, 1 };
	MusicTrack silentTrack = NULL;
	MusicSequenceGetIndTrack(silent, 0, &silentTrack);
	printf("W: add velocity 0 = %d\n", (int) MusicTrackNewMIDINoteEvent(silentTrack, 0, &velocityZero));
	create("velocity 0", silent, kMusicSequenceFile_MIDIType, 0);
	MusicSequenceSetSequenceType(seconds, kMusicSequenceType_Samples);
	create("samples", seconds, kMusicSequenceFile_MIDIType, 0);

	const char* path = "/tmp/probe-w.mid";
	CFURLRef url = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8*) path, (CFIndex) strlen(path), false);
	unlink(path);
	printf("W: load missing file = %d\n", (int) MusicSequenceFileLoad(sequence, url, 0, 0));
	printf("W: create file = %d\n", (int) MusicSequenceFileCreate(sequence, url, kMusicSequenceFile_MIDIType, 0, 0));
	printf("W: create over it = %d\n", (int) MusicSequenceFileCreate(sequence, url, kMusicSequenceFile_MIDIType, 0, 0));
	struct stat info = { 0 };
	chmod(path, 0600);
	printf("W: create with erase = %d\n", (int) MusicSequenceFileCreate(sequence, url, kMusicSequenceFile_MIDIType,
		kMusicSequenceFileFlags_EraseFile, 0));
	stat(path, &info);
	printf("W: mode after erase = %o\n", info.st_mode & 0777);
	unlink(path);
	CFRelease(url);
	return 0;
}
