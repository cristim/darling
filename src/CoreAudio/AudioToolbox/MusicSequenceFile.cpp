/*
This file is part of Darling.

Copyright (C) 2026 Lubos Dolezel

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// Standard MIDI files (Standard MIDI File 1.0) and music sequences.
//
// The file is untrusted: every read is checked against the end of its chunk, and nothing is
// allocated from a length or a count that the file states before the bytes are there.
//
// "macOS" in a comment is what macOS 26.7.3 was observed to do:
// https://github.com/cristim/darling/actions/runs/51327658278
// https://github.com/cristim/darling/actions/runs/51340712703

#include <AudioToolbox/AudioFile.h>
#include <AudioToolbox/MusicPlayer.h>
#include <CarbonCore/MacErrors.h>
#include <algorithm>
#include <cerrno>
#include <climits>
#include <cstddef>
#include <cstring>
#include <fcntl.h>
#include <map>
#include <new>
#include <sys/stat.h>
#include <unistd.h>
#include "MusicSequenceImpl.h"

namespace
{

// Darling's own limit on the size of a file, which bounds the memory the events need.
const size_t kMaxFileSize = 16 * 1024 * 1024;

// The ticks in a second of an SMPTE time base, or 0 when the division is not one.
//
// QUIRK: 29 frames a second count as 29, not as the drop frame rate of 30000/1001 that the file
// format means. Evidence: black-box observation on macOS 26.7.3
// (run 51327658278), tier 2: a note at tick 1000, at 40 ticks a frame, is 0.862069 seconds in.
// Test: tests/src/audiotoolbox_midi_files.c, testOtherForms.
Float64 smpteTicksPerSecond(SInt16 division)
{
	const int frames = -(division >> 8);
	if (frames != 24 && frames != 25 && frames != 29 && frames != 30)
		return 0;
	return frames * (division & 0xFF);
}

struct Reader
{
	const UInt8* pos;
	const UInt8* end;

	size_t left() const { return static_cast<size_t>(end - pos); }

	bool byte(UInt8& out)
	{
		if (pos == end)
			return false;
		out = *pos++;
		return true;
	}

	bool big(int count, UInt32& out)
	{
		out = 0;
		for (UInt8 b; count > 0; count--)
		{
			if (!byte(b))
				return false;
			out = (out << 8) | b;
		}
		return true;
	}

	// A variable-length quantity, which the file format limits to four bytes.
	bool variable(UInt32& out)
	{
		out = 0;
		UInt8 b = 0x80;
		for (int i = 0; i < 4 && (b & 0x80); i++)
		{
			if (!byte(b))
				return false;
			out = (out << 7) | (b & 0x7F);
		}
		return !(b & 0x80);
	}

	bool take(size_t count, Reader& out)
	{
		if (count > left())
			return false;
		out = { pos, pos + count };
		pos += count;
		return true;
	}
};

// Times are in beats, or in seconds for a file with an SMPTE time base.
struct FileTrack
{
	std::vector<MusicEvent> events;
	MusicTimeStamp end = 0;
};

struct File
{
	SInt16 division = 0;
	bool smpte = false;
	std::vector<MusicEvent> tempo;
	std::vector<FileTrack> tracks;
	// With kMusicSequenceLoadSMF_ChannelsToTracks: one track per channel, and one for the rest.
	FileTrack channels[16];
	FileTrack other;
};

// The bytes of a MIDIMetaEvent or MIDIRawData: a header, whose last field is the length of the
// data that follows it.
std::vector<UInt8> sized(const UInt8* header, size_t headerSize, UInt32 length)
{
	std::vector<UInt8> out(header, header + headerSize);
	std::memcpy(out.data() + headerSize - sizeof(length), &length, sizeof(length));
	return out;
}

bool readTrack(Reader in, File& file, FileTrack& track, Float64 ticksPerUnit)
{
	// The positions in track.events of the notes that have no note-off yet, by channel and note.
	std::map<UInt16, std::vector<size_t>> sounding;
	// At most 2^28 ticks for each of fewer than 2^23 events: no overflow.
	UInt64 tick = 0;
	UInt8 running = 0;

	auto setDuration = [](MusicEvent& event, MusicTimeStamp until, UInt8 release) {
		MIDINoteMessage note;
		std::memcpy(&note, event.data.data(), sizeof(note));
		note.duration = static_cast<Float32>(until - event.time);
		note.releaseVelocity = release;
		std::memcpy(event.data.data(), &note, sizeof(note));
	};

	bool ended = false;
	while (!ended && in.left() > 0)
	{
		UInt32 delta = 0;
		UInt8 status = 0;
		if (!in.variable(delta) || !in.byte(status))
			return false;
		tick += delta;
		const MusicTimeStamp time = tick / ticksPerUnit;

		if (status < 0x80)
		{
			// Running status: this is already the first data byte.
			if (running == 0)
				return false;
			in.pos--;
			status = running;
		}

		if (status < 0xF0)
		{
			running = status;
			UInt8 data1 = 0, data2 = 0;
			const bool twoBytes = (status & 0xE0) != 0xC0;
			if (!in.byte(data1) || (twoBytes && !in.byte(data2)))
				return false;
			// QUIRK: the high bit of a data byte is ignored, where the file format forbids it.
			// Evidence: black-box observation on macOS 26.7.3 (run 51327658278), tier 2.
			// Test: tests/src/audiotoolbox_midi_files.c, testOtherForms.
			data1 &= 0x7F;
			data2 &= 0x7F;

			const UInt8 kind = status & 0xF0;
			const UInt8 channel = status & 0x0F;
			const UInt16 key = static_cast<UInt16>((channel << 8) | data1);
			if (kind == 0x90 && data2 > 0)
			{
				const MIDINoteMessage note = { channel, data1, data2, 0, 0 };
				sounding[key].push_back(track.events.size());
				track.events.emplace_back(time, kMusicEventType_MIDINoteMessage, &note, sizeof(note));
			}
			else if (kind == 0x80 || kind == 0x90)
			{
				// As on macOS, a note-off ends the latest sounding note of its pitch, and one
				// without a note is dropped.
				auto it = sounding.find(key);
				if (it != sounding.end() && !it->second.empty())
				{
					setDuration(track.events[it->second.back()], time, kind == 0x80 ? data2 : 0);
					it->second.pop_back();
				}
			}
			else
			{
				const MIDIChannelMessage message = { status, data1, data2, 0 };
				track.events.emplace_back(time, kMusicEventType_MIDIChannelMessage, &message, sizeof(message));
			}
			continue;
		}

		// QUIRK: running status holds across a meta or system exclusive event, where the file format
		// says that it ends. Evidence: black-box observation on macOS 26.7.3 (runs 51327658278 and
		// 51340712703), tier 2.
		// Test: tests/src/audiotoolbox_midi_files.c, testOtherForms and testChunks.
		UInt8 type = 0;
		UInt32 length = 0;
		Reader body;
		if (status == 0xFF)
		{
			if (!in.byte(type) || type > 0x7F || !in.variable(length) || !in.take(length, body))
				return false;
			if (type == 0x2F)
				ended = true;
			else if (type == 0x51)
			{
				// A tempo that is too short or zero says nothing. An SMPTE file counts real time,
				// which a tempo does not change.
				UInt32 microseconds = 0;
				if (body.big(3, microseconds) && microseconds != 0 && !file.smpte)
				{
					const ExtendedTempoEvent tempo = { 60e6 / microseconds };
					file.tempo.emplace_back(time, kMusicEventType_ExtendedTempo, &tempo, sizeof(tempo));
				}
			}
			else
			{
				const UInt8 header[offsetof(MIDIMetaEvent, data)] = { type };
				std::vector<UInt8> data = sized(header, sizeof(header), length);
				data.insert(data.end(), body.pos, body.end);
				track.events.emplace_back(time, kMusicEventType_Meta, std::move(data));
			}
		}
		else if (status == 0xF0 || status == 0xF7)
		{
			if (!in.variable(length) || !in.take(length, body))
				return false;
			// The status byte F0 is part of the message; F7 only introduces bytes to send as they are.
			const UInt8 header[offsetof(MIDIRawData, data)] = {};
			std::vector<UInt8> data = sized(header, sizeof(header), length + (status == 0xF0 ? 1 : 0));
			if (status == 0xF0)
				data.push_back(status);
			data.insert(data.end(), body.pos, body.end);
			track.events.emplace_back(time, kMusicEventType_MIDIRawData, std::move(data));
		}
		else
			return false;
	}

	// A note that is never ended keeps the duration 0, and a track has to end with its end of
	// track event, both as on macOS.
	track.end = tick / ticksPerUnit;
	return ended;
}

// The time signature, and the SMPTE offset, which Apple's page on MusicSequenceSetSequenceType
// places in the tempo track.
bool isTempoTrackMeta(const MusicEvent& event)
{
	return event.type == kMusicEventType_Meta && (event.data[0] == 0x58 || event.data[0] == 0x54);
}

// Puts the events of a chunk where they go: the time signature and the SMPTE offset go to the
// tempo map, as on macOS. A chunk that leaves nothing for a track of its own makes none.
void distribute(File& file, FileTrack& track, bool byChannel)
{
	FileTrack rest;
	rest.end = track.end;
	for (MusicEvent& event : track.events)
	{
		if (isTempoTrackMeta(event))
		{
			file.tempo.push_back(std::move(event));
			continue;
		}
		FileTrack* to = &rest;
		if (byChannel)
		{
			if (event.type == kMusicEventType_MIDINoteMessage)
				to = &file.channels[event.data[offsetof(MIDINoteMessage, channel)] & 0x0F];
			else if (event.type == kMusicEventType_MIDIChannelMessage)
				to = &file.channels[event.data[offsetof(MIDIChannelMessage, status)] & 0x0F];
			else
				to = &file.other;
		}
		// As on macOS, a track of one channel is as long as the chunk its events came from.
		to->end = std::max(to->end, track.end);
		to->events.push_back(std::move(event));
	}
	if (!byChannel && !rest.events.empty())
		file.tracks.push_back(std::move(rest));
}

OSStatus parse(const UInt8* data, size_t size, bool byChannel, File& file)
{
	Reader in = { data, data + size };
	UInt32 id = 0, length = 0, format = 0, count = 0, division = 0;
	Reader header;
	// What is no MIDI file is told from a damaged one.
	// QUIRK: format 2, which the file format defines, and a file of no tracks are refused as no
	// MIDI file. Evidence: black-box observation on macOS 26.7.3 (runs 51327658278 and
	// 51340712703), tier 2.
	// Test: tests/src/audiotoolbox_midi_files.c, testOtherForms and testChunks.
	if (!in.big(4, id))
		return kAudioUnitErr_InvalidFile;
	if (id != 'MThd')
		return kAudioUnitErr_UnknownFileType;
	if (!in.big(4, length) || !in.take(length, header) || !header.big(2, format)
		|| !header.big(2, count) || !header.big(2, division))
		return kAudioUnitErr_InvalidFile;
	if (format > 1 || count == 0)
		return kAudioUnitErr_UnknownFileType;

	file.division = static_cast<SInt16>(division);
	file.smpte = file.division < 0;
	const Float64 ticksPerUnit = file.smpte ? smpteTicksPerSecond(file.division) : division;
	if (!(ticksPerUnit > 0))
		return kAudioUnitErr_InvalidFile;

	// A file with fewer tracks than it states, or a chunk that is cut short, is refused, as on
	// macOS, and what follows the last track is ignored.
	for (UInt32 found = 0; found < count;)
	{
		Reader chunk;
		if (!in.big(4, id) || !in.big(4, length) || !in.take(length, chunk))
			return kAudioUnitErr_InvalidFile;
		if (id != 'MTrk')
			continue;

		FileTrack track;
		if (!readTrack(chunk, file, track, ticksPerUnit))
			return kAudioUnitErr_InvalidFile;
		distribute(file, track, byChannel);
		found++;
	}

	if (byChannel)
	{
		for (FileTrack& channel : file.channels)
		{
			if (!channel.events.empty())
				file.tracks.push_back(std::move(channel));
		}
		if (!file.other.events.empty())
			file.tracks.push_back(std::move(file.other));
	}
	return noErr;
}

}
