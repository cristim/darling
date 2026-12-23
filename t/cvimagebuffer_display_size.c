// CFLAGS: -framework CoreVideo -framework CoreFoundation -DDARLING=1
//
// CVImageBufferGetDisplaySize: the size in square pixels, 640 x 480 for an NTSC DV frame. The
// DARLING part states Darling's own choices for what Apple's page leaves open.
#include <CoreVideo/CoreVideo.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define EXPECT(c) do { if (!(c)) { printf("FAIL: %s (line %d)\n", #c, __LINE__); failures++; } } while (0)

// Attaches a dictionary of `count` of the numbers.
static void attach(CVPixelBufferRef buffer, CFStringRef key, const CFStringRef* keys, const int* values, int count)
{
	CFMutableDictionaryRef dictionary = CFDictionaryCreateMutable(NULL, 0,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	for (int i = 0; i < count; i++)
	{
		CFNumberRef number = CFNumberCreate(NULL, kCFNumberIntType, &values[i]);
		CFDictionarySetValue(dictionary, keys[i], number);
		CFRelease(number);
	}
	CVBufferSetAttachment(buffer, key, dictionary, kCVAttachmentMode_ShouldPropagate);
	CFRelease(dictionary);
}

static int sizeIs(CGSize size, double width, double height)
{
	return size.width == width && size.height == height;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	CVPixelBufferRef buffer = NULL;
	EXPECT(CVPixelBufferCreate(NULL, 720, 480, kCVPixelFormatType_32BGRA, NULL, &buffer) == kCVReturnSuccess);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 720, 480));
	EXPECT(sizeIs(CVImageBufferGetDisplaySize((CVImageBufferRef) CFSTR("not a buffer")), 0, 0));

	CFStringRef apertureKeys[4] = { kCVImageBufferCleanApertureWidthKey, kCVImageBufferCleanApertureHeightKey,
		kCVImageBufferCleanApertureHorizontalOffsetKey, kCVImageBufferCleanApertureVerticalOffsetKey };
	const int aperture[4] = { 704, 480, 0, 0 };
	CFStringRef aspectKeys[2] = { kCVImageBufferPixelAspectRatioHorizontalSpacingKey,
		kCVImageBufferPixelAspectRatioVerticalSpacingKey };
	const int ntsc[2] = { 10, 11 };
	attach(buffer, kCVImageBufferCleanApertureKey, apertureKeys, aperture, 4);
	attach(buffer, kCVImageBufferPixelAspectRatioKey, aspectKeys, ntsc, 2);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 640, 480));

#ifdef DARLING
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(NULL), 0, 0));

	// An aspect ratio that is incomplete, zero, negative or not a dictionary is ignored.
	const int zero[2] = { 10, 0 }, negative[2] = { -10, 11 };
	attach(buffer, kCVImageBufferPixelAspectRatioKey, aspectKeys, ntsc, 1);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 704, 480));
	attach(buffer, kCVImageBufferPixelAspectRatioKey, aspectKeys, zero, 2);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 704, 480));
	attach(buffer, kCVImageBufferPixelAspectRatioKey, aspectKeys, negative, 2);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 704, 480));
	CVBufferSetAttachment(buffer, kCVImageBufferPixelAspectRatioKey, CFSTR("10:11"), kCVAttachmentMode_ShouldPropagate);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 704, 480));

	// An empty clean aperture leaves the encoded size.
	const int empty[4] = { 0, 480, 0, 0 };
	attach(buffer, kCVImageBufferCleanApertureKey, apertureKeys, empty, 4);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 720, 480));

	// The display dimensions come first, unless incomplete or not positive.
	CFStringRef displayKeys[2] = { kCVImageBufferDisplayWidthKey, kCVImageBufferDisplayHeightKey };
	const int display[2] = { 320, 200 }, noHeight[2] = { 320, 0 };
	attach(buffer, kCVImageBufferDisplayDimensionsKey, displayKeys, display, 2);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 320, 200));
	attach(buffer, kCVImageBufferDisplayDimensionsKey, displayKeys, display, 1);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 720, 480));
	attach(buffer, kCVImageBufferDisplayDimensionsKey, displayKeys, noHeight, 2);
	EXPECT(sizeIs(CVImageBufferGetDisplaySize(buffer), 720, 480));
#endif

	CVPixelBufferRelease(buffer);
	printf(failures ? "FAILED\n" : "PASS\n");
	return failures != 0;
}
