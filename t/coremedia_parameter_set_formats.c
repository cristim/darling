// CFLAGS: -framework CoreFoundation -framework CoreMedia -framework CoreVideo -DDARLING=1
// Video format descriptions made from parameter sets. Without -DDARLING only what Apple documents or
// what was measured on macOS 26.7.3 is checked; Darling's own choices are under #ifdef DARLING.
// The parameter sets below were written out field by field from the syntax of ITU-T H.264 7.3.2,
// with emulation prevention bytes where the syntax needs them.

#include <CoreMedia/CoreMedia.h>
#include <CoreVideo/CoreVideo.h>
#include <stdio.h>
#include <string.h>

static int failures;

// -12710 and -12712, the two codes macOS answers here
enum { unparsable = -12710, missing = -12712 };

#define EXPECT(cond) do { if (!(cond)) { failures++; printf("FAIL line %d: %s\n", __LINE__, #cond); } } while (0)

// Baseline profile, level 3.1, 80x45 macroblocks: 1280x720.
static const uint8_t sps720[] = { 0x67, 0x42, 0x00, 0x1f, 0xda, 0x01, 0x40, 0x16, 0xe4 };
// High profile, level 4.0, 4:2:0, 8 bits, 120x68 macroblocks less 8 rows at the bottom: 1920x1080.
// VUI: aspect ratio 14 (4:3), video range, primaries, transfer and matrix 1 (BT.709).
static const uint8_t sps1080[] = { 0x67, 0x64, 0x00, 0x28, 0xac, 0xb4, 0x03, 0xc0, 0x11, 0x3f, 0x2e, 0x1c,
	0xd4, 0x04, 0x04, 0x04, 0x08 };
// High 4:2:2 profile, 40x30 macroblocks cropped by 1, 2, 3, 4 units of 2x1 samples: 634x473.
static const uint8_t sps422[] = { 0x67, 0x7a, 0x00, 0x1e, 0xbc, 0xb4, 0x05, 0x01, 0xee, 0x99, 0x0a, 0x80 };
// Baseline, 2x2 macroblocks cropped by 16 units of 2 samples from 32 columns: nothing left.
static const uint8_t spsNothingLeft[] = { 0x67, 0x42, 0x00, 0x1f, 0xda, 0x25, 0xc4, 0x89, 0xd0 };
static const uint8_t pps[] = { 0x68, 0xce, 0x3c, 0x80 };
static const uint8_t spsExtension[] = { 0x6d, 0xd0 }; // set 0, no auxiliary pictures

// HEVC Main profile, level 3.1, one layer. The video parameter set is id 0; the sequence parameter set
// is 1920x1088, 4:2:0, 8 bits, with a conformance window of 8 rows at the bottom: 1920x1080.
static const uint8_t hevcVps[] = { 0x40, 0x01, 0x0c, 0x01, 0xff, 0xff, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03,
	0x00, 0x00, 0x03, 0x00, 0x5d, 0x97, 0x02, 0x40 };
static const uint8_t hevcSps[] = { 0x42, 0x01, 0x01, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00, 0x03,
	0x00, 0x5d, 0xa0, 0x03, 0xc0, 0x80, 0x11, 0x07, 0xcb, 0x96, 0x5e, 0x49, 0x30, 0x82 };
static const uint8_t hevcPps[] = { 0x44, 0x01, 0xc0, 0x71, 0x80, 0x12 };
static const uint8_t hevcSei[] = { 0x4e, 0x01, 0x06, 0x01, 0xd0, 0x80 }; // a recovery point
// sps720 with a VUI that only says chroma_sample_loc_type 1 (center) for both fields.
static const uint8_t spsCentered[] = { 0x67, 0x42, 0x00, 0x1f, 0xda, 0x01, 0x40, 0x16, 0xe8, 0xa4, 0x08 };

// sps720 has id 0; this is 640x480 with id 1.
static const uint8_t spsSecond[] = { 0x67, 0x42, 0x00, 0x1f, 0x56, 0x80, 0xa0, 0x3d, 0x90 };
static const uint8_t ppsSecond[] = { 0x68, 0x48, 0xe3, 0xc8 }; // set 1, for that one

// hevcSps with a VUI that says full range and BT.709 primaries, transfer and matrix
static const uint8_t hevcSpsVui[] = { 0x42, 0x01, 0x01, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00, 0x03,
	0x00, 0x5d, 0xa0, 0x03, 0xc0, 0x80, 0x11, 0x07, 0xcb, 0x96, 0x5e, 0x49, 0x30, 0x89, 0xb8, 0x08, 0x08, 0x08, 0x04 };
// Main 10 profile, 10 bits, no VUI
static const uint8_t hevcSpsMain10[] = { 0x42, 0x01, 0x01, 0x02, 0x20, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00,
	0x03, 0x00, 0x5d, 0xa0, 0x03, 0xc0, 0x80, 0x11, 0x07, 0xca, 0xd9, 0x65, 0xe4, 0x93, 0x08, 0x20 };
#ifdef DARLING
// hevcSps with everything that may stand before the VUI: scaling lists, PCM, three short-term reference
// picture sets of which the second and third are predicted from the one before, and long-term pictures.
// VUI: aspect ratio 14 (4:3), full range, primaries 9, transfer 16, matrix 9, chroma location 2 (top left).
static const uint8_t hevcSpsFull[] = { 0x42, 0x01, 0x01, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00,
	0x03, 0x00, 0x5d, 0xa0, 0x03, 0xc0, 0x80, 0x11, 0x07, 0xcb, 0x96, 0x5e, 0x49, 0x3f, 0xff, 0xfe, 0xaa, 0xff, 0xff, 0xff, 0xff,
	0xff, 0xff, 0xff, 0xff, 0xd5, 0x5f, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xfd, 0x55, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
	0xff, 0xff, 0xde, 0xef, 0x72, 0x35, 0xfd, 0xd7, 0xfd, 0x81, 0xc2, 0x5e, 0x1c, 0xdc, 0x24, 0x40, 0x26, 0xd8, 0x08 };
#endif

static OSStatus h264(const uint8_t *first, size_t firstSize, const uint8_t *second, size_t secondSize,
	int nalLength, CMFormatDescriptionRef *out)
{
	const uint8_t *sets[] = { first, second };
	const size_t sizes[] = { firstSize, secondSize };
	return CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, sets, sizes, nalLength, out);
}

static void expectSet(CMFormatDescriptionRef desc, size_t index, const uint8_t *bytes, size_t length,
	size_t total, int nalLength)
{
	const uint8_t *set = NULL;
	size_t size = 0, count = 0;
	int header = 0;
	EXPECT(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(desc, index, &set, &size, &count, &header) == noErr);
	EXPECT(count == total && header == nalLength);
	EXPECT(size == length && set != NULL && memcmp(set, bytes, length) == 0);
}

static CFDictionaryRef numbers(const CFStringRef *keys, const int *values, int count)
{
	CFNumberRef objects[4];
	for (int i = 0; i < count; i++)
		objects[i] = CFNumberCreate(NULL, kCFNumberIntType, &values[i]);
	CFDictionaryRef dictionary = CFDictionaryCreate(NULL, (const void **)keys, (const void **)objects, count,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	for (int i = 0; i < count; i++)
		CFRelease(objects[i]);
	return dictionary;
}

static void testGeometry(void)
{
	const CFStringRef apertureKeys[] = { kCMFormatDescriptionKey_CleanApertureWidth,
		kCMFormatDescriptionKey_CleanApertureHeight, kCMFormatDescriptionKey_CleanApertureHorizontalOffset,
		kCMFormatDescriptionKey_CleanApertureVerticalOffset };
	const CFStringRef ratioKeys[] = { kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing,
		kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing };
	const int apertureValues[] = { 1440, 1040, 10, -4 }, ratioValues[] = { 4, 3 };
	CFTypeRef values[] = { numbers(apertureKeys, apertureValues, 4), numbers(ratioKeys, ratioValues, 2) };
	const CFStringRef keys[] = { kCMFormatDescriptionExtension_CleanAperture,
		kCMFormatDescriptionExtension_PixelAspectRatio };
	CFDictionaryRef extensions = CFDictionaryCreate(NULL, (const void **)keys, (const void **)values, 2,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	CMFormatDescriptionRef desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreate(NULL, kCMVideoCodecType_H264, 1920, 1080, extensions, &desc) == noErr);
	CFRelease(extensions);
	CFRelease(values[0]);
	CFRelease(values[1]);
	if (desc == NULL)
		return;

	CGSize size = CMVideoFormatDescriptionGetPresentationDimensions(desc, false, false);
	EXPECT(size.width == 1920 && size.height == 1080);
	size = CMVideoFormatDescriptionGetPresentationDimensions(desc, true, false);
	EXPECT(size.width == 2560 && size.height == 1080);
	size = CMVideoFormatDescriptionGetPresentationDimensions(desc, false, true);
	EXPECT(size.width == 1440 && size.height == 1040);
	size = CMVideoFormatDescriptionGetPresentationDimensions(desc, true, true);
	EXPECT(size.width == 1920 && size.height == 1040);
	CGRect top = CMVideoFormatDescriptionGetCleanAperture(desc, true);
	EXPECT(top.size.width == 1440 && top.size.height == 1040);
	CGRect bottom = CMVideoFormatDescriptionGetCleanAperture(desc, false);
	EXPECT(top.origin.x == 250 && top.origin.y == 16);
	EXPECT(bottom.origin.x == 250 && bottom.origin.y == 24);
	CFRelease(desc);

	// nothing for audio or no description
	AudioStreamBasicDescription asbd = { 44100, 'lpcm', 0, 4, 1, 4, 2, 16, 0 };
	CMAudioFormatDescriptionRef audio = NULL;
	EXPECT(CMAudioFormatDescriptionCreate(NULL, &asbd, 0, NULL, 0, NULL, NULL, &audio) == noErr);
	CMFormatDescriptionRef none[] = { audio, NULL };
	for (int i = 0; i < 2; i++) {
		top = CMVideoFormatDescriptionGetCleanAperture(none[i], true);
		EXPECT(top.size.width == 0 && top.size.height == 0);
		EXPECT(CMVideoFormatDescriptionGetPresentationDimensions(none[i], true, true).width == 0);
	}
	if (audio != NULL)
		CFRelease(audio);
}

static void testArguments(void)
{
	const uint8_t *sets[] = { sps720, pps }, *holes[] = { sps720, NULL };
	const size_t sizes[] = { sizeof(sps720), sizeof(pps) };
	CMFormatDescriptionRef desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, holes, sizes, 4, &desc) == missing);
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, NULL, sizes, 4, &desc) == missing);
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, sets, NULL, 4, &desc) == missing);
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, sets, sizes, 4, NULL) == unparsable);
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 2, NULL, sizes, 4, NULL, &desc) == missing);
	EXPECT(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(NULL, 0, NULL, NULL, NULL, NULL) == unparsable);
	EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(NULL, 0, NULL, NULL, NULL, NULL) == unparsable);
}

static int intValue(CFDictionaryRef dictionary, CFStringRef key)
{
	int value = -1;
	CFNumberRef number = dictionary != NULL ? CFDictionaryGetValue(dictionary, key) : NULL;
	if (number != NULL)
		CFNumberGetValue(number, kCFNumberIntType, &value);
	return value;
}

// What macOS adds for progressive 4:2:0 and 4:2:2 sets.
static void expectChroma(CMFormatDescriptionRef desc, CFStringRef location)
{
	CFTypeRef top = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_ChromaLocationTopField);
	CFTypeRef bottom = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_ChromaLocationBottomField);
	EXPECT(top != NULL && CFEqual(top, location));
	EXPECT(bottom != NULL && CFEqual(bottom, location));
	CFTypeRef fields = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FieldCount);
	int count = 0;
	EXPECT(fields != NULL && CFNumberGetValue(fields, kCFNumberIntType, &count) && count == 1);
}

static void testH264(void)
{
	CMFormatDescriptionRef desc = NULL;
	EXPECT(h264(sps720, sizeof(sps720), pps, sizeof(pps), 4, &desc) == noErr && desc != NULL);
	if (desc != NULL) {
		CMVideoDimensions size = CMVideoFormatDescriptionGetDimensions(desc);
		EXPECT(size.width == 1280 && size.height == 720);
		EXPECT(CMFormatDescriptionGetMediaType(desc) == kCMMediaType_Video);
		EXPECT(CMFormatDescriptionGetMediaSubType(desc) == kCMVideoCodecType_H264);
		expectSet(desc, 0, sps720, sizeof(sps720), 2, 4);
		expectSet(desc, 1, pps, sizeof(pps), 2, 4);
		const uint8_t *set = NULL;
		size_t length = 1;
		EXPECT(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(desc, 2, &set, &length, NULL, NULL) == missing);
		expectChroma(desc, kCMFormatDescriptionChromaLocation_Left);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FullRangeVideo) == NULL);
		CFRelease(desc);
	}

	const uint8_t *sets[] = { sps1080, pps, spsExtension };
	const size_t sizes[] = { sizeof(sps1080), sizeof(pps), sizeof(spsExtension) };
	desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 3, sets, sizes, 2, &desc) == noErr);
	if (desc != NULL) {
		CMVideoDimensions size = CMVideoFormatDescriptionGetDimensions(desc);
		EXPECT(size.width == 1920 && size.height == 1080);
		expectSet(desc, 0, sps1080, sizeof(sps1080), 3, 2);
		expectSet(desc, 2, spsExtension, sizeof(spsExtension), 3, 2);
		expectChroma(desc, kCMFormatDescriptionChromaLocation_Left);
		CGSize wide = CMVideoFormatDescriptionGetPresentationDimensions(desc, true, false);
		EXPECT(wide.width == 2560 && wide.height == 1080);
		wide = CMVideoFormatDescriptionGetPresentationDimensions(desc, false, true);
		EXPECT(wide.width == 1920 && wide.height == 1080);
		CFDictionaryRef ratio = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_PixelAspectRatio);
		EXPECT(ratio != NULL && intValue(ratio, kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing) == 4
			&& intValue(ratio, kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing) == 3);
		CFTypeRef primaries = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_ColorPrimaries);
		EXPECT(primaries != NULL && CFEqual(primaries, kCMFormatDescriptionColorPrimaries_ITU_R_709_2));
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FullRangeVideo)
			== kCFBooleanFalse);
		CFRelease(desc);
	}

	desc = NULL;
	EXPECT(h264(sps422, sizeof(sps422), pps, sizeof(pps), 1, &desc) == noErr);
	if (desc != NULL) {
		CMVideoDimensions size = CMVideoFormatDescriptionGetDimensions(desc);
		EXPECT(size.width == 634 && size.height == 473);
		CFRelease(desc);
	}

	// an extension on a baseline profile, and the picture set given first
	const uint8_t *baseline[] = { pps, sps720, spsExtension };
	const size_t baselineSizes[] = { sizeof(pps), sizeof(sps720), sizeof(spsExtension) };
	desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 3, baseline, baselineSizes, 4, &desc) == noErr);
	if (desc != NULL) {
		expectSet(desc, 0, sps720, sizeof(sps720), 3, 4);
		expectSet(desc, 1, spsExtension, sizeof(spsExtension), 3, 4);
		expectSet(desc, 2, pps, sizeof(pps), 3, 4);
		CFRelease(desc);
	}

	desc = NULL;
	EXPECT(h264(sps720, sizeof(sps720), sps720, sizeof(sps720), 4, &desc) == missing); // no PPS
	EXPECT(h264(pps, sizeof(pps), pps, sizeof(pps), 4, &desc) == missing); // no SPS
	EXPECT(h264(sps720, sizeof(sps720), pps, sizeof(pps), 3, &desc) == missing);
	EXPECT(h264(sps720, sizeof(sps720), pps, 0, 4, &desc) == missing);
	EXPECT(h264(sps720, sizeof(sps720), spsExtension, sizeof(spsExtension), 4, &desc) == missing);
	const uint8_t slice[] = { 0x65, 0x88, 0x80 };
	EXPECT(h264(sps720, sizeof(sps720), slice, sizeof(slice), 4, &desc) == missing);
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 1, sets, sizes, 4, &desc) == missing);
	EXPECT(h264(sps720, 5, pps, sizeof(pps), 4, &desc) == unparsable); // cut short
	EXPECT(h264(spsNothingLeft, sizeof(spsNothingLeft), pps, sizeof(pps), 4, &desc) == unparsable);
	const uint8_t *two[] = { sps720, sps1080, pps };
	const size_t twoSizes[] = { sizeof(sps720), sizeof(sps1080), sizeof(pps) };
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 3, two, twoSizes, 4, &desc) == unparsable);
	EXPECT(desc == NULL);
	// two sequence parameter sets are refused with different ids too
	const uint8_t *both[] = { sps720, spsSecond, pps, ppsSecond };
	const size_t bothSizes[] = { sizeof(sps720), sizeof(spsSecond), sizeof(pps), sizeof(ppsSecond) };
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 4, both, bothSizes, 4, &desc) == unparsable);
#ifdef DARLING
	EXPECT(h264(spsCentered, sizeof(spsCentered), pps, sizeof(pps), 4, &desc) == noErr);
	if (desc != NULL) {
		expectChroma(desc, kCMFormatDescriptionChromaLocation_Center);
		CFRelease(desc);
	}
	// a High profile record with other bytes after the picture set, without the reserved bits
	static const uint8_t tailed[] = { 1, 0x64, 0, 0x28, 0xff, 0xe1, 0, 4, 0x67, 0x64, 0, 0x28, 1, 0, 2, 0x68, 0xce,
		0, 0, 0, 1, 0, 0 };
	CFDataRef record = CFDataCreate(NULL, tailed, sizeof(tailed));
	CFStringRef atomName = CFSTR("avcC"), key = kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms;
	CFDictionaryRef atoms = CFDictionaryCreate(NULL, (const void **)&atomName, (const void **)&record, 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	CFDictionaryRef extensions = CFDictionaryCreate(NULL, (const void **)&key, (const void **)&atoms, 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	CMFormatDescriptionRef tailDesc = NULL;
	size_t count = 0;
	EXPECT(CMVideoFormatDescriptionCreate(NULL, kCMVideoCodecType_H264, 64, 64, extensions, &tailDesc) == noErr);
	EXPECT(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(tailDesc, 0, NULL, NULL, &count, NULL) == noErr
		&& count == 2);
	if (tailDesc != NULL)
		CFRelease(tailDesc);
	CFRelease(extensions);
	CFRelease(atoms);
	CFRelease(record);
#endif
}

static OSStatus hevc(const uint8_t *sps, size_t size, CFDictionaryRef extensions, CMFormatDescriptionRef *out)
{
	const uint8_t *sets[] = { hevcVps, sps, hevcPps };
	const size_t sizes[] = { sizeof(hevcVps), size, sizeof(hevcPps) };
	return CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 3, sets, sizes, 4, extensions, out);
}

static int depthOf(CMFormatDescriptionRef desc)
{
	int depth = -1;
	CFNumberRef number = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_BitsPerComponent);
	if (number != NULL)
		CFNumberGetValue(number, kCFNumberIntType, &depth);
	return depth;
}

// the second byte of the hvcC record holds the profile space, tier and profile
static int profileByte(CMFormatDescriptionRef desc)
{
	CFDictionaryRef atoms = CMFormatDescriptionGetExtension(desc,
		kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms);
	CFDataRef record = atoms != NULL ? CFDictionaryGetValue(atoms, CFSTR("hvcC")) : NULL;
	return record != NULL && CFDataGetLength(record) > 1 ? CFDataGetBytePtr(record)[1] : -1;
}

static void testHEVCExtensions(void)
{
	CMFormatDescriptionRef desc = NULL;
	EXPECT(hevc(hevcSpsVui, sizeof(hevcSpsVui), NULL, &desc) == noErr);
	if (desc != NULL) {
		expectChroma(desc, kCMFormatDescriptionChromaLocation_Left);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FullRangeVideo)
			== kCFBooleanTrue);
		CFTypeRef primaries = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_ColorPrimaries);
		EXPECT(primaries != NULL && CFEqual(primaries, kCMFormatDescriptionColorPrimaries_ITU_R_709_2));
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_TransferFunction) != NULL);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_YCbCrMatrix) != NULL);
		CFRelease(desc);
		desc = NULL;
	}

	// 10 bits; the record's profile is the video parameter set's (Main), not this set's (Main 10)
	EXPECT(hevc(hevcSpsMain10, sizeof(hevcSpsMain10), NULL, &desc) == noErr);
	if (desc != NULL) {
		EXPECT(depthOf(desc) == 10 && profileByte(desc) == 1);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FullRangeVideo)
			== kCFBooleanFalse);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_ColorPrimaries) == NULL);
		CFRelease(desc);
		desc = NULL;
	}

	const CFStringRef depthKey[] = { kCMFormatDescriptionExtension_BitsPerComponent };
	const int twelve = 12;
	CFDictionaryRef own = numbers(depthKey, &twelve, 1);
	EXPECT(hevc(hevcSpsMain10, sizeof(hevcSpsMain10), own, &desc) == noErr);
	CFRelease(own);
	if (desc != NULL) {
		EXPECT(depthOf(desc) == 12);
		CFRelease(desc);
		desc = NULL;
	}

#ifdef DARLING
	// without a video parameter set the profile is the sequence parameter set's
	const uint8_t *alone[] = { hevcSpsMain10, hevcPps };
	const size_t aloneSizes[] = { sizeof(hevcSpsMain10), sizeof(hevcPps) };
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 2, alone, aloneSizes, 4, NULL, &desc) == noErr);
	if (desc != NULL) {
		EXPECT(profileByte(desc) == 2);
		CFRelease(desc);
		desc = NULL;
	}

	EXPECT(hevc(hevcSpsFull, sizeof(hevcSpsFull), NULL, &desc) == noErr);
	if (desc != NULL) {
		expectChroma(desc, kCMFormatDescriptionChromaLocation_TopLeft);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FullRangeVideo)
			== kCFBooleanTrue);
		CFDictionaryRef ratio = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_PixelAspectRatio);
		EXPECT(ratio != NULL && intValue(ratio, kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing) == 4);
		CFTypeRef transfer = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_TransferFunction);
		EXPECT(transfer != NULL && CFEqual(transfer, kCVImageBufferTransferFunction_SMPTE_ST_2084_PQ));
		CFRelease(desc);
		desc = NULL;
	}

	// cut after the bit depths: taken, but nothing is said about what was not read
	EXPECT(hevc(hevcSps, 26, NULL, &desc) == noErr);
	if (desc != NULL) {
		EXPECT(depthOf(desc) == 8);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FieldCount) == NULL);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FullRangeVideo) == NULL);
		CFRelease(desc);
		desc = NULL;
	}
	EXPECT(hevc(hevcSps, 24, NULL, &desc) == unparsable);
#endif
}

static void testHEVC(void)
{
	// given as SPS, PPS, VPS; the record keeps them by type
	const uint8_t *sets[] = { hevcSps, hevcPps, hevcVps };
	const size_t sizes[] = { sizeof(hevcSps), sizeof(hevcPps), sizeof(hevcVps) };
	CFStringRef key = CFSTR("com.example.extension"), value = CFSTR("kept");
	CFDictionaryRef extensions = CFDictionaryCreate(NULL, (const void **)&key, (const void **)&value, 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	CMFormatDescriptionRef desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 3, sets, sizes, 4, extensions, &desc) == noErr);
	CFRelease(extensions);
	if (desc != NULL) {
		CMVideoDimensions size = CMVideoFormatDescriptionGetDimensions(desc);
		EXPECT(size.width == 1920 && size.height == 1080);
		EXPECT(CMFormatDescriptionGetMediaSubType(desc) == kCMVideoCodecType_HEVC);
		const uint8_t *set = NULL;
		size_t length = 0, count = 0;
		int header = 0;
		EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(desc, 0, &set, &length, &count, &header) == noErr);
		EXPECT(count == 3 && header == 4);
		// these parameter sets have no VUI
		expectChroma(desc, kCMFormatDescriptionChromaLocation_Left);
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FullRangeVideo)
			== kCFBooleanFalse);
		CFTypeRef bits = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_BitsPerComponent);
		int depth = 0;
		EXPECT(bits != NULL && CFNumberGetValue(bits, kCFNumberIntType, &depth) && depth == 8);
		CFTypeRef kept = CMFormatDescriptionGetExtension(desc, CFSTR("com.example.extension"));
		EXPECT(kept != NULL && CFEqual(kept, CFSTR("kept")));
		EXPECT(length == sizeof(hevcVps) && set != NULL && memcmp(set, hevcVps, length) == 0);
		EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(desc, 1, &set, &length, NULL, NULL) == noErr);
		EXPECT(length == sizeof(hevcSps) && set != NULL && memcmp(set, hevcSps, length) == 0);
		EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(desc, 3, &set, &length, NULL, NULL) == missing);
#ifdef DARLING
		// an avcC getter finds no record here
		EXPECT(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(desc, 0, &set, &length, NULL, NULL) != noErr);
#endif
		CFRelease(desc);
	}
	// accepted: no video parameter set, no picture parameter set, and an SEI message, which is kept
	const uint8_t *few[] = { hevcSps, hevcPps, hevcVps, hevcSei };
	const size_t fewSizes[] = { sizeof(hevcSps), sizeof(hevcPps), sizeof(hevcVps), sizeof(hevcSei) };
	const uint8_t *noPps[] = { hevcVps, hevcSps };
	const size_t noPpsSizes[] = { sizeof(hevcVps), sizeof(hevcSps) };
	for (int i = 0; i < 3; i++) {
		const size_t total[] = { 2, 2, 4 };
		size_t count = 0;
		desc = NULL;
		EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, i == 2 ? 4 : 2, i == 1 ? noPps : few,
			i == 1 ? noPpsSizes : fewSizes, 4, NULL, &desc) == noErr);
		if (desc != NULL) {
			EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(desc, 0, NULL, NULL, &count, NULL) == noErr
				&& count == total[i]);
			CFRelease(desc);
		}
	}

	desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 2, sets + 1, sizes + 1, 4, NULL, &desc)
		== unparsable); // no SPS
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 3, sets, sizes, 3, NULL, &desc) == missing);
	const uint8_t *mixed[] = { hevcSps, pps };
	const size_t mixedSizes[] = { sizeof(hevcSps), sizeof(pps) };
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 2, mixed, mixedSizes, 4, NULL, &desc) == missing);
#ifdef DARLING
	// dictionaries that do not retain their values: the description must keep what was in them
	CFDataRef atom = CFDataCreate(NULL, (const uint8_t *)"abc", 3);
	CFStringRef atomName = CFSTR("dvcC"), atomsKey = kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms;
	CFDictionaryRef atoms = CFDictionaryCreate(NULL, (const void **)&atomName, (const void **)&atom, 1,
		&kCFTypeDictionaryKeyCallBacks, NULL);
	CFDictionaryRef borrowed = CFDictionaryCreate(NULL, (const void **)&atomsKey, (const void **)&atoms, 1,
		&kCFTypeDictionaryKeyCallBacks, NULL);
	desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 3, sets, sizes, 4, borrowed, &desc) == noErr);
	EXPECT(CFGetRetainCount(atom) == 2); // the reference above and the description's
	CFRelease(borrowed);
	CFRelease(atoms);
	CFRelease(atom);
	if (desc != NULL) {
		CFDictionaryRef kept = CMFormatDescriptionGetExtension(desc, atomsKey);
		CFDataRef back = kept != NULL ? CFDictionaryGetValue(kept, atomName) : NULL;
		EXPECT(back != NULL && CFDataGetLength(back) == 3 && memcmp(CFDataGetBytePtr(back), "abc", 3) == 0);
		EXPECT(kept != NULL && CFDictionaryGetValue(kept, CFSTR("hvcC")) != NULL);
		CFRelease(desc);
	}

	// a record too short for its header
	CFDataRef shortRecord = CFDataCreate(NULL, (const uint8_t *)"abc", 3);
	CFStringRef shortName = CFSTR("hvcC");
	CFDictionaryRef shortAtoms = CFDictionaryCreate(NULL, (const void **)&shortName, (const void **)&shortRecord, 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	CFDictionaryRef shortExtensions = CFDictionaryCreate(NULL, (const void **)&atomsKey, (const void **)&shortAtoms, 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreate(NULL, kCMVideoCodecType_HEVC, 64, 64, shortExtensions, &desc) == noErr);
	const uint8_t *set = hevcSps;
	size_t length = 1, count = 1;
	int header = 1;
	EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(desc, 0, &set, &length, &count, &header) == missing);
	EXPECT(set == NULL && length == 0 && count == 0 && header == 0);
	if (desc != NULL)
		CFRelease(desc);
	CFRelease(shortExtensions);
	CFRelease(shortAtoms);
	CFRelease(shortRecord);

	// a caller's hvcC atom is replaced; atoms that are no dictionary are refused
	CFDataRef junk = CFDataCreate(NULL, (const uint8_t *)"abc", 3);
	CFStringRef junkName = CFSTR("hvcC");
	CFTypeRef wrong[] = { CFDictionaryCreate(NULL, (const void **)&junkName, (const void **)&junk, 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks), CFSTR("text") };
	for (int i = 0; i < 2; i++) {
		CFDictionaryRef own = CFDictionaryCreate(NULL, (const void **)&atomsKey, (const void **)&wrong[i], 1,
			&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
		desc = NULL;
		EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 3, sets, sizes, 4, own, &desc)
			== (i == 0 ? noErr : unparsable));
		if (desc != NULL) {
			EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(desc, 2, NULL, NULL, NULL, NULL) == noErr);
			CFRelease(desc);
		}
		CFRelease(own);
	}
	CFRelease(wrong[0]);
	CFRelease(junk);
#endif
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	testH264();
	testHEVC();
	testHEVCExtensions();
	testGeometry();
	testArguments();
	if (failures == 0)
		printf("PASS\n");
	return failures;
}
