// clang -o probe-V probe-V-imagebuffer.c -framework CoreVideo -framework CoreFoundation && ./probe-V
// What CVImageBufferGetDisplaySize answers for the cases Apple's page does not describe.
#include <CoreVideo/CoreVideo.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
#include <unistd.h>

static CFDictionaryRef dict(const CFStringRef* keys, const double* values, int count)
{
	CFMutableDictionaryRef d = CFDictionaryCreateMutable(NULL, 0,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	for (int i = 0; i < count; i++)
		CFDictionarySetValue(d, keys[i], CFNumberCreate(NULL, kCFNumberDoubleType, &values[i]));
	return d;
}

// A 720 x 480 buffer with the given attachments; a count of 0 attaches nothing.
static void run(const char* name, double cw, double ch, int cn, double ah, double av, int an,
	double dw, double dh, int dn)
{
	CVPixelBufferRef b = NULL;
	CVPixelBufferCreate(NULL, 720, 480, kCVPixelFormatType_32BGRA, NULL, &b);
	CFStringRef ck[4] = { kCVImageBufferCleanApertureWidthKey, kCVImageBufferCleanApertureHeightKey,
		kCVImageBufferCleanApertureHorizontalOffsetKey, kCVImageBufferCleanApertureVerticalOffsetKey };
	CFStringRef ak[2] = { kCVImageBufferPixelAspectRatioHorizontalSpacingKey,
		kCVImageBufferPixelAspectRatioVerticalSpacingKey };
	CFStringRef dk[2] = { kCVImageBufferDisplayWidthKey, kCVImageBufferDisplayHeightKey };
	double c[4] = { cw, ch, 0, 0 }, a[2] = { ah, av }, d[2] = { dw, dh };
	if (cn)
		CVBufferSetAttachment(b, kCVImageBufferCleanApertureKey, dict(ck, c, cn), kCVAttachmentMode_ShouldPropagate);
	if (an)
		CVBufferSetAttachment(b, kCVImageBufferPixelAspectRatioKey, dict(ak, a, an), kCVAttachmentMode_ShouldPropagate);
	if (dn)
		CVBufferSetAttachment(b, kCVImageBufferDisplayDimensionsKey, dict(dk, d, dn), kCVAttachmentMode_ShouldPropagate);
	CGSize s = CVImageBufferGetDisplaySize(b);
	printf("V: %s: %.10g x %.10g\n", name, s.width, s.height);
	CVPixelBufferRelease(b);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(50);
	CGSize s = CVImageBufferGetDisplaySize(NULL);
	printf("V: NULL: %g x %g\n", s.width, s.height);
	run("plain", 0, 0, 0, 0, 0, 0, 0, 0, 0);
	run("clean 704x480", 704, 480, 4, 0, 0, 0, 0, 0, 0);
	run("aspect 10:11", 0, 0, 0, 10, 11, 2, 0, 0, 0);
	run("aspect 40:33", 0, 0, 0, 40, 33, 2, 0, 0, 0);
	run("aspect 11:10", 0, 0, 0, 11, 10, 2, 0, 0, 0);
	run("clean+aspect", 704, 480, 4, 10, 11, 2, 0, 0, 0);
	run("fractional clean", 703.5, 479.5, 4, 0, 0, 0, 0, 0, 0);
	run("display", 0, 0, 0, 0, 0, 0, 320, 200, 2);
	run("display+clean+aspect", 704, 480, 4, 10, 11, 2, 320, 200, 2);
	run("display width only", 0, 0, 0, 10, 11, 2, 320, 200, 1);
	run("display zero height", 0, 0, 0, 0, 0, 0, 320, 0, 2);
	run("display negative", 0, 0, 0, 0, 0, 0, -320, 200, 2);
	run("aspect width only", 0, 0, 0, 10, 11, 1, 0, 0, 0);
	run("aspect zero", 0, 0, 0, 10, 0, 2, 0, 0, 0);
	run("aspect negative", 0, 0, 0, -10, 11, 2, 0, 0, 0);
	run("clean zero width", 0, 480, 4, 0, 0, 0, 0, 0, 0);
	run("clean negative", -704, 480, 4, 0, 0, 0, 0, 0, 0);
	run("clean width only", 704, 480, 1, 10, 11, 2, 0, 0, 0);
	return 0;
}
