#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#define SYM(n) dlsym(RTLD_DEFAULT, n)
#ifdef CAT
#define PATH "/System/iOSSupport/System/Library/Frameworks/MapKit.framework/MapKit"
#define T "cat"
#else
#define PATH "/System/Library/Frameworks/MapKit.framework/MapKit"
#define T "mac"
#endif
static unsigned hash(const char *n) { unsigned char b[1024]; memset(b, 0xAA, sizeof b); ((void (*)(void *))SYM(n))(b); unsigned h = 5381; for (int i = 0; i < 496; i++) h = h * 33 + b[i]; return h; }
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); alarm(30); dlopen(PATH, RTLD_NOW); int w = atoi(argv[1]); @autoreleasepool {
	if (w == 0) printf("A7 %s catalyst %d iosarm %d modern %d\n", T, ((BOOL (*)(void))SYM("MapKitIdiomIsMacCatalyst"))(), ((BOOL (*)(void))SYM("_MKIsIOSARMAppOnMac"))(), ((BOOL (*)(void))SYM("_MKMapViewUseModernControls"))());
	if (w == 1) { double *r = SYM("MKCoordinateRegionInvalid"), *p = SYM("MKPopoverSmallCalloutHeight"); printf("A7 %s region %g %g %g %g popover %g\n", T, r[0], r[1], r[2], r[3], *p); }
	if (w == 2) { id (*f)(id) = SYM("MKCurrencySymbolForLocale"); for (NSString *l in @[ @"en_US", @"de_CH", @"en", @"pl_PL", @"sv_SE", @"en_AU", @"pt_BR", @"ru_RU", @"da_DK", @"zh_TW", @"en_IN", @"fr_CA", @"es_MX" ]) { NSLocale *x = [NSLocale localeWithLocaleIdentifier:l]; printf("A7 %s money %s = [%s], locale says [%s] code %s\n", T, l.UTF8String, [f(x) UTF8String], [[x objectForKey:NSLocaleCurrencySymbol] UTF8String], x.currencyCode.UTF8String); } }
	if (w == 3) { double (*f)(double) = SYM("MKZoomLevelForScaleF"); double v[] = { 1e-9, 4.76837158203125e-7, 1e9, -1, INFINITY }; printf("A7 %s zoom", T); for (int i = 0; i < 5; i++) printf(" %g=%g", v[i], f(v[i])); printf("\n"); }
	if (w == 4) { BOOL (*get)(void) = SYM("MKGetHasUserConsentedToAddingContributions"); void (*set)(BOOL) = SYM("MKSetHasUserConsentedToAddingContributions"); printf("A7 %s consent %d", T, get()); set(1); printf(" yes %d", get()); set(0); printf(" no %d\n", get()); }
	if (w == 5) printf("A7 %s compact %u junction %u\n", T, hash("MKDefaultCompactManeuverMetrics"), hash("MKDefaultJunctionManeuverMetrics"));
	if (w == 6) { id q = (__bridge id)*(void **)SYM("MKMenuSeperatorIdentifier"); printf("A7 %s separator %s type %s integer %ld\n", T, object_getClassName(q), [q objCType], (long)[q integerValue]); }
	if (w == 7) { double *q; const char *n[] = { "MKTransitArtworkIncidentBadgeBottomOffset", "MKTransitArtworkIncidentBadgeTrailingOffset", "MKTransitInfoLabelViewNoMaxWidth", "_MKURLHandlerDefaultZoomLevel" }; for (int i = 0; i < 4; i++) { q = SYM(n[i]); printf("A7 %s %s %g\n", T, n[i], *q); } }
	} return 0; }
