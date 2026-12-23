// What VTCreateCGImageFromCVPixelBuffer answers for a buffer with an attached colour space, and what happens to the outputs on an error.
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreMedia/CoreMedia.h>
#include <CoreVideo/CoreVideo.h>
#include <VideoToolbox/VideoToolbox.h>
#include <stdio.h>

static void attached(const char *name, OSType format, CGColorSpaceRef space, int straight)
{
	CVPixelBufferRef buffer = NULL;
	CVReturn made = CVPixelBufferCreate(NULL, 4, 2, format, NULL, &buffer);
	if (made != kCVReturnSuccess) {
		printf("C2: %s: CVPixelBufferCreate = %d\n", name, made);
		return;
	}
	if (space != NULL)
		CVBufferSetAttachment(buffer, kCVImageBufferCGColorSpaceKey, space, kCVAttachmentMode_ShouldPropagate);
	if (straight)
		CVBufferSetAttachment(buffer, kCVImageBufferAlphaChannelModeKey, kCVImageBufferAlphaChannelMode_StraightAlpha,
			kCVAttachmentMode_ShouldPropagate);
	CGImageRef const before = (CGImageRef)(uintptr_t)0x10;
	CGImageRef image = before;
	OSStatus status = VTCreateCGImageFromCVPixelBuffer(buffer, NULL, &image);
	printf("C2: %s: status = %d, output %s\n", name, (int)status, image == before ? "untouched" : image == NULL ? "NULL" : "image");
	if (status == noErr && image != before && image != NULL) {
		CGColorSpaceRef got = CGImageGetColorSpace(image);
		printf("C2: %s: bitmap info = 0x%x, components = %d\n", name, (unsigned)CGImageGetBitmapInfo(image),
			got ? (int)CGColorSpaceGetNumberOfComponents(got) : -1);
		CGImageRelease(image);
	}
	CVPixelBufferRelease(buffer);
}

static void encoder(const char *name, CMVideoCodecType codec)
{
	CFStringRef const idBefore = (CFStringRef)(uintptr_t)0x10;
	CFDictionaryRef const listBefore = (CFDictionaryRef)(uintptr_t)0x10;
	CFStringRef encoderID = idBefore;
	CFDictionaryRef list = listBefore;
	OSStatus status = VTCopySupportedPropertyDictionaryForEncoder(1280, 720, codec, NULL, &encoderID, &list);
	printf("C2: %s: status = %d, id %s, properties %s\n", name, (int)status,
		encoderID == idBefore ? "untouched" : encoderID == NULL ? "NULL" : "set",
		list == listBefore ? "untouched" : list == NULL ? "NULL" : "set");
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	CGColorSpaceRef srgb = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
	CGColorSpaceRef gray = CGColorSpaceCreateDeviceGray();
	CGColorSpaceRef cmyk = CGColorSpaceCreateDeviceCMYK();
	attached("BGRA, no space", kCVPixelFormatType_32BGRA, NULL, 0);
	attached("BGRA, sRGB", kCVPixelFormatType_32BGRA, srgb, 0);
	attached("BGRA, sRGB, straight", kCVPixelFormatType_32BGRA, srgb, 1);
	attached("BGRA, gray", kCVPixelFormatType_32BGRA, gray, 0);
	attached("BGRA, gray, straight", kCVPixelFormatType_32BGRA, gray, 1);
	attached("BGRA, CMYK", kCVPixelFormatType_32BGRA, cmyk, 0);
	attached("24RGB, no space", kCVPixelFormatType_24RGB, NULL, 0);
	attached("8 gray, no space", kCVPixelFormatType_OneComponent8, NULL, 0);
	encoder("encoder H.264", kCMVideoCodecType_H264);
	encoder("encoder unknown codec", 'zzzz');
	CGColorSpaceRelease(srgb);
	CGColorSpaceRelease(gray);
	CGColorSpaceRelease(cmyk);
	return 0;
}
