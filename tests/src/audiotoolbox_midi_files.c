// CFLAGS: -DDARLING=1 -framework AudioToolbox -framework CoreFoundation
// Standard MIDI files and music sequences: MusicSequenceFileLoad, LoadData, Create and CreateData.
//
// The files are built here. Rows outside DARLING are what macOS 26.7.3 does, observed in
// https://github.com/cristim/darling/actions/runs/51327658278 and
// https://github.com/cristim/darling/actions/runs/51340712703.
// Under DARLING: what was not observed, and where Darling differs on purpose (a failed load leaves
// the sequence as it was, and an SMPTE file gives its notes their times).
#include <AudioToolbox/AudioToolbox.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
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
	CHECK(trackCount(song) == 1); // the chunk with only the tempo map is no track
	static char text[4096], reread[4096];
	describeAll(song, text, sizeof(text));
	CHECK(strstr(text, " 120.000\n") != NULL);
	CHECK(strstr(text, " 0 60 100 0 1.0000\n") != NULL);
	CHECK(strstr(text, " 0 64 90 ") != NULL);
	CHECK(strstr(text, " c0 05 00\n") != NULL);
	CHECK(strstr(text, " b1 07 65\n") != NULL);
	CHECK(strstr(text, " f0 7e 7f 09 f7\n") != NULL);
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
#ifdef DARLING
	CHECK(strstr(text, " 0 64 90 33 1.0000\n") != NULL);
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

// What a file may hold besides its notes.
static void testChunks(void)
{
	// A system exclusive event between a status and the data that runs on it, then junk.
	static const UInt8 exclusive[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0, 96,
		'M', 'T', 'r', 'k', 0, 0, 0, 15, 0, 0x90, 60, 100, 0, 0xF0, 1, 0xF7, 96, 60, 0, 0, 0xFF, 0x2F, 0,
		'j', 'u', 'n', 'k'
	};
	// Format 1: a track with a note, an empty one and one with only a tempo.
	static const UInt8 later[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 1, 0, 3, 0, 96,
		'M', 'T', 'r', 'k', 0, 0, 0, 11, 0, 0x90, 60, 100, 96, 60, 0, 0, 0xFF, 0x2F, 0,
		'M', 'T', 'r', 'k', 0, 0, 0, 4, 0, 0xFF, 0x2F, 0,
		'M', 'T', 'r', 'k', 0, 0, 0, 11, 0, 0xFF, 0x51, 3, 7, 0xA1, 0x20, 0, 0xFF, 0x2F, 0
	};
	static const UInt8 none[] = { 'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 0, 0, 96 };
	static const UInt8 three[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 3, 0, 1, 0, 96, 'M', 'T', 'r', 'k', 0, 0, 0, 4, 0, 0xFF, 0x2F, 0
	};
	static char text[512];
	MusicSequence sequence = NULL;

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, exclusive, sizeof(exclusive), 0) == noErr);
	describeAll(sequence, text, sizeof(text));
	CHECK(strstr(text, "0.0000 6: 0 60 100 0 1.0000\n") != NULL);
	DisposeMusicSequence(sequence);

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, later, sizeof(later), 0) == noErr);
	CHECK(trackCount(sequence) == 1);
	DisposeMusicSequence(sequence);

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, none, sizeof(none), 0) == kAudioUnitErr_UnknownFileType);
	CHECK(loadBytes(sequence, three, sizeof(three), 0) == kAudioUnitErr_UnknownFileType);
	CHECK(trackCount(sequence) == 0);
	DisposeMusicSequence(sequence);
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
	// Two notes of one pitch, a note that is never ended, running status after a meta event and a
	// note number with its high bit set.
	static const UInt8 notes[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 0, 0, 1, 0, 96,
		'M', 'T', 'r', 'k', 0, 0, 0, 36,
		0, 0x90, 60, 100, 48, 60, 90, 48, 60, 0, 48, 60, 0,
		0, 0x90, 62, 1, 0, 0x90, 64, 1, 0, 0xFF, 0x06, 0, 96, 64, 0,
		0, 0x90, 0x80, 1, 0, 0xFF, 0x2F, 0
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
	for (UInt32 i = 0; i < 3; i++) // each as long as the chunk
	{
		MusicTimeStamp length = 0;
		UInt32 size = sizeof(length);
		CHECK(MusicTrackGetProperty(trackAt(sequence, i), kSequenceTrackProperty_TrackLength, &length, &size)
			== noErr);
		CHECK(length == 1.0);
	}
	DisposeMusicSequence(sequence);

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, patterns, sizeof(patterns), 0) == kAudioUnitErr_UnknownFileType); // format 2
	CHECK(trackCount(sequence) == 0);
	DisposeMusicSequence(sequence);

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, notes, sizeof(notes), 0) == noErr);
	static char played[1024];
	describeAll(sequence, played, sizeof(played));
	CHECK(strstr(played, "0.0000 6: 0 60 100 0 1.5000\n") != NULL); // a note-off ends the latest note
	CHECK(strstr(played, "0.5000 6: 0 60 90 0 0.5000\n") != NULL);
	CHECK(strstr(played, " 0 62 1 0 0.0000\n") != NULL);
	CHECK(strstr(played, " 0 64 1 0 1.0000\n") != NULL);
	CHECK(strstr(played, " 0 0 1 0 0.0000\n") != NULL);
	DisposeMusicSequence(sequence);

	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, smpte, sizeof(smpte), 0) == noErr);
	CHECK(trackCount(sequence) == 1);
	MusicSequenceType type = 0;
	CHECK(MusicSequenceGetSequenceType(sequence, &type) == noErr && type == kMusicSequenceType_Seconds);
	// Saved with resolution 0 or its own, it gets a time signature and a tempo.
	static const UInt8 head[] = {
		'M', 'T', 'h', 'd', 0, 0, 0, 6, 0, 1, 0, 2, 0xE7, 40,
		'M', 'T', 'r', 'k', 0, 0, 0, 19,
		0, 0xFF, 0x58, 4, 4, 2, 24, 8, 0, 0xFF, 0x51, 3, 7, 0xA1, 0x20, 0, 0xFF, 0x2F, 0
	};
	static const SInt16 asked[] = { 0, -6360 };
	CFDataRef data = NULL;
	for (int i = 0; i < 2; i++)
	{
		data = NULL;
		CHECK(MusicSequenceFileCreateData(sequence, kMusicSequenceFile_MIDIType, 0, asked[i], &data) == noErr);
		CHECK(data != NULL && CFDataGetLength(data) > (CFIndex) sizeof(head)
			&& memcmp(CFDataGetBytePtr(data), head, sizeof(head)) == 0);
		if (data != NULL && i == 0)
			CFRelease(data);
	}
#ifdef DARLING
	// The notes are placed through the tempo of 120 that holds without a tempo event; none is added.
	static char text[512], reread[512];
	describeAll(sequence, text, sizeof(text));
	CHECK(strncmp(text, "track\n", 6) == 0);
	CHECK(strstr(text, "2.0000 6: 0 60 100 0 1.0000\n") != NULL);
	if (data != NULL)
	{
		MusicSequence again = NULL;
		NewMusicSequence(&again);
		CHECK(MusicSequenceFileLoadData(again, data, kMusicSequenceFile_MIDIType, 0) == noErr);
		describeAll(again, reread, sizeof(reread));
		const char* tracks = strstr(reread, "track\n"); // the file adds a time signature
		CHECK(tracks != NULL && strcmp(text, tracks) == 0);
		DisposeMusicSequence(again);
	}
#endif
	if (data != NULL)
		CFRelease(data);
	DisposeMusicSequence(sequence);

	// The same note at 29 frames a second, which counts as 29.
	static UInt8 drop[sizeof(smpte)];
	memcpy(drop, smpte, sizeof(smpte));
	drop[12] = 0xE3;
	NewMusicSequence(&sequence);
	CHECK(loadBytes(sequence, drop, sizeof(drop), 0) == noErr);
	MusicTrack tempo = NULL;
	SInt16 resolution = 0;
	UInt32 size = sizeof(resolution);
	MusicSequenceGetTempoTrack(sequence, &tempo);
	CHECK(MusicTrackGetProperty(tempo, kSequenceTrackProperty_TimeResolution, &resolution, &size) == noErr);
	CHECK(resolution == -7384);
#ifdef DARLING
	describeAll(sequence, text, sizeof(text));
	CHECK(strstr(text, "1.7241 6: 0 60 100 0 0.8621\n") != NULL);
#endif
	DisposeMusicSequence(sequence);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(50);
	testSong();
	testChunks();
	testOtherForms();
	if (g_failures)
		printf("%d failures\n", g_failures);
	else
		printf("PASS\n");
	return g_failures != 0;
}
