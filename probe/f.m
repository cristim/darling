// f CASE: equality with one guess per text; numbers; how functions behave. Never a text of the libraries.
#import <Foundation/Foundation.h>
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <malloc/malloc.h>
#include <string.h>
static const char *const g[][3] = {
#include "g.h"
};
static void *F, *U;
static void rect(const char *w, CGRect r) { printf("%s {%g %g %g %g}\n", w, r.origin.x, r.origin.y, r.size.width, r.size.height); }
static const char *const nums[] = { "kEpisodePersistentIdNotInMediaLibrary", "kMaxSubscribeDownloadForSerialWithSeasons", "kMTAutoDownloadVideoDefault", "kMTDefaultDisplayScale", "kMTEpisodePlayheadCutoffForPartiallyPlayed", "kMTGoDarkCountLimit", "kMTIntentsArtworkSize", "kMTPreferredArtworkSize", "kMTPreferredChannelUberArtworkHeight", "kMTPreferredChannelUberArtworkWidth", "kMTPreferredShowUberArtworkHeight", "kMTPreferredShowUberArtworkWidth", "kMTSerpentAdamIdOffset", "kMTSharingArtworkSize", "kMZKeyValueStorePlistFormatNetworkData", "kMTCollectionViewInterItemSpacing", "kMTCollectionViewInterLineSpacing", "kMTCollectionViewVerticalSectionInset" };
#define N (int)(sizeof(nums) / sizeof(*nums))
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); int k = atoi(v[1]);
#if TARGET_OS_MACCATALYST
	U = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/PodcastsUI.framework/Versions/A/PodcastsUI", RTLD_NOW);
#endif
	F = dlopen("/System/Library/PrivateFrameworks/PodcastsFoundation.framework/Versions/A/PodcastsFoundation", RTLD_NOW);
	void *any = U ? U : F;
	if (k == 0) for (size_t i = 0; i < sizeof(g) / sizeof(*g); i++) { bool ui = !strcmp(g[i][0], "PodcastsUI"); if (ui != !!U) continue; NSString **p = dlsym(ui ? U : F, g[i][1]); printf("guess %s equal %d\n", g[i][1], p && [*p isEqualToString:@(g[i][2])]); }
	if (k == 1) for (int i = 0; i < N; i++) { bool ui = !strncmp(nums[i], "kMTCollectionView", 17); if (ui != !!U) continue; uint8_t *p = dlsym(any, nums[i]); size_t gap = 64; for (int j = 0; j < N; j++) { uint8_t *q = dlsym(any, nums[j]); if (q > p && (size_t)(q - p) < gap) gap = q - p; } long long l = 0; double d = 0; size_t s = gap < 8 ? gap : 8; memcpy(&l, p, s); if (s == 8) memcpy(&d, p, 8); printf("number %s gap %zu long %lld double %.17g\n", nums[i], gap, l, d); }
#if TARGET_OS_MACCATALYST
	CGRect in = CGRectMake(3, 5, 10, 20), out = CGRectMake(100, 200, 55, 75);
	if (k == 2) { CGRect (*f)(CGRect, CGRect) = dlsym(U, "CGRectCenterRectInRect"); rect("center", f(in, out)); rect("center big", f(CGRectMake(0, 0, 80, 90.5), out)); rect("center half", f(CGRectMake(0, 0, 10.5, 20.25), CGRectMake(.5, .25, 55, 75))); }
	for (int w = 0; w < 2; w++) if (k == 3 + w) { CGRect (*f)(CGRect, CGRect, CGFloat) = dlsym(U, w ? "IMRectCenteredYInRectScale" : "IMRectCenteredXInRectScale"); for (int s = 1; s <= 3; s++) { char b[32]; snprintf(b, 32, "%s s%d", w ? "cy" : "cx", s); rect(b, f(in, out, s)); rect(b, f(CGRectMake(3, 5, 10.3, 20.7), CGRectMake(100.2, 200.4, 55, 75), s)); rect(b, f(CGRectMake(-3, -5, 80, 90), CGRectMake(-10.6, -20.6, 55.1, 75.1), s)); } }
	if (k == 5) { CGFloat (*f)(CGFloat, CGFloat) = dlsym(U, "IMRoundToPixel"); double x[] = { 0, 1.1, 1.3, 1.5, 1.7, -1.3, -1.7, 2.25 }; for (int s = 1; s <= 3; s++) { printf("round s%d", s); for (int i = 0; i < 8; i++) printf(" %g", f(x[i], s)); puts(""); } }
	if (k == 6) { const char *n[] = { "isMac", "isPad", "isTouch", "isTV" }; for (int i = 0; i < 4; i++) printf("%s %d\n", n[i], ((bool (*)(void))dlsym(U, n[i]))()); }
#else
	const char *flags[] = { "isRunningUnitTests", "os_feature_enabled_blue_pluto", "os_feature_enabled_categories_in_search", "os_feature_enabled_download_consistency_checks", "os_feature_enabled_experimental_serial_episode_count", "os_feature_enabled_hlsrss", "os_feature_enabled_podcasts_better_media_suggestions", "os_feature_enabled_serial_sort_auto_downloads", "os_feature_enabled_story_sharing", "prefers_video_launch_page" };
	if (k >= 10 && k < 20) printf("flag %s %d\n", flags[k - 10], ((bool (*)(void))dlsym(F, flags[k - 10]))());
	if (k == 2) { const char *n[] = { "ArtworkDownload", "AsyncTask", "BackgroundFetching", "CloudSync", "Database", "Default", "Download", "DRM", "FeedUpdate", "FeedUpdateDiagnostics", "FeedUpdateIngester", "Following", "iTunesMigration", "Lifecycle", "MacOSSpecific", "MediaRemote", "Metrics", "Network", "Notifications", "Playback", "Privacy", "Siri", "Spotlight", "UPPSync" }; for (int i = 0; i < 24; i++) { char s[64]; snprintf(s, 64, "_MTLogCategory%s", n[i]); id (*f)(void) = dlsym(F, s); id a = f(); printf("log %s is log %d same %d\n", n[i], [a isKindOfClass:NSClassFromString(@"OS_os_log")], a == f()); } }
	if (k == 3) { long (*f)(long, long) = dlsym(F, "PFMostRestrictiveLimit"); long p[][2] = { {0,0}, {0,5}, {5,0}, {3,7}, {7,3}, {-1,5}, {5,-1}, {-3,-1}, {-1,0}, {0,-1}, {4,4} }; for (int i = 0; i < 11; i++) printf("limit %ld %ld -> %ld\n", p[i][0], p[i][1], f(p[i][0], p[i][1])); }
	if (k == 4) { long long (*f)(void) = dlsym(F, "mt_randomPersistID"); int neg = 0, big = 0, obj = 0, same = 0; long long last = 0; for (int i = 0; i < 1000; i++) { long long a = f(); neg += a < 0; big += a > 0xffffffffLL || a < -0xffffffffLL; obj += a > 0 && malloc_size((void *)a) > 0; same += a == last; last = a; } printf("random negative %d above32 %d heap %d repeats %d\n", neg, big, obj, same); }
	if (k == 5 || k == 6) { id (*f)(long) = dlsym(F, "IMAccessibilityLocalizedNumber"); long x[] = { 0, 7, 1234567 }; for (int i = 0; i < 3; i++) { NSNumber *n = @(x[i]); id r = k == 5 ? f(x[i]) : ((id (*)(id))f)(n); NSString *d = [NSNumberFormatter localizedStringFromNumber:n numberStyle:NSNumberFormatterDecimalStyle], *s = [NSNumberFormatter localizedStringFromNumber:n numberStyle:NSNumberFormatterSpellOutStyle]; printf("number text %d %ld nil %d length %lu plain %d decimal %d spelled %d\n", k, x[i], !r, (unsigned long)[r length], [r isEqual:n.stringValue], [r isEqual:d], [r isEqual:s]); } }
#endif
	return 0; } }
