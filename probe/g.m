// g.m CASE: one call per process. Prints classes, lengths, equality and numbers, never a text.
#import <Cocoa/Cocoa.h>
#include <dlfcn.h>
static void *m;
static void t(const char *w, id o, id g) { if (!o) { printf("%s nil\n", w); return; } printf("%s string=%d", w, [o isKindOfClass:[NSString class]]); if ([o isKindOfClass:[NSString class]]) printf(" length=%lu same=%d", (unsigned long)[o length], g ? [o isEqual:g] : -1); puts(""); }
int main(int c, char **v) { @autoreleasepool { setbuf(stdout, NULL); m = dlopen("/System/Library/PrivateFrameworks/PhotosUIEdit.framework/PhotosUIEdit", RTLD_NOW); if (!m) { puts("no library"); return 1; } int k = atoi(v[1]);
	if (k < 24) { id (*f)(NSInteger) = dlsym(m, "PEEditActionTypeString"); char w[40]; snprintf(w, 40, "actiontype %d", k - 2); t(w, f(k - 2), nil); }
	if (k == 24) { id (*f)(id) = dlsym(m, "PELocalizedString"); t("localized own key", f(@"darling no such key"), @"darling no such key"); }
	if (k == 25) { id (*f)(id) = dlsym(m, "PELocalizedString"); t("localized empty", f(@""), @""); }
	if (k == 26) { id (*f)(id) = dlsym(m, "PELocalizedString"); t("localized nil", f(nil), nil); }
	if (k == 27) { BOOL (*f)(id, id, id) = dlsym(m, "PEAdjustmentCanApplyAdjustments"); printf("canapply nil %d\n", f(nil, nil, nil)); }
	if (k == 28) { id a[2]; id (*f)(NSInteger) = dlsym(m, "PEEditActionTypeString"); a[0] = f(1); a[1] = f(100000); t("actiontype 100000", a[1], a[0]); }
	return 0; } }
