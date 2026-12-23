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
 * Format descriptions, block buffers, sample buffers and the host time clock as CF objects.
 */

#include <CoreMedia/CoreMedia.h>
#include "CMAttachmentStore.h"
#include "CMClass.h"
#include <CoreFoundation/CFRuntime.h>
#include <CoreVideo/CoreVideo.h>
#include <Block.h>
#include <dispatch/dispatch.h>
#include <mach/mach_time.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>

#pragma mark - Format descriptions

struct opaqueCMFormatDescription {
	CFRuntimeBase base;
	CMMediaType mediaType;
	FourCharCode subType;
	CFDictionaryRef extensions;
	CMVideoDimensions dimensions;
	AudioStreamBasicDescription asbd;
	void *layout;
	size_t layoutSize;
	void *cookie;
	size_t cookieSize;
};

static void formatDescriptionFinalize(CFTypeRef cf)
{
	struct opaqueCMFormatDescription *desc = (struct opaqueCMFormatDescription *)cf;
	if (desc->extensions != NULL)
		CFRelease(desc->extensions);
	free(desc->layout);
	free(desc->cookie);
}

static Boolean sameBytes(const void *a, size_t aSize, const void *b, size_t bSize)
{
	return aSize == bSize && (aSize == 0 || memcmp(a, b, aSize) == 0);
}

/* Descriptions of the same media type and subtype whose parameters and extensions are equal are
   equal. */
static Boolean formatDescriptionEqual(CFTypeRef cf1, CFTypeRef cf2)
{
	const struct opaqueCMFormatDescription *a = cf1, *b = cf2;
	if (a->mediaType != b->mediaType || a->subType != b->subType)
		return false;
	if (a->extensions != b->extensions && (a->extensions == NULL || b->extensions == NULL
		|| !CFEqual(a->extensions, b->extensions)))
		return false;
	if (a->mediaType == kCMMediaType_Video)
		return a->dimensions.width == b->dimensions.width && a->dimensions.height == b->dimensions.height;
	if (a->mediaType == kCMMediaType_Audio)
		return memcmp(&a->asbd, &b->asbd, sizeof(a->asbd)) == 0
			&& sameBytes(a->layout, a->layoutSize, b->layout, b->layoutSize)
			&& sameBytes(a->cookie, a->cookieSize, b->cookie, b->cookieSize);
	return true;
}

static CFHashCode formatDescriptionHash(CFTypeRef cf)
{
	const struct opaqueCMFormatDescription *desc = cf;
	return (CFHashCode)desc->mediaType ^ ((CFHashCode)desc->subType << 1);
}

CM_CLASS(CMFormatDescription_, "CMFormatDescription", .finalize = formatDescriptionFinalize, .equal = formatDescriptionEqual, .hash = formatDescriptionHash)

static struct opaqueCMFormatDescription *newFormatDescription(CFAllocatorRef allocator, CMMediaType mediaType,
	FourCharCode subType, CFDictionaryRef extensions)
{
	struct opaqueCMFormatDescription *desc = CM_NEW(struct opaqueCMFormatDescription *, CMFormatDescription_, allocator);
	if (desc == NULL)
		return NULL;
	desc->mediaType = mediaType;
	desc->subType = subType;
	desc->extensions = extensions != NULL ? CFDictionaryCreateCopy(allocator, extensions) : NULL;
	return desc;
}

CFTypeID CMFormatDescriptionGetTypeID(void) { return CMFormatDescription_GetTypeID(); }

Boolean CMFormatDescriptionEqual(CMFormatDescriptionRef desc1, CMFormatDescriptionRef desc2)
{
	if (desc1 == NULL || desc2 == NULL)
		return desc1 == desc2;
	return CFEqual(desc1, desc2);
}

CMMediaType CMFormatDescriptionGetMediaType(CMFormatDescriptionRef desc) { return desc ? desc->mediaType : 0; }
FourCharCode CMFormatDescriptionGetMediaSubType(CMFormatDescriptionRef desc) { return desc ? desc->subType : 0; }
CFDictionaryRef CMFormatDescriptionGetExtensions(CMFormatDescriptionRef desc) { return desc ? desc->extensions : NULL; }

CFPropertyListRef CMFormatDescriptionGetExtension(CMFormatDescriptionRef desc, CFStringRef extensionKey)
{
	if (desc == NULL || desc->extensions == NULL || extensionKey == NULL)
		return NULL;
	return CFDictionaryGetValue(desc->extensions, extensionKey);
}

OSStatus CMVideoFormatDescriptionCreate(CFAllocatorRef allocator, CMVideoCodecType codecType, int32_t width,
	int32_t height, CFDictionaryRef extensions, CMVideoFormatDescriptionRef *formatDescriptionOut)
{
	if (formatDescriptionOut == NULL)
		return kCMFormatDescriptionError_InvalidParameter;
	*formatDescriptionOut = NULL;
	struct opaqueCMFormatDescription *desc = newFormatDescription(allocator, kCMMediaType_Video, codecType, extensions);
	if (desc == NULL)
		return kCMFormatDescriptionError_AllocationFailed;
	desc->dimensions = (CMVideoDimensions){ width, height };
	*formatDescriptionOut = desc;
	return noErr;
}

/* The extensions are the buffer's propagated attachments (its color, aspect and chroma keys), as
   Apple's are. */
OSStatus CMVideoFormatDescriptionCreateForImageBuffer(CFAllocatorRef allocator, CVImageBufferRef imageBuffer,
	CMVideoFormatDescriptionRef *formatDescriptionOut)
{
	if (formatDescriptionOut != NULL)
		*formatDescriptionOut = NULL;
	if (imageBuffer == NULL || formatDescriptionOut == NULL || CFGetTypeID(imageBuffer) != CVPixelBufferGetTypeID())
		return kCMFormatDescriptionError_InvalidParameter;
	CFDictionaryRef extensions = CVBufferCopyAttachments(imageBuffer, kCVAttachmentMode_ShouldPropagate);
	OSStatus status = CMVideoFormatDescriptionCreate(allocator, CVPixelBufferGetPixelFormatType(imageBuffer),
		(int32_t)CVPixelBufferGetWidth(imageBuffer), (int32_t)CVPixelBufferGetHeight(imageBuffer), extensions,
		formatDescriptionOut);
	if (extensions != NULL)
		CFRelease(extensions);
	return status;
}

Boolean CMVideoFormatDescriptionMatchesImageBuffer(CMVideoFormatDescriptionRef desc, CVImageBufferRef imageBuffer)
{
	if (desc == NULL || imageBuffer == NULL || desc->mediaType != kCMMediaType_Video
		|| CFGetTypeID(imageBuffer) != CVPixelBufferGetTypeID())
		return false;
	return desc->subType == CVPixelBufferGetPixelFormatType(imageBuffer)
		&& desc->dimensions.width == (int32_t)CVPixelBufferGetWidth(imageBuffer)
		&& desc->dimensions.height == (int32_t)CVPixelBufferGetHeight(imageBuffer);
}

CMVideoDimensions CMVideoFormatDescriptionGetDimensions(CMVideoFormatDescriptionRef videoDesc)
{
	if (videoDesc == NULL || videoDesc->mediaType != kCMMediaType_Video)
		return (CMVideoDimensions){ 0, 0 };
	return videoDesc->dimensions;
}

CMVideoCodecType CMVideoFormatDescriptionGetCodecType(CMVideoFormatDescriptionRef videoDesc)
{
	if (videoDesc == NULL)
		return 0;
	/* The codec type is the format description's media subtype; macOS does not check the media type. */
	return videoDesc->subType;
}

/* The parameter sets of an avcC atom among the extensions' sample description atoms. */
OSStatus CMVideoFormatDescriptionGetH264ParameterSetAtIndex(CMFormatDescriptionRef videoDesc, size_t parameterSetIndex,
	const uint8_t **parameterSetPointerOut, size_t *parameterSetSizeOut, size_t *parameterSetCountOut,
	int *NALUnitHeaderLengthOut)
{
	CFDictionaryRef atoms = videoDesc ? (CFDictionaryRef)CMFormatDescriptionGetExtension(videoDesc,
		kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms) : NULL;
	if (atoms == NULL || CFGetTypeID(atoms) != CFDictionaryGetTypeID())
		return kCMFormatDescriptionError_InvalidParameter;
	CFDataRef avcC = CFDictionaryGetValue(atoms, CFSTR("avcC"));
	if (avcC == NULL || CFGetTypeID(avcC) != CFDataGetTypeID() || CFDataGetLength(avcC) < 7)
		return kCMFormatDescriptionError_InvalidParameter;
	const uint8_t *p = CFDataGetBytePtr(avcC), *end = p + CFDataGetLength(avcC);
	int nalLength = (p[4] & 3) + 1;
	const uint8_t *sets[64];
	size_t sizes[64], count = 0;
	p += 5;
	for (int kind = 0; kind < 2 && p < end; kind++) {
		unsigned n = kind == 0 ? (*p++ & 0x1f) : *p++;
		for (unsigned i = 0; i < n; i++) {
			if (end - p < 2)
				return kCMFormatDescriptionError_InvalidParameter;
			size_t size = ((size_t)p[0] << 8) | p[1];
			p += 2;
			if ((size_t)(end - p) < size || count == 64)
				return kCMFormatDescriptionError_InvalidParameter;
			sets[count] = p;
			sizes[count++] = size;
			p += size;
		}
	}
	if (parameterSetCountOut != NULL)
		*parameterSetCountOut = count;
	if (NALUnitHeaderLengthOut != NULL)
		*NALUnitHeaderLengthOut = nalLength;
	if (parameterSetPointerOut == NULL && parameterSetSizeOut == NULL)
		return noErr;
	if (parameterSetIndex >= count) {
		if (parameterSetPointerOut != NULL)
			*parameterSetPointerOut = NULL;
		if (parameterSetSizeOut != NULL)
			*parameterSetSizeOut = 0;
		return kCMFormatDescriptionBridgeError_InvalidParameter;
	}
	if (parameterSetPointerOut != NULL)
		*parameterSetPointerOut = sets[parameterSetIndex];
	if (parameterSetSizeOut != NULL)
		*parameterSetSizeOut = sizes[parameterSetIndex];
	return noErr;
}

static void *copyBytes(const void *bytes, size_t size)
{
	if (bytes == NULL || size == 0)
		return NULL;
	void *copy = malloc(size);
	if (copy != NULL)
		memcpy(copy, bytes, size);
	return copy;
}

OSStatus CMAudioFormatDescriptionCreate(CFAllocatorRef allocator, const AudioStreamBasicDescription *asbd,
	size_t layoutSize, const AudioChannelLayout *layout, size_t magicCookieSize, const void *magicCookie,
	CFDictionaryRef extensions, CMAudioFormatDescriptionRef *formatDescriptionOut)
{
	if (formatDescriptionOut != NULL)
		*formatDescriptionOut = NULL;
	/* QUIRK: a non-zero layout or cookie size with a NULL pointer is not an error; the description is made
	   without that layout or cookie. Observed on macOS 10.14.4 and 26.7.3 (black-box, tier 2).
	   Test: test_quirk_audio_description_null_layout_with_size in coremedia_objects.c */
	if (asbd == NULL || formatDescriptionOut == NULL)
		return kCMFormatDescriptionError_InvalidParameter;
	struct opaqueCMFormatDescription *desc = newFormatDescription(allocator, kCMMediaType_Audio, asbd->mFormatID, extensions);
	if (desc == NULL)
		return kCMFormatDescriptionError_AllocationFailed;
	desc->asbd = *asbd;
	desc->layout = copyBytes(layout, layoutSize);
	desc->layoutSize = desc->layout ? layoutSize : 0;
	desc->cookie = copyBytes(magicCookie, magicCookieSize);
	desc->cookieSize = desc->cookie ? magicCookieSize : 0;
	*formatDescriptionOut = desc;
	return noErr;
}

const AudioStreamBasicDescription *CMAudioFormatDescriptionGetStreamBasicDescription(CMAudioFormatDescriptionRef desc)
{
	return desc != NULL && desc->mediaType == kCMMediaType_Audio ? &desc->asbd : NULL;
}

const AudioChannelLayout *CMAudioFormatDescriptionGetChannelLayout(CMAudioFormatDescriptionRef desc, size_t *sizeOut)
{
	if (sizeOut != NULL)
		*sizeOut = desc ? desc->layoutSize : 0;
	return desc ? desc->layout : NULL;
}

const void *CMAudioFormatDescriptionGetMagicCookie(CMAudioFormatDescriptionRef desc, size_t *sizeOut)
{
	if (sizeOut != NULL)
		*sizeOut = desc ? desc->cookieSize : 0;
	return desc ? desc->cookie : NULL;
}

#pragma mark - Block buffers

/* A buffer is a list of segments: a memory block it owns, or a range of a retained buffer (target).
   Segments are only ever appended, so the offset of a byte in a buffer never changes.

   "Measured" below means: a small public-API program run on macOS 26.7.3 (25G342), a GitHub-hosted
   Mac: https://github.com/cristim/darling/actions/runs/51292612550 */
struct blockSegment {
	size_t start;	// offset of the segment in the data of the buffer
	size_t offset;	// of the data in the memory block or in the target
	size_t length;
	CMBlockBufferRef target;
	void *memory;
	size_t blockLength;
	CFAllocatorRef blockAllocator;
	CMBlockBufferCustomBlockSource source;
	Boolean hasSource;
};

struct OpaqueCMBlockBuffer {
	CFRuntimeBase base;
	struct blockSegment *segments;
	size_t count;
	size_t capacity;
	size_t dataLength;
	CMAttachmentStore bearerAttachments;
};

static void blockBufferFinalize(CFTypeRef cf)
{
	struct OpaqueCMBlockBuffer *buffer = (struct OpaqueCMBlockBuffer *)cf;
	for (size_t i = 0; i < buffer->count; i++) {
		struct blockSegment *segment = &buffer->segments[i];
		if (segment->target != NULL)
			CFRelease(segment->target);
		if (segment->memory != NULL) {
			if (segment->hasSource) {
				if (segment->source.FreeBlock != NULL)
					segment->source.FreeBlock(segment->source.refCon, segment->memory, segment->blockLength);
			} else if (segment->blockAllocator != kCFAllocatorNull) {
				CFAllocatorDeallocate(segment->blockAllocator, segment->memory);
			}
		}
		if (segment->blockAllocator != NULL)
			CFRelease(segment->blockAllocator);
	}
	free(buffer->segments);
	CMAttachmentStoreRelease(&buffer->bearerAttachments);
}

CM_CLASS(CMBlockBuffer_, "CMBlockBuffer", .finalize = blockBufferFinalize)

CFTypeID CMBlockBufferGetTypeID(void) { return CMBlockBuffer_GetTypeID(); }

static Boolean reserveSegments(struct OpaqueCMBlockBuffer *buffer, size_t more)
{
	if (more <= buffer->capacity - buffer->count)
		return true;
	size_t limit = SIZE_MAX / sizeof(*buffer->segments);
	if (more > limit - buffer->count)
		return false;
	size_t needed = buffer->count + more;
	size_t capacity = buffer->capacity > needed / 2 && buffer->capacity <= limit / 2 ? buffer->capacity * 2 : needed;
	struct blockSegment *segments = realloc(buffer->segments, capacity * sizeof(*segments));
	if (segments == NULL)
		return false;
	buffer->segments = segments;
	buffer->capacity = capacity;
	return true;
}

/* The caller has reserved the room and checked that the total length does not overflow. */
static void addSegment(struct OpaqueCMBlockBuffer *buffer, struct blockSegment segment)
{
	segment.start = buffer->dataLength;
	buffer->segments[buffer->count++] = segment;
	buffer->dataLength += segment.length;
	if (segment.target != NULL)
		CFRetain(segment.target);
}

/* The longest run from an offset that stays in one memory block, found by following references. */
struct blockPiece {
	CMBlockBufferRef buffer;	// the last buffer reached, and the offset in its data
	size_t offset;
	size_t length;
	struct blockSegment *block;	// NULL where a reference reaches past the data of its target
	char *bytes;			// NULL there, and in a block that is not allocated yet
};

static struct blockPiece pieceAt(CMBlockBufferRef buffer, size_t offset, size_t limit)
{
	struct blockSegment *block = NULL;
	size_t within = 0;
	while (offset < buffer->dataLength) {
		/* the last segment that starts at or before the offset */
		size_t low = 0, high = buffer->count;
		while (high - low > 1) {
			size_t middle = low + (high - low) / 2;
			if (buffer->segments[middle].start <= offset)
				low = middle;
			else
				high = middle;
		}
		struct blockSegment *segment = &buffer->segments[low];
		within = offset - segment->start;
		if (segment->length - within < limit)
			limit = segment->length - within;
		if (segment->target == NULL) {
			block = segment;
			break;
		}
		offset = segment->offset + within;
		buffer = segment->target;
	}
	char *bytes = block != NULL && block->memory != NULL ? (char *)block->memory + block->offset + within : NULL;
	return (struct blockPiece){ buffer, offset, limit, block, bytes };
}

/* Memory is taken from the custom source, or the block allocator, and freed the same way;
   kCFAllocatorNull frees nothing. A block given without memory is only allocated when asked for. */
static OSStatus assureSegment(struct blockSegment *segment)
{
	if (segment->memory != NULL)
		return kCMBlockBufferNoErr;
	if (segment->hasSource)
		segment->memory = segment->source.AllocateBlock(segment->source.refCon, segment->blockLength);
	else
		segment->memory = CFAllocatorAllocate(segment->blockAllocator, segment->blockLength, 0);
	return segment->memory != NULL ? kCMBlockBufferNoErr : kCMBlockBufferBlockAllocationFailedErr;
}

/* Why the bytes of a piece cannot be reached. Measured: a reference past the data of an empty
   target gives the bad offset error. GUESS: one past the data of another target does too. */
static OSStatus pieceError(struct blockPiece piece)
{
	return piece.block == NULL ? kCMBlockBufferBadOffsetParameterErr : kCMBlockBufferUnallocatedBlockErr;
}

/* Allocates every block that can be reached. The empty buffer error reports a reference to a buffer
   that is still empty (measured). GUESS: the other blocks are allocated before it is reported. */
static OSStatus assureMemory(struct OpaqueCMBlockBuffer *buffer)
{
	Boolean emptyTarget = false;
	OSStatus status = kCMBlockBufferNoErr;
	for (size_t i = 0; i < buffer->count && status == kCMBlockBufferNoErr; i++) {
		struct blockSegment *segment = &buffer->segments[i];
		if (segment->target == NULL) {
			status = assureSegment(segment);
			continue;
		}
		for (size_t done = 0; done < segment->length && status == kCMBlockBufferNoErr;) {
			struct blockPiece piece = pieceAt(segment->target, segment->offset + done, segment->length - done);
			if (piece.block != NULL)
				status = assureSegment(piece.block);
			else if (piece.buffer->count == 0)
				emptyTarget = true;
			done += piece.length;
		}
	}
	return status == kCMBlockBufferNoErr && emptyTarget ? kCMBlockBufferEmptyBBufErr : status;
}

/* A new buffer without segments; capacity is the number to make room for. */
static OSStatus newBlockBuffer(CFAllocatorRef structureAllocator, size_t capacity, CMBlockBufferRef *blockBufferOut)
{
	if (blockBufferOut == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	*blockBufferOut = NULL;
	struct OpaqueCMBlockBuffer *buffer = CM_NEW(struct OpaqueCMBlockBuffer *, CMBlockBuffer_, structureAllocator);
	if (buffer == NULL)
		return kCMBlockBufferStructureAllocationFailedErr;
	if (!reserveSegments(buffer, capacity)) {
		CFRelease(buffer);
		return kCMBlockBufferStructureAllocationFailedErr;
	}
	*blockBufferOut = buffer;
	return kCMBlockBufferNoErr;
}

OSStatus CMBlockBufferCreateEmpty(CFAllocatorRef structureAllocator, uint32_t subBlockCapacity,
	CMBlockBufferFlags flags, CMBlockBufferRef *blockBufferOut)
{
	return newBlockBuffer(structureAllocator, subBlockCapacity, blockBufferOut);
}

/* On failure the buffer is unchanged and the memory block still belongs to the caller. */
static OSStatus appendMemoryBlock(CMBlockBufferRef theBuffer, void *memoryBlock, size_t blockLength,
	CFAllocatorRef blockAllocator, const CMBlockBufferCustomBlockSource *customBlockSource, size_t offsetToData,
	size_t dataLength, CMBlockBufferFlags flags)
{
	if (theBuffer == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	if (blockLength == 0 || offsetToData > blockLength || dataLength > blockLength - offsetToData
		|| dataLength > SIZE_MAX - theBuffer->dataLength)
		return kCMBlockBufferBadLengthParameterErr;
	/* measured: a source that would have to allocate and cannot is refused at once */
	if (customBlockSource != NULL && (customBlockSource->version != kCMBlockBufferCustomBlockSourceVersion
		|| (memoryBlock == NULL && customBlockSource->AllocateBlock == NULL)))
		return kCMBlockBufferBadCustomBlockSourceErr;
	if (!reserveSegments(theBuffer, 1))
		return kCMBlockBufferStructureAllocationFailedErr;
	struct blockSegment segment = { .offset = offsetToData, .length = dataLength, .memory = memoryBlock,
		.blockLength = blockLength };
	if (customBlockSource != NULL) {
		segment.source = *customBlockSource;
		segment.hasSource = true;
	} else {
		segment.blockAllocator = CFRetain(blockAllocator != NULL ? blockAllocator : CFAllocatorGetDefault());
	}
	if ((flags & kCMBlockBufferAssureMemoryNowFlag) != 0) {
		OSStatus status = assureSegment(&segment);
		if (status != kCMBlockBufferNoErr) {
			if (segment.blockAllocator != NULL)
				CFRelease(segment.blockAllocator);
			return status;
		}
	}
	addSegment(theBuffer, segment);
	return kCMBlockBufferNoErr;
}

/* Measured: appending a data length of 0 is refused. GUESS: creating a buffer with one, which was
   not measured, stays accepted. */
OSStatus CMBlockBufferAppendMemoryBlock(CMBlockBufferRef theBuffer, void *memoryBlock, size_t blockLength,
	CFAllocatorRef blockAllocator, const CMBlockBufferCustomBlockSource *customBlockSource, size_t offsetToData,
	size_t dataLength, CMBlockBufferFlags flags)
{
	if (theBuffer != NULL && dataLength == 0)
		return kCMBlockBufferBadLengthParameterErr;
	return appendMemoryBlock(theBuffer, memoryBlock, blockLength, blockAllocator, customBlockSource,
		offsetToData, dataLength, flags);
}

OSStatus CMBlockBufferCreateWithMemoryBlock(CFAllocatorRef structureAllocator, void *memoryBlock, size_t blockLength,
	CFAllocatorRef blockAllocator, const CMBlockBufferCustomBlockSource *customBlockSource, size_t offsetToData,
	size_t dataLength, CMBlockBufferFlags flags, CMBlockBufferRef *blockBufferOut)
{
	OSStatus status = newBlockBuffer(structureAllocator, 1, blockBufferOut);
	if (status != kCMBlockBufferNoErr)
		return status;
	status = appendMemoryBlock(*blockBufferOut, memoryBlock, blockLength, blockAllocator,
		customBlockSource, offsetToData, dataLength, flags);
	if (status != kCMBlockBufferNoErr) {
		CFRelease(*blockBufferOut);
		*blockBufferOut = NULL;
	}
	return status;
}

/* Whether from is to, or reaches it through references. Appends keep the references free of cycles. */
static Boolean refersTo(CMBlockBufferRef from, CMBlockBufferRef to)
{
	if (from == to)
		return true;
	CFMutableSetRef seen = CFSetCreateMutable(NULL, 0, NULL);
	CFMutableArrayRef pending = CFArrayCreateMutable(NULL, 0, NULL);
	CFArrayAppendValue(pending, from);
	Boolean found = false;
	while (!found && CFArrayGetCount(pending) > 0) {
		CFIndex last = CFArrayGetCount(pending) - 1;
		CMBlockBufferRef buffer = (CMBlockBufferRef)CFArrayGetValueAtIndex(pending, last);
		CFArrayRemoveValueAtIndex(pending, last);
		for (size_t i = 0; i < buffer->count && !found; i++) {
			CMBlockBufferRef target = buffer->segments[i].target;
			if (target == to) {
				found = true;
			} else if (target != NULL && !CFSetContainsValue(seen, target)) {
				CFSetAddValue(seen, target);
				CFArrayAppendValue(pending, target);
			}
		}
	}
	CFRelease(pending);
	CFRelease(seen);
	return found;
}

/* A dataLength of 0 takes what the target holds from offsetToData on, at the time of the call. Unless
   told not to, the new segments target the buffers that own the memory, so that references to references
   do not nest. On failure nothing is appended. */
OSStatus CMBlockBufferAppendBufferReference(CMBlockBufferRef theBuffer, CMBlockBufferRef targetBBuf,
	size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags)
{
	if (theBuffer == NULL || targetBBuf == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	size_t targetLength = targetBBuf->dataLength;
	if ((flags & kCMBlockBufferPermitEmptyReferenceFlag) == 0) {
		/* the errors are the measured ones */
		if (targetLength == 0)
			return kCMBlockBufferEmptyBBufErr;
		if (offsetToData >= targetLength)
			return kCMBlockBufferBadOffsetParameterErr;
		if (dataLength > targetLength - offsetToData)
			return kCMBlockBufferBadLengthParameterErr;
	}
	size_t length = dataLength != 0 ? dataLength : offsetToData < targetLength ? targetLength - offsetToData : 0;
	/* measured through CreateWithBufferReference of an empty target: an empty reference is refused, also
	   when permitted. GUESS: at the end of a target with data too. */
	if (length == 0 || length > SIZE_MAX - offsetToData || length > SIZE_MAX - theBuffer->dataLength)
		return kCMBlockBufferBadLengthParameterErr;
	/* Differs from macOS: it accepts a buffer appended to itself, or to one that refers back to it (measured).
	   Here a reference that would make a cycle, which would never be freed, is refused. Only the
	   buffers that the new segments will target can close one. */
	Boolean direct = (flags & kCMBlockBufferDontOptimizeDepthFlag) != 0;
	if (direct && refersTo(targetBBuf, theBuffer))
		return kCMBlockBufferBadPointerParameterErr;
	size_t pieces = direct ? 1 : 0;
	for (size_t done = 0; !direct && done < length; pieces++) {
		struct blockPiece piece = pieceAt(targetBBuf, offsetToData + done, length - done);
		if (refersTo(piece.buffer, theBuffer))
			return kCMBlockBufferBadPointerParameterErr;
		done += piece.length;
	}
	if (!reserveSegments(theBuffer, pieces))
		return kCMBlockBufferStructureAllocationFailedErr;
	if (direct) {
		addSegment(theBuffer, (struct blockSegment){ .offset = offsetToData, .length = length, .target = targetBBuf });
		return kCMBlockBufferNoErr;
	}
	for (size_t done = 0; done < length;) {
		struct blockPiece piece = pieceAt(targetBBuf, offsetToData + done, length - done);
		addSegment(theBuffer, (struct blockSegment){ .offset = piece.offset, .length = piece.length,
			.target = piece.buffer });
		done += piece.length;
	}
	return kCMBlockBufferNoErr;
}

OSStatus CMBlockBufferCreateWithBufferReference(CFAllocatorRef structureAllocator, CMBlockBufferRef bufferReference,
	size_t offsetToData, size_t dataLength, CMBlockBufferFlags flags, CMBlockBufferRef *blockBufferOut)
{
	OSStatus status = newBlockBuffer(structureAllocator, 1, blockBufferOut);
	if (status != kCMBlockBufferNoErr)
		return status;
	/* measured: a dataLength of 0 means the rest of the data, as when appending a reference */
	status = CMBlockBufferAppendBufferReference(*blockBufferOut, bufferReference, offsetToData, dataLength, flags);
	if (status != kCMBlockBufferNoErr) {
		CFRelease(*blockBufferOut);
		*blockBufferOut = NULL;
	}
	return status;
}

OSStatus CMBlockBufferAssureBlockMemory(CMBlockBufferRef theBuffer)
{
	if (theBuffer == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	/* documented to fail on an empty buffer; the error is the measured one */
	return theBuffer->count == 0 ? kCMBlockBufferEmptyBBufErr : assureMemory(theBuffer);
}

size_t CMBlockBufferGetDataLength(CMBlockBufferRef theBuffer) { return theBuffer ? theBuffer->dataLength : 0; }

/* Empty means without any memory block or reference.
   QUIRK: NULL is empty too, although the documentation says otherwise. Evidence: measured. Test:
   tests/src/coremedia_block_buffer_segments.c. */
Boolean CMBlockBufferIsEmpty(CMBlockBufferRef theBuffer) { return theBuffer == NULL || theBuffer->count == 0; }

/* A length of 0 means the rest of the data. Blocks that happen to be adjacent in memory are not
   treated as one (measured). */
Boolean CMBlockBufferIsRangeContiguous(CMBlockBufferRef theBuffer, size_t offset, size_t length)
{
	if (theBuffer == NULL || offset >= theBuffer->dataLength || length > theBuffer->dataLength - offset)
		return false;
	if (length == 0)
		length = theBuffer->dataLength - offset;
	struct blockPiece piece = pieceAt(theBuffer, offset, length);
	return piece.bytes != NULL && piece.length == length;
}

OSStatus CMBlockBufferGetDataPointer(CMBlockBufferRef theBuffer, size_t offset, size_t *lengthAtOffsetOut,
	size_t *totalLengthOut, char **dataPointerOut)
{
	if (theBuffer == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	if (lengthAtOffsetOut != NULL)
		*lengthAtOffsetOut = 0;
	if (totalLengthOut != NULL)
		*totalLengthOut = theBuffer->dataLength;
	if (dataPointerOut != NULL)
		*dataPointerOut = NULL;
	if (offset >= theBuffer->dataLength)
		return kCMBlockBufferBadOffsetParameterErr;	// measured also for an empty buffer
	struct blockPiece piece = pieceAt(theBuffer, offset, theBuffer->dataLength - offset);
	if (piece.bytes == NULL)
		return pieceError(piece);
	if (lengthAtOffsetOut != NULL)
		*lengthAtOffsetOut = piece.length;
	if (dataPointerOut != NULL)
		*dataPointerOut = piece.bytes;
	return kCMBlockBufferNoErr;
}

OSStatus CMBlockBufferCopyDataBytes(CMBlockBufferRef theSourceBuffer, size_t offsetToData, size_t dataLength,
	void *destination)
{
	if (theSourceBuffer == NULL || destination == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	/* measured: copying nothing is a bad length */
	if (dataLength == 0 || offsetToData > theSourceBuffer->dataLength
		|| dataLength > theSourceBuffer->dataLength - offsetToData)
		return kCMBlockBufferBadLengthParameterErr;
	for (size_t done = 0; done < dataLength;) {
		struct blockPiece piece = pieceAt(theSourceBuffer, offsetToData + done, dataLength - done);
		if (piece.bytes == NULL)
			return pieceError(piece);
		memcpy((char *)destination + done, piece.bytes, piece.length);
		done += piece.length;
	}
	return kCMBlockBufferNoErr;
}

/* Allocates what is not yet allocated, then makes sure that all of the range can be written, so that
   a failure leaves the data as it was. */
static OSStatus prepareWrite(CMBlockBufferRef buffer, size_t offset, size_t length)
{
	OSStatus status = assureMemory(buffer);
	/* GUESS: a reference to an empty buffer only matters when the range runs through it */
	if (status != kCMBlockBufferNoErr && status != kCMBlockBufferEmptyBBufErr)
		return status;
	for (size_t done = 0; done < length;) {
		struct blockPiece piece = pieceAt(buffer, offset + done, length - done);
		if (piece.bytes == NULL)
			return pieceError(piece);
		done += piece.length;
	}
	return kCMBlockBufferNoErr;
}

OSStatus CMBlockBufferFillDataBytes(char fillByte, CMBlockBufferRef destinationBuffer, size_t offsetIntoDestination,
	size_t dataLength)
{
	if (destinationBuffer == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	if (offsetIntoDestination > destinationBuffer->dataLength
		|| dataLength > destinationBuffer->dataLength - offsetIntoDestination)
		return kCMBlockBufferBadLengthParameterErr;
	if (dataLength == 0)
		return kCMBlockBufferNoErr;	// GUESS: unlike replacing nothing, filling nothing succeeds
	OSStatus status = prepareWrite(destinationBuffer, offsetIntoDestination, dataLength);
	if (status != kCMBlockBufferNoErr)
		return status;
	for (size_t done = 0; done < dataLength;) {
		struct blockPiece piece = pieceAt(destinationBuffer, offsetIntoDestination + done, dataLength - done);
		memset(piece.bytes, fillByte, piece.length);
		done += piece.length;
	}
	return kCMBlockBufferNoErr;
}

/* The range itself when it is contiguous and no copy was asked for, else an allocated copy of it. */
OSStatus CMBlockBufferCreateContiguous(CFAllocatorRef structureAllocator, CMBlockBufferRef sourceBuffer,
	CFAllocatorRef blockAllocator, const CMBlockBufferCustomBlockSource *customBlockSource, size_t offsetToData,
	size_t dataLength, CMBlockBufferFlags flags, CMBlockBufferRef *blockBufferOut)
{
	if (blockBufferOut == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	*blockBufferOut = NULL;
	if (sourceBuffer == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	/* The errors are the measured ones. Differs from macOS: it leaves the output as it was for these
	   three; it is NULL here. */
	if (sourceBuffer->dataLength == 0)
		return kCMBlockBufferEmptyBBufErr;
	if (offsetToData >= sourceBuffer->dataLength)
		return kCMBlockBufferBadOffsetParameterErr;
	if (dataLength > sourceBuffer->dataLength - offsetToData)
		return kCMBlockBufferBadLengthParameterErr;
	if (dataLength == 0)
		dataLength = sourceBuffer->dataLength - offsetToData;
	/* measured: the custom block source is only looked at when a copy is made */
	if ((flags & kCMBlockBufferAlwaysCopyDataFlag) == 0
		&& CMBlockBufferIsRangeContiguous(sourceBuffer, offsetToData, dataLength))
		return CMBlockBufferCreateWithBufferReference(structureAllocator, sourceBuffer, offsetToData, dataLength,
			flags, blockBufferOut);

	CMBlockBufferRef copy = NULL;
	OSStatus status = CMBlockBufferCreateWithMemoryBlock(structureAllocator, NULL, dataLength, blockAllocator,
		customBlockSource, 0, dataLength, flags | kCMBlockBufferAssureMemoryNowFlag, &copy);
	if (status != kCMBlockBufferNoErr)
		return status;
	/* measured: an unallocated source gives the unallocated block error */
	status = CMBlockBufferCopyDataBytes(sourceBuffer, offsetToData, dataLength, copy->segments[0].memory);
	if (status != kCMBlockBufferNoErr) {
		CFRelease(copy);
		return status;
	}
	*blockBufferOut = copy;
	return kCMBlockBufferNoErr;
}

/* A pointer into the buffer when the range is contiguous, else into temporaryBlock with a copy. */
OSStatus CMBlockBufferAccessDataBytes(CMBlockBufferRef theBuffer, size_t offset, size_t length,
	void *temporaryBlock, char **returnedPointerOut)
{
	if (returnedPointerOut == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	*returnedPointerOut = NULL;
	/* measured: temporaryBlock is required even when nothing has to be copied */
	if (theBuffer == NULL || temporaryBlock == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	/* The measured error. Differs from macOS: for a length of 0 it leaves the pointer as it was; it is
	   NULL here. */
	if (length == 0 || offset > theBuffer->dataLength || length > theBuffer->dataLength - offset)
		return kCMBlockBufferBadLengthParameterErr;
	struct blockPiece piece = pieceAt(theBuffer, offset, length);
	if (piece.bytes != NULL && piece.length == length) {
		*returnedPointerOut = piece.bytes;
		return kCMBlockBufferNoErr;
	}
	OSStatus status = CMBlockBufferCopyDataBytes(theBuffer, offset, length, temporaryBlock);
	if (status == kCMBlockBufferNoErr)
		*returnedPointerOut = temporaryBlock;
	return status;
}

/* Allocates the memory of the whole buffer first, as documented. */
OSStatus CMBlockBufferReplaceDataBytes(const void *sourceBytes, CMBlockBufferRef destinationBuffer,
	size_t offsetIntoDestination, size_t dataLength)
{
	if (sourceBytes == NULL || destinationBuffer == NULL)
		return kCMBlockBufferBadPointerParameterErr;
	/* replacing nothing is a bad length (measured on an empty buffer) */
	if (dataLength == 0 || offsetIntoDestination > destinationBuffer->dataLength
		|| dataLength > destinationBuffer->dataLength - offsetIntoDestination)
		return kCMBlockBufferBadLengthParameterErr;
	OSStatus status = prepareWrite(destinationBuffer, offsetIntoDestination, dataLength);
	if (status != kCMBlockBufferNoErr)
		return status;
	for (size_t done = 0; done < dataLength;) {
		struct blockPiece piece = pieceAt(destinationBuffer, offsetIntoDestination + done, dataLength - done);
		memmove(piece.bytes, (const char *)sourceBytes + done, piece.length);
		done += piece.length;
	}
	return kCMBlockBufferNoErr;
}

#pragma mark - Sample buffers

/* "Measured" for sample buffers: public calls made on macOS 26.7.3 (25G342),
   https://github.com/cristim/darling/actions/runs/51299916754 */
/* A buffer is invalidating while its invalidation callback runs, when it still answers as a valid one. */
enum { kSampleBufferValid, kSampleBufferInvalidating, kSampleBufferInvalid };

struct opaqueCMSampleBuffer {
	CFRuntimeBase base;
	CMBlockBufferRef dataBuffer;
	CVImageBufferRef imageBuffer;
	CMFormatDescriptionRef formatDescription;
	CMItemCount numSamples;
	CMSampleTimingInfo *timing;
	CMItemCount numTiming;
	size_t *sizes;
	CMItemCount numSizes;
	CFMutableArrayRef attachments;
	Boolean dataReady;
	CMSampleBufferMakeDataReadyCallback makeDataReady;
	void *makeDataReadyRefcon;
	CMAttachmentStore bearerAttachments;
	OSStatus dataFailure;
	int validity;
	CMSampleBufferInvalidateCallback invalidateCallback;
	uint64_t invalidateRefCon;
	CMSampleBufferInvalidateHandler invalidateHandler;
	/* The buffer this one was copied from before its data was ready. */
	CMSampleBufferRef readinessSource;
};

static void sampleBufferFinalize(CFTypeRef cf)
{
	struct opaqueCMSampleBuffer *sbuf = (struct opaqueCMSampleBuffer *)cf;
	if (sbuf->dataBuffer != NULL)
		CFRelease(sbuf->dataBuffer);
	if (sbuf->imageBuffer != NULL)
		CFRelease(sbuf->imageBuffer);
	if (sbuf->formatDescription != NULL)
		CFRelease(sbuf->formatDescription);
	if (sbuf->attachments != NULL)
		CFRelease(sbuf->attachments);
	free(sbuf->timing);
	free(sbuf->sizes);
	if (sbuf->invalidateHandler != NULL)
		Block_release(sbuf->invalidateHandler);
	if (sbuf->readinessSource != NULL)
		CFRelease(sbuf->readinessSource);
	CMAttachmentStoreRelease(&sbuf->bearerAttachments);
}

CM_CLASS(CMSampleBuffer_, "CMSampleBuffer", .finalize = sampleBufferFinalize)

CFTypeID CMSampleBufferGetTypeID(void) { return CMSampleBuffer_GetTypeID(); }

static struct opaqueCMSampleBuffer *newSampleBuffer(CFAllocatorRef allocator, CMFormatDescriptionRef formatDescription,
	CMItemCount numSamples, CMItemCount numSampleTimingEntries, const CMSampleTimingInfo *sampleTimingArray,
	CMItemCount numSampleSizeEntries, const size_t *sampleSizeArray, OSStatus *status)
{
	if (numSamples < 0 || numSampleTimingEntries < 0 || numSampleSizeEntries < 0
		/* measured with one entry of each: no samples take no entries */
		|| (numSamples == 0 && (numSampleTimingEntries > 0 || numSampleSizeEntries > 0))
		|| (numSampleTimingEntries > 0 && sampleTimingArray == NULL) || (numSampleSizeEntries > 0 && sampleSizeArray == NULL)
		|| (numSampleTimingEntries > 1 && numSampleTimingEntries != numSamples)
		|| (numSampleSizeEntries > 1 && numSampleSizeEntries != numSamples)) {
		*status = kCMSampleBufferError_InvalidEntryCount;
		return NULL;
	}
	struct opaqueCMSampleBuffer *sbuf = CM_NEW(struct opaqueCMSampleBuffer *, CMSampleBuffer_, allocator);
	if (sbuf == NULL) {
		*status = kCMSampleBufferError_AllocationFailed;
		return NULL;
	}
	sbuf->formatDescription = formatDescription ? CFRetain(formatDescription) : NULL;
	sbuf->numSamples = numSamples;
	sbuf->timing = copyBytes(sampleTimingArray, numSampleTimingEntries * sizeof(CMSampleTimingInfo));
	sbuf->numTiming = sbuf->timing ? numSampleTimingEntries : 0;
	sbuf->sizes = copyBytes(sampleSizeArray, numSampleSizeEntries * sizeof(size_t));
	sbuf->numSizes = sbuf->sizes ? numSampleSizeEntries : 0;
	*status = noErr;
	return sbuf;
}

/* A buffer that is not ready is made ready by the callback when CMSampleBufferMakeDataReady asks for
   it, not at creation. */
static void setDataReady(struct opaqueCMSampleBuffer *sbuf, Boolean dataReady,
	CMSampleBufferMakeDataReadyCallback callback, void *refcon)
{
	sbuf->dataReady = dataReady;
	if (!dataReady) {
		sbuf->makeDataReady = callback;
		sbuf->makeDataReadyRefcon = refcon;
	}
}

OSStatus CMSampleBufferCreate(CFAllocatorRef allocator, CMBlockBufferRef dataBuffer, Boolean dataReady,
	CMSampleBufferMakeDataReadyCallback makeDataReadyCallback, void *makeDataReadyRefcon,
	CMFormatDescriptionRef formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries,
	const CMSampleTimingInfo *sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t *sampleSizeArray,
	CMSampleBufferRef *sampleBufferOut)
{
	if (sampleBufferOut == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	*sampleBufferOut = NULL;
	OSStatus status;
	struct opaqueCMSampleBuffer *sbuf = newSampleBuffer(allocator, formatDescription, numSamples,
		numSampleTimingEntries, sampleTimingArray, numSampleSizeEntries, sampleSizeArray, &status);
	if (sbuf == NULL)
		return status;
	sbuf->dataBuffer = dataBuffer ? (CMBlockBufferRef)CFRetain(dataBuffer) : NULL;
	setDataReady(sbuf, dataReady, makeDataReadyCallback, makeDataReadyRefcon);
	*sampleBufferOut = sbuf;
	return noErr;
}

OSStatus CMSampleBufferCreateReady(CFAllocatorRef allocator, CMBlockBufferRef dataBuffer,
	CMFormatDescriptionRef formatDescription, CMItemCount numSamples, CMItemCount numSampleTimingEntries,
	const CMSampleTimingInfo *sampleTimingArray, CMItemCount numSampleSizeEntries, const size_t *sampleSizeArray,
	CMSampleBufferRef *sampleBufferOut)
{
	return CMSampleBufferCreate(allocator, dataBuffer, true, NULL, NULL, formatDescription, numSamples,
		numSampleTimingEntries, sampleTimingArray, numSampleSizeEntries, sampleSizeArray, sampleBufferOut);
}

OSStatus CMSampleBufferCreateForImageBuffer(CFAllocatorRef allocator, CVImageBufferRef imageBuffer,
	Boolean dataReady, CMSampleBufferMakeDataReadyCallback makeDataReadyCallback, void *makeDataReadyRefcon,
	CMVideoFormatDescriptionRef formatDescription, const CMSampleTimingInfo *sampleTiming,
	CMSampleBufferRef *sampleBufferOut)
{
	if (sampleBufferOut != NULL)
		*sampleBufferOut = NULL;
	if (imageBuffer == NULL || formatDescription == NULL || sampleTiming == NULL || sampleBufferOut == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMVideoFormatDescriptionMatchesImageBuffer(formatDescription, imageBuffer))
		return kCMSampleBufferError_InvalidMediaFormat;
	OSStatus status;
	struct opaqueCMSampleBuffer *sbuf = newSampleBuffer(allocator, formatDescription, 1, 1, sampleTiming, 0, NULL, &status);
	if (sbuf == NULL)
		return status;
	sbuf->imageBuffer = (CVImageBufferRef)CFRetain(imageBuffer);
	setDataReady(sbuf, dataReady, makeDataReadyCallback, makeDataReadyRefcon);
	*sampleBufferOut = sbuf;
	return noErr;
}

OSStatus CMSampleBufferCreateReadyWithImageBuffer(CFAllocatorRef allocator, CVImageBufferRef imageBuffer,
	CMVideoFormatDescriptionRef formatDescription, const CMSampleTimingInfo *sampleTiming,
	CMSampleBufferRef *sampleBufferOut)
{
	return CMSampleBufferCreateForImageBuffer(allocator, imageBuffer, true, NULL, NULL, formatDescription,
		sampleTiming, sampleBufferOut);
}

/* Measured: the accessors that cannot return kCMSampleBufferError_Invalidated answer for an invalidated
   buffer as they do for NULL, and invalidation releases none of the buffer's objects. */
Boolean CMSampleBufferIsValid(CMSampleBufferRef sbuf) { return sbuf != NULL && sbuf->validity != kSampleBufferInvalid; }

/* A copy made before its data was ready follows its original. "Measured (copies)": public calls made on
   macOS 26.7.3 (25G342), https://github.com/cristim/darling/actions/runs/51327658278 */
static Boolean isReady(CMSampleBufferRef sbuf)
{
	return sbuf->dataReady || (sbuf->readinessSource != NULL && isReady(sbuf->readinessSource));
}

/* Measured (copies): a copy that is not ready has the failure of its original, and
   kCMSampleBufferError_DataCanceled once the original is invalidated.
   "Measured (copies 2)": the same system, https://github.com/cristim/darling/actions/runs/51340712703 */
static OSStatus failureOf(CMSampleBufferRef sbuf)
{
	if (sbuf->dataFailure != noErr)
		return sbuf->dataFailure;
	if (sbuf->readinessSource == NULL || isReady(sbuf))
		return noErr;
	OSStatus failure = failureOf(sbuf->readinessSource);
	if (failure != noErr)
		return failure;
	return sbuf->readinessSource->validity == kSampleBufferInvalid ? kCMSampleBufferError_DataCanceled : noErr;
}

Boolean CMSampleBufferDataIsReady(CMSampleBufferRef sbuf)
{
	return CMSampleBufferIsValid(sbuf) && isReady(sbuf);
}

/* Readiness cannot be undone, and a failed buffer does not become ready (measured). GUESS: the answer
   is the recorded status; the measured one was also kCMSampleBufferError_DataFailed. Measured (copies
   2): a copy whose original has failed or was invalidated is refused with that failure. */
OSStatus CMSampleBufferSetDataReady(CMSampleBufferRef sbuf)
{
	if (sbuf == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMSampleBufferIsValid(sbuf))
		return kCMSampleBufferError_Invalidated;
	OSStatus failure = failureOf(sbuf);
	if (failure != noErr)
		return failure;
	sbuf->dataReady = true;
	return noErr;
}

/* Measured: the first failure stays, a ready buffer cannot fail, and a status of noErr is recorded as
   kCMSampleBufferError_DataFailed. A later call on a failed buffer, or on a copy of a failed or
   invalidated one, answers kCMSampleBufferError_DataFailed (measured (copies 2) for the copies). */
OSStatus CMSampleBufferSetDataFailed(CMSampleBufferRef sbuf, OSStatus status)
{
	if (sbuf == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMSampleBufferIsValid(sbuf))
		return kCMSampleBufferError_Invalidated;
	if (failureOf(sbuf) != noErr)
		return kCMSampleBufferError_DataFailed;
	/* a copy can be ready through its original */
	if (CMSampleBufferDataIsReady(sbuf))
		return kCMSampleBufferError_AlreadyHasDataBuffer;
	sbuf->dataFailure = status != noErr ? status : kCMSampleBufferError_DataFailed;
	return noErr;
}

/* Measured: the status is only written for a failed buffer. */
Boolean CMSampleBufferHasDataFailed(CMSampleBufferRef sbuf, OSStatus *statusOut)
{
	OSStatus failure = CMSampleBufferIsValid(sbuf) ? failureOf(sbuf) : noErr;
	if (failure == noErr)
		return false;
	if (statusOut != NULL)
		*statusOut = failure;
	return true;
}

OSStatus CMSampleBufferMakeDataReady(CMSampleBufferRef sbuf)
{
	if (sbuf == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	struct opaqueCMSampleBuffer *mutable = (struct opaqueCMSampleBuffer *)sbuf;
	if (!CMSampleBufferIsValid(sbuf))
		return kCMSampleBufferError_Invalidated;
	if (isReady(sbuf))
		return noErr;
	/* measured: the recorded failure is returned */
	OSStatus failure = failureOf(sbuf);
	if (failure != noErr)
		return failure;
	if (mutable->makeDataReady == NULL)
		return kCMSampleBufferError_BufferNotReady;
	/* The callback may release the last reference of its caller. */
	CFRetain(sbuf);
	OSStatus status = mutable->makeDataReady(sbuf, mutable->makeDataReadyRefcon);
	/* The callback may have marked the data failed, or invalidated the buffer. Differs from macOS: it
	   answers noErr then (measured), leaving the buffer unready. */
	if (status == noErr)
		status = CMSampleBufferSetDataReady(sbuf);
	CFRelease(sbuf);
	return status;
}

CVImageBufferRef CMSampleBufferGetImageBuffer(CMSampleBufferRef sbuf) { return CMSampleBufferIsValid(sbuf) ? sbuf->imageBuffer : NULL; }
CMBlockBufferRef CMSampleBufferGetDataBuffer(CMSampleBufferRef sbuf) { return CMSampleBufferIsValid(sbuf) ? sbuf->dataBuffer : NULL; }
CMFormatDescriptionRef CMSampleBufferGetFormatDescription(CMSampleBufferRef sbuf) { return CMSampleBufferIsValid(sbuf) ? sbuf->formatDescription : NULL; }
CMItemCount CMSampleBufferGetNumSamples(CMSampleBufferRef sbuf) { return CMSampleBufferIsValid(sbuf) ? sbuf->numSamples : 0; }

CMTime CMSampleBufferGetPresentationTimeStamp(CMSampleBufferRef sbuf)
{
	return CMSampleBufferIsValid(sbuf) && sbuf->numTiming > 0 ? sbuf->timing[0].presentationTimeStamp : kCMTimeInvalid;
}

CMTime CMSampleBufferGetDecodeTimeStamp(CMSampleBufferRef sbuf)
{
	return CMSampleBufferIsValid(sbuf) && sbuf->numTiming > 0 ? sbuf->timing[0].decodeTimeStamp : kCMTimeInvalid;
}

/* One timing entry for many samples gives each sample's duration. */
CMTime CMSampleBufferGetDuration(CMSampleBufferRef sbuf)
{
	if (!CMSampleBufferIsValid(sbuf))
		return kCMTimeInvalid;
	if (sbuf->numTiming == 1)
		return CMTimeMultiply(sbuf->timing[0].duration, (int32_t)sbuf->numSamples);
	CMTime total = kCMTimeZero;
	for (CMItemCount i = 0; i < sbuf->numTiming; i++)
		total = CMTimeAdd(total, sbuf->timing[i].duration);
	return total;
}

CFArrayRef CMSampleBufferGetSampleAttachmentsArray(CMSampleBufferRef sbuf, Boolean createIfNecessary)
{
	if (!CMSampleBufferIsValid(sbuf))
		return NULL;
	if (sbuf->attachments == NULL && createIfNecessary) {
		struct opaqueCMSampleBuffer *mutable = (struct opaqueCMSampleBuffer *)sbuf;
		mutable->attachments = CFArrayCreateMutable(NULL, sbuf->numSamples, &kCFTypeArrayCallBacks);
		for (CMItemCount i = 0; i < sbuf->numSamples; i++) {
			CFMutableDictionaryRef dict = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks,
				&kCFTypeDictionaryValueCallBacks);
			CFArrayAppendValue(mutable->attachments, dict);
			CFRelease(dict);
		}
	}
	return sbuf->attachments;
}

/* A single timing entry describes the first sample; the later ones follow it, one duration apart. The
   buffer must have timing. */
static CMSampleTimingInfo sampleTiming(CMSampleBufferRef sbuf, CMItemIndex index)
{
	CMSampleTimingInfo timing = sbuf->timing[sbuf->numTiming == 1 ? 0 : index];
	if (index > 0 && sbuf->numTiming == 1 && CMTIME_IS_NUMERIC(timing.duration)) {
		CMTime step = CMTimeMultiply(timing.duration, (int32_t)index);
		timing.presentationTimeStamp = CMTimeAdd(timing.presentationTimeStamp, step);
		if (CMTIME_IS_VALID(timing.decodeTimeStamp))
			timing.decodeTimeStamp = CMTimeAdd(timing.decodeTimeStamp, step);
	}
	return timing;
}

/* Each sample in turn, as a sample buffer of its own sharing the data through a block buffer that
   refers to the parent's. */
OSStatus CMSampleBufferCallForEachSample(CMSampleBufferRef sbuf,
	OSStatus (*callback)(CMSampleBufferRef sampleBuffer, CMItemCount index, void *refcon), void *refcon)
{
	if (sbuf == NULL || callback == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMSampleBufferIsValid(sbuf))
		return kCMSampleBufferError_Invalidated;
	if (sbuf->numSamples > 1 && sbuf->numSizes == 0)
		return kCMSampleBufferError_CannotSubdivide;
	if (sbuf->numSamples <= 1)
		return sbuf->numSamples == 1 ? callback(sbuf, 0, refcon) : noErr;
	/* Measured on macOS 26.7.3 (25G342): several samples without timing are refused, after the check of
	   their sizes, and a single one without timing is handed out.
	   https://github.com/cristim/darling/actions/runs/51327658278 */
	if (sbuf->numTiming == 0)
		return kCMSampleBufferError_BufferHasNoSampleTimingInfo;
	size_t offset = 0;
	for (CMItemCount i = 0; i < sbuf->numSamples; i++) {
		size_t size = sbuf->sizes[sbuf->numSizes == 1 ? 0 : i];
		CMSampleTimingInfo timing = sampleTiming(sbuf, i);
		CMBlockBufferRef block = NULL;
		OSStatus status = noErr;
		size_t dataLength = CMBlockBufferGetDataLength(sbuf->dataBuffer);
		if (size == 0 && offset < dataLength)
			status = newBlockBuffer(NULL, 0, &block);	// a sample without bytes gets an empty data buffer
		else if (offset < dataLength && size <= dataLength - offset)
			status = CMBlockBufferCreateWithBufferReference(NULL, sbuf->dataBuffer, offset, size, 0, &block);
		CMSampleBufferRef sample = NULL;
		if (status == noErr)
			status = CMSampleBufferCreate(NULL, block, true, NULL, NULL, sbuf->formatDescription, 1,
				1, &timing, 1, &size, &sample);
		if (block != NULL)
			CFRelease(block);
		if (status == noErr)
			status = callback(sample, i, refcon);
		if (sample != NULL)
			CFRelease(sample);
		if (status != noErr)
			return status;
		offset += size;
	}
	return noErr;
}

OSStatus CMSampleBufferGetSampleTimingInfo(CMSampleBufferRef sbuf, CMItemIndex sampleIndex,
	CMSampleTimingInfo *timingInfoOut)
{
	if (sbuf == NULL || timingInfoOut == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMSampleBufferIsValid(sbuf))
		return kCMSampleBufferError_Invalidated;
	/* measured: missing timing is reported before a bad index */
	if (sbuf->numTiming == 0)
		return kCMSampleBufferError_BufferHasNoSampleTimingInfo;
	if (sampleIndex < 0 || sampleIndex >= sbuf->numSamples)
		return kCMSampleBufferError_SampleIndexOutOfRange;
	*timingInfoOut = sampleTiming(sbuf, sampleIndex);
	return noErr;
}

/* The stored entries, one for all samples or one each. A NULL array only asks for their number.
   Measured: a short array is left untouched. */
static OSStatus copyEntries(const void *entries, CMItemCount count, size_t entrySize, CMItemCount capacity,
	void *arrayOut, CMItemCount *neededOut, OSStatus noEntries)
{
	if (neededOut != NULL)
		*neededOut = count;
	if (count == 0)
		return noEntries;
	if (arrayOut == NULL)
		return noErr;
	if (capacity < count)
		return kCMSampleBufferError_ArrayTooSmall;
	memcpy(arrayOut, entries, count * entrySize);
	return noErr;
}

/* Measured: the number of entries needed is left as it was. */
static OSStatus cannotCopyEntries(CMSampleBufferRef sbuf)
{
	return sbuf == NULL ? kCMSampleBufferError_RequiredParameterMissing : kCMSampleBufferError_Invalidated;
}

OSStatus CMSampleBufferGetSampleTimingInfoArray(CMSampleBufferRef sbuf, CMItemCount numSampleTimingEntries,
	CMSampleTimingInfo *timingArrayOut, CMItemCount *timingArrayEntriesNeededOut)
{
	if (!CMSampleBufferIsValid(sbuf))
		return cannotCopyEntries(sbuf);
	return copyEntries(sbuf->timing, sbuf->numTiming, sizeof(*timingArrayOut), numSampleTimingEntries,
		timingArrayOut, timingArrayEntriesNeededOut, kCMSampleBufferError_BufferHasNoSampleTimingInfo);
}

OSStatus CMSampleBufferGetSampleSizeArray(CMSampleBufferRef sbuf, CMItemCount sizeArrayEntries,
	size_t *sizeArrayOut, CMItemCount *sizeArrayEntriesNeededOut)
{
	if (!CMSampleBufferIsValid(sbuf))
		return cannotCopyEntries(sbuf);
	return copyEntries(sbuf->sizes, sbuf->numSizes, sizeof(*sizeArrayOut), sizeArrayEntries, sizeArrayOut,
		sizeArrayEntriesNeededOut, kCMSampleBufferError_BufferHasNoSampleSizes);
}

size_t CMSampleBufferGetSampleSize(CMSampleBufferRef sbuf, CMItemIndex sampleIndex)
{
	if (!CMSampleBufferIsValid(sbuf) || sbuf->numSizes == 0 || sampleIndex < 0 || sampleIndex >= sbuf->numSamples)
		return 0;
	return sbuf->sizes[sbuf->numSizes == 1 ? 0 : sampleIndex];
}

size_t CMSampleBufferGetTotalSampleSize(CMSampleBufferRef sbuf)
{
	size_t total = 0;
	for (CMItemIndex i = 0; i < CMSampleBufferGetNumSamples(sbuf); i++)
		total += CMSampleBufferGetSampleSize(sbuf, i);
	return total;
}

/* Measured: a second callback or handler is refused with this error, and NULL is accepted. GUESS: the
   error when setting one while the buffer is being invalidated. */
static OSStatus canSetInvalidation(CMSampleBufferRef sbuf)
{
	if (sbuf == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (sbuf->validity != kSampleBufferValid)
		return kCMSampleBufferError_Invalidated;
	return sbuf->invalidateCallback != NULL || sbuf->invalidateHandler != NULL
		? kCMSampleBufferError_RequiredParameterMissing : noErr;
}

OSStatus CMSampleBufferSetInvalidateCallback(CMSampleBufferRef sbuf,
	CMSampleBufferInvalidateCallback invalidateCallback, uint64_t invalidateRefCon)
{
	OSStatus status = canSetInvalidation(sbuf);
	if (status == noErr) {
		sbuf->invalidateCallback = invalidateCallback;
		sbuf->invalidateRefCon = invalidateRefCon;
	}
	return status;
}

OSStatus CMSampleBufferSetInvalidateHandler(CMSampleBufferRef sbuf, CMSampleBufferInvalidateHandler invalidateHandler)
{
	OSStatus status = canSetInvalidation(sbuf);
	if (status == noErr)
		sbuf->invalidateHandler = Block_copy(invalidateHandler);
	return status;
}

/* Only the first call runs the callback, also when it comes from several threads or from the callback
   itself, which gets noErr as on macOS. Differs from macOS: it runs the callback again then (measured),
   without end if the callback always invalidates. The buffer stays usable until the callback returns
   (measured). */
OSStatus CMSampleBufferInvalidate(CMSampleBufferRef sbuf)
{
	if (sbuf == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	int was = __sync_val_compare_and_swap(&sbuf->validity, kSampleBufferValid, kSampleBufferInvalidating);
	if (was != kSampleBufferValid)
		return was == kSampleBufferInvalidating ? noErr : kCMSampleBufferError_Invalidated;
	/* The callback may release the last reference of its caller. */
	CFRetain(sbuf);
	if (sbuf->invalidateCallback != NULL)
		sbuf->invalidateCallback(sbuf, sbuf->invalidateRefCon);
	if (sbuf->invalidateHandler != NULL) {
		sbuf->invalidateHandler(sbuf);
		/* A handler that captured the buffer would otherwise keep it alive. */
		Block_release(sbuf->invalidateHandler);
		sbuf->invalidateHandler = NULL;
	}
	sbuf->validity = kSampleBufferInvalid;
	CFRelease(sbuf);
	return noErr;
}

#pragma mark - Copies

static OSStatus makeSourceReady(CMSampleBufferRef sbuf, void *source)
{
	return CMSampleBufferMakeDataReady((CMSampleBufferRef)source);
}

/* A shallow copy: data and format are shared, sizes and timing are its own. Invalidation callbacks stay
   with the original, and so does its make ready callback: a copy of a buffer that is not ready asks the
   original. All measured (copies). */
static OSStatus copySampleBuffer(CFAllocatorRef allocator, CMSampleBufferRef sbuf, CMItemCount numTiming,
	const CMSampleTimingInfo *timing, CMSampleBufferRef *sampleBufferOut)
{
	OSStatus status;
	/* no samples take no entry at creation, but a copy keeps the one it is given */
	Boolean timingOfNone = sbuf->numSamples == 0 && numTiming == 1;
	struct opaqueCMSampleBuffer *copy = newSampleBuffer(allocator, sbuf->formatDescription, sbuf->numSamples,
		timingOfNone ? 0 : numTiming, timing, sbuf->numSizes, sbuf->sizes, &status);
	if (copy == NULL)
		return status;
	if (timingOfNone) {
		copy->timing = copyBytes(timing, sizeof(*timing));
		copy->numTiming = copy->timing ? 1 : 0;
	}
	copy->dataBuffer = sbuf->dataBuffer ? (CMBlockBufferRef)CFRetain(sbuf->dataBuffer) : NULL;
	copy->imageBuffer = sbuf->imageBuffer ? (CVImageBufferRef)CFRetain(sbuf->imageBuffer) : NULL;
	if (isReady(sbuf)) {
		copy->dataReady = true;
	} else {
		copy->readinessSource = (CMSampleBufferRef)CFRetain(sbuf);
		copy->makeDataReady = makeSourceReady;
		copy->makeDataReadyRefcon = (void *)sbuf;
	}
	/* The documentation names the buffer attachments that propagate. Measured (copies): the per-sample
	   ones are copied too, into an array and dictionaries of the copy's own. */
	CMPropagateAttachments(sbuf, copy);
	if (sbuf->attachments != NULL) {
		copy->attachments = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
		for (CFIndex i = 0; i < CFArrayGetCount(sbuf->attachments); i++) {
			CFMutableDictionaryRef dict = CFDictionaryCreateMutableCopy(NULL, 0,
				CFArrayGetValueAtIndex(sbuf->attachments, i));
			CFArrayAppendValue(copy->attachments, dict);
			CFRelease(dict);
		}
	}
	*sampleBufferOut = copy;
	return noErr;
}

/* QUIRK: an invalidated buffer can be copied, although the documentation of CMSampleBufferInvalidate
   makes such a buffer unusable. Evidence: measured (copies 2), the copy is valid and ready, with the
   timing and sizes of the original. Test: tests/src/coremedia_sample_buffer_copies.c. */
static OSStatus canCopy(CMSampleBufferRef sbuf, CMSampleBufferRef *sampleBufferOut)
{
	if (sampleBufferOut == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	*sampleBufferOut = NULL;
	return sbuf == NULL ? kCMSampleBufferError_RequiredParameterMissing : noErr;
}

OSStatus CMSampleBufferCreateCopy(CFAllocatorRef allocator, CMSampleBufferRef sbuf,
	CMSampleBufferRef *sampleBufferOut)
{
	OSStatus status = canCopy(sbuf, sampleBufferOut);
	return status != noErr ? status
		: copySampleBuffer(allocator, sbuf, sbuf->numTiming, sbuf->timing, sampleBufferOut);
}

/* Measured (copies): no entries give a copy without timing, a count without an array is refused, and
   a buffer without samples takes one entry, which it keeps (measured (copies 2)). */
OSStatus CMSampleBufferCreateCopyWithNewTiming(CFAllocatorRef allocator, CMSampleBufferRef originalSBuf,
	CMItemCount numSampleTimingEntries, const CMSampleTimingInfo *sampleTimingArray,
	CMSampleBufferRef *sampleBufferOut)
{
	OSStatus status = canCopy(originalSBuf, sampleBufferOut);
	if (status != noErr)
		return status;
	if (numSampleTimingEntries > 0 && sampleTimingArray == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	return copySampleBuffer(allocator, originalSBuf, numSampleTimingEntries, sampleTimingArray, sampleBufferOut);
}

#pragma mark - Audio sample buffers

/* A block buffer that refers to the packets one after the other, which is how sample sizes describe
   them here. */
static OSStatus gatherPackets(CFAllocatorRef allocator, CMBlockBufferRef data, CMItemCount count,
	const AudioStreamPacketDescription *packets, CMBlockBufferRef *blockOut)
{
	OSStatus status = CMBlockBufferCreateEmpty(allocator, 0, 0, blockOut);
	for (CMItemCount i = 0; status == noErr && i < count; i++) {
		/* a length of 0 would mean the rest of the data */
		if (packets[i].mDataByteSize != 0)
			status = CMBlockBufferAppendBufferReference(*blockOut, data, (size_t)packets[i].mStartOffset,
				packets[i].mDataByteSize, 0);
	}
	return status;
}

/* Sizes and timing from the packet descriptions. One timing entry serves packets of a constant number of
   frames, and one size entry packets without descriptions. PCM that is not interleaved has no sample
   sizes, as the documentation of CMSampleBufferGetSampleSize says. Packets that do not follow one
   another from the start of the data (gaps, as a parser that strips headers leaves, overlaps or another
   order) are joined into a new block buffer.
   "Measured (audio)": public calls made on macOS 26.7.3 (25G342),
   https://github.com/cristim/darling/actions/runs/51327658278 . The errors below are the measured ones
   except InvalidSampleData and InvalidMediaFormat (GUESS). Differs from macOS: it accepts packets and a
   sample count that reach outside the data, which would be read there later, and gaps with no data to
   gather, so these are refused. For packets that do not follow one another it keeps the caller's data
   buffer and gives no sample sizes, and CMSampleBufferCallForEachSample then fails with
   kCMSampleBufferError_CannotSubdivide (https://github.com/cristim/darling/actions/runs/51340712703).
   Joined, with sizes, the packets keep their boundaries. */
OSStatus CMAudioSampleBufferCreateWithPacketDescriptions(CFAllocatorRef allocator, CMBlockBufferRef dataBuffer,
	Boolean dataReady, CMSampleBufferMakeDataReadyCallback makeDataReadyCallback, void *makeDataReadyRefcon,
	CMFormatDescriptionRef formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp,
	const AudioStreamPacketDescription *packetDescriptions, CMSampleBufferRef *sampleBufferOut)
{
	if (sampleBufferOut == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	*sampleBufferOut = NULL;
	if (formatDescription == NULL || CMFormatDescriptionGetMediaType(formatDescription) != kCMMediaType_Audio)
		return kCMSampleBufferError_RequiredParameterMissing;
	const AudioStreamBasicDescription *asbd = CMAudioFormatDescriptionGetStreamBasicDescription(formatDescription);
	if (asbd == NULL || !(asbd->mSampleRate >= 1 && asbd->mSampleRate < INT32_MAX))
		return kCMSampleBufferError_InvalidMediaFormat;
	if (numSamples <= 0)
		return kCMSampleBufferError_InvalidEntryCount;
	if (!CMTIME_IS_NUMERIC(presentationTimeStamp))
		return kCMSampleBufferError_SampleTimingInfoInvalid;
	if (dataBuffer == NULL && dataReady)
		return kCMSampleBufferError_RequiredParameterMissing;
	/* Without descriptions every packet has the same bytes and frames. */
	if (packetDescriptions == NULL && (asbd->mBytesPerPacket == 0 || asbd->mFramesPerPacket == 0))
		return kCMSampleBufferError_RequiredParameterMissing;
	/* The bounds also keep the multiplications below from wrapping. */
	if ((size_t)numSamples > SIZE_MAX / sizeof(CMSampleTimingInfo) || (uint64_t)numSamples > UINT32_MAX)
		return kCMSampleBufferError_AllocationFailed;

	/* measured (audio) with 44100.5, which gave 44100 */
	int32_t timescale = (int32_t)asbd->mSampleRate;
	/* Without descriptions the number of frames is not 0 here. */
	CMItemCount numTiming = asbd->mFramesPerPacket == 0 ? numSamples : 1;
	CMItemCount numSizes = packetDescriptions != NULL ? numSamples : 1;
	UInt32 planes = 1;
	if (packetDescriptions == NULL && asbd->mFormatID == kAudioFormatLinearPCM
		&& (asbd->mFormatFlags & kAudioFormatFlagIsNonInterleaved) != 0)
		planes = asbd->mChannelsPerFrame;
	CMSampleTimingInfo *timing = malloc(numTiming * sizeof(*timing));
	size_t *sizes = malloc(numSizes * sizeof(*sizes));
	uint64_t total = 0;
	OSStatus status = timing != NULL && sizes != NULL ? noErr : kCMSampleBufferError_AllocationFailed;
	if (status == noErr) {
		timing[0] = (CMSampleTimingInfo){ CMTimeMake(asbd->mFramesPerPacket, timescale), presentationTimeStamp,
			kCMTimeInvalid };
		if (packetDescriptions == NULL) {
			sizes[0] = asbd->mBytesPerPacket;
			total = (uint64_t)numSamples * asbd->mBytesPerPacket;
			if (planes == 0 || total > UINT64_MAX / planes)
				status = kCMSampleBufferError_InvalidSampleData;
			else
				total *= planes;
		}
	}
	CMTime next = presentationTimeStamp;
	size_t length = dataBuffer != NULL ? CMBlockBufferGetDataLength(dataBuffer) : 0;
	Boolean gaps = false;
	for (CMItemCount i = 0; status == noErr && packetDescriptions != NULL && i < numSamples; i++) {
		const AudioStreamPacketDescription *packet = &packetDescriptions[i];
		uint64_t offset = (uint64_t)packet->mStartOffset;
		if (packet->mStartOffset < 0
			|| (length != 0 && (offset > length || packet->mDataByteSize > length - offset))) {
			status = kCMSampleBufferError_InvalidSampleData;
			break;
		}
		gaps = gaps || offset != total;
		sizes[i] = packet->mDataByteSize;
		total += packet->mDataByteSize;
		if (asbd->mFramesPerPacket == 0) {
			timing[i] = (CMSampleTimingInfo){ CMTimeMake(packet->mVariableFramesInPacket, timescale), next,
				kCMTimeInvalid };
			next = CMTimeAdd(next, timing[i].duration);
		}
	}
	/* A block buffer that has no data yet can be empty, but then it cannot be referred to. Without gaps,
	   anything longer must hold every packet. */
	if (status == noErr && (gaps ? length == 0 : dataBuffer != NULL && (dataReady || length != 0) && total > length))
		status = kCMSampleBufferError_InvalidSampleData;
	CMBlockBufferRef gathered = NULL;
	if (status == noErr && gaps)
		status = gatherPackets(allocator, dataBuffer, numSamples, packetDescriptions, &gathered);
	if (status == noErr)
		status = CMSampleBufferCreate(allocator, gaps ? gathered : dataBuffer, dataReady, makeDataReadyCallback,
			makeDataReadyRefcon, formatDescription, numSamples, numTiming, timing, planes > 1 ? 0 : numSizes, sizes,
			sampleBufferOut);
	if (gathered != NULL)
		CFRelease(gathered);
	free(timing);
	free(sizes);
	return status;
}

OSStatus CMAudioSampleBufferCreateReadyWithPacketDescriptions(CFAllocatorRef allocator, CMBlockBufferRef dataBuffer,
	CMFormatDescriptionRef formatDescription, CMItemCount numSamples, CMTime presentationTimeStamp,
	const AudioStreamPacketDescription *packetDescriptions, CMSampleBufferRef *sampleBufferOut)
{
	if (dataBuffer == NULL) {
		if (sampleBufferOut != NULL)
			*sampleBufferOut = NULL;
		return kCMSampleBufferError_RequiredParameterMissing;
	}
	return CMAudioSampleBufferCreateWithPacketDescriptions(allocator, dataBuffer, true, NULL, NULL,
		formatDescription, numSamples, presentationTimeStamp, packetDescriptions, sampleBufferOut);
}

#pragma mark - Audio buffer lists

/* How the data of an audio sample buffer divides into the buffers of an AudioBufferList: one buffer, or
   one per channel for PCM that is not interleaved, whose planes follow one another. bytesPerFrame is 0
   for other than PCM. */
struct audioPlanes {
	UInt32 planes, channels, bytesPerFrame;
};

static Boolean audioPlanes(CMSampleBufferRef sbuf, struct audioPlanes *out)
{
	CMFormatDescriptionRef format = sbuf->formatDescription;
	const AudioStreamBasicDescription *asbd = CMFormatDescriptionGetMediaType(format) == kCMMediaType_Audio
		? CMAudioFormatDescriptionGetStreamBasicDescription(format) : NULL;
	if (asbd == NULL || asbd->mChannelsPerFrame == 0)
		return false;
	Boolean pcm = asbd->mFormatID == kAudioFormatLinearPCM;
	Boolean planar = pcm && (asbd->mFormatFlags & kAudioFormatFlagIsNonInterleaved) != 0;
	out->planes = planar ? asbd->mChannelsPerFrame : 1;
	out->channels = planar ? 1 : asbd->mChannelsPerFrame;
	out->bytesPerFrame = pcm ? asbd->mBytesPerFrame : 0;
	return !pcm || out->bytesPerFrame != 0;
}

/* The bytes of one plane, or 0 when there is no sample or the planes together do not fit in memory. */
static size_t planeSize(CMSampleBufferRef sbuf, const struct audioPlanes *layout)
{
	size_t samples = (size_t)sbuf->numSamples;
	return samples > SIZE_MAX / layout->bytesPerFrame / layout->planes ? 0 : samples * layout->bytesPerFrame;
}

/* The data is copied and the buffer is ready afterwards, without sample sizes for planar PCM. Every
   buffer of the list must have exactly the bytes of the samples. A copy of a failed or invalidated
   buffer takes data too and is ready; a failed buffer itself answers noErr and stays failed (GUESS: it
   keeps the data). Measured (audio) and (copies 2); GUESS: the error for other than audio. PCM only. */
OSStatus CMSampleBufferSetDataBufferFromAudioBufferList(CMSampleBufferRef sbuf,
	CFAllocatorRef blockBufferStructureAllocator, CFAllocatorRef blockBufferBlockAllocator, uint32_t flags,
	const AudioBufferList *bufferList)
{
	if (sbuf == NULL || bufferList == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMSampleBufferIsValid(sbuf))
		return kCMSampleBufferError_Invalidated;
	struct audioPlanes layout;
	if (!audioPlanes(sbuf, &layout))
		return kCMSampleBufferError_InvalidMediaTypeForOperation;
	if (layout.bytesPerFrame == 0)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (sbuf->dataBuffer != NULL)
		return kCMSampleBufferError_AlreadyHasDataBuffer;
	size_t plane = planeSize(sbuf, &layout);
	if (plane == 0)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (bufferList->mNumberBuffers != layout.planes)
		return kCMSampleBufferError_RequiredParameterMissing;
	for (UInt32 i = 0; i < layout.planes; i++) {
		if (bufferList->mBuffers[i].mData == NULL || bufferList->mBuffers[i].mDataByteSize != plane)
			return kCMSampleBufferError_RequiredParameterMissing;
	}
	size_t total = plane * layout.planes;
	CMBlockBufferRef block = NULL;
	OSStatus status = CMBlockBufferCreateWithMemoryBlock(blockBufferStructureAllocator, NULL, total,
		blockBufferBlockAllocator, NULL, 0, total, kCMBlockBufferAssureMemoryNowFlag, &block);
	for (UInt32 i = 0; status == noErr && i < layout.planes; i++)
		status = CMBlockBufferReplaceDataBytes(bufferList->mBuffers[i].mData, block, i * plane, plane);
	if (status != noErr) {
		if (block != NULL)
			CFRelease(block);
		return status;
	}
	sbuf->dataBuffer = block;
	sbuf->dataReady = sbuf->dataFailure == noErr;
	return noErr;
}

/* The list points into the sample buffer's own data when that is contiguous, at whatever alignment,
   and into an aligned copy otherwise. With the Assure16ByteAlignment flag an unaligned buffer is copied
   too (measured (copies 2)). The output block buffer keeps whichever it is alive and is not written on
   failure (measured (audio) and (copies 2)). Without a format the answer is the measured -12710, and
   without a block buffer output RequiredParameterMissing (measured (copies 2)). GUESS: the errors not
   reached by those calls.
   QUIRK: a list larger than needed is refused as too small, although the documentation only names an
   insufficient size. Evidence: measured (audio) and (copies 2), 8, 39, 41 and 72 bytes where 40 were
   needed. Test: tests/src/coremedia_sample_buffer_copies.c. */
OSStatus CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(CMSampleBufferRef sbuf,
	size_t *bufferListSizeNeededOut, AudioBufferList *bufferListOut, size_t bufferListSize,
	CFAllocatorRef blockBufferStructureAllocator, CFAllocatorRef blockBufferBlockAllocator, uint32_t flags,
	CMBlockBufferRef *blockBufferOut)
{
	if (sbuf == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMSampleBufferIsValid(sbuf))
		return kCMSampleBufferError_Invalidated;
	if (sbuf->formatDescription == NULL)
		return kCMFormatDescriptionError_InvalidParameter;
	struct audioPlanes layout;
	if (!audioPlanes(sbuf, &layout))
		return kCMSampleBufferError_InvalidMediaTypeForOperation;
	/* as wide as size_t, so that the bound means something on 32 bit and no compiler objects on 64 */
	size_t planes = layout.planes;
	if (planes > (SIZE_MAX - offsetof(AudioBufferList, mBuffers)) / sizeof(AudioBuffer))
		return kCMSampleBufferError_InvalidMediaFormat;
	size_t needed = offsetof(AudioBufferList, mBuffers) + planes * sizeof(AudioBuffer);
	if (bufferListSizeNeededOut != NULL)
		*bufferListSizeNeededOut = needed;
	if (bufferListOut == NULL)
		return noErr;
	if (bufferListSize != needed)
		return kCMSampleBufferError_ArrayTooSmall;
	if (blockBufferOut == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMSampleBufferDataIsReady(sbuf) || sbuf->dataBuffer == NULL)
		return kCMSampleBufferError_BufferNotReady;

	size_t length = CMBlockBufferGetDataLength(sbuf->dataBuffer);
	size_t plane = layout.bytesPerFrame != 0 ? planeSize(sbuf, &layout) : length;
	/* A buffer's size is 32 bits, and the stride below must not wrap. */
	if (plane == 0 || plane > UINT32_MAX - 15 || plane > length / layout.planes)
		return kCMSampleBufferError_InvalidSampleData;
	size_t total = plane * layout.planes, stride = plane, contiguous = 0;
	char *data = NULL;
	CMBlockBufferRef block = NULL;
	if (CMBlockBufferGetDataPointer(sbuf->dataBuffer, 0, &contiguous, NULL, &data) == noErr && contiguous >= total
		&& (!(flags & kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment)
			|| (((uintptr_t)data & 15) == 0 && (layout.planes == 1 || (plane & 15) == 0)))) {
		block = (CMBlockBufferRef)CFRetain(sbuf->dataBuffer);
	} else {
		stride = (plane + 15) & ~(size_t)15;
		if (layout.planes > SIZE_MAX / stride)
			return kCMSampleBufferError_AllocationFailed;
		size_t size = stride * layout.planes;
		OSStatus status = CMBlockBufferCreateWithMemoryBlock(blockBufferStructureAllocator, NULL, size,
			blockBufferBlockAllocator, NULL, 0, size, kCMBlockBufferAssureMemoryNowFlag, &block);
		if (status == noErr)
			status = CMBlockBufferGetDataPointer(block, 0, NULL, NULL, &data);
		for (UInt32 i = 0; status == noErr && i < layout.planes; i++)
			status = CMBlockBufferCopyDataBytes(sbuf->dataBuffer, i * plane, plane, data + i * stride);
		if (status != noErr) {
			if (block != NULL)
				CFRelease(block);
			return status;
		}
	}
	bufferListOut->mNumberBuffers = layout.planes;
	for (UInt32 i = 0; i < layout.planes; i++)
		bufferListOut->mBuffers[i] = (AudioBuffer){ layout.channels, (UInt32)plane, data + i * stride };
	*blockBufferOut = block;
	return noErr;
}

/* Every buffer of the list must have exactly the bytes of the frames; their sizes are left as they are.
   Measured (audio) and (copies 2). Differs from macOS: with no buffer, or one for two planes, it answers
   noErr and the samples stayed zero, a silent loss, so fewer buffers than planes are refused. It also
   answered noErr to a negative offset, seen only with such a one buffer list, which writes nothing; a
   negative offset would read before the data and is refused.
   QUIRK: a list with more buffers than planes is accepted, although the documentation asks for the same
   number of channels. Evidence: measured (copies 2), three buffers for two planes, where only the status
   noErr was seen; GUESS: the first ones are filled. Test: tests/src/coremedia_sample_buffer_copies.c. */
OSStatus CMSampleBufferCopyPCMDataIntoAudioBufferList(CMSampleBufferRef sbuf, int32_t frameOffset,
	int32_t numFrames, AudioBufferList *bufferList)
{
	if (sbuf == NULL || bufferList == NULL)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (!CMSampleBufferIsValid(sbuf))
		return kCMSampleBufferError_Invalidated;
	struct audioPlanes layout;
	if (!audioPlanes(sbuf, &layout))
		return kCMSampleBufferError_InvalidMediaTypeForOperation;
	if (layout.bytesPerFrame == 0)
		return kCMSampleBufferError_InvalidSampleData;
	if (!CMSampleBufferDataIsReady(sbuf) || sbuf->dataBuffer == NULL)
		return kCMSampleBufferError_BufferNotReady;
	if (frameOffset < 0 || numFrames < 0)
		return kCMSampleBufferError_RequiredParameterMissing;
	if (numFrames > sbuf->numSamples - frameOffset)
		return kCMSampleBufferError_SampleIndexOutOfRange;
	size_t plane = planeSize(sbuf, &layout);
	if (plane == 0 || plane > CMBlockBufferGetDataLength(sbuf->dataBuffer) / layout.planes)
		return kCMSampleBufferError_InvalidSampleData;
	size_t skip = (size_t)frameOffset * layout.bytesPerFrame, size = (size_t)numFrames * layout.bytesPerFrame;
	UInt32 count = bufferList->mNumberBuffers;
	if (count < layout.planes)
		return kCMSampleBufferError_RequiredParameterMissing;
	count = layout.planes;
	for (UInt32 i = 0; i < count; i++) {
		if (bufferList->mBuffers[i].mData == NULL || bufferList->mBuffers[i].mDataByteSize != size)
			return kCMSampleBufferError_RequiredParameterMissing;
	}
	OSStatus status = noErr;
	for (UInt32 i = 0; status == noErr && size != 0 && i < count; i++)
		status = CMBlockBufferCopyDataBytes(sbuf->dataBuffer, i * plane + skip, size, bufferList->mBuffers[i].mData);
	return status;
}

#pragma mark - Clocks

/* The host time clock is the only clock: it reads mach_absolute_time and reports it with a large integer
   timescale. GUESS: the documentation gives nanoseconds only as an example ("e.g."), without saying which
   timescale it is; one billion is that example. */
#define kHostClockTimeScale 1000000000

struct OpaqueCMClock {
	CFRuntimeBase base;
};

CM_CLASS(CMClock_, "CMClock")

CFTypeID CMClockGetTypeID(void) { return CMClock_GetTypeID(); }

CMClockRef CMClockGetHostTimeClock(void)
{
	static CMClockRef hostClock;
	static dispatch_once_t once;
	dispatch_once(&once, ^{ hostClock = CM_NEW(CMClockRef, CMClock_, kCFAllocatorSystemDefault); });
	return hostClock;
}

static Boolean hostTimebase(mach_timebase_info_data_t *info)
{
	return mach_timebase_info(info) == KERN_SUCCESS && info->numer != 0 && info->denom != 0;
}

/* a * b / c rounded to the nearest integer, without a 128-bit type (the i386 slice has none). Returns false
   when c is 0 or the result does not fit 64 bits. The host time conversions round to the nearest unit, halves
   away from zero (observed on macOS 26.7.3 and 10.14.4 with positive and, on magnitudes, negative times). */
static Boolean mulDivRounded(uint64_t a, uint64_t b, uint64_t c, uint64_t *result)
{
	if (c == 0)
		return false;
	uint64_t a0 = a & 0xffffffffu, a1 = a >> 32, b0 = b & 0xffffffffu, b1 = b >> 32;
	uint64_t p00 = a0 * b0, p01 = a0 * b1, p10 = a1 * b0, p11 = a1 * b1;
	uint64_t mid = (p00 >> 32) + (p01 & 0xffffffffu) + (p10 & 0xffffffffu);
	uint64_t lo = (p00 & 0xffffffffu) | (mid << 32);
	uint64_t hi = p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);

	/* binary long division of hi:lo by c; the running remainder can need a 65th bit */
	uint64_t quotientHigh = 0, quotientLow = 0, remainder = 0;
	for (int bit = 127; bit >= 0; bit--) {
		Boolean carry = (remainder >> 63) != 0;
		remainder = (remainder << 1) | (((bit >= 64 ? hi : lo) >> (bit & 63)) & 1);
		Boolean subtract = carry || remainder >= c;
		if (subtract)
			remainder -= c;
		if (bit >= 64)
			quotientHigh |= (uint64_t)subtract << (bit - 64);
		else
			quotientLow |= (uint64_t)subtract << bit;
	}
	if (quotientHigh != 0)
		return false;
	if (remainder >= c - remainder) {
		if (quotientLow == UINT64_MAX)
			return false;
		quotientLow++;
	}
	*result = quotientLow;
	return true;
}

CMTime CMClockMakeHostTimeFromSystemUnits(uint64_t hostTime)
{
	mach_timebase_info_data_t info;
	uint64_t ns;
	/* GUESS: the documentation does not cover a failing timebase query (mach_timebase_info does not fail in
	   practice); the time is then invalid. */
	if (!hostTimebase(&info))
		return kCMTimeInvalid;
	/* nanoseconds per tick are numer / denom. GUESS: a nanosecond count that needs more than 64 bits is not
	   representable; the documentation does not say what the conversion returns then, so it gives an invalid
	   time. */
	if (!mulDivRounded(hostTime, info.numer, info.denom, &ns))
		return kCMTimeInvalid;
	/* QUIRK: a nanosecond count above INT64_MAX is not rejected: the value wraps to a negative one, as the
	   64-bit value of a CMTime is signed. Observed on macOS 26.7.3 and 10.14.4 (x86_64 and i386) with a 1:1
	   timebase, for UINT64_MAX (value -1) and 2^63 (value INT64_MIN) (tier 2, black-box probe
	   mac-probes/cristim/batch7a/hosttime.c and hosttime2.c).
	   Test: tests/src/coremedia_clock.c, "host time above INT64_MAX wraps (quirk)". */
	return CMTimeMake((int64_t)ns, kHostClockTimeScale);
}

uint64_t CMClockConvertHostTimeToSystemUnits(CMTime hostTime)
{
	mach_timebase_info_data_t info;
	uint64_t ticks;
	/* An invalid, infinite or indefinite time gives 0, and so does a zero timescale, a failing timebase
	   query or ticks that need more than 64 bits (macOS 26.7.3 and 10.14.4 give 0 for the time cases; the
	   other two are GUESS: the documentation does not cover them). */
	if (!hostTimebase(&info) || (hostTime.flags & (kCMTimeFlags_Valid | kCMTimeFlags_ImpliedValueFlagsMask)) != kCMTimeFlags_Valid
			|| hostTime.timescale == 0)
		return 0;
	/* ticks = value / timescale seconds * 1e9 ns/s * denom / numer ticks/ns, on magnitudes, rounded to the
	   nearest tick with halves away from zero (observed for positive and negative times). */
	const Boolean negative = (hostTime.value < 0) != (hostTime.timescale < 0);
	const uint64_t magnitude = hostTime.value < 0 ? 0 - (uint64_t)hostTime.value : (uint64_t)hostTime.value;
	const uint64_t scale = hostTime.timescale < 0 ? 0 - (uint64_t)(int64_t)hostTime.timescale : (uint64_t)hostTime.timescale;
	if (!mulDivRounded(magnitude, 1000000000ull * info.denom, scale * info.numer, &ticks))
		return 0;
	/* QUIRK: a negative time is not rejected: its tick count is negated modulo 2^64 (-5 ns gives
	   2^64 - 5 with a 1:1 timebase), which also covers a negative timescale. Observed on macOS 26.7.3 and
	   10.14.4 (x86_64 and i386) (tier 2, black-box probe mac-probes/cristim/batch7a/hosttime2.c).
	   Test: tests/src/coremedia_clock.c, "negative host time wraps (quirk)". */
	return negative ? 0 - ticks : ticks;
}

CMTime CMClockGetTime(CMClockRef clock)
{
	/* GUESS: the documentation does not say what a NULL or foreign clock gives; an invalid time. */
	if (clock == NULL || CFGetTypeID(clock) != CMClock_GetTypeID())
		return kCMTimeInvalid;
	return CMClockMakeHostTimeFromSystemUnits(mach_absolute_time());
}

OSStatus CMClockGetAnchorTime(CMClockRef clock, CMTime *clockTimeOut, CMTime *referenceClockTimeOut)
{
	/* The clock must be given, and be a clock; both outputs are optional. Observed on macOS 26.7.3 and 10.14.4
	   (tests/src/coremedia_clock_invalidate.c): NULL is MissingRequiredParameter, a non-clock InvalidParameter,
	   and a NULL output is simply not written. */
	if (clock == NULL)
		return kCMClockError_MissingRequiredParameter;
	if (CFGetTypeID(clock) != CMClock_GetTypeID())
		return kCMClockError_InvalidParameter;
	CMTime now = CMClockMakeHostTimeFromSystemUnits(mach_absolute_time());
	if (!CMTIME_IS_VALID(now))
		return kCMClockError_UnsupportedOperation;
	/* The host time clock is its own reference clock: both outputs are the same reading (observed on macOS
	   26.7.3 and 10.14.4, tests/src/coremedia_clock_invalidate.c). */
	if (clockTimeOut != NULL)
		*clockTimeOut = now;
	if (referenceClockTimeOut != NULL)
		*referenceClockTimeOut = now;
	return noErr;
}

Boolean CMClockMightDrift(CMClockRef clock, CMClockRef otherClock)
{
	/* QUIRK: true whenever the two arguments are not the same object, whatever they are (a CFString passed
	   as the second clock gives true), false for the same object. The host time clock is the only clock, so
	   it never drifts against itself. Evidence: black-box observation on macOS 26.7.3 and 10.14.4, tier 2
	   (a clock against itself 0, against another object 1, NULL against NULL 0; NULL against a clock crashes
	   there and is true here). Test: tests/src/coremedia_clock_invalidate.c, clock_might_drift_other_object. */
	return clock != otherClock;
}

void CMClockInvalidate(CMClockRef clock)
{
	/* The documentation says that invalidating makes a clock fail from then on, and that only the owner of a
	   clock should do it. The host time clock is a singleton with no client owner, and macOS crashes when it
	   is invalidated (observed on 26.7.3 and 10.14.4), so there is no behaviour to follow; the call is ignored
	   here, because every timebase in the process depends on that clock. NULL and other objects are ignored on
	   macOS too. */
	(void)clock;
}

#pragma mark - Attachment bearers

CMAttachmentStore *CMCoreGetAttachmentStore(CFTypeRef object)
{
	CFTypeID type = CFGetTypeID(object);
	if (type == CMSampleBuffer_GetTypeID())
		return &((struct opaqueCMSampleBuffer *)object)->bearerAttachments;
	if (type == CMBlockBuffer_GetTypeID())
		return &((struct OpaqueCMBlockBuffer *)object)->bearerAttachments;
	return NULL;
}

void CMAttachmentStoreRelease(CMAttachmentStore *store)
{
	if (store->propagating != NULL)
		CFRelease(store->propagating);
	if (store->local != NULL)
		CFRelease(store->local);
	store->propagating = store->local = NULL;
}
