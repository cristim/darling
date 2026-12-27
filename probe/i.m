// i.m CASE: prints equal or not equal to one guess, lengths, numbers and kinds, never a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
static void *S(const char *f, const char *n) { char b[300]; snprintf(b, sizeof b, "/System/Library/PrivateFrameworks/%s.framework/%s", f, f); void *m = dlopen(b, RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
static const char *const guesses[][3] = {
	{ "Slideshows", "kMPSlideAnimatedCropCenterKey", "center" }, { "Slideshows", "kMPSlideAnimatedCropZoomKey", "scale" },
	{ "Slideshows", "kOMSlideshowExport60FPSKey", "export60FPS" }, { "Slideshows", "kOMSlideshowExportHeightKey", "exportHeight" },
	{ "Slideshows", "kOMSlideshowExportPresetKey", "exportPreset" }, { "Slideshows", "kOMSlideshowExportWidthKey", "exportWidth" },
	{ "PhotoPrintProduct", "KHProjectCreateMethodEmpty", "empty" }, { "PhotoPrintProduct", "KHProjectCreateParamsMethod", "method" } };
static const char *const synopsis[] = { "CollectionGroups", "GroupItems", "ItemAttachments", "ItemType", "ItemValue" };
#define PL(n) S("PhotoLibraryServices", n)
static void text(const char *n, id o) { if (!o) printf("%s: nil\n", n); else if ([o isKindOfClass:[NSString class]]) printf("%s: a string of length %lu\n", n, (unsigned long)[o length]); else printf("%s: an object that is no string\n", n); }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL);
	if (k == 0) for (int i = 0; i < 8; i++) printf("%s: equal to the guess \"%s\": %d\n", guesses[i][1], guesses[i][2], [*(NSString **)S(guesses[i][0], guesses[i][1]) isEqualToString:[NSString stringWithUTF8String:guesses[i][2]]]);
	if (k == 1) for (int i = 0; i < 5; i++) { char b[80]; snprintf(b, sizeof b, "kOMSlideshowSynopsis%s", synopsis[i]); id o = *(id *)S("Slideshows", b); text(b, o); }
	if (k == 2) printf("PLRecentlyDeletedDurationDays, first 4 bytes as int = %d\n", *(const int *)PL("PLRecentlyDeletedDurationDays"));
	if (k == 3) { const char *n[] = { "OKMediaItem", "OFNSViewController", "KHDBModel", "KHEditor", "KHSplitViewController", "PLManagedObject", "PLVirtualResource", "PLDaemonJob", "PLEditSource" }; S("Slideshows", "OBJC_CLASS_$_OMSlideshow"); S("PhotoPrintProduct", "OBJC_CLASS_$_KHProject"); PL("OBJC_CLASS_$_PLPhotoLibrary"); for (int i = 0; i < 9; i++) { Class q = objc_getClass(n[i]); const char *f = q ? class_getImageName(q) : NULL; printf("%s is in %s\n", n[i], f ? strrchr(f, '/') + 1 : "nothing"); } }
	const char *b[] = { "PLIsCloudPhotoLibraryEnabledForCurrentUser", "PLIsCloudPhotoLibraryRestricted", "PLCloudPhotoLibraryKeepOriginalsIsEnabled", "PLShouldShowSharedLibrarySetting" };
	if (k >= 4 && k <= 7) printf("%s() = %d\n", b[k - 4], ((BOOL (*)(id))PL(b[k - 4]))(nil));
	if (k == 8) printf("PLCanEnableSharedStreamsForAccount(nil) = %d\n", ((BOOL (*)(id))PL("PLCanEnableSharedStreamsForAccount"))(nil));
	const char *t[] = { "PLResourceLocalAvailabilityName", "PLResourceLocalAvailabilityTargetName", "PLResourceRemoteAvailabilityName", "PLResourceTypeName" };
	if (k >= 9 && k <= 12) for (int i = -2; i < 6; i++) { char q[90]; snprintf(q, sizeof q, "%s(%d)", t[k - 9], i); text(q, ((id (*)(long))PL(t[k - 9]))(i)); }
	if (k == 13) { id p = @{ @"a": @1 }; id o = ((id (*)(id))PL("PLPrettyPrintPList"))(p); text("PLPrettyPrintPList", o); printf("equal to -description: %d\n", [o isEqual:[p description]]); }
	return 0; } }
