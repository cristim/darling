// CFLAGS: -framework CoreVideo -framework CoreFoundation -DDARLING=1
//
// CVPixelBufferGetExtendedPixels: a buffer created without extended pixel attributes has none, whatever
// its row alignment. The DARLING part states what Darling answers where it does not do what was asked.
#include <CoreVideo/CoreVideo.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define EXPECT(c) do { if (!(c)) { printf("FAIL: %s (line %d)\n", #c, __LINE__); failures++; } } while (0)

static CVPixelBufferRef create(OSType format, CFDictionaryRef attributes)
{
	CVPixelBufferRef buffer = NULL;
	EXPECT(CVPixelBufferCreate(NULL, 64, 48, format, attributes, &buffer) == kCVReturnSuccess);
	return buffer;
}

static void expectNone(CVPixelBufferRef buffer)
{
	size_t left = 99, right = 99, top = 99, bottom = 99;
	CVPixelBufferGetExtendedPixels(buffer, &left, &right, &top, &bottom);
	EXPECT(left == 0 && right == 0 && top == 0 && bottom == 0);
	// Every output is optional.
	right = 99;
	CVPixelBufferGetExtendedPixels(buffer, NULL, &right, NULL, NULL);
	EXPECT(right == 0);
	CVPixelBufferGetExtendedPixels(buffer, NULL, NULL, NULL, NULL);
}

static CFDictionaryRef dictionary(CFStringRef key, CFTypeRef value, CFStringRef key2, CFTypeRef value2)
{
	const void* keys[2] = { key, key2 };
	const void* values[2] = { value, value2 };
	return CFDictionaryCreate(NULL, keys, values, key2 ? 2 : 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	CFDictionaryRef empty = CFDictionaryCreate(NULL, NULL, NULL, 0,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	CFDictionaryRef surface = dictionary(kCVPixelBufferIOSurfacePropertiesKey, empty, NULL, NULL);
	const OSType formats[2] = { kCVPixelFormatType_32BGRA, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange };
	for (int i = 0; i < 4; i++)
	{
		CVPixelBufferRef buffer = create(formats[i % 2], i < 2 ? NULL : surface);
		expectNone(buffer);
		CVPixelBufferRelease(buffer);
	}

#ifdef DARLING
	// The extended pixel attributes are not acted on, so none are reported.
	int eight = 8;
	CFNumberRef number = CFNumberCreate(NULL, kCFNumberIntType, &eight);
	CFDictionaryRef extended = dictionary(kCVPixelBufferExtendedPixelsRightKey, number,
		kCVPixelBufferExtendedPixelsBottomKey, number);
	CVPixelBufferRef buffer = create(kCVPixelFormatType_32BGRA, extended);
	expectNone(buffer);
	CVPixelBufferRelease(buffer);
	expectNone(NULL);
	CFRelease(extended);
	CFRelease(number);
#endif

	CFRelease(surface);
	CFRelease(empty);
	printf(failures ? "FAILED\n" : "PASS\n");
	return failures != 0;
}
