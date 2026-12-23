// CFLAGS: -DDARLING=1 -framework AudioToolbox -framework CoreFoundation
// Standard MIDI files and music sequences: MusicSequenceFileLoad, LoadData, Create and CreateData.
//
// The files are built here. What Apple's documentation leaves open (error codes, where meta events
// go, SMPTE files, what a damaged file does) is Darling's own choice and is checked under DARLING
// only; elsewhere a damaged file only has to be survived.
#include <AudioToolbox/AudioToolbox.h>
#include <math.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <unistd.h>

static int g_failures = 0;

#define CHECK(cond) do { if (!(cond)) { printf("FAIL %d: %s\n", __LINE__, #cond); g_failures++; } } while (0)

// Format 1, 96 ticks a beat: a tempo map, then one track.
static const UInt8 kSong[] = {
	'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 1, 0, 2, 0, 96,
	'M', 'T', 'r', 'k', 0, 0, 0, 19,
	0, 0xFF, 0x51, 3, 0x07, 0xA1, 0x20, // 120 beats a minute
	0, 0xFF, 0x58, 4, 4, 2, 24, 8,
	0, 0xFF, 0x2F, 0,
	'M', 'T', 'r', 'k', 0, 0, 0, 39,
	0, 0xFF, 0x03, 2, 'h', 'i',
	0, 0xC0, 5,
	0, 0x90, 60, 100,
	0, 64, 90, // running status
	96, 60, 0, // a note-on of velocity 0 ends a note
	0, 0x80, 64, 33,
	0, 0xB1, 7, 101,
	0, 0xF0, 4, 0x7E, 0x7F, 0x09, 0xF7,
	0x81, 0x40, 0xFF, 0x2F, 0 // the track ends two beats later
};

static OSStatus loadBytes(MusicSequence sequence, const UInt8* bytes, size_t size, MusicSequenceLoadFlags flags)
{
	CFDataRef data = CFDataCreate(NULL, bytes, (CFIndex) size);
	OSStatus status = MusicSequenceFileLoadData(sequence, data, kMusicSequenceFile_MIDIType, flags);
	CFRelease(data);
	return status;
}

static UInt32 trackCount(MusicSequence sequence)
{
	UInt32 count = 12345;
	CHECK(MusicSequenceGetTrackCount(sequence, &count) == noErr);
	return count;
}

static MusicTrack trackAt(MusicSequence sequence, UInt32 index)
{
	MusicTrack track = NULL;
	CHECK(MusicSequenceGetIndTrack(sequence, index, &track) == noErr);
	return track;
}

static void appendBytes(char* out, size_t size, const UInt8* bytes, UInt32 count)
{
	for (UInt32 i = 0; i < count; i++)
		snprintf(out + strlen(out), size - strlen(out), " %02x", bytes[i]);
}

// The events of a track as text, one a line.
static void describe(MusicTrack track, char* out, size_t size)
{
	MusicEventIterator iterator = NULL;
	CHECK(NewMusicEventIterator(track, &iterator) == noErr);
	Boolean has = false;
	while (MusicEventIteratorHasCurrentEvent(iterator, &has) == noErr && has)
	{
		MusicTimeStamp time = 0;
		MusicEventType type = 0;
		const void* data = NULL;
		UInt32 length = 0;
		CHECK(MusicEventIteratorGetEventInfo(iterator, &time, &type, &data, &length) == noErr);
		snprintf(out + strlen(out), size - strlen(out), "%.4f %u:", time, (unsigned) type);
		if (type == kMusicEventType_MIDINoteMessage)
		{
			const MIDINoteMessage* note = data;
			snprintf(out + strlen(out), size - strlen(out), " %u %u %u %u %.4f", note->channel, note->note,
				note->velocity, note->releaseVelocity, note->duration);
		}
		else if (type == kMusicEventType_MIDIChannelMessage)
		{
			const MIDIChannelMessage* message = data;
			const UInt8 bytes[] = { message->status, message->data1, message->data2 };
			appendBytes(out, size, bytes, 3);
		}
		else if (type == kMusicEventType_MIDIRawData)
		{
			const MIDIRawData* raw = data;
			appendBytes(out, size, raw->data, raw->length);
		}
		else if (type == kMusicEventType_Meta)
		{
			const MIDIMetaEvent* meta = data;
			appendBytes(out, size, &meta->metaEventType, 1);
			appendBytes(out, size, meta->data, meta->dataLength);
		}
		else if (type == kMusicEventType_ExtendedTempo)
			snprintf(out + strlen(out), size - strlen(out), " %.3f", ((const ExtendedTempoEvent*) data)->bpm);
		snprintf(out + strlen(out), size - strlen(out), "\n");
		MusicEventIteratorNextEvent(iterator);
	}
	DisposeMusicEventIterator(iterator);
}

static void describeAll(MusicSequence sequence, char* out, size_t size)
{
	MusicTrack tempo = NULL;
	out[0] = 0;
	CHECK(MusicSequenceGetTempoTrack(sequence, &tempo) == noErr);
	describe(tempo, out, size);
	for (UInt32 i = 0; i < trackCount(sequence); i++)
	{
		snprintf(out + strlen(out), size - strlen(out), "track\n");
		describe(trackAt(sequence, i), out, size);
	}
}

static void testSong(void)
{
	MusicSequence song = NULL, again = NULL;
	CHECK(NewMusicSequence(&song) == noErr && NewMusicSequence(&again) == noErr);
	CHECK(loadBytes(song, kSong, sizeof(kSong), kMusicSequenceLoadSMF_PreserveTracks) == noErr);
#ifdef DARLING
	CHECK(trackCount(song) == 1); // the tempo map chunk is no track of its own
#endif
	static char text[4096], reread[4096];
	describeAll(song, text, sizeof(text));
	CHECK(strstr(text, " 120.000\n") != NULL);
	CHECK(strstr(text, " 0 60 100 ") != NULL);
	CHECK(strstr(text, " 0 64 90 ") != NULL);
	CHECK(strstr(text, " c0 05 00\n") != NULL);
	CHECK(strstr(text, " b1 07 65\n") != NULL);
	CHECK(strstr(text, " f0 7e 7f 09 f7\n") != NULL);
#ifdef DARLING
	CHECK(strstr(text, " 0 60 100 0 1.0000\n") != NULL);
	CHECK(strstr(text, " 0 64 90 33 1.0000\n") != NULL);
	CHECK(strstr(text, " 58 04 02 18 08\ntrack\n") != NULL); // the time signature is in the tempo track
	CHECK(strstr(text, " 03 68 69\n") != NULL);
	MusicTimeStamp length = 0;
	UInt32 size = sizeof(length);
	CHECK(MusicTrackGetProperty(trackAt(song, 0), kSequenceTrackProperty_TrackLength, &length, &size) == noErr);
	CHECK(length == 3.0);
	MusicTrack tempo = NULL;
	SInt16 resolution = 0;
	size = sizeof(resolution);
	MusicSequenceGetTempoTrack(song, &tempo);
	CHECK(MusicTrackGetProperty(tempo, kSequenceTrackProperty_TimeResolution, &resolution, &size) == noErr);
	CHECK(resolution == 96);
#endif

	CFDataRef data = NULL;
	CHECK(MusicSequenceFileCreateData(song, kMusicSequenceFile_MIDIType, 0, 0, &data) == noErr);
	CHECK(data != NULL);
	if (data != NULL)
	{
		CHECK(MusicSequenceFileLoadData(again, data, kMusicSequenceFile_MIDIType, 0) == noErr);
		describeAll(again, reread, sizeof(reread));
#ifdef DARLING
		CHECK(strcmp(text, reread) == 0);
		CFDataRef second = NULL;
		CHECK(MusicSequenceFileCreateData(again, kMusicSequenceFile_MIDIType, 0, 0, &second) == noErr);
		CHECK(second != NULL && CFEqual(data, second));
		if (second != NULL)
			CFRelease(second);
#endif
		CFRelease(data);
	}
	DisposeMusicSequence(song);
	DisposeMusicSequence(again);
}

static void testOtherForms(void)
{
	// Format 0 with two channels, and a marker.
	static const UInt8 mixed[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0, 96,
		'M', 'T', 'r', 'k', 0, 0, 0, 25,
		0, 0xFF, 0x06, 1, 'a', 0, 0x90, 60, 100, 0, 0x91, 62, 100,
		96, 0x80, 60, 0, 0, 0x81, 62, 0, 0, 0xFF, 0x2F, 0
	};
	static const UInt8 patterns[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 2, 0, 2, 0, 96,
		'M', 'T', 'r', 'k', 0, 0, 0, 11, 0, 0x90, 60, 1, 96, 60, 0, 0, 0xFF, 0x2F, 0,
		'M', 'T', 'r', 'k', 0, 0, 0, 11, 0, 0x90, 62, 1, 96, 62, 0, 0, 0xFF, 0x2F, 0
	};
	// 25 frames a second of 40 ticks: a note at tick 1000, one second in, that lasts half a second.
	static const UInt8 smpte[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0xE7, 40,
		'M', 'T', 'r', 'k', 0, 0, 0, 13,
		0x87, 0x68, 0x90, 60, 100, 0x83, 0x74, 60, 0, 0, 0xFF, 0x2F, 0
	};
	MusicSequence sequence = NULL;

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, mixed, sizeof(mixed), kMusicSequenceLoadSMF_PreserveTracks) == noErr);
	CHECK(trackCount(sequence) == 1);
	DisposeMusicSequence(sequence);

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, mixed, sizeof(mixed), kMusicSequenceLoadSMF_ChannelsToTracks) == noErr);
	CHECK(trackCount(sequence) == 3);
	DisposeMusicSequence(sequence);

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, patterns, sizeof(patterns), 0) == noErr);
	CHECK(trackCount(sequence) == 2);
	DisposeMusicSequence(sequence);

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, smpte, sizeof(smpte), 0) == noErr);
	CHECK(trackCount(sequence) == 1);
#ifdef DARLING
	static char text[512], reread[512];
	MusicSequenceType type = 0;
	CHECK(MusicSequenceGetSequenceType(sequence, &type) == noErr && type == kMusicSequenceType_Seconds);
	describeAll(sequence, text, sizeof(text));
	CHECK(strstr(text, "1.0000 6: 0 60 100 0 0.5000\n") != NULL);
	CFDataRef data = NULL;
	CHECK(MusicSequenceFileCreateData(sequence, kMusicSequenceFile_MIDIType, 0, 0, &data) == noErr);
	if (data != NULL)
	{
		CHECK(CFDataGetBytePtr(data)[12] == 0xE7 && CFDataGetBytePtr(data)[13] == 40);
		MusicSequence again = NULL;
		NewMusicSequence(&again);
		CHECK(MusicSequenceFileLoadData(again, data, kMusicSequenceFile_AnyType, 0) == noErr);
		describeAll(again, reread, sizeof(reread));
		CHECK(strcmp(text, reread) == 0);
		DisposeMusicSequence(again);
		CFRelease(data);
	}
#endif
	DisposeMusicSequence(sequence);
}

// A damaged file: Darling refuses it and leaves the sequence alone.
static void damaged(int line, const UInt8* bytes, size_t size)
{
	// An exact copy, so that a read past the end is one past the block.
	UInt8* copy = malloc(size ? size : 1);
	memcpy(copy, bytes, size);
	MusicSequence sequence = NULL;
	NewMusicSequence(&sequence);
	OSStatus status = loadBytes(sequence, copy, size, 0);
#ifdef DARLING
	if (status != kAudioFileInvalidFileError || trackCount(sequence) != 0)
	{
		printf("FAIL %d: damaged file of %zu bytes gives %d\n", line, size, (int) status);
		g_failures++;
	}
#else
	(void) status;
	(void) line;
#endif
	DisposeMusicSequence(sequence);
	free(copy);
}

#define ONE_TRACK 'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0, 96, 'M', 'T', 'r', 'k'
#define DAMAGED(...) do { static const UInt8 b[] = { __VA_ARGS__ }; damaged(__LINE__, b, sizeof(b)); } while (0)

static void testHostile(void)
{
	for (size_t size = 0; size < sizeof(kSong); size++)
		damaged(__LINE__, kSong, size);
	DAMAGED('R', 'I', 'F', 'F', 0, 0, 0, 6, 0, 0, 0, 1, 0, 96);
	DAMAGED('M', 'T', 'h', 'd', 0xFF, 0xFF, 0xFF, 0xFF, 0, 0, 0, 1, 0, 96);
	DAMAGED('M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 1, 0xFF, 0xFF, 0, 96); // 65535 tracks, none there
	DAMAGED('M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0, 0, 'M', 'T', 'r', 'k', 0, 0, 0, 0); // no ticks
	DAMAGED('M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0xE7, 0, 'M', 'T', 'r', 'k', 0, 0, 0, 0);
	DAMAGED('M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0x80, 40, 'M', 'T', 'r', 'k', 0, 0, 0, 0);
	DAMAGED(ONE_TRACK, 0xFF, 0xFF, 0xFF, 0xFF); // the chunk length lies
	DAMAGED(ONE_TRACK, 0, 0, 0, 8, 0x81, 0x80, 0x80, 0x80, 0, 0x90, 60, 1); // a delta time of five bytes
	DAMAGED(ONE_TRACK, 0, 0, 0, 3, 0, 60, 1); // running status without a status
	DAMAGED(ONE_TRACK, 0, 0, 0, 4, 0, 0x90, 0x80, 1);
	DAMAGED(ONE_TRACK, 0, 0, 0, 7, 0, 0xFF, 1, 0xFF, 0xFF, 0xFF, 0x7F); // the meta event length lies
	DAMAGED(ONE_TRACK, 0, 0, 0, 6, 0, 0xF0, 0xFF, 0xFF, 0xFF, 0x7F);
	DAMAGED(ONE_TRACK, 0, 0, 0, 2, 0, 0xF4);

	// 3000 tracks of one note each, and delta times that add up to more than 32 bits.
	static const UInt8 header[] = { 'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 1, 0x0B, 0xB8, 0, 96 };
	static const UInt8 chunk[] = { 'M', 'T', 'r', 'k', 0, 0, 0, 12,
		0, 0x90, 60, 1, 96, 0x80, 60, 0, 0, 0xFF, 0x2F, 0 };
	static UInt8 many[sizeof(header) + 3000 * sizeof(chunk)];
	memcpy(many, header, sizeof(header));
	for (int i = 0; i < 3000; i++)
		memcpy(many + sizeof(header) + i * sizeof(chunk), chunk, sizeof(chunk));
	MusicSequence sequence = NULL;
	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, many, sizeof(many), 0) == noErr);
	CHECK(trackCount(sequence) == 3000);
	DisposeMusicSequence(sequence);

	// The last four bytes are the end of the track.
	static UInt8 late[22 + 100 * 7 + 4] = { ONE_TRACK, 0, 0, 0x02, 0xC0 };
	for (int i = 0; i < 100; i++)
		memcpy(late + 22 + i * 7, (const UInt8[]) { 0xFF, 0xFF, 0xFF, 0x7F, 0xB0, 7, 1 }, 7);
	memcpy(late + 22 + 100 * 7, (const UInt8[]) { 0, 0xFF, 0x2F, 0 }, 4);
	NewMusicSequence(&sequence);
	OSStatus status = loadBytes(sequence, late, sizeof(late), 0);
#ifdef DARLING
	CHECK(status == noErr);
	// Once the events before them are gone, the others are further apart than a file can say.
	CHECK(MusicTrackClear(trackAt(sequence, 0), 0, 99.0 * 0x0FFFFFFF / 96) == noErr);
	CFDataRef data = NULL;
	CHECK(MusicSequenceFileCreateData(sequence, kMusicSequenceFile_MIDIType, 0, 0, &data) == kAudio_ParamError);
#else
	(void) status;
#endif
	DisposeMusicSequence(sequence);
}

#ifdef DARLING
// Appending, the type and the resolution of a sequence that is loaded into.
static void testRules(void)
{
	// Format 0, 48 ticks a beat: an SMPTE offset and a note.
	static const UInt8 offset[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0, 48,
		'M', 'T', 'r', 'k', 0, 0, 0, 20,
		0, 0xFF, 0x54, 5, 1, 2, 3, 4, 5, 0, 0x90, 60, 100, 48, 60, 0, 0, 0xFF, 0x2F, 0
	};
	static char text[1024];
	MusicSequence sequence = NULL;
	MusicTrack tempo = NULL, track = NULL;
	MusicSequenceType type = 0;

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, offset, sizeof(offset), 0) == noErr);
	describeAll(sequence, text, sizeof(text));
	CHECK(strstr(text, " 54 01 02 03 04 05\ntrack\n") != NULL);
	CHECK(loadBytes(sequence, kSong, sizeof(kSong), 0) == noErr);
	CHECK(trackCount(sequence) == 2);
	SInt16 resolution = 0;
	UInt32 size = sizeof(resolution);
	MusicSequenceGetTempoTrack(sequence, &tempo);
	CHECK(MusicTrackGetProperty(tempo, kSequenceTrackProperty_TimeResolution, &resolution, &size) == noErr);
	CHECK(resolution == 48); // that of the first load
	DisposeMusicSequence(sequence);

	// An empty sequence takes the type of the file.
	NewMusicSequence(&sequence);
	CHECK(MusicSequenceSetSequenceType(sequence, kMusicSequenceType_Seconds) == noErr);
	CHECK(loadBytes(sequence, kSong, sizeof(kSong), 0) == noErr);
	CHECK(MusicSequenceGetSequenceType(sequence, &type) == noErr && type == kMusicSequenceType_Beats);
	DisposeMusicSequence(sequence);

	// A sequence of seconds with a track takes no file of beats.
	NewMusicSequence(&sequence);
	CHECK(MusicSequenceSetSequenceType(sequence, kMusicSequenceType_Seconds) == noErr);
	CHECK(MusicSequenceNewTrack(sequence, &track) == noErr);
	CHECK(loadBytes(sequence, kSong, sizeof(kSong), 0) == kAudioToolboxErr_InvalidSequenceType);
	CHECK(trackCount(sequence) == 1);
	describeAll(sequence, text, sizeof(text));
	CHECK(strcmp(text, "track\n") == 0);
	CHECK(MusicSequenceGetSequenceType(sequence, &type) == noErr && type == kMusicSequenceType_Seconds);
	DisposeMusicSequence(sequence);
}

// Replacing a file keeps its permissions, and a write that fails keeps the file.
static void testReplace(MusicSequence song, CFURLRef url, const char* path)
{
	struct stat before, after;
	CHECK(chmod(path, 0600) == 0);
	CHECK(MusicSequenceFileCreate(song, url, kMusicSequenceFile_MIDIType,
		kMusicSequenceFileFlags_EraseFile, 0) == noErr);
	CHECK(stat(path, &before) == 0 && (before.st_mode & 0777) == 0600);

	// A limit on the size of files stands in for a full disk.
	struct rlimit old, small;
	CHECK(getrlimit(RLIMIT_FSIZE, &old) == 0);
	small = old;
	small.rlim_cur = 8;
	signal(SIGXFSZ, SIG_IGN);
	int limited = setrlimit(RLIMIT_FSIZE, &small) == 0;
	OSStatus status = MusicSequenceFileCreate(song, url, kMusicSequenceFile_MIDIType,
		kMusicSequenceFileFlags_EraseFile, 0);
	setrlimit(RLIMIT_FSIZE, &old);
	if (!limited || status == noErr)
		printf("note: no file size limit here, a failed write is not tested\n");
	else
		CHECK(stat(path, &after) == 0 && after.st_size == before.st_size);
}
#endif

static void testFiles(void)
{
	char directory[] = "/tmp/midifiles.XXXXXX";
	CHECK(mkdtemp(directory) != NULL);
	char path[sizeof(directory) + 16];
	snprintf(path, sizeof(path), "%s/song.mid", directory);
	CFURLRef url = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8*) path, (CFIndex) strlen(path), false);

	MusicSequence song = NULL, again = NULL;
	NewMusicSequence(&song);
	NewMusicSequence(&again);
	CHECK(MusicSequenceFileLoad(again, url, kMusicSequenceFile_AnyType, 0) != noErr); // no such file yet
	CHECK(loadBytes(song, kSong, sizeof(kSong), 0) == noErr);
	CHECK(MusicSequenceFileCreate(song, url, kMusicSequenceFile_MIDIType, 0, 0) == noErr);
#ifdef DARLING
	CHECK(MusicSequenceFileCreate(song, url, kMusicSequenceFile_MIDIType, 0, 0) == kAudioFilePermissionsError);
	CHECK(MusicSequenceFileCreate(song, url, kMusicSequenceFile_iMelodyType,
		kMusicSequenceFileFlags_EraseFile, 0) == kAudioFileUnsupportedFileTypeError);
	CHECK(MusicSequenceFileLoad(again, url, kMusicSequenceFile_iMelodyType, 0) == kAudioFileUnsupportedFileTypeError);
	CHECK(MusicSequenceFileCreate(song, url, kMusicSequenceFile_MIDIType,
		kMusicSequenceFileFlags_EraseFile, -6360) == kAudio_ParamError);
#endif
	CHECK(MusicSequenceFileCreate(song, url, kMusicSequenceFile_MIDIType,
		kMusicSequenceFileFlags_EraseFile, 480) == noErr);
	CHECK(MusicSequenceFileLoad(again, url, kMusicSequenceFile_AnyType, 0) == noErr);
	static char text[4096], reread[4096];
	describeAll(song, text, sizeof(text));
	describeAll(again, reread, sizeof(reread));
#ifdef DARLING
	CHECK(strcmp(text, reread) == 0);
	testReplace(song, url, path);
#endif

	// A sequence of samples has no form in a MIDI file.
	MusicSequence samples = NULL;
	NewMusicSequence(&samples);
	CHECK(MusicSequenceSetSequenceType(samples, kMusicSequenceType_Samples) == noErr);
	CFDataRef data = NULL;
	CHECK(MusicSequenceFileCreateData(samples, kMusicSequenceFile_MIDIType, 0, 0, &data) != noErr);

	DisposeMusicSequence(samples);
	DisposeMusicSequence(song);
	DisposeMusicSequence(again);
	CFRelease(url);
	unlink(path);
	CHECK(rmdir(directory) == 0); // no temporary file is left behind
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(50);
	testSong();
	testOtherForms();
	testHostile();
#ifdef DARLING
	testRules();
#endif
	testFiles();
	if (g_failures)
		printf("%d failures\n", g_failures);
	else
		printf("PASS\n");
	return g_failures != 0;
}
