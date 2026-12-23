// CFLAGS: -framework CoreMedia -framework CoreVideo -framework CoreFoundation
// Second run: two SPS with different ids, an HEVC VUI, the geometry calls and NULL arguments.
#include <CoreMedia/CoreMedia.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static const uint8_t spsFirst[] = { 0x67, 0x42, 0x00, 0x1f, 0xda, 0x01, 0x40, 0x16, 0xe4 };
static const uint8_t spsSecond[] = { 0x67, 0x42, 0x00, 0x1f, 0x56, 0x80, 0xa0, 0x3d, 0x90 };
static const uint8_t ppsFirst[] = { 0x68, 0xce, 0x3c, 0x80 };
static const uint8_t ppsSecond[] = { 0x68, 0x48, 0xe3, 0xc8 };
// Main profile 1920x1080; the VUI says full range and BT.709 primaries, transfer and matrix
static const uint8_t hevcVps[] = { 0x40, 0x01, 0x0c, 0x01, 0xff, 0xff, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00, 0x03, 0x00, 0x5d, 0x97, 0x02, 0x40 };
static const uint8_t hevcSpsVui[] = { 0x42, 0x01, 0x01, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00, 0x03, 0x00, 0x5d, 0xa0, 0x03, 0xc0, 0x80, 0x11, 0x07, 0xcb, 0x96, 0x5e, 0x49, 0x30, 0x89, 0xb8, 0x08, 0x08, 0x08, 0x04 };
static const uint8_t hevcSpsMain10[] = { 0x42, 0x01, 0x01, 0x02, 0x20, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00, 0x03, 0x00, 0x5d, 0xa0, 0x03, 0xc0, 0x80, 0x11, 0x07, 0xca, 0xd9, 0x65, 0xe4, 0x93, 0x08, 0x20 };
static const uint8_t hevcPps[] = { 0x44, 0x01, 0xc0, 0x71, 0x80, 0x12 };

#define SENTINEL ((CMFormatDescriptionRef)(uintptr_t)0x1)

static void show(const char *what, CFTypeRef object)
{
	static char text[8192];
	CFStringRef description = object ? CFCopyDescription(object) : NULL;
	if (description == NULL || !CFStringGetCString(description, text, sizeof(text), kCFStringEncodingUTF8))
		snprintf(text, sizeof(text), "%s", object ? "(too long)" : "NULL");
	printf("P: %s = %s\n", what, text);
	if (description)
		CFRelease(description);
}

static void geometry(const char *what, CMFormatDescriptionRef d)
{
	CMVideoDimensions n = CMVideoFormatDescriptionGetDimensions(d);
	CGRect top = CMVideoFormatDescriptionGetCleanAperture(d, true), bottom = CMVideoFormatDescriptionGetCleanAperture(d, false);
	printf("P: %s: dimensions %dx%d, aperture top %g,%g %gx%g, bottom %g,%g\n", what, n.width, n.height,
		top.origin.x, top.origin.y, top.size.width, top.size.height, bottom.origin.x, bottom.origin.y);
	for (int i = 0; i < 4; i++) {
		CGSize s = CMVideoFormatDescriptionGetPresentationDimensions(d, i & 1, i >> 1);
		printf("P: %s: presentation(par %d, aperture %d) = %gx%g\n", what, i & 1, i >> 1, s.width, s.height);
	}
}

static void sets(const char *what, CMFormatDescriptionRef d, int hevc)
{
	for (size_t i = 0; i < 6; i++) {
		const uint8_t *p = (const uint8_t *)1; size_t size = 99, count = 99; int header = 99;
		OSStatus st = hevc ? CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(d, i, &p, &size, &count, &header)
			: CMVideoFormatDescriptionGetH264ParameterSetAtIndex(d, i, &p, &size, &count, &header);
		printf("P: %s: set %zu = %d, pointer %s, size %zu, count %zu, header %d, first byte %d\n", what, i, (int)st,
			p == (const uint8_t *)1 ? "untouched" : p ? "set" : "NULL", size, count, header,
			st == 0 && p && p != (const uint8_t *)1 ? p[0] : -1);
		if (st != 0)
			break;
	}
}

static void made(const char *what, OSStatus st, CMFormatDescriptionRef d, int hevc)
{
	printf("P: %s = %d, out %s\n", what, (int)st, d == SENTINEL ? "untouched" : d ? "set" : "NULL");
	if (st != 0 || d == NULL || d == SENTINEL)
		return;
	show(what, CMFormatDescriptionGetExtensions(d));
	geometry(what, d);
	sets(what, d, hevc);
	CFRelease(d);
}

typedef struct { const uint8_t *p; size_t n; } Set;
#define S(a) { a, sizeof(a) }

static void create(const char *what, int hevc, int nalLength, CFDictionaryRef extensions, size_t count, const Set *list)
{
	const uint8_t *pointers[64]; size_t sizes[64];
	for (size_t i = 0; i < count; i++) {
		pointers[i] = list[i].p;
		sizes[i] = list[i].n;
	}
	CMFormatDescriptionRef d = SENTINEL;
	OSStatus st = hevc ? CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, count, pointers, sizes, nalLength, extensions, &d)
		: CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, count, pointers, sizes, nalLength, &d);
	made(what, st, d, hevc);
}

#define TRY(what, hevc, length, ext, ...) do { Set l_[] = { __VA_ARGS__ }; create(what, hevc, length, ext, sizeof(l_) / sizeof(l_[0]), l_); } while (0)

static sigjmp_buf env;
static void fault(int s) { siglongjmp(env, s); }
#define SAFE(what, expr) do { int s_ = sigsetjmp(env, 1); if (s_ == 0) printf("P: %s = %ld\n", what, (long)(expr)); else printf("P: %s = signal %d\n", what, s_); } while (0)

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

/* a description with the given clean aperture and pixel aspect, either of which may be NULL */
static CMFormatDescriptionRef shaped(const int *aperture, const int *ratio)
{
	const CFStringRef apertureKeys[] = { kCMFormatDescriptionKey_CleanApertureWidth, kCMFormatDescriptionKey_CleanApertureHeight,
		kCMFormatDescriptionKey_CleanApertureHorizontalOffset, kCMFormatDescriptionKey_CleanApertureVerticalOffset };
	const CFStringRef ratioKeys[] = { kCMFormatDescriptionKey_PixelAspectRatioHorizontalSpacing,
		kCMFormatDescriptionKey_PixelAspectRatioVerticalSpacing };
	CFMutableDictionaryRef extensions = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks,
		&kCFTypeDictionaryValueCallBacks);
	if (aperture)
		CFDictionarySetValue(extensions, kCMFormatDescriptionExtension_CleanAperture, numbers(apertureKeys, aperture, 4));
	if (ratio)
		CFDictionarySetValue(extensions, kCMFormatDescriptionExtension_PixelAspectRatio, numbers(ratioKeys, ratio, 2));
	CMFormatDescriptionRef d = NULL;
	printf("P: create 1920x1080 = %d\n", (int)CMVideoFormatDescriptionCreate(NULL, kCMVideoCodecType_H264, 1920, 1080, extensions, &d));
	return d;
}

int main(void)
{
	static char alternate[65536];
	alarm(50);
	setvbuf(stdout, NULL, _IONBF, 0);

	TRY("SPS 0, SPS 1, PPS 0, PPS 1", 0, 4, NULL, S(spsFirst), S(spsSecond), S(ppsFirst), S(ppsSecond));
	TRY("SPS 0, SPS 1, PPS 1, PPS 0", 0, 4, NULL, S(spsFirst), S(spsSecond), S(ppsSecond), S(ppsFirst));
	TRY("PPS 0, PPS 1, SPS 0, SPS 1", 0, 4, NULL, S(ppsFirst), S(ppsSecond), S(spsFirst), S(spsSecond));
	TRY("SPS 1, SPS 0, PPS 0, PPS 1", 0, 4, NULL, S(spsSecond), S(spsFirst), S(ppsFirst), S(ppsSecond));
	TRY("HEVC with a VUI: full range, BT.709", 1, 4, NULL, S(hevcVps), S(hevcSpsVui), S(hevcPps));
	TRY("HEVC Main 10", 1, 4, NULL, S(hevcVps), S(hevcSpsMain10), S(hevcPps));
	int twelve = 12;
	CFStringRef depthKey = kCMFormatDescriptionExtension_BitsPerComponent;
	CFNumberRef depth = CFNumberCreate(NULL, kCFNumberIntType, &twelve);
	CFDictionaryRef own = CFDictionaryCreate(NULL, (const void **)&depthKey, (const void **)&depth, 1,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	TRY("HEVC Main 10, caller says BitsPerComponent 12", 1, 4, own, S(hevcVps), S(hevcSpsMain10), S(hevcPps));

	const int aperture[] = { 1440, 1040, 10, -4 }, ratio[] = { 4, 3 };
	geometry("aperture 1440x1040 at 10,-4", shaped(aperture, NULL));
	geometry("pixel aspect 4:3", shaped(NULL, ratio));
	geometry("aperture and pixel aspect", shaped(aperture, ratio));

	/* risky from here on */
	stack_t stack = { .ss_sp = alternate, .ss_size = sizeof(alternate) };
	struct sigaction action = { .sa_handler = fault, .sa_flags = SA_ONSTACK };
	sigaltstack(&stack, NULL);
	sigaction(SIGSEGV, &action, NULL); sigaction(SIGBUS, &action, NULL); sigaction(SIGABRT, &action, NULL);
	sigaction(SIGTRAP, &action, NULL); sigaction(SIGILL, &action, NULL);

	CMAudioFormatDescriptionRef audio = NULL;
	AudioStreamBasicDescription asbd = { 44100, 'lpcm', 0, 4, 1, 4, 2, 16, 0 };
	CMAudioFormatDescriptionCreate(NULL, &asbd, 0, NULL, 0, NULL, NULL, &audio);
	SAFE("audio aperture width", CMVideoFormatDescriptionGetCleanAperture(audio, true).size.width);
	SAFE("audio aperture height", CMVideoFormatDescriptionGetCleanAperture(audio, true).size.height);
	SAFE("audio presentation width", CMVideoFormatDescriptionGetPresentationDimensions(audio, true, true).width);

	const uint8_t *pointers[] = { spsFirst, ppsFirst }, *holes[] = { spsFirst, NULL };
	size_t sizes[] = { sizeof(spsFirst), sizeof(ppsFirst) };
	CMFormatDescriptionRef out = SENTINEL;
	SAFE("NULL set", CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, holes, sizes, 4, &out));
	printf("P: NULL set: out %s\n", out == SENTINEL ? "untouched" : out ? "set" : "NULL");
	SAFE("NULL pointers", CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, NULL, sizes, 4, &out));
	SAFE("NULL sizes", CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, pointers, NULL, 4, &out));
	SAFE("NULL out", CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, pointers, sizes, 4, NULL));
	SAFE("HEVC NULL pointers", CMVideoFormatDescriptionCreateFromHEVCParameterSets(NULL, 2, NULL, sizes, 4, NULL, &out));
	SAFE("H.264 getter NULL description", CMVideoFormatDescriptionGetH264ParameterSetAtIndex(NULL, 0, NULL, NULL, NULL, NULL));
	SAFE("HEVC getter NULL description", CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(NULL, 0, NULL, NULL, NULL, NULL));
	SAFE("aperture width of NULL", CMVideoFormatDescriptionGetCleanAperture(NULL, true).size.width);
	SAFE("presentation width of NULL", CMVideoFormatDescriptionGetPresentationDimensions(NULL, true, true).width);
	printf("P: end\n");
	return 0;
}
