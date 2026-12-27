// f CASE: equality with one guess per text; numbers; how functions behave. Never a text of the libraries.
#import <Foundation/Foundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <string.h>
static const char *const g[][3] = {
#include "g.h"
};
#define P "/System/Library/PrivateFrameworks/"
#define SR P "ScreenReader.framework/Versions/A/"
static void *lib(const char *n) { const char *p = !strcmp(n, "ScreenReaderCore") ? P "ScreenReaderCore.framework/ScreenReaderCore" : !strcmp(n, "ScreenReader") ? SR "ScreenReader" : !strcmp(n, "BrailleTranslation") ? SR "Frameworks/BrailleTranslation.framework/BrailleTranslation" : SR "Frameworks/ScreenReaderOutput.framework/ScreenReaderOutput"; return dlopen(p, RTLD_NOW); }
static void show(const char *w, id o, NSString *same) { if (!o) printf("%s nil\n", w); else if ([o isKindOfClass:NSString.class]) printf("%s string length %lu equal %d\n", w, (unsigned long)[o length], same && [o isEqualToString:same]); else printf("%s %s count %ld\n", w, [o isKindOfClass:NSArray.class] ? "array" : [o isKindOfClass:NSDictionary.class] ? "dictionary" : [o isKindOfClass:NSSet.class] ? "set" : "other object", [o respondsToSelector:@selector(count)] ? (long)[o count] : -1L); }
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); int k = atoi(v[1]); void *h = lib("ScreenReader"), *x = lib("ScreenReaderOutput"), *y = lib("ScreenReaderCore");
	if (k == 0) for (size_t i = 0; i < sizeof(g) / sizeof(*g); i++) { NSString **p = dlsym(lib(g[i][0]), g[i][1]); printf("guess %s equal %d\n", g[i][1], p && [*p isEqualToString:@(g[i][2])]); }
	if (k == 1) { double *a = dlsym(x, "kSCROBrailleInputMemorizeNowInterval"), *b = dlsym(x, "kSCROBrailleInputMemorizePulseInterval"); int *n = dlsym(h, "SCRDisplayTextFontSizesCount"); printf("now %.17g pulse %.17g count %d\n", *a, *b, *n); }
	id (*f)(id) = NULL;
	if (k == 2) { f = dlsym(h, "SCRLocalizedStringForKey"); show("localized unknown", f(@"DarlingUnknownKey"), @"DarlingUnknownKey"); }
	if (k == 3) { f = dlsym(h, "SCRLocalizedStringForKey"); show("localized nil", f(nil), @""); }
	if (k == 4) { f = dlsym(h, "SCRTitleForCommand"); show("title unknown", f(@"DarlingUnknownCommand"), @"DarlingUnknownCommand"); }
	if (k == 5) { f = dlsym(h, "SCRTitleForCommand"); show("title nil", f(nil), @""); }
	if (k == 6) { f = dlsym(h, "SCRTitleForCommandIfExists"); show("title if exists unknown", f(@"DarlingUnknownCommand"), @"DarlingUnknownCommand"); }
	if (k == 7) { f = dlsym(h, "SCRTitleForCommandIfExists"); show("title if exists nil", f(nil), @""); }
	if (k == 8) show("braille families", ((id (*)(void))dlsym(h, "SCRBrailleCommandFamilies"))(), nil);
	if (k == 9) show("custom keys", ((id (*)(void))dlsym(h, "SCRCustomCommandKeys"))(), nil);
	if (k == 10) { f = dlsym(h, "SCRLocalizedStringForComposedCharacter"); show("character a", f(@"a"), @"a"); show("character unknown", f(@"\U0010FFFD"), @"\U0010FFFD"); }
	if (k == 11) { long (*q)(id, id, void *) = dlsym(h, "SCRCompareCommands"); printf("compare commands a b %ld, b a %ld, a a %ld\n", (long)(int)q(@"a", @"b", NULL), (long)(int)q(@"b", @"a", NULL), (long)(int)q(@"a", @"a", NULL)); }
	if (k == 12) { long (*q)(id, id, void *) = dlsym(h, "SCRCompareCommandFamilies"); printf("compare families a b %ld, b a %ld, a a %ld\n", (long)(int)q(@"a", @"b", NULL), (long)(int)q(@"b", @"a", NULL), (long)(int)q(@"a", @"a", NULL)); }
	if (k == 13) { bool (*q)(CGEventRef) = dlsym(h, "SCRCGEventIsNumPadKey"); int kc[] = { 0, 36, 65, 67, 69, 71, 75, 76, 78, 81, 82, 83, 91, 92, 123 }; for (int i = 0; i < 15; i++) for (int m = 0; m < 2; m++) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, kc[i], true); CGEventSetFlags(e, m ? kCGEventFlagMaskNumericPad : 0); printf("%d/%d:%d ", kc[i], m, q(e)); } puts(""); }
	if (k == 14) { id **p = dlsym(y, "SCRCSharedConfiguration"); printf("shared %d\n", *(void **)p != NULL); [NSClassFromString(@"SCRCConfiguration") class]; printf("shared after class %d\n", *(void **)p != NULL); }
	if (k == 15) { void *(*q)(void) = dlsym(x, "_SCROD_LOG"); id o = q(); printf("log %d is log %d same %d\n", !!o, [o isKindOfClass:NSClassFromString(@"OS_os_log")], o == (id)q()); }
	return 0; } }
