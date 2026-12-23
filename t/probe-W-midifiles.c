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

	// Run 51327658278 answered the rest; these rows are still open.
	start(0, 1, 0, 96);
	TRACK(0, 0x90, 60, 100, 0, 0xF0, 1, 0xF7, 96, 60, 0, END);
	one("running status after sysex", g_file, g_size, 0);
	start(1, 3, 0, 96);
	TRACK(NOTE, END);
	TRACK(END);
	TRACK(TEMPO, END);
	one("empty and tempo only later chunks", g_file, g_size, 0);
	start(0, 1, 0, 96);
	TRACK(0, 0xFF, 0x03, 1, 'n', END);
	one("format0 name only", g_file, g_size, 0);
	start(0, 1, 0, 96);
	TRACK(NOTE, END);
	memcpy(g_file + g_size, "junk", 4);
	g_size += 4;
	one("bytes after the last track", g_file, g_size, 0);
	start(0, 0, 0, 96);
	one("no tracks", g_file, g_size, 0);
	start(3, 1, 0, 96);
	TRACK(NOTE, END);
	one("format 3", g_file, g_size, 0);
	one("three bytes", g_file, 3, 0);
	start(0, 1, 0xE3, 40);
	TRACK(0x87, 0x68, 0x90, 60, 100, 0x83, 0x74, 0x80, 60, 33, END);
	one("smpte 29", g_file, g_size, 0);

	// A file of beats with one tempo into empty sequences that are not of type beats.
	start(1, 2, 0, 48);
	TRACK(TEMPO, END);
	TRACK(NOTE, END);
	into("one tempo into empty seconds", sequenceOf(kMusicSequenceType_Seconds, 0, 0));
	into("one tempo into empty samples", sequenceOf(kMusicSequenceType_Samples, 0, 0));

	// What a tempo track that has only one of tempo and time signature is written with.
	MusicSequence written = sequenceOf(kMusicSequenceType_Beats, 0, 1);
	create("tempo only", written, kMusicSequenceFile_MIDIType, 0);
	MusicTrack track = NULL;
	MusicSequenceGetTempoTrack(written, &track);
	MusicTrackClear(track, 0, 100);
	MusicTrackNewExtendedTempoEvent(track, 4, 90);
	create("tempo at beat 4", written, kMusicSequenceFile_MIDIType, 0);
	create("unknown type", written, 'none', 0);
	load("unknown hint", written, g_file, g_size, 'none', 0);
	DisposeMusicSequence(written);

	// An SMPTE file into a sequence with a tempo event, and what an SMPTE-loaded and a hand-made
	// sequence of seconds are saved as.
	start(0, 1, 0xE7, 40);
	TRACK(0x87, 0x68, 0x90, 60, 100, 0x83, 0x74, 60, 0, END);
	into("smpte into one tempo", sequenceOf(kMusicSequenceType_Beats, 0, 1));
	start(1, 2, 0xE7, 40);
	TRACK(TEMPO, END);
	TRACK(NOTE, END);
	one("smpte with its own tempo", g_file, g_size, 0);
	start(0, 1, 0xE7, 40);
	TRACK(0x87, 0x68, 0x90, 60, 100, 0x83, 0x74, 60, 0, END);
	MusicSequence loaded = NULL;
	NewMusicSequence(&loaded);
	load("smpte to save", loaded, g_file, g_size, kMusicSequenceFile_AnyType, 0);
	create("smpte loaded, 0", loaded, kMusicSequenceFile_MIDIType, 0);
	create("smpte loaded, -6360", loaded, kMusicSequenceFile_MIDIType, -6360);
	DisposeMusicSequence(loaded);
	MusicSequence seconds = sequenceOf(kMusicSequenceType_Seconds, 0, 1);
	const MIDINoteMessage note = { 0, 60, 100, 0, 1 };
	MusicSequenceNewTrack(seconds, &track);
	MusicTrackNewMIDINoteEvent(track, 1, &note);
	create("seconds by hand, 0", seconds, kMusicSequenceFile_MIDIType, 0);
	create("seconds by hand, -6360", seconds, kMusicSequenceFile_MIDIType, -6360);
	DisposeMusicSequence(seconds);
	return 0;
}
