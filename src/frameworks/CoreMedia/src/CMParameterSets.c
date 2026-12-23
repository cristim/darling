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
 * The getters that read parameter sets back out of a format description's decoder configuration
 * record (ISO/IEC 14496-15).
 */

#include <CoreMedia/CoreMedia.h>
#include <stdbool.h>

/* The profiles whose avcC record goes on with the chroma format, bit depths and SPS extensions. */
static bool hasRecordExtension(unsigned profile)
{
	return profile == 100 || profile == 110 || profile == 122 || profile == 144;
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
