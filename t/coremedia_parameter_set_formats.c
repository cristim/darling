// CFLAGS: -framework CoreFoundation -framework CoreMedia -DDARLING=1
// Video format descriptions made from parameter sets. Without -DDARLING only what Apple documents
// is checked; choices the documentation leaves open are under #ifdef DARLING.
// The parameter sets below were written out field by field from the syntax of ITU-T H.264 7.3.2,
// with emulation prevention bytes where the syntax needs them.

#include <CoreMedia/CoreMedia.h>
#include <stdio.h>
#include <string.h>

static int failures;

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
#ifdef DARLING
	CGRect bottom = CMVideoFormatDescriptionGetCleanAperture(desc, false);
	EXPECT(top.origin.x == 250 && top.origin.y == 16);
	EXPECT(bottom.origin.x == 250 && bottom.origin.y == 24);
#endif
	CFRelease(desc);
}

#ifdef DARLING
static int intValue(CFDictionaryRef dictionary, CFStringRef key)
{
	int value = -1;
	CFNumberRef number = CFDictionaryGetValue(dictionary, key);
	if (number != NULL)
		CFNumberGetValue(number, kCFNumberIntType, &value);
	return value;
}
#endif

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
#ifdef DARLING
		CFDictionaryRef ratio = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_PixelAspectRatio);
		EXPECT(ratio != NULL && intValue(ratio, kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing) == 4
			&& intValue(ratio, kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing) == 3);
		CFTypeRef primaries = CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_ColorPrimaries);
		EXPECT(primaries != NULL && CFEqual(primaries, kCMFormatDescriptionColorPrimaries_ITU_R_709_2));
		EXPECT(CMFormatDescriptionGetExtension(desc, kCMFormatDescriptionExtension_FullRangeVideo)
			== kCFBooleanFalse);
#endif
		CFRelease(desc);
	}

	desc = NULL;
	EXPECT(h264(sps422, sizeof(sps422), pps, sizeof(pps), 1, &desc) == noErr);
	if (desc != NULL) {
		CMVideoDimensions size = CMVideoFormatDescriptionGetDimensions(desc);
		EXPECT(size.width == 634 && size.height == 473);
		CFRelease(desc);
	}

	desc = NULL;
	EXPECT(h264(sps720, sizeof(sps720), sps720, sizeof(sps720), 4, &desc) != noErr); // no PPS
	EXPECT(h264(pps, sizeof(pps), pps, sizeof(pps), 4, &desc) != noErr); // no SPS
	EXPECT(h264(sps720, sizeof(sps720), pps, sizeof(pps), 3, &desc) != noErr);
	const uint8_t slice[] = { 0x65, 0x88, 0x80 };
	EXPECT(h264(sps720, sizeof(sps720), slice, sizeof(slice), 4, &desc) != noErr);
	EXPECT(CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 1, sets, sizes, 4, &desc) != noErr);
#ifdef DARLING
	EXPECT(h264(sps720, 5, pps, sizeof(pps), 4, &desc) != noErr); // cut short
	EXPECT(h264(spsNothingLeft, sizeof(spsNothingLeft), pps, sizeof(pps), 4, &desc) != noErr);
	EXPECT(desc == NULL);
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
	EXPECT(h264(sps720, sizeof(sps720), spsExtension, sizeof(spsExtension), 4, &desc)
		== kCMFormatDescriptionError_InvalidParameter);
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
#ifdef DARLING
		CFTypeRef kept = CMFormatDescriptionGetExtension(desc, CFSTR("com.example.extension"));
		EXPECT(kept != NULL && CFEqual(kept, CFSTR("kept")));
		EXPECT(length == sizeof(hevcVps) && set != NULL && memcmp(set, hevcVps, length) == 0);
		EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(desc, 1, &set, &length, NULL, NULL) == noErr);
		EXPECT(length == sizeof(hevcSps) && set != NULL && memcmp(set, hevcSps, length) == 0);
		EXPECT(CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(desc, 3, &set, &length, NULL, NULL) != noErr);
		// an avcC getter finds no record here
		EXPECT(CMVideoFormatDescriptionGetH264ParameterSetAtIndex(desc, 0, &set, &length, NULL, NULL) != noErr);
#endif
		CFRelease(desc);
	}
	desc = NULL;
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 2, sets + 1, sizes + 1, 4, NULL, &desc)
		!= noErr); // no SPS
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 3, sets, sizes, 0, NULL, &desc) != noErr);
#ifdef DARLING
	const uint8_t *mixed[] = { hevcSps, pps };
	const size_t mixedSizes[] = { sizeof(hevcSps), sizeof(pps) };
	EXPECT(CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 2, mixed, mixedSizes, 4, NULL, &desc) != noErr);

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
#endif
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	testH264();
	testHEVC();
	testGeometry();
	if (failures == 0)
		printf("PASS\n");
	return failures;
}
