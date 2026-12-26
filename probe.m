// What the documented ATSUI font fallback calls do on this macOS. Each is looked up by its documented name.
#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
typedef UInt32 FontID; typedef UInt16 Method;
#define P(ret, name, ...) static ret (*name)(__VA_ARGS__)
P(OSStatus, SetFB, ItemCount, const FontID *, Method); P(OSStatus, GetFB, ItemCount, FontID *, Method *, ItemCount *);
P(OSStatus, CreateObj, void **); P(OSStatus, SetObj, void *, ItemCount, const FontID *, Method); P(OSStatus, GetObj, void *, ItemCount, FontID *, Method *, ItemCount *); P(OSStatus, DisposeObj, void *);
P(OSStatus, FindFont, const void *, ByteCount, UInt32, UInt32, UInt32, UInt32, FontID *);
P(OSStatus, CreateStyle, void **); P(OSStatus, SetAttr, void *, ItemCount, const UInt32 *, const ByteCount *, void *const *);
P(OSStatus, CreateLayout, const UniChar *, UInt32, UInt32, UInt32, ItemCount, const UInt32 *, void **, void **);
P(OSStatus, Match, void *, UInt32, UInt32, FontID *, UInt32 *, UInt32 *); P(OSStatus, Transient, void *, Boolean); P(OSStatus, LayoutCtl, void *, ItemCount, const UInt32 *, const ByteCount *, void *const *);
static void get(const char *what) { FontID f[8] = {99, 99, 99, 99, 99, 99, 99, 99}; Method m = 77; ItemCount n = 88; if (!GetFB) return; OSStatus r = GetFB(8, f, &m, &n); printf("%s: get %d count %lu method %d fonts %u %u %u\n", what, (int)r, (unsigned long)n, m, f[0], f[1], f[2]); }
static FontID font(const char *name) { FontID f = 0; OSStatus r = FindFont(name, strlen(name), 4, 0xffffffff, 0xffffffff, 0xffffffff, &f); printf("font %s: %d id %u\n", name, (int)r, f); return f; }
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
	void *h = dlopen("/System/Library/Frameworks/Carbon.framework/Carbon", RTLD_NOW);
#define L(v, n) v = dlsym(h, n); printf("%s %s\n", n, v ? "present" : "missing")
	L(SetFB, "ATSUSetFontFallbacks"); L(GetFB, "ATSUGetFontFallbacks"); L(CreateObj, "ATSUCreateFontFallbacks"); L(SetObj, "ATSUSetObjFontFallbacks"); L(GetObj, "ATSUGetObjFontFallbacks"); L(DisposeObj, "ATSUDisposeFontFallbacks"); L(FindFont, "ATSUFindFontFromName"); L(CreateStyle, "ATSUCreateStyle"); L(SetAttr, "ATSUSetAttributes"); L(CreateLayout, "ATSUCreateTextLayoutWithTextPtr"); L(Match, "ATSUMatchFontsToText"); L(Transient, "ATSUSetTransientFontMatching"); L(LayoutCtl, "ATSUSetLayoutControls");
	if (!FindFont || !CreateStyle || !SetAttr || !CreateLayout || !Match) { printf("DONE\n"); return 0; }
	FontID helv = font("Helvetica"), apple = font("Apple Symbols"), menlo = font("Menlo Regular"), hira = font("Hiragino Sans W3"), arialu = font("Arial Unicode MS");
	get("at start");
	static const UniChar text[] = {'a', 0x2192, 0x65e5, 'b'}; void *style, *layout = NULL; CreateStyle(&style); UInt32 tag = 261; ByteCount size = 4; void *val = &helv; printf("font attribute %d\n", (int)SetAttr(style, 1, &tag, &size, &val));
	UInt32 len = 4; printf("layout %d\n", (int)CreateLayout(text, 0, 4, 4, 1, &len, &style, &layout));
	void (^match)(const char *) = ^(const char *w) { for (UInt32 at = 0; at < 4;) { FontID f = 0; UInt32 o = 0, n = 0; OSStatus r = Match(layout, at, 4 - at, &f, &o, &n); printf("%s: match from %u: %d font %u at %u length %u\n", w, at, (int)r, f, o, n); if (r == 0 || n == 0) break; at = o + n; } };
	match("no fallbacks set");
	if (SetFB) { FontID two[] = {apple, arialu ? arialu : hira}, one[] = {menlo}, bad[] = {0x7ffffff0};
		for (Method m = 0; m < 6; m++) { printf("set 2 fonts, method %d: %d\n", m, (int)SetFB(2, two, m)); get("  then"); match("  then"); }
		for (Method m = 2; m < 4; m++) { printf("set Menlo, method %d: %d\n", m, (int)SetFB(1, one, m)); get("  then"); match("  then"); }
		printf("0 fonts, NULL, method 3: %d\n", (int)SetFB(0, NULL, 3)); get("  then"); match("  then"); printf("1 font, NULL, method 2: %d\n", (int)SetFB(1, NULL, 2)); get("  then"); printf("unknown id: %d\n", (int)SetFB(1, bad, 2)); get("  then"); printf("0 fonts, method 0: %d\n", (int)SetFB(0, NULL, 0)); get("  then"); match("  then"); }
	printf("DONE\n"); return 0; } }
