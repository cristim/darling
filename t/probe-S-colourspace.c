// CFLAGS: -framework CoreGraphics -framework CoreFoundation -Wno-deprecated-declarations
// What do the public HDR queries answer for colour spaces made from these names?
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>

static void show(const char *label, CFStringRef name)
{
	CGColorSpaceRef s = CGColorSpaceCreateWithName(name);
	if (s == NULL) {
		printf("S: %s = NULL\n", label);
		return;
	}
	char copied[128] = "(none)";
	CFStringRef n = CGColorSpaceCopyName(s);
	if (n != NULL) {
		CFStringGetCString(n, copied, sizeof copied, kCFStringEncodingUTF8);
		CFRelease(n);
	}
	printf("S: %s = components %zu, model %d, name %s, HDR %d, 2100TF %d, PQ %d, HLG %d, wide gamut %d\n", label,
		CGColorSpaceGetNumberOfComponents(s), (int)CGColorSpaceGetModel(s), copied, CGColorSpaceIsHDR(s),
		CGColorSpaceUsesITUR_2100TF(s), CGColorSpaceIsPQBased(s), CGColorSpaceIsHLGBased(s), CGColorSpaceIsWideGamutRGB(s));
	CGColorSpaceRelease(s);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	show("ITUR_2020_PQ", kCGColorSpaceITUR_2020_PQ);
	show("ITUR_2020_PQ_EOTF", kCGColorSpaceITUR_2020_PQ_EOTF);
	show("ITUR_2020_HLG", kCGColorSpaceITUR_2020_HLG);
	show("DisplayP3_PQ_EOTF", kCGColorSpaceDisplayP3_PQ_EOTF);
	show("ITUR_709", kCGColorSpaceITUR_709);
	show("CoreMedia709", kCGColorSpaceCoreMedia709);
	show("ITUR_709_HLG", kCGColorSpaceITUR_709_HLG);
	return 0;
}
