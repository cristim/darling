// The documented object-based ATSUI font fallback calls on this macOS, one case per process. Functions looked up by documented name.
#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
typedef UInt32 FontID; typedef UInt16 Method;
#define F(ret, name, ...) ((ret (*)(__VA_ARGS__))dlsym(RTLD_DEFAULT, name))
static FontID idOf(CFStringRef name) { CTFontRef f = CTFontCreateWithName(name, 12, NULL); FontID i = CTFontGetPlatformFont(f, NULL); CFStringRef got = CTFontCopyPostScriptName(f); printf("%s -> %s id %u\n", [(__bridge NSString *)name UTF8String], [(__bridge NSString *)got UTF8String], i); return i; }
int main(int argc, char **argv) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); int which = argc > 1 ? atoi(argv[1]) : 0; printf("--- case %d\n", which);
	dlopen("/System/Library/Frameworks/Carbon.framework/Carbon", RTLD_NOW);
	FontID helv = idOf(CFSTR("Helvetica")), sym = idOf(CFSTR("AppleSymbols")), menlo = idOf(CFSTR("Menlo-Regular")), uni = idOf(CFSTR("ArialUnicodeMS"));
	void *obj = NULL; printf("create %d\n", (int)F(OSStatus, "ATSUCreateFontFallbacks", void **)(&obj));
	FontID two[] = {sym, uni}, one[] = {menlo}, bad[] = {0x7ffffff0}; const FontID *list = NULL; ItemCount n = 0; Method m = 0;
	switch (which) { case 1: list = two; n = 2; m = 0; break; case 2: list = two; n = 2; m = 1; break; case 3: list = two; n = 2; m = 2; break; case 4: list = two; n = 2; m = 3; break; case 5: list = one; n = 1; m = 3; break; case 6: list = bad; n = 1; m = 2; break; case 7: n = 1; m = 2; break; case 8: list = two; n = 2; m = 4; break; case 9: m = 3; break; }
	if (which) printf("set count %lu method %d: %d\n", (unsigned long)n, m, (int)F(OSStatus, "ATSUSetObjFontFallbacks", void *, ItemCount, const FontID *, Method)(obj, n, list, m));
	FontID got[4] = {99, 99, 99, 99}; Method gm = 77; ItemCount gn = 88; OSStatus r = F(OSStatus, "ATSUGetObjFontFallbacks", void *, ItemCount, FontID *, Method *, ItemCount *)(obj, 4, got, &gm, &gn); printf("get %d count %lu method %d fonts %u %u %u\n", (int)r, (unsigned long)gn, gm, got[0], got[1], got[2]);
	static const UniChar text[] = {'a', 0x2192, 0x65e5, 'b'}; void *style = NULL, *layout = NULL; UInt32 len = 4, tag = 261, lineTag = 13; ByteCount size = sizeof(FontID), psize = sizeof(void *); void *val = &helv, *pval = &obj;
	printf("style %d\n", (int)F(OSStatus, "ATSUCreateStyle", void **)(&style)); printf("font %d\n", (int)F(OSStatus, "ATSUSetAttributes", void *, ItemCount, const UInt32 *, const ByteCount *, void *const *)(style, 1, &tag, &size, &val));
	printf("layout %d\n", (int)F(OSStatus, "ATSUCreateTextLayoutWithTextPtr", const UniChar *, UInt32, UInt32, UInt32, ItemCount, const UInt32 *, void **, void **)(text, 0, 4, 4, 1, &len, &style, &layout));
	printf("control %d\n", (int)F(OSStatus, "ATSUSetLayoutControls", void *, ItemCount, const UInt32 *, const ByteCount *, void *const *)(layout, 1, &lineTag, &psize, &pval));
	for (UInt32 at = 0; at < 4;) { FontID f = 0; UInt32 o = 0, k = 0; r = F(OSStatus, "ATSUMatchFontsToText", void *, UInt32, UInt32, FontID *, UInt32 *, UInt32 *)(layout, at, 4 - at, &f, &o, &k); printf("match from %u: %d font %u at %u length %u\n", at, (int)r, f, o, k); if (r == 0 || k == 0) break; at = o + k; }
	return 0; } }
