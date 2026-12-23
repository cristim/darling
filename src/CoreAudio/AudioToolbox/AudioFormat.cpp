/*
This file is part of Darling.

Copyright (C) 2020 Lubos Dolezel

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
#include <AudioToolbox/AudioFormat.h>
#include <CarbonCore/MacErrors.h>
#include <CoreFoundation/CoreFoundation.h>
#include "AACCookie.h"
#include <algorithm>
#include <cstddef>
#include <cstring>

// These go through the FFmpeg codecs used by AudioConverter
static const UInt32 DECODE_FORMATS[] = {
	kAudioFormatLinearPCM, kAudioFormatULaw, kAudioFormatALaw, kAudioFormatMPEGLayer1, kAudioFormatMPEGLayer2,
	kAudioFormatMPEGLayer3, kAudioFormatMPEG4AAC, kAudioFormatAC3, kAudioFormatAppleLossless, kAudioFormatFLAC,
};
static const UInt32 ENCODE_FORMATS[] = {
	kAudioFormatLinearPCM, kAudioFormatULaw, kAudioFormatALaw,
};

static bool layoutChannelCount(const AudioChannelLayout* layout, UInt32* count)
{
	if (layout->mChannelLayoutTag == kAudioChannelLayoutTag_UseChannelDescriptions)
		*count = layout->mNumberChannelDescriptions;
	else if (layout->mChannelLayoutTag == kAudioChannelLayoutTag_UseChannelBitmap)
		*count = __builtin_popcount(layout->mChannelBitmap);
	else
		*count = AudioChannelLayoutTag_GetNumberOfChannels(layout->mChannelLayoutTag);

	return *count != 0;
}

static CFStringRef layoutName(const AudioChannelLayout* layout)
{
	switch (layout->mChannelLayoutTag)
	{
		case kAudioChannelLayoutTag_Mono:
			return CFSTR("Mono");
		case kAudioChannelLayoutTag_Stereo:
			return CFSTR("Stereo");
		default:
			break;
	}

	UInt32 channels = 0;
	layoutChannelCount(layout, &channels);
	return CFStringCreateWithFormat(nullptr, nullptr, CFSTR("%u Channels"), (unsigned) channels);
}

static OSStatus fillFormatInfo(AudioStreamBasicDescription* format)
{
	switch (format->mFormatID)
	{
		case kAudioFormatLinearPCM:
			if (!format->mBitsPerChannel)
				return kAudioFormatBadPropertySizeError;
			format->mFramesPerPacket = 1;
			format->mBytesPerFrame = format->mBytesPerPacket = (format->mBitsPerChannel + 7) / 8 * format->mChannelsPerFrame;
			break;
		case kAudioFormatULaw:
		case kAudioFormatALaw:
			format->mBitsPerChannel = 8;
			format->mFramesPerPacket = 1;
			format->mBytesPerFrame = format->mBytesPerPacket = format->mChannelsPerFrame;
			break;
		case kAudioFormatMPEGLayer1:
			format->mFramesPerPacket = 384;
			break;
		case kAudioFormatMPEGLayer2:
		case kAudioFormatMPEGLayer3:
			format->mFramesPerPacket = 1152;
			break;
		case kAudioFormatMPEG4AAC:
			format->mFramesPerPacket = 1024;
			break;
		case kAudioFormatAC3:
			format->mFramesPerPacket = 1536;
			format->mFormatFlags = 0;
			break;
		case kAudioFormatAppleLossless:
			format->mFramesPerPacket = 4096;
			break;
		case kAudioFormatFLAC:
			break;
		default:
			return kAudioFormatUnsupportedDataFormatError;
	}
	return noErr;
}

template <size_t N>
static OSStatus copyFormatList(const UInt32 (&list)[N], UInt32* ioSize, void* out)
{
	if (out)
	{
		*ioSize = std::min<UInt32>(*ioSize, sizeof(list));
		memcpy(out, list, *ioSize);
	}
	else
		*ioSize = sizeof(list);
	return noErr;
}

// Reads an AudioSpecificConfig (ISO/IEC 14496-3, 1.6.2.1). Bits past the end read as zero.
struct BitReader
{
	const uint8_t* data;
	size_t size;
	size_t position;

	uint32_t read(unsigned count)
	{
		uint32_t value = 0;
		for (; count; count--, position++)
			value = (value << 1) | (position / 8 < size ? (data[position / 8] >> (7 - position % 8)) & 1 : 0);
		return value;
	}
	size_t left() const { return position < size * 8 ? size * 8 - position : 0; }
	bool overrun() const { return position > size * 8; }
};

static const UInt32 AAC_SAMPLE_RATES[] = {
	96000, 88200, 64000, 48000, 44100, 32000, 24000, 22050, 16000, 12000, 11025, 8000, 7350,
};

// By channel configuration (ISO/IEC 14496-3, table 1.19); 7 is the one with eight channels
// GUESS: the layouts of configurations 3, 4, 5 and 7 were not measured
static const AudioChannelLayoutTag AAC_LAYOUTS[] = {
	0, kAudioChannelLayoutTag_Mono, kAudioChannelLayoutTag_Stereo, kAudioChannelLayoutTag_AAC_3_0,
	kAudioChannelLayoutTag_AAC_4_0, kAudioChannelLayoutTag_AAC_5_0, kAudioChannelLayoutTag_AAC_5_1,
	kAudioChannelLayoutTag_AAC_7_1,
};

static UInt32 readObjectType(BitReader& bits)
{
	const UInt32 type = bits.read(5);
	return type == 31 ? 32 + bits.read(6) : type;
}

// 0 for the reserved indexes
static UInt32 readSampleRate(BitReader& bits)
{
	const UInt32 index = bits.read(4);
	if (index == 15)
		return bits.read(24);
	return index < 13 ? AAC_SAMPLE_RATES[index] : 0;
}

struct AACStream
{
	UInt32 sampleRate; // of the AAC LC core
	UInt32 channelConfig;
	bool sbr, ps;
};

// Takes AAC LC streams, alone or under SBR and PS, however those are signalled. Refused are other object
// types, channels described by a program config element, a core rate written out in 24 bits, which the
// FFmpeg decoder refuses, and packets of 960 frames, which macOS refuses.
// GUESS: of SBR and PS only SBR at twice the rate and PS over a mono core were measured, and of the other
// object types only AAC Main
static bool parseAudioSpecificConfig(const uint8_t* data, size_t size, AACStream* stream)
{
	// Everything read here is in the first few bytes
	BitReader bits = { data, std::min<size_t>(size, 64), 0 };

	UInt32 type = readObjectType(bits);
	const UInt32 rateIndex = bits.read(4);
	const UInt32 channelConfig = bits.read(4);
	UInt32 extensionRate = 0;
	bool sbr = false, ps = false;

	// Explicit signalling: object type SBR (5) or PS (29) in front of the core's
	if (type == 5 || type == 29)
	{
		sbr = true;
		ps = type == 29;
		extensionRate = readSampleRate(bits);
		type = readObjectType(bits);
	}
	if (type != 2 || rateIndex >= 13 || channelConfig < 1 || channelConfig > 7)
		return false;

	// GASpecificConfig
	if (bits.read(1)) // frameLengthFlag: 960 frames
		return false;
	if (bits.read(1)) // dependsOnCoreCoder
		bits.read(14);
	if (bits.read(1)) // extensionFlag
		bits.read(1);
	if (bits.overrun())
		return false;

	// Backward compatible signalling: a sync extension after the core's configuration
	if (!sbr && bits.left() >= 16 && bits.read(11) == 0x2b7 && readObjectType(bits) == 5 && bits.read(1))
	{
		extensionRate = readSampleRate(bits);
		sbr = !bits.overrun();
		if (bits.left() >= 12 && bits.read(11) == 0x548)
			ps = bits.read(1);
	}

	stream->sampleRate = AAC_SAMPLE_RATES[rateIndex];
	stream->channelConfig = channelConfig;
	// The decoder doubles the rate for SBR
	stream->sbr = sbr && extensionRate == 2 * stream->sampleRate;
	// PS makes stereo of a mono core
	stream->ps = stream->sbr && ps && channelConfig == 1;
	return true;
}

static constexpr UInt32 MAX_LAYERS = 3;
// QUIRK: macOS states a size of six entries for any AAC format list and answers a size query with a specifier
// of 4 bytes; answers 'what' to either call without a specifier, and 'who?' for a format it keeps no list of,
// setting a queried size to 0; answers '!dat' for a cookie it cannot read; gives an empty list without a
// cookie; takes a buffer of the stated size or more, or of one entry, which gets the first, and answers '!siz'
// to the smaller ones tried (0, 47, 49, 95, 96, 143, 144, 287 bytes); answers '!siz' to room other than 4 bytes
// for the FirstPlayableFormatFromList index (0, 3, 5, 8, 16 tried), and sets the index to all ones when nothing
// is playable. None of this is documented. Evidence, tier 2: black-box runs through the public API on macOS
// 26.7.3 (25G342), https://github.com/cristim/darling/actions/runs/51370776872,
// https://github.com/cristim/darling/actions/runs/51394448071 and
// https://github.com/cristim/darling/actions/runs/51424944108
// Test: tests/src/audiotoolbox_format_list.c
static constexpr UInt32 FORMAT_LIST_SIZE = 6 * sizeof(AudioFormatListItem);
static constexpr OSStatus NO_FORMAT_LIST = 'who?';
static constexpr OSStatus BAD_LIST_DATA = '!dat';

// GUESS: of the formats without layers only MP3 was measured; of the AAC
// formats, LD and ELD were not, nor an HE or HE v2 format ID with a cookie
static bool hasFormatList(AudioFormatID format)
{
	return format == kAudioFormatMPEG4AAC || format == kAudioFormatMPEG4AAC_HE || format == kAudioFormatMPEG4AAC_HE_V2;
}

// The formats in the stream that an AudioFormatInfo describes, the richest first: more channels, then a
// higher sample rate. Each is one AudioConverter can decode the stream to.
static OSStatus listFormats(UInt32 specifierSize, const void* specifier, AudioFormatListItem* list, UInt32* count)
{
	if (!specifier)
		return kAudioFormatUnspecifiedError;
	// Unlike macOS, which reads on past a short specifier, this refuses one
	if (specifierSize < sizeof(AudioFormatInfo))
		return kAudioFormatBadSpecifierSizeError;

	const AudioFormatInfo* info = static_cast<const AudioFormatInfo*>(specifier);
	if (!hasFormatList(info->mASBD.mFormatID))
		return NO_FORMAT_LIST;

	// Without a cookie the list is empty, whatever the description says
	*count = 0;
	if (!info->mMagicCookie || !info->mMagicCookieSize)
		return noErr;

	// Unlike macOS, a bare AudioSpecificConfig is read too: AudioFile here hands out one as the cookie
	const uint8_t* config = static_cast<const uint8_t*>(info->mMagicCookie);
	size_t configSize = info->mMagicCookieSize;
	// GUESS: the version and flags of an esds box in front are skipped; this was not tried on macOS
	unwrapAACCookie(config, configSize);

	AACStream stream;
	if (!parseAudioSpecificConfig(config, configSize, &stream))
		return BAD_LIST_DATA;

	AudioStreamBasicDescription format = {};
	format.mSampleRate = stream.sampleRate;
	format.mFormatID = kAudioFormatMPEG4AAC;
	format.mFramesPerPacket = 1024;
	format.mChannelsPerFrame = stream.channelConfig == 7 ? 8 : stream.channelConfig;
	const AudioChannelLayoutTag layout = AAC_LAYOUTS[stream.channelConfig];

	if (stream.sbr)
	{
		AudioStreamBasicDescription high = format;
		high.mFormatID = kAudioFormatMPEG4AAC_HE;
		high.mSampleRate *= 2;
		high.mFramesPerPacket *= 2;
		if (stream.ps)
		{
			AudioStreamBasicDescription stereo = high;
			stereo.mFormatID = kAudioFormatMPEG4AAC_HE_V2;
			stereo.mChannelsPerFrame = 2;
			list[(*count)++] = { stereo, kAudioChannelLayoutTag_Stereo };
		}
		list[(*count)++] = { high, layout };
	}
	list[(*count)++] = { format, layout };
	return noErr;
}

static bool canDecode(AudioFormatID format)
{
	return format == kAudioFormatMPEG4AAC_HE || format == kAudioFormatMPEG4AAC_HE_V2
		|| std::find(std::begin(DECODE_FORMATS), std::end(DECODE_FORMATS), format) != std::end(DECODE_FORMATS);
}

OSStatus AudioFormatGetPropertyInfo( AudioFormatPropertyID inPropertyID,
       UInt32 inSpecifierSize,
       const void * _Nullable inSpecifier,
       UInt32 * outPropertyDataSize)
{
	if (!outPropertyDataSize)
		return kAudio_ParamError;

	switch (inPropertyID)
	{
		case kAudioFormatProperty_DecodeFormatIDs:
			*outPropertyDataSize = sizeof(DECODE_FORMATS);
			return noErr;
		case kAudioFormatProperty_EncodeFormatIDs:
			*outPropertyDataSize = sizeof(ENCODE_FORMATS);
			return noErr;
		case kAudioFormatProperty_FormatInfo:
			*outPropertyDataSize = sizeof(AudioStreamBasicDescription);
			return noErr;
		case kAudioFormatProperty_FormatList:
			// As macOS does, look no further than the format ID: the cookie is read with the list. macOS reads it
			// even past the size of a short specifier, which is not done here.
			if (!inSpecifier)
				return kAudioFormatUnspecifiedError;
			if (inSpecifierSize >= sizeof(AudioFormatInfo)
				&& !hasFormatList(static_cast<const AudioFormatInfo*>(inSpecifier)->mASBD.mFormatID))
			{
				*outPropertyDataSize = 0;
				return NO_FORMAT_LIST;
			}
			*outPropertyDataSize = FORMAT_LIST_SIZE;
			return noErr;
		case kAudioFormatProperty_FirstPlayableFormatFromList:
		case kAudioFormatProperty_FormatIsVBR:
		case kAudioFormatProperty_NumberOfChannelsForLayout:
			*outPropertyDataSize = sizeof(UInt32);
			return noErr;
		case kAudioFormatProperty_ChannelLayoutName:
			*outPropertyDataSize = sizeof(CFStringRef);
			return noErr;
		default:
			return kAudioFormatUnsupportedPropertyError;
	}
}

OSStatus AudioFormatGetProperty( AudioFormatPropertyID inPropertyID,
      UInt32 inSpecifierSize,
      const void * _Nullable inSpecifier,
      UInt32 * _Nullable ioPropertyDataSize,
      void * _Nullable outPropertyData)
{
	if (!ioPropertyDataSize)
		return kAudio_ParamError;

	switch (inPropertyID)
	{
		case kAudioFormatProperty_DecodeFormatIDs:
			return copyFormatList(DECODE_FORMATS, ioPropertyDataSize, outPropertyData);
		case kAudioFormatProperty_EncodeFormatIDs:
			return copyFormatList(ENCODE_FORMATS, ioPropertyDataSize, outPropertyData);
		case kAudioFormatProperty_FormatInfo:
		{
			// The format to fill in comes in the property data
			if (*ioPropertyDataSize < sizeof(AudioStreamBasicDescription) || !outPropertyData)
				return kAudioFormatBadPropertySizeError;
			return fillFormatInfo(static_cast<AudioStreamBasicDescription*>(outPropertyData));
		}
		case kAudioFormatProperty_FormatList:
		{
			AudioFormatListItem list[MAX_LAYERS];
			UInt32 count;
			const OSStatus status = listFormats(inSpecifierSize, inSpecifier, list, &count);
			if (status != noErr)
				return status;

			UInt32 size = count * sizeof(AudioFormatListItem);
			if (outPropertyData)
			{
				// QUIRK: the sizes described above NO_FORMAT_LIST, however long the list is. macOS writes over the
				// whole buffer, and did so with '!siz' for room of 96 to 287 bytes, not for 47; only the entries are
				// written here. Without a cookie it leaves a size of one entry as it is; here the size is that of
				// what was written, 0. GUESS: without a cookie the sizes other than 0, 48, 288 and 384 bytes.
				if (*ioPropertyDataSize == sizeof(AudioFormatListItem))
					size = std::min<UInt32>(size, sizeof(AudioFormatListItem));
				else if (*ioPropertyDataSize < FORMAT_LIST_SIZE)
					return kAudioFormatBadPropertySizeError;
				memcpy(outPropertyData, list, size);
			}
			*ioPropertyDataSize = size;
			return noErr;
		}
		case kAudioFormatProperty_FirstPlayableFormatFromList:
		{
			// GUESS: measured was a specifier of size 0, not a missing one
			if (!inSpecifier || !inSpecifierSize)
				return kAudioFormatBadSpecifierSizeError;
			// QUIRK: as described above NO_FORMAT_LIST, more room than the index takes is an error too
			if (*ioPropertyDataSize != sizeof(UInt32) || !outPropertyData)
				return kAudioFormatBadPropertySizeError;

			const AudioFormatListItem* list = static_cast<const AudioFormatListItem*>(inSpecifier);
			for (UInt32 i = 0; i < inSpecifierSize / sizeof(AudioFormatListItem); i++)
			{
				if (canDecode(list[i].mASBD.mFormatID))
				{
					*static_cast<UInt32*>(outPropertyData) = i;
					*ioPropertyDataSize = sizeof(UInt32);
					return noErr;
				}
			}
			// QUIRK: as described above NO_FORMAT_LIST, the index is all ones when nothing is playable
			*static_cast<UInt32*>(outPropertyData) = ~UInt32(0);
			return kAudioFormatUnsupportedDataFormatError;
		}
		case kAudioFormatProperty_FormatIsVBR:
		{
			if (inSpecifierSize < sizeof(AudioStreamBasicDescription) || *ioPropertyDataSize < sizeof(UInt32) || !outPropertyData)
				return kAudioFormatBadPropertySizeError;

			AudioStreamBasicDescription format = *static_cast<const AudioStreamBasicDescription*>(inSpecifier);
			OSStatus status = fillFormatInfo(&format);
			if (status != noErr)
				return status;

			*static_cast<UInt32*>(outPropertyData) = (format.mBytesPerPacket == 0);
			return noErr;
		}
		case kAudioFormatProperty_NumberOfChannelsForLayout:
		{
			if (inSpecifierSize < offsetof(AudioChannelLayout, mChannelDescriptions) || *ioPropertyDataSize < sizeof(UInt32) || !outPropertyData)
				return kAudioFormatBadPropertySizeError;
			if (!layoutChannelCount(static_cast<const AudioChannelLayout*>(inSpecifier), static_cast<UInt32*>(outPropertyData)))
				return kAudioFormatUnsupportedDataFormatError;
			return noErr;
		}
		case kAudioFormatProperty_ChannelLayoutName:
		{
			if (inSpecifierSize < offsetof(AudioChannelLayout, mChannelDescriptions) || *ioPropertyDataSize < sizeof(CFStringRef) || !outPropertyData)
				return kAudioFormatBadPropertySizeError;

			CFStringRef name = layoutName(static_cast<const AudioChannelLayout*>(inSpecifier));
			*static_cast<CFStringRef*>(outPropertyData) = (CFStringRef) CFRetain(name);
			CFRelease(name);
			return noErr;
		}
		default:
			return kAudioFormatUnsupportedPropertyError;
	}
}
