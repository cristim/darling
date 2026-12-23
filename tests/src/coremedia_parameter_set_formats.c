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

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	testH264();
	if (failures == 0)
		printf("PASS\n");
	return failures;
}
