// CFLAGS: -framework CoreMedia -framework CoreVideo -framework CoreFoundation
// What do the parameter set and geometry calls answer where the documentation is silent?
#include <CoreMedia/CoreMedia.h>
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static const uint8_t avcSps720[] = { 0x67, 0x42, 0x00, 0x1f, 0xda, 0x01, 0x40, 0x16, 0xe4 };
static const uint8_t avcSps1080[] = { 0x67, 0x64, 0x00, 0x28, 0xac, 0xb4, 0x03, 0xc0, 0x11, 0x3f, 0x2e, 0x1c, 0xd4, 0x04, 0x04, 0x04, 0x08 };
static const uint8_t avcSps422[] = { 0x67, 0x7a, 0x00, 0x1e, 0xbc, 0xb4, 0x05, 0x01, 0xee, 0x99, 0x0a, 0x80 };
static const uint8_t avcSpsCropped[] = { 0x67, 0x42, 0x00, 0x1f, 0xda, 0x25, 0xc4, 0x89, 0xd0 };
static const uint8_t avcPps[] = { 0x68, 0xce, 0x3c, 0x80 };
static const uint8_t avcSpsExt[] = { 0x6d, 0xd0 };
static const uint8_t hevcVps[] = { 0x40, 0x01, 0x0c, 0x01, 0xff, 0xff, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00, 0x03, 0x00, 0x5d, 0x97, 0x02, 0x40 };
static const uint8_t hevcSps[] = { 0x42, 0x01, 0x01, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00, 0x03, 0x00, 0x5d, 0xa0, 0x03, 0xc0, 0x80, 0x11, 0x07, 0xcb, 0x96, 0x5e, 0x49, 0x30, 0x82 };
static const uint8_t hevcPps[] = { 0x44, 0x01, 0xc0, 0x71, 0x80, 0x12 };
static const uint8_t avcSei[] = { 0x06, 0x06, 0x01, 0xc4, 0x80 };
static const uint8_t hevcSei[] = { 0x4e, 0x01, 0x06, 0x01, 0xd0, 0x80 };
static const uint8_t avcSlice[] = { 0x65, 0x88, 0x80 };

#define SENTINEL ((CMFormatDescriptionRef)(uintptr_t)0x1)

static void show(const char *what, CFTypeRef object)
{
	static char text[8192];
	CFStringRef description = object ? CFCopyDescription(object) : NULL;
	if (description == NULL || !CFStringGetCString(description, text, sizeof(text), kCFStringEncodingUTF8))
		snprintf(text, sizeof(text), "%s", object ? "(too long)" : "NULL");
	printf("H: %s = %s\n", what, text);
	if (description)
		CFRelease(description);
}

static void geometry(const char *what, CMFormatDescriptionRef d)
{
	CMVideoDimensions n = CMVideoFormatDescriptionGetDimensions(d);
	CGRect top = CMVideoFormatDescriptionGetCleanAperture(d, true), bottom = CMVideoFormatDescriptionGetCleanAperture(d, false);
	printf("H: %s: dimensions %dx%d, aperture top %g,%g %gx%g, bottom %g,%g\n", what, n.width, n.height,
		top.origin.x, top.origin.y, top.size.width, top.size.height, bottom.origin.x, bottom.origin.y);
	for (int i = 0; i < 4; i++) {
		CGSize s = CMVideoFormatDescriptionGetPresentationDimensions(d, i & 1, i >> 1);
		printf("H: %s: presentation(par %d, aperture %d) = %gx%g\n", what, i & 1, i >> 1, s.width, s.height);
	}
}

static void sets(const char *what, CMFormatDescriptionRef d, int hevc)
{
	for (size_t i = 0; i < 6; i++) {
		const uint8_t *p = (const uint8_t *)1; size_t size = 99, count = 99; int header = 99;
		OSStatus st = hevc ? CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(d, i, &p, &size, &count, &header)
			: CMVideoFormatDescriptionGetH264ParameterSetAtIndex(d, i, &p, &size, &count, &header);
		printf("H: %s: set %zu = %d, pointer %s, size %zu, count %zu, header %d, first byte %d\n", what, i, (int)st,
			p == (const uint8_t *)1 ? "untouched" : p ? "set" : "NULL", size, count, header,
			st == 0 && p && p != (const uint8_t *)1 ? p[0] : -1);
		if (st != 0)
			break;
	}
}

static void made(const char *what, OSStatus st, CMFormatDescriptionRef d, int hevc)
{
	printf("H: %s = %d, out %s\n", what, (int)st, d == SENTINEL ? "untouched" : d ? "set" : "NULL");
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

static CFDictionaryRef one(CFStringRef key, CFTypeRef value)
{
	return CFDictionaryCreate(NULL, (const void **)&key, &value, 1, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
}

static sigjmp_buf env;
static void fault(int s) { siglongjmp(env, s); }
#define SAFE(what, expr) do { int s_ = sigsetjmp(env, 1); if (s_ == 0) printf("H: %s = %ld\n", what, (long)(expr)); else printf("H: %s = signal %d\n", what, s_); } while (0)

int main(void)
{
	static char alternate[65536];
	alarm(50);
	setvbuf(stdout, NULL, _IONBF, 0);

	TRY("h264 720", 0, 4, NULL, S(avcSps720), S(avcPps));
	TRY("h264 1080 with VUI and extension", 0, 4, NULL, S(avcSps1080), S(avcPps), S(avcSpsExt));
	TRY("h264 4:2:2 cropped", 0, 1, NULL, S(avcSps422), S(avcPps));
	TRY("h264 PPS first", 0, 2, NULL, S(avcPps), S(avcSps720));
	TRY("h264 two SPS", 0, 4, NULL, S(avcSps720), S(avcSps1080), S(avcPps));
	TRY("h264 crop leaves nothing", 0, 4, NULL, S(avcSpsCropped), S(avcPps));
	TRY("h264 extension on baseline", 0, 4, NULL, S(avcSps720), S(avcPps), S(avcSpsExt));
	TRY("h264 with SEI", 0, 4, NULL, S(avcSps720), S(avcPps), S(avcSei));
	TRY("h264 with slice", 0, 4, NULL, S(avcSps720), S(avcPps), S(avcSlice));
	TRY("h264 no PPS", 0, 4, NULL, S(avcSps720), S(avcSps720));
	TRY("h264 no SPS", 0, 4, NULL, S(avcPps), S(avcPps));
	TRY("h264 truncated SPS", 0, 4, NULL, { avcSps720, 5 }, S(avcPps));
	TRY("h264 empty set", 0, 4, NULL, S(avcSps720), S(avcPps), { avcPps, 0 });
	TRY("h264 one set", 0, 4, NULL, S(avcSps720));
	TRY("h264 length 3", 0, 3, NULL, S(avcSps720), S(avcPps));

	TRY("hevc", 1, 4, NULL, S(hevcSps), S(hevcPps), S(hevcVps));
	TRY("hevc no VPS", 1, 4, NULL, S(hevcSps), S(hevcPps));
	TRY("hevc with SEI", 1, 4, NULL, S(hevcVps), S(hevcSps), S(hevcPps), S(hevcSei));
	TRY("hevc no SPS", 1, 4, NULL, S(hevcVps), S(hevcPps));
	TRY("hevc no PPS", 1, 4, NULL, S(hevcVps), S(hevcSps));
	TRY("hevc given an H.264 PPS", 1, 4, NULL, S(hevcSps), S(avcPps));
	TRY("hevc length 3", 1, 3, NULL, S(hevcSps), S(hevcPps));
	CFDictionaryRef plain = one(CFSTR("com.example.extension"), CFSTR("kept"));
	TRY("hevc with an extension", 1, 4, plain, S(hevcVps), S(hevcSps), S(hevcPps));
	CFDataRef data = CFDataCreate(NULL, (const uint8_t *)"abc", 3);
	CFDictionaryRef atoms = one(CFSTR("hvcC"), data), with = one(kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms, atoms);
	TRY("hevc with its own hvcC", 1, 4, with, S(hevcVps), S(hevcSps), S(hevcPps));
	CFDictionaryRef bad = one(kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms, CFSTR("text"));
	TRY("hevc atoms not a dictionary", 1, 4, bad, S(hevcVps), S(hevcSps), S(hevcPps));

	/* geometry of a description with a clean aperture and a pixel aspect ratio */
	CFStringRef keys[] = { kCMFormatDescriptionKey_CleanApertureWidth, kCMFormatDescriptionKey_CleanApertureHeight,
		kCMFormatDescriptionKey_CleanApertureHorizontalOffset, kCMFormatDescriptionKey_CleanApertureVerticalOffset };
	int values[] = { 1440, 1040, 10, -4 };
	CFNumberRef numbers[4];
	for (int i = 0; i < 4; i++)
		numbers[i] = CFNumberCreate(NULL, kCFNumberIntType, &values[i]);
	CFDictionaryRef aperture = CFDictionaryCreate(NULL, (const void **)keys, (const void **)numbers, 4,
		&kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	CMFormatDescriptionRef d = NULL;
	CMVideoFormatDescriptionCreate(NULL, kCMVideoCodecType_H264, 1920, 1080,
		one(kCMFormatDescriptionExtension_CleanAperture, aperture), &d);
	geometry("aperture 1440x1040 at 10,-4", d);
	printf("H: HEVC getter on H.264 = %d\n", (int)CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(d, 0, NULL, NULL, NULL, NULL));

	/* risky from here on */
	stack_t stack = { .ss_sp = alternate, .ss_size = sizeof(alternate) };
	struct sigaction action = { .sa_handler = fault, .sa_flags = SA_ONSTACK };
	sigaltstack(&stack, NULL);
	sigaction(SIGSEGV, &action, NULL); sigaction(SIGBUS, &action, NULL); sigaction(SIGABRT, &action, NULL);
	sigaction(SIGTRAP, &action, NULL); sigaction(SIGILL, &action, NULL);
	const uint8_t *pointers[] = { avcSps720, avcPps }, *holes[] = { avcSps720, NULL };
	size_t sizes[] = { sizeof(avcSps720), sizeof(avcPps) };
	CMFormatDescriptionRef out = SENTINEL;
	SAFE("NULL set", CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, holes, sizes, 4, &out));
	printf("H: NULL set: out %s\n", out == SENTINEL ? "untouched" : out ? "set" : "NULL");
	SAFE("NULL pointers", CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, NULL, sizes, 4, &out));
	SAFE("NULL sizes", CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, pointers, NULL, 4, &out));
	SAFE("NULL out", CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, pointers, sizes, 4, NULL));
	SAFE("H.264 getter NULL description", CMVideoFormatDescriptionGetH264ParameterSetAtIndex(NULL, 0, NULL, NULL, NULL, NULL));
	SAFE("HEVC getter NULL description", CMVideoFormatDescriptionGetHEVCParameterSetAtIndex(NULL, 0, NULL, NULL, NULL, NULL));
	SAFE("aperture width of NULL", CMVideoFormatDescriptionGetCleanAperture(NULL, true).size.width);
	SAFE("presentation width of NULL", CMVideoFormatDescriptionGetPresentationDimensions(NULL, true, true).width);
	CMAudioFormatDescriptionRef audio = NULL;
	AudioStreamBasicDescription asbd = { 44100, 'lpcm', 0, 4, 1, 4, 2, 16, 0 };
	CMAudioFormatDescriptionCreate(NULL, &asbd, 0, NULL, 0, NULL, NULL, &audio);
	SAFE("audio aperture width", CMVideoFormatDescriptionGetCleanAperture(audio, true).size.width);
	SAFE("audio presentation width", CMVideoFormatDescriptionGetPresentationDimensions(audio, true, true).width);
	printf("H: end\n");
	return 0;
}
