// f CASE: functions of HomeUI. For texts only equality with our guess and the length.
#import <UIKit/UIKit.h>
#include <dlfcn.h>
static void *h; static void *s(const char *n) { return dlsym(h, n); }
static void text(const char *w, id o, NSString *same) { if (!o) printf("%s nil\n", w); else if (![o isKindOfClass:NSString.class]) printf("%s other object\n", w); else printf("%s string length %lu equal %d\n", w, (unsigned long)[o length], same && [o isEqualToString:same]); }
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/HomeUI.framework/HomeUI", RTLD_NOW); if (!h) return 1; int k = atoi(v[1]);
	if (k == 0) { NSString **p = s("HUViewControllerClassIdentifierServiceLikeItemDetails"); printf("guess ServiceLikeItemDetails equal %d\n", [*p isEqualToString:@"serviceLikeItemDetails"]); }
	if (k == 1) { UIImage *(*f)(NSString *) = s("HUImageNamed"); UIImage *i = f(@"DarlingUnknownImage"); printf("image unknown %s\n", i ? "object" : "nil"); }
	if (k == 2) { UIImage *(*f)(NSString *) = s("HUImageNamed"); printf("image nil %s\n", f(nil) ? "object" : "nil"); }
	if (k == 3) { unsigned long r = ((unsigned long (*)(void))s("HUIsPhoneIdiom"))(); printf("phone %#lx low byte %d idiom %ld\n", r, (int)(r & 255), (long)UIDevice.currentDevice.userInterfaceIdiom); }
	if (k == 4) { id (*f)(NSString *) = s("HULocalizedString"); text("localized unknown", f(@"DarlingUnknownKey"), @"DarlingUnknownKey"); text("localized empty", f(@""), @""); }
	if (k == 5) { id (*f)(NSString *) = s("HULocalizedString"); text("localized nil", f(nil), @""); }
	if (k >= 6 && k < 14) { id (*f)(NSUInteger) = s("HUStringFromIncomingInvitationResponseControllerState"); char w[32]; snprintf(w, sizeof(w), "invitation state %d", k - 6); text(w, f(k - 6), nil); }
	if (k == 14) { long (*f)(CGSize) = s("HUViewSizeSubclassForViewSize"); long last = -99; for (int x = 0; x <= 3000; x++) { long r = f(CGSizeMake(x, 5000)); if (r != last) printf("width %d height 5000: %ld\n", x, r); last = r; } last = -99; for (int y = 0; y <= 3000; y++) { long r = f(CGSizeMake(5000, y)); if (r != last) printf("width 5000 height %d: %ld\n", y, r); last = r; } }
	if (k == 15) { long (*f)(CGSize) = s("HUViewSizeSubclassForViewSize"); int seen = 0; for (int x = 0; x <= 1500; x += 5) { long last = -99; for (int y = 0; y <= 1500; y += 5) { long r = f(CGSizeMake(x, y)), d = f(CGSizeMake(x, 5000)); if (r != d) seen++; } } printf("grid: %d of 90601 differ from the answer for their width alone\n", seen); }
	return 0; } }
