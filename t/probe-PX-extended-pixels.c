// clang -o probe-PX probe-PX-extended-pixels.c -framework CoreVideo -framework CoreFoundation && ./probe-PX
// Which extended pixels and row lengths macOS gives, one difference at a time. Printf only.
#include <CoreVideo/CoreVideo.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
#include <unistd.h>

static void run(const char* name, size_t width, size_t height, OSType format, int surface, int extra)
{
	CFMutableDictionaryRef attributes = CFDictionaryCreateMutable(NULL, 0,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	if (surface)
		CFDictionarySetValue(attributes, kCVPixelBufferIOSurfacePropertiesKey, CFDictionaryCreate(NULL, NULL, NULL, 0,
			&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks));
	if (extra)
	{
		CFNumberRef number = CFNumberCreate(NULL, kCFNumberIntType, &extra);
		CFDictionarySetValue(attributes, kCVPixelBufferExtendedPixelsRightKey, number);
		CFDictionarySetValue(attributes, kCVPixelBufferExtendedPixelsBottomKey, number);
	}
	CVPixelBufferRef buffer = NULL;
	CVReturn result = CVPixelBufferCreate(NULL, width, height, format, attributes, &buffer);
	if (result != kCVReturnSuccess)
	{
		printf("PX: %s: create %d\n", name, result);
		return;
	}
	size_t left = 999, right = 999, top = 999, bottom = 999;
	CVPixelBufferGetExtendedPixels(buffer, &left, &right, &top, &bottom);
	printf("PX: %s: extended %zu %zu %zu %zu, bytes per row %zu, data size %zu\n", name, left, right, top, bottom,
		CVPixelBufferIsPlanar(buffer) ? CVPixelBufferGetBytesPerRowOfPlane(buffer, 0) : CVPixelBufferGetBytesPerRow(buffer),
		CVPixelBufferGetDataSize(buffer));
	CVPixelBufferRelease(buffer);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);
	const OSType v = kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange;
	for (int surface = 0; surface < 2; surface++)
	{
		printf("PX: IOSurface %d\n", surface);
		run("BGRA 64x48", 64, 48, kCVPixelFormatType_32BGRA, surface, 0);
		run("BGRA 63x47", 63, 47, kCVPixelFormatType_32BGRA, surface, 0);
		run("420v 64x48", 64, 48, v, surface, 0);
		run("420v 1920x1080", 1920, 1080, v, surface, 0);
		run("BGRA 64x48 right+bottom 8", 64, 48, kCVPixelFormatType_32BGRA, surface, 8);
		run("420v 1920x1080 right+bottom 8", 1920, 1080, v, surface, 8);
	}
	return 0;
}
