// f CASE: details of functions of ScreenReader. No text and no entry of a table is printed.
#import <Foundation/Foundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#define P "/System/Library/PrivateFrameworks/"
static void kind(const char *w, id o) { printf("%s ordered set %d mutable %d", w, [o isKindOfClass:NSOrderedSet.class], [o isKindOfClass:NSMutableOrderedSet.class]); int s = 0, n = 0; for (id e in o) { n++; s += [e isKindOfClass:NSString.class]; } printf(" entries %d strings %d\n", n, s); }
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); int k = atoi(v[1]); void *h = dlopen(P "ScreenReader.framework/ScreenReader", RTLD_NOW), *y = dlopen(P "ScreenReaderCore.framework/ScreenReaderCore", RTLD_NOW);
	if (k == 0) { bool (*q)(CGEventRef) = dlsym(h, "SCRCGEventIsNumPadKey"); printf("number pad:"); for (int i = 0; i < 128; i++) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, i, true); if (q(e)) printf(" %d", i); } CGEventRef u = CGEventCreateKeyboardEvent(NULL, 82, false), m = CGEventCreateMouseEvent(NULL, kCGEventMouseMoved, CGPointZero, 0); printf("\nkey up 82: %d, mouse: %d\n", q(u), q(m)); }
	if (k == 1) { bool (*q)(CGEventRef) = dlsym(h, "SCRCGEventIsNumPadKey"); printf("null event %d\n", q(NULL)); }
	if (k == 2) { kind("braille families", ((id (*)(void))dlsym(h, "SCRBrailleCommandFamilies"))()); }
	if (k == 3) { kind("custom keys", ((id (*)(void))dlsym(h, "SCRCustomCommandKeys"))()); }
	if (k == 4) { void *f = dlsym(h, "SCRDisplayTextFontIndexForFontSize"); double d[] = { -1, 0, 1e6 }; for (int i = 0; i < 3; i++) printf("size %g: as double %ld, as float %ld, as integer %ld\n", d[i], ((long (*)(double))f)(d[i]), ((long (*)(float))f)((float)d[i]), ((long (*)(long))f)((long)d[i])); }
	if (k == 5) { id **p = dlsym(y, "SCRCSharedConfiguration"); [NSClassFromString(@"SCRCConfiguration") class]; id o = *(id *)p; printf("shared is SCRCConfiguration %d\n", [o isKindOfClass:NSClassFromString(@"SCRCConfiguration")]); }
	if (k == 6) { void (*q)(void) = dlsym(h, "SCRBundleExtrasInitialize"); q(); puts("extras returned"); }
	if (k == 7) { id (*q)(id) = dlsym(h, "SCRLocalizedStringForComposedCharacter"); id o = q(nil); printf("character nil: %s\n", o ? "object" : "nil"); }
	if (k == 8) { long (*q)(id, id, void *) = dlsym(h, "SCRCompareCommands"); printf("compare commands nil nil %ld\n", (long)(int)q(nil, nil, NULL)); NSDictionary *e = @{}; printf("compare commands of empty dictionaries %ld\n", (long)(int)q(e, e, NULL)); }
	return 0; } }
