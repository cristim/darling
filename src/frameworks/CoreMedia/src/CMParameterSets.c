/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Developers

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

/*
 * Video format descriptions made from parameter sets (ITU-T H.264 and H.265), with the decoder configuration
 * record of ISO/IEC 14496-15, and the getters that read the sets back out of that record.
 */

#include <CoreMedia/CoreMedia.h>
#include <CoreVideo/CoreVideo.h>
#include <stdbool.h>

/* Reads an RBSP from a NAL unit's payload, skipping emulation prevention bytes. */
typedef struct {
	const uint8_t *data;
	size_t size, pos;
	unsigned bit, zeros;
	bool bad; /* ran past the end, or a value was out of range */
} BitReader;

static uint32_t readBits(BitReader *r, unsigned count)
{
	uint32_t value = 0;
	while (count-- > 0) {
		if (r->bit == 0 && r->zeros >= 2 && r->pos < r->size && r->data[r->pos] == 3) {
			r->pos++;
			r->zeros = 0;
		}
		if (r->pos >= r->size) {
			r->bad = true;
			return 0;
		}
		value = (value << 1) | ((r->data[r->pos] >> (7 - r->bit)) & 1);
		if (++r->bit == 8) {
			r->zeros = r->data[r->pos] == 0 ? r->zeros + 1 : 0;
			r->bit = 0;
			r->pos++;
		}
	}
	return value;
}

/* An Exp-Golomb code of at most 31 leading zeros, no larger than max. */
static uint32_t readUE(BitReader *r, uint32_t max)
{
	unsigned zeros = 0;
	while (readBits(r, 1) == 0) {
		if (r->bad || ++zeros > 31) {
			r->bad = true;
			return 0;
		}
	}
	uint32_t value = ((uint32_t)1 << zeros) - 1 + readBits(r, zeros);
	if (value > max) {
		r->bad = true;
		return 0;
	}
	return value;
}

static int64_t readSE(BitReader *r)
{
	uint32_t code = readUE(r, UINT32_MAX);
	return (code & 1) ? (int64_t)(code / 2) + 1 : -(int64_t)(code / 2);
}

typedef struct {
	unsigned profile, chromaFormat, bitDepthLuma, bitDepthChroma; /* bit depths less 8 */
	CMVideoDimensions dimensions; /* cropped */
	/* from the VUI; zero sizes and code points of 2 (unspecified) without one */
	uint32_t aspectWidth, aspectHeight;
	bool hasVideoSignal, fullRange;
	unsigned primaries, transfer, matrix;
	/* HEVC only: general part of profile_tier_level, sub-layers */
	uint8_t profileTierLevel[12];
	unsigned layers, nested;
} SequenceInfo;

/* Cropping offsets are in units of unitX and unitY samples; something must remain of the picture. */
static void readCropping(BitReader *r, uint32_t width, uint32_t height, unsigned unitX, unsigned unitY,
	SequenceInfo *info)
{
	uint64_t cropX = 0, cropY = 0;
	if (readBits(r, 1)) {
		cropX = readUE(r, UINT16_MAX);
		cropX = (cropX + readUE(r, UINT16_MAX)) * unitX;
		cropY = readUE(r, UINT16_MAX);
		cropY = (cropY + readUE(r, UINT16_MAX)) * unitY;
	}
	if (width == 0 || height == 0 || width > UINT16_MAX || height > UINT16_MAX || cropX >= width || cropY >= height)
		r->bad = true;
	else
		info->dimensions = (CMVideoDimensions){ (int32_t)(width - cropX), (int32_t)(height - cropY) };
}

static void skipScalingList(BitReader *r, unsigned size)
{
	int next = 8;
	for (unsigned i = 0; i < size && next != 0 && !r->bad; i++) {
		int64_t delta = readSE(r);
		if (delta < -128 || delta > 127)
			r->bad = true;
		else
			next = (next + (int)delta + 256) % 256;
	}
}

/* The profiles whose sequence parameter set has a chroma format and bit depths. */
static bool hasChromaFields(unsigned profile)
{
	switch (profile) {
	case 44: case 83: case 86: case 100: case 110: case 118: case 122: case 128:
	case 134: case 135: case 138: case 139: case 144: case 244: /* 144: High 4:4:4 of the 2005 text */
		return true;
	default:
		return false;
	}
}

/* The profiles whose avcC record goes on with the chroma format, bit depths and SPS extensions. */
static bool hasRecordExtension(unsigned profile)
{
	return profile == 100 || profile == 110 || profile == 122 || profile == 144;
}

/* The start of vui_parameters (H.264 E.1.1): sample aspect ratio and video signal type. */
static void readVUI(BitReader *r, SequenceInfo *info)
{
	static const uint8_t ratios[][2] = { /* Table E-1, indices 1 to 16 */
		{ 1, 1 }, { 12, 11 }, { 10, 11 }, { 16, 11 }, { 40, 33 }, { 24, 11 }, { 20, 11 }, { 32, 11 },
		{ 80, 33 }, { 18, 11 }, { 15, 11 }, { 64, 33 }, { 160, 99 }, { 4, 3 }, { 3, 2 }, { 2, 1 } };
	if (readBits(r, 1)) {
		uint32_t index = readBits(r, 8);
		if (index == 255) {
			info->aspectWidth = readBits(r, 16);
			info->aspectHeight = readBits(r, 16);
		} else if (index >= 1 && index <= 16) {
			info->aspectWidth = ratios[index - 1][0];
			info->aspectHeight = ratios[index - 1][1];
		}
	}
	if (readBits(r, 1)) /* overscan */
		readBits(r, 1);
	info->hasVideoSignal = readBits(r, 1);
	if (info->hasVideoSignal) {
		readBits(r, 3); /* video format */
		info->fullRange = readBits(r, 1);
		if (readBits(r, 1)) {
			info->primaries = readBits(r, 8);
			info->transfer = readBits(r, 8);
			info->matrix = readBits(r, 8);
		}
	}
}

/* seq_parameter_set_data of H.264 7.3.2.1.1, as far as the dimensions and the VUI need. */
static bool readH264SPS(const uint8_t *nal, size_t size, SequenceInfo *info)
{
	BitReader r = { nal + 1, size - 1 };
	*info = (SequenceInfo){ .chromaFormat = 1, .primaries = 2, .transfer = 2, .matrix = 2 };
	bool separatePlanes = false;
	info->profile = readBits(&r, 8);
	readBits(&r, 16); /* constraint flags and level */
	readUE(&r, 31);
	if (hasChromaFields(info->profile)) {
		info->chromaFormat = readUE(&r, 3);
		if (info->chromaFormat == 3)
			separatePlanes = readBits(&r, 1);
		info->bitDepthLuma = readUE(&r, 6);
		info->bitDepthChroma = readUE(&r, 6);
		readBits(&r, 1); /* transform bypass */
		if (readBits(&r, 1)) {
			for (unsigned i = 0; i < (info->chromaFormat == 3 && info->profile != 144 ? 12 : 8); i++) {
				if (readBits(&r, 1))
					skipScalingList(&r, i < 6 ? 16 : 64);
			}
		}
	}
	readUE(&r, 12); /* frame number bits */
	uint32_t orderType = readUE(&r, 2);
	if (orderType == 0) {
		readUE(&r, 12);
	} else if (orderType == 1) {
		readBits(&r, 1);
		readSE(&r);
		readSE(&r);
		for (uint32_t n = readUE(&r, 255); n > 0 && !r.bad; n--)
			readSE(&r);
	}
	readUE(&r, UINT32_MAX); /* reference frames */
	readBits(&r, 1);
	uint32_t width = (readUE(&r, 4095) + 1) * 16;
	uint32_t height = (readUE(&r, 4095) + 1) * 16;
	unsigned frameOnly = readBits(&r, 1);
	if (!frameOnly)
		readBits(&r, 1);
	readBits(&r, 1); /* direct 8x8 inference */

	unsigned chroma = separatePlanes ? 0 : info->chromaFormat;
	unsigned unitX = chroma == 1 || chroma == 2 ? 2 : 1;
	unsigned unitY = (chroma == 1 ? 2 : 1) * (2 - frameOnly);
	readCropping(&r, width, height * (2 - frameOnly), unitX, unitY, info);
	if (readBits(&r, 1))
		readVUI(&r, info);
	return !r.bad;
}

/* seq_parameter_set_rbsp of H.265 7.3.2.2, as far as the bit depths. The VUI comes after the scaling
   lists and reference picture sets, and is not read. */
static bool readHEVCSPS(const uint8_t *nal, size_t size, SequenceInfo *info)
{
	BitReader r = { nal + 2, size - 2 };
	*info = (SequenceInfo){ .primaries = 2, .transfer = 2, .matrix = 2 };
	readBits(&r, 4); /* video parameter set id */
	unsigned extraLayers = readBits(&r, 3);
	if (extraLayers > 6)
		return false;
	info->layers = extraLayers + 1;
	info->nested = readBits(&r, 1);
	for (unsigned i = 0; i < 12; i++)
		info->profileTierLevel[i] = readBits(&r, 8);
	bool profilePresent[6], levelPresent[6];
	for (unsigned i = 0; i < extraLayers; i++) {
		profilePresent[i] = readBits(&r, 1);
		levelPresent[i] = readBits(&r, 1);
	}
	if (extraLayers > 0)
		readBits(&r, 2 * (8 - extraLayers));
	for (unsigned i = 0; i < extraLayers; i++) {
		for (unsigned bytes = (profilePresent[i] ? 11 : 0) + (levelPresent[i] ? 1 : 0); bytes > 0; bytes--)
			readBits(&r, 8);
	}
	readUE(&r, 15);
	info->chromaFormat = readUE(&r, 3);
	if (info->chromaFormat == 3)
		readBits(&r, 1); /* separate colour planes: crop units are one sample either way */
	uint32_t width = readUE(&r, UINT16_MAX);
	uint32_t height = readUE(&r, UINT16_MAX);
	readCropping(&r, width, height, info->chromaFormat == 1 || info->chromaFormat == 2 ? 2 : 1,
		info->chromaFormat == 1 ? 2 : 1, info);
	info->bitDepthLuma = readUE(&r, 7); /* hvcC has 3 bits for each */
	info->bitDepthChroma = readUE(&r, 7);
	return !r.bad;
}

static void appendByte(CFMutableDataRef data, unsigned value)
{
	uint8_t byte = value;
	CFDataAppendBytes(data, &byte, 1);
}

/* Appends each set whose first byte has this type under the mask, after its 16-bit length. */
static void appendSets(CFMutableDataRef record, const uint8_t *const *sets, const size_t *sizes, size_t count,
	unsigned mask, unsigned type)
{
	for (size_t i = 0; i < count; i++) {
		if ((sets[i][0] & mask) != type)
			continue;
		appendByte(record, sizes[i] >> 8);
		appendByte(record, sizes[i]);
		CFDataAppendBytes(record, sets[i], sizes[i]);
	}
}

static void copyEntry(const void *key, const void *value, void *copy)
{
	CFDictionarySetValue(copy, key, value);
}

/* A copy that retains its entries and compares keys as CF objects, whatever callbacks the source
   (which may be NULL) was made with. */
static CFMutableDictionaryRef retainingCopy(CFDictionaryRef source)
{
	CFMutableDictionaryRef copy = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks,
		&kCFTypeDictionaryValueCallBacks);
	if (copy != NULL && source != NULL)
		CFDictionaryApplyFunction(source, copyEntry, copy);
	return copy;
}

/* Makes the description, with the record as a sample description atom, where VideoToolbox and the
   getters look for it. Keeps the other extensions and atoms. */
static OSStatus createDescription(CFAllocatorRef allocator, CMVideoCodecType codec, CFStringRef atomName,
	CFDataRef record, CMVideoDimensions dimensions, CFMutableDictionaryRef extensions,
	CMFormatDescriptionRef *descriptionOut)
{
	CFDictionaryRef given = CFDictionaryGetValue(extensions, kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms);
	if (given != NULL && CFGetTypeID(given) != CFDictionaryGetTypeID())
		return kCMFormatDescriptionError_InvalidParameter;
	CFMutableDictionaryRef atoms = retainingCopy(given);
	if (atoms == NULL)
		return kCMFormatDescriptionError_AllocationFailed;
	CFDictionarySetValue(atoms, atomName, record);
	CFDictionarySetValue(extensions, kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms, atoms);
	CFRelease(atoms);
	return CMVideoFormatDescriptionCreate(allocator, codec, dimensions.width, dimensions.height, extensions,
		descriptionOut);
}

static void setIfNamed(CFMutableDictionaryRef dictionary, CFStringRef key, CFStringRef name)
{
	if (name != NULL)
		CFDictionarySetValue(dictionary, key, name);
}

/* GUESS: which extensions macOS derives from the VUI. */
static void addVUIExtensions(CFMutableDictionaryRef extensions, const SequenceInfo *info)
{
	if (info->aspectWidth > 0 && info->aspectHeight > 0) {
		CFNumberRef numbers[] = { CFNumberCreate(NULL, kCFNumberSInt32Type, &info->aspectWidth),
			CFNumberCreate(NULL, kCFNumberSInt32Type, &info->aspectHeight) };
		CFStringRef keys[] = { kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing,
			kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing };
		CFDictionaryRef ratio = CFDictionaryCreate(NULL, (const void **)keys, (const void **)numbers, 2,
			&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
		CFDictionarySetValue(extensions, kCMFormatDescriptionExtension_PixelAspectRatio, ratio);
		CFRelease(ratio);
		CFRelease(numbers[0]);
		CFRelease(numbers[1]);
	}
	if (!info->hasVideoSignal)
		return;
	CFDictionarySetValue(extensions, kCMFormatDescriptionExtension_FullRangeVideo,
		info->fullRange ? kCFBooleanTrue : kCFBooleanFalse);
	setIfNamed(extensions, kCMFormatDescriptionExtension_ColorPrimaries,
		CVColorPrimariesGetStringForIntegerCodePoint(info->primaries));
	setIfNamed(extensions, kCMFormatDescriptionExtension_TransferFunction,
		CVTransferFunctionGetStringForIntegerCodePoint(info->transfer));
	setIfNamed(extensions, kCMFormatDescriptionExtension_YCbCrMatrix,
		CVYCbCrMatrixGetStringForIntegerCodePoint(info->matrix));
}

static bool validArguments(size_t count, const uint8_t *const *sets, const size_t *sizes, int nalLength)
{
	/* The upper bound is what a record's 16-bit counts can hold. */
	return count >= 2 && count <= UINT16_MAX && sets != NULL && sizes != NULL
		&& (nalLength == 1 || nalLength == 2 || nalLength == 4);
}

/* GUESS: every input that cannot make a description answers kCMFormatDescriptionError_InvalidParameter
   and leaves NULL in the output. The first sequence parameter set gives the dimensions. */
OSStatus CMVideoFormatDescriptionCreateFromH264ParameterSets(CFAllocatorRef allocator, size_t parameterSetCount,
	const uint8_t *const *parameterSetPointers, const size_t *parameterSetSizes, int NALUnitHeaderLength,
	CMFormatDescriptionRef *formatDescriptionOut)
{
	if (formatDescriptionOut == NULL)
		return kCMFormatDescriptionError_InvalidParameter;
	*formatDescriptionOut = NULL;
	if (!validArguments(parameterSetCount, parameterSetPointers, parameterSetSizes, NALUnitHeaderLength))
		return kCMFormatDescriptionError_InvalidParameter;

	SequenceInfo info, first;
	const uint8_t *firstSPS = NULL;
	size_t spsCount = 0, ppsCount = 0, extensionCount = 0;
	for (size_t i = 0; i < parameterSetCount; i++) {
		const uint8_t *nal = parameterSetPointers[i];
		size_t size = parameterSetSizes[i];
		if (nal == NULL || size < 2 || size > UINT16_MAX || (nal[0] & 0x80))
			return kCMFormatDescriptionError_InvalidParameter;
		switch (nal[0] & 0x1f) {
		case 7:
			if (!readH264SPS(nal, size, &info))
				return kCMFormatDescriptionError_InvalidParameter;
			if (spsCount++ == 0) {
				first = info;
				firstSPS = nal;
			}
			break;
		case 8:
			ppsCount++;
			break;
		case 13:
			extensionCount++;
			break;
		default:
			return kCMFormatDescriptionError_InvalidParameter;
		}
	}
	/* The record counts sequence sets in 5 bits and the others in 8, and only some profiles have room
	   for extensions. */
	if (spsCount < 1 || spsCount > 31 || ppsCount < 1 || ppsCount > 255 || extensionCount > 255
		|| (extensionCount > 0 && !hasRecordExtension(first.profile)))
		return kCMFormatDescriptionError_InvalidParameter;

	CFMutableDataRef record = CFDataCreateMutable(NULL, 0);
	CFMutableDictionaryRef extensions = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks,
		&kCFTypeDictionaryValueCallBacks);
	OSStatus status = kCMFormatDescriptionError_AllocationFailed;
	if (record != NULL && extensions != NULL) {
		appendByte(record, 1);
		CFDataAppendBytes(record, firstSPS + 1, 3); /* profile, constraints, level */
		appendByte(record, 0xfc | (NALUnitHeaderLength - 1));
		appendByte(record, 0xe0 | spsCount);
		appendSets(record, parameterSetPointers, parameterSetSizes, parameterSetCount, 0x1f, 7);
		appendByte(record, ppsCount);
		appendSets(record, parameterSetPointers, parameterSetSizes, parameterSetCount, 0x1f, 8);
		if (hasRecordExtension(first.profile)) {
			appendByte(record, 0xfc | first.chromaFormat);
			appendByte(record, 0xf8 | first.bitDepthLuma);
			appendByte(record, 0xf8 | first.bitDepthChroma);
			appendByte(record, extensionCount);
			appendSets(record, parameterSetPointers, parameterSetSizes, parameterSetCount, 0x1f, 13);
		}
		addVUIExtensions(extensions, &first);
		status = createDescription(allocator, kCMVideoCodecType_H264, CFSTR("avcC"), record, first.dimensions,
			extensions, formatDescriptionOut);
	}
	if (record != NULL)
		CFRelease(record);
	if (extensions != NULL)
		CFRelease(extensions);
	return status;
}

/* GUESS: the NAL unit types taken are the parameter sets (32 to 34) and SEI messages (39, 40); only
   base layer units; a video parameter set is not required; the caller's extensions are kept, apart
   from an hvcC atom, which is replaced. */
OSStatus CMVideoFormatDescriptionCreateFromHEVCParameterSets(CFAllocatorRef allocator, size_t parameterSetCount,
	const uint8_t *const *parameterSetPointers, const size_t *parameterSetSizes, int NALUnitHeaderLength,
	CFDictionaryRef extensions, CMFormatDescriptionRef *formatDescriptionOut)
{
	static const unsigned types[] = { 32, 33, 34, 39, 40 }; /* the order of the record's arrays */
	if (formatDescriptionOut == NULL)
		return kCMFormatDescriptionError_InvalidParameter;
	*formatDescriptionOut = NULL;
	if (!validArguments(parameterSetCount, parameterSetPointers, parameterSetSizes, NALUnitHeaderLength)
		|| (extensions != NULL && CFGetTypeID(extensions) != CFDictionaryGetTypeID()))
		return kCMFormatDescriptionError_InvalidParameter;

	SequenceInfo info, first;
	size_t counts[5] = { 0 };
	for (size_t i = 0; i < parameterSetCount; i++) {
		const uint8_t *nal = parameterSetPointers[i];
		size_t size = parameterSetSizes[i];
		if (nal == NULL || size < 3 || size > UINT16_MAX || (nal[0] & 0x81) || (nal[1] >> 3))
			return kCMFormatDescriptionError_InvalidParameter;
		unsigned kind = 0;
		while (kind < 5 && types[kind] != ((nal[0] >> 1) & 0x3fu))
			kind++;
		if (kind == 5)
			return kCMFormatDescriptionError_InvalidParameter;
		if (kind == 1) {
			if (!readHEVCSPS(nal, size, &info))
				return kCMFormatDescriptionError_InvalidParameter;
			if (counts[1] == 0)
				first = info;
		}
		counts[kind]++;
	}
	if (counts[1] == 0 || counts[2] == 0)
		return kCMFormatDescriptionError_InvalidParameter;

	CFMutableDataRef record = CFDataCreateMutable(NULL, 0);
	CFMutableDictionaryRef all = retainingCopy(extensions);
	OSStatus status = kCMFormatDescriptionError_AllocationFailed;
	if (record != NULL && all != NULL) {
		unsigned arrays = 0;
		for (unsigned kind = 0; kind < 5; kind++)
			arrays += counts[kind] > 0;
		appendByte(record, 1);
		CFDataAppendBytes(record, first.profileTierLevel, 12);
		/* minimum spatial segmentation and parallelism type are unknown, the frame rate unspecified */
		const uint8_t fields[] = { 0xf0, 0, 0xfc, 0xfc | first.chromaFormat, 0xf8 | first.bitDepthLuma,
			0xf8 | first.bitDepthChroma, 0, 0,
			(first.layers << 3) | (first.nested << 2) | (NALUnitHeaderLength - 1), arrays };
		CFDataAppendBytes(record, fields, sizeof(fields));
		for (unsigned kind = 0; kind < 5; kind++) {
			if (counts[kind] == 0)
				continue;
			appendByte(record, (kind < 3 ? 0x80 : 0) | types[kind]); /* parameter set arrays are complete */
			appendByte(record, counts[kind] >> 8);
			appendByte(record, counts[kind]);
			appendSets(record, parameterSetPointers, parameterSetSizes, parameterSetCount, 0x7e, types[kind] << 1);
		}
		status = createDescription(allocator, kCMVideoCodecType_HEVC, CFSTR("hvcC"), record, first.dimensions,
			all, formatDescriptionOut);
	}
	if (record != NULL)
		CFRelease(record);
	if (all != NULL)
		CFRelease(all);
	return status;
}

#pragma mark - Reading the record

typedef struct {
	size_t wanted, count, size;
	const uint8_t *set; /* the wanted one */
} SetSearch;

/* Walks n length-prefixed sets; false when they do not fit. */
static bool walkSets(const uint8_t **p, const uint8_t *end, unsigned n, SetSearch *search)
{
	for (unsigned i = 0; i < n; i++) {
		if (end - *p < 2)
			return false;
		size_t size = ((size_t)(*p)[0] << 8) | (*p)[1];
		*p += 2;
		if ((size_t)(end - *p) < size)
			return false;
		if (search->count++ == search->wanted) {
			search->set = *p;
			search->size = size;
		}
		*p += size;
	}
	return true;
}

static CFDataRef recordOfAtom(CMFormatDescriptionRef desc, CFStringRef atomName)
{
	CFDictionaryRef atoms = desc ? (CFDictionaryRef)CMFormatDescriptionGetExtension(desc,
		kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms) : NULL;
	if (atoms == NULL || CFGetTypeID(atoms) != CFDictionaryGetTypeID())
		return NULL;
	CFDataRef record = CFDictionaryGetValue(atoms, atomName);
	return record != NULL && CFGetTypeID(record) == CFDataGetTypeID() ? record : NULL;
}

/* The pointer is into the record, which the description owns. */
static OSStatus answerSearch(const SetSearch *search, int nalLength, const uint8_t **pointerOut, size_t *sizeOut,
	size_t *countOut, int *nalLengthOut)
{
	if (countOut != NULL)
		*countOut = search->count;
	if (nalLengthOut != NULL)
		*nalLengthOut = nalLength;
	if (pointerOut == NULL && sizeOut == NULL)
		return noErr;
	if (pointerOut != NULL)
		*pointerOut = search->set;
	if (sizeOut != NULL)
		*sizeOut = search->size;
	return search->wanted < search->count ? noErr : kCMFormatDescriptionBridgeError_InvalidParameter;
}

/* The parameter sets of an avcC atom among the extensions' sample description atoms. */
OSStatus CMVideoFormatDescriptionGetH264ParameterSetAtIndex(CMFormatDescriptionRef videoDesc, size_t parameterSetIndex,
	const uint8_t **parameterSetPointerOut, size_t *parameterSetSizeOut, size_t *parameterSetCountOut,
	int *NALUnitHeaderLengthOut)
{
	CFDataRef avcC = recordOfAtom(videoDesc, CFSTR("avcC"));
	if (avcC == NULL || CFDataGetLength(avcC) < 7)
		return kCMFormatDescriptionError_InvalidParameter;
	const uint8_t *p = CFDataGetBytePtr(avcC), *end = p + CFDataGetLength(avcC);
	unsigned profile = p[1];
	int nalLength = (p[4] & 3) + 1;
	SetSearch search = { parameterSetIndex };
	p += 5;
	for (int kind = 0; kind < 2 && p < end; kind++) {
		unsigned n = kind == 0 ? (*p++ & 0x1f) : *p++;
		if (!walkSets(&p, end, n, &search))
			return kCMFormatDescriptionError_InvalidParameter;
	}
	/* Records in files often end early or carry other bytes here: extensions that lack the reserved
	   bits or do not fit are left out, not an error. */
	if (hasRecordExtension(profile) && end - p >= 4 && (p[0] & 0xfc) == 0xfc && (p[1] & p[2] & 0xf8) == 0xf8) {
		SetSearch extended = search;
		unsigned n = p[3];
		p += 4;
		if (walkSets(&p, end, n, &extended))
			search = extended;
	}
	return answerSearch(&search, nalLength, parameterSetPointerOut, parameterSetSizeOut, parameterSetCountOut,
		NALUnitHeaderLengthOut);
}

/* The parameter sets of an hvcC atom, in the order of its arrays. */
OSStatus CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(CMFormatDescriptionRef videoDesc, size_t parameterSetIndex,
	const uint8_t **parameterSetPointerOut, size_t *parameterSetSizeOut, size_t *parameterSetCountOut,
	int *NALUnitHeaderLengthOut)
{
	CFDataRef hvcC = recordOfAtom(videoDesc, CFSTR("hvcC"));
	if (hvcC == NULL || CFDataGetLength(hvcC) < 23)
		return kCMFormatDescriptionError_InvalidParameter;
	const uint8_t *p = CFDataGetBytePtr(hvcC), *end = p + CFDataGetLength(hvcC);
	int nalLength = (p[21] & 3) + 1;
	unsigned arrays = p[22];
	SetSearch search = { parameterSetIndex };
	p += 23;
	for (unsigned i = 0; i < arrays; i++) {
		if (end - p < 3)
			return kCMFormatDescriptionError_InvalidParameter;
		unsigned n = (p[1] << 8) | p[2];
		p += 3;
		if (!walkSets(&p, end, n, &search))
			return kCMFormatDescriptionError_InvalidParameter;
	}
	return answerSearch(&search, nalLength, parameterSetPointerOut, parameterSetSizeOut, parameterSetCountOut,
		NALUnitHeaderLengthOut);
}
