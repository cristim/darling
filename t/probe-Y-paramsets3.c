// CFLAGS: -framework CoreMedia -framework CoreVideo -framework CoreFoundation
// Third run: which other pairs of sequence parameter sets are refused, the HEVC fields after the bit depths,
// and the whole hvcC record.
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

static const uint8_t hevcSpsFull[] = { 0x42, 0x01, 0x01, 0x01, 0x60, 0x00, 0x00, 0x03, 0x00, 0x90, 0x00, 0x00, 0x03, 0x00, 0x00,
	0x03, 0x00, 0x5d, 0xa0, 0x03, 0xc0, 0x80, 0x11, 0x07, 0xcb, 0x96, 0x5e, 0x49, 0x3f, 0xff, 0xfe, 0xaa, 0xff, 0xff, 0xff, 0xff,
	0xff, 0xff, 0xff, 0xff, 0xd5, 0x5f, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xfd, 0x55, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff,
	0xff, 0xff, 0xde, 0xef, 0x72, 0x35, 0xfd, 0xd7, 0xfd, 0x81, 0xc2, 0x5e, 0x1c, 0xdc, 0x24, 0x40, 0x26, 0xd8, 0x08 };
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
	CFDictionaryRef atoms = CMFormatDescriptionGetExtension(d, kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms);
	CFDataRef record = atoms ? CFDictionaryGetValue(atoms, hevc ? CFSTR("hvcC") : CFSTR("avcC")) : NULL;
	if (record) {
		printf("P: %s: record", what);
		for (CFIndex i = 0; i < CFDataGetLength(record); i++)
			printf(" %02x", CFDataGetBytePtr(record)[i]);
		printf("\n");
	}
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

int main(void)
{
	alarm(50);
	setvbuf(stdout, NULL, _IONBF, 0);
	static const uint8_t spsOtherLevel[] = { 0x67, 0x42, 0x00, 0x20, 0xda, 0x01, 0x40, 0x16, 0xe4 };
	TRY("the same SPS twice", 0, 4, NULL, S(spsFirst), S(spsFirst), S(ppsFirst));
	TRY("two SPS of one id and size, levels differ", 0, 4, NULL, S(spsFirst), S(spsOtherLevel), S(ppsFirst));
	TRY("two HEVC SPS", 1, 4, NULL, S(hevcVps), S(hevcSpsVui), S(hevcSpsMain10), S(hevcPps));
	TRY("the same HEVC SPS twice", 1, 4, NULL, S(hevcVps), S(hevcSpsVui), S(hevcSpsVui), S(hevcPps));
	TRY("HEVC, every field before the VUI", 1, 4, NULL, S(hevcVps), S(hevcSpsFull), S(hevcPps));
	const Set cut[] = { S(hevcVps), { hevcSpsVui, 26 }, S(hevcPps) };
	create("HEVC SPS cut after the bit depths", 1, 4, NULL, 3, cut);
	TRY("HEVC Main 10 without VPS", 1, 4, NULL, S(hevcSpsMain10), S(hevcPps));
	TRY("HEVC Main 10", 1, 4, NULL, S(hevcVps), S(hevcSpsMain10), S(hevcPps));
	printf("P: end\n");
	return 0;
}
