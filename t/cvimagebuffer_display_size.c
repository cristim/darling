// CFLAGS: -framework CoreVideo -framework CoreFoundation -DDARLING=1
//
// CVImageBufferGetDisplaySize: the size in square pixels, 640 x 480 for an NTSC DV frame. The rows
// outside DARLING are what macOS 26.7.3 answered
// (https://github.com/cristim/darling/actions/runs/51327658278); the DARLING part states Darling's
// own choices for what was not measured.
#include <CoreVideo/CoreVideo.h>
#include <CoreFoundation/CoreFoundation.h>
#include <math.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
static CVPixelBufferRef buffer;

// Attaches a dictionary of the first `count` numbers; a count of 0 attaches nothing.
static void attach(CFStringRef key, const CFStringRef* keys, const double* values, int count)
{
	if (count == 0)
		return;
	CFMutableDictionaryRef dictionary = CFDictionaryCreateMutable(NULL, 0,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	for (int i = 0; i < count; i++)
	{
		CFNumberRef number = CFNumberCreate(NULL, kCFNumberDoubleType, &values[i]);
		CFDictionarySetValue(dictionary, keys[i], number);
		CFRelease(number);
	}
	CVBufferSetAttachment(buffer, key, dictionary, kCVAttachmentMode_ShouldPropagate);
	CFRelease(dictionary);
}

// The display size with a clean aperture of cw x ch, a pixel aspect ratio of ah:av and display
// dimensions of dw x dh, each of which has as many of its numbers as the count after it says.
static CGSize sized(double cw, double ch, int cn, double ah, double av, int an, double dw, double dh, int dn)
{
	CFStringRef apertureKeys[4] = { kCVImageBufferCleanApertureWidthKey, kCVImageBufferCleanApertureHeightKey,
		kCVImageBufferCleanApertureHorizontalOffsetKey, kCVImageBufferCleanApertureVerticalOffsetKey };
	CFStringRef aspectKeys[2] = { kCVImageBufferPixelAspectRatioHorizontalSpacingKey,
		kCVImageBufferPixelAspectRatioVerticalSpacingKey };
	CFStringRef displayKeys[2] = { kCVImageBufferDisplayWidthKey, kCVImageBufferDisplayHeightKey };
	const double aperture[4] = { cw, ch, 0, 0 }, aspect[2] = { ah, av }, display[2] = { dw, dh };

	CVBufferRemoveAllAttachments(buffer);
	attach(kCVImageBufferCleanApertureKey, apertureKeys, aperture, cn);
	attach(kCVImageBufferPixelAspectRatioKey, aspectKeys, aspect, an);
	attach(kCVImageBufferDisplayDimensionsKey, displayKeys, display, dn);
	return CVImageBufferGetDisplaySize(buffer);
}

static void expectSize(int line, CGSize size, double width, double height)
{
	if (fabs(size.width - width) < 1e-6 && fabs(size.height - height) < 1e-6)
		return;
	printf("FAIL: line %d: %g x %g, not %g x %g\n", line, size.width, size.height, width, height);
	failures++;
}
#define EXPECT_SIZE(size, width, height) expectSize(__LINE__, size, width, height)

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	if (CVPixelBufferCreate(NULL, 720, 480, kCVPixelFormatType_32BGRA, NULL, &buffer) != kCVReturnSuccess)
	{
		printf("FAIL: no buffer\n");
		return 1;
	}
	EXPECT_SIZE(CVImageBufferGetDisplaySize(NULL), 0, 0);
	EXPECT_SIZE(CVImageBufferGetDisplaySize((CVImageBufferRef) CFSTR("not a buffer")), 0, 0);
	EXPECT_SIZE(CVImageBufferGetDisplaySize(buffer), 720, 480);

	EXPECT_SIZE(sized(704, 480, 4, 0, 0, 0, 0, 0, 0), 704, 480);
	EXPECT_SIZE(sized(0, 0, 0, 10, 11, 2, 0, 0, 0), 7200.0 / 11, 480);
	EXPECT_SIZE(sized(0, 0, 0, 40, 33, 2, 0, 0, 0), 9600.0 / 11, 480);
	EXPECT_SIZE(sized(0, 0, 0, 11, 10, 2, 0, 0, 0), 792, 480);
	EXPECT_SIZE(sized(704, 480, 4, 10, 11, 2, 0, 0, 0), 640, 480);
	EXPECT_SIZE(sized(703.5, 479.5, 4, 0, 0, 0, 0, 0, 0), 703.5, 479.5);

	// Display dimensions come first, whatever they hold.
	EXPECT_SIZE(sized(0, 0, 0, 0, 0, 0, 320, 200, 2), 320, 200);
	EXPECT_SIZE(sized(704, 480, 4, 10, 11, 2, 320, 200, 2), 320, 200);
	EXPECT_SIZE(sized(0, 0, 0, 10, 11, 2, 320, 200, 1), 0, 0);
	EXPECT_SIZE(sized(0, 0, 0, 0, 0, 0, 320, 0, 2), 320, 0);
	EXPECT_SIZE(sized(0, 0, 0, 0, 0, 0, -320, 200, 2), -320, 200);

	// An incomplete, zero or negative aspect ratio is ignored.
	EXPECT_SIZE(sized(0, 0, 0, 10, 11, 1, 0, 0, 0), 720, 480);
	EXPECT_SIZE(sized(0, 0, 0, 10, 0, 2, 0, 0, 0), 720, 480);
	EXPECT_SIZE(sized(0, 0, 0, -10, 11, 2, 0, 0, 0), 720, 480);

	// An empty or negative clean aperture is used; an incomplete one is ignored.
	EXPECT_SIZE(sized(0, 480, 4, 0, 0, 0, 0, 0, 0), 0, 480);
	EXPECT_SIZE(sized(-704, 480, 4, 0, 0, 0, 0, 0, 0), -704, 480);
	EXPECT_SIZE(sized(704, 480, 1, 10, 11, 2, 0, 0, 0), 7200.0 / 11, 480);

#ifdef DARLING
	// Attachments that are not dictionaries are ignored.
	CVBufferRemoveAllAttachments(buffer);
	CVBufferSetAttachment(buffer, kCVImageBufferPixelAspectRatioKey, CFSTR("10:11"), kCVAttachmentMode_ShouldPropagate);
	CVBufferSetAttachment(buffer, kCVImageBufferDisplayDimensionsKey, CFSTR("320x200"), kCVAttachmentMode_ShouldPropagate);
	EXPECT_SIZE(CVImageBufferGetDisplaySize(buffer), 720, 480);
#endif

	CVPixelBufferRelease(buffer);
	printf(failures ? "FAILED\n" : "PASS\n");
	return failures != 0;
}
