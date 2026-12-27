// Calls C functions of GeoServices whose names say what they take. Every case runs in its own process.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <unistd.h>
typedef struct { double a, b; } P2; typedef struct { double a, b, c; } P3; typedef struct { double a, b, c, d; } P4;
static void *lib;
#define F(ret, name, ...) ((ret (*)(__VA_ARGS__))dlsym(lib, name))
static void run(const char *what, void (^block)(void)) {
	fflush(stdout); pid_t p = fork();
	if (!p) { alarm(5); printf("%s = ", what); @autoreleasepool { block(); } puts(""); fflush(stdout); _exit(0); }
	int s = 0; waitpid(p, &s, 0); if (s) printf("%s CRASH %d\n", what, s);
}
static void obj(id o) { printf("%s <%s>", o ? [[o description] UTF8String] : "nil", o ? class_getName(object_getClass(o)) : "-"); }
#define R(...) run([NSString stringWithFormat:__VA_ARGS__].UTF8String, ^
int main(void) {
	setvbuf(stdout, NULL, _IOFBF, 1 << 16); lib = dlopen("/System/Library/PrivateFrameworks/NewsCore.framework/NewsCore", RTLD_NOW);
	printf("lib %d\n", lib != NULL); void (^say)(id) = ^(id o) { printf("%s ", o ? class_getName(object_getClass(o)) : "nil"); if (o) printf("%s", [[[o description] stringByReplacingOccurrencesOfString:NSHomeDirectory() withString:@"~"] UTF8String]); };
	static const char *text[] = { "FCArticleListPathComponent", "FCDefaultsSuiteName", "FCEnableSolitaireGrouping", "FCExcerptURLScheme", "FCNotificationArticleCategory", "FCNotificationChannelNotificationSupportCategory", "FCNotificationMarketingExtensionBundleIdentifier", "FCOnboardingVersionToResetTo", "FCOperationPurposeArticle", "FCPersonalizationClearSuggestions", "FCPersonalizationDisregardTimeForSuggestions", "FCPersonalizationSimulateSuggestions", "FCPurchaseListChangedNotificationName", "FCSensitiveDefaultsSuiteName", "FCShouldResetOnboardingVersion", "FCSimulateServerSidePrivateDataReset", "FCUserActionDatePathComponent", "FCWidgetArticleListArticleID", "FCWidgetArticleListArticleRecordData", "FCWidgetArticleListFlintDocumentURL", "FCWidgetArticleListParentIssueRecordData", "FCWidgetArticleListReferralItemQueryItemName", "FCWidgetArticleListSectionName", "FCWidgetArticleListSourceChannelID", "FCWidgetArticleListSourceChannelRecordData", "FCWidgetEngagementFilePathQueryItemName", "FCWidgetModeGroupIDPathComponent", "OBJC_METACLASS_$_FCOperation", NULL }, *logs[] = { "FCAnalyticsLog", "FCAutoFavoritesLog", "FCBiomeLog", "FCDefaultLog", "FCDiagnosticsLog", "FCOperationLog", "FCPersonalizationLog", "FCPPTLog", "FCPrivateDataLog", "FCProgressivePersonalizationLog", "FCPushNotificationsLog", "FCTranslationLog", NULL };
	for (int i = 0; text[i]; i++) R(@"text %s", text[i]) { id o = *(id *)dlsym(lib, text[i]); if (o && [o isKindOfClass:[NSString class]]) printf("[%s]", [o UTF8String]); else printf("%s", o ? class_getName(object_getClass(o)) : "nil"); });
	for (int i = 0; logs[i]; i++) R(@"log %s", logs[i]) { id o = *(id *)dlsym(lib, logs[i]); printf("%s", o ? class_getName(object_getClass(o)) : "nil"); });
	static dispatch_semaphore_t d; d = dispatch_semaphore_create(0); static dispatch_queue_t u; u = dispatch_queue_create("u", 0);
	static long qs[] = { 0, 9, 0x11, 0x15, 0x19, 0x21, -1 };
	for (int i = 0; i < 7; i++) { long q = qs[i]; R(@"async(block,%ld)", q) { F(void, "FCDispatchAsyncWithQualityOfService", id, long)(^{ printf("0x%x %s ", qos_class_self(), dispatch_queue_get_label(NULL)); dispatch_semaphore_signal(d); }, q); printf("timeout=%d", dispatch_semaphore_wait(d, dispatch_time(0, 1000000000)) != 0); }); }
	R(@"async(queue,qos,block)") { F(void, "FCDispatchAsyncWithQualityOfService", id, long, id)(u, 0x19, ^{ printf("0x%x %s ", qos_class_self(), dispatch_queue_get_label(NULL)); dispatch_semaphore_signal(d); }); printf("timeout=%d", dispatch_semaphore_wait(d, dispatch_time(0, 1000000000)) != 0); });
	for (int done = 0; done < 2; done++) {
		#define G dispatch_group_t g = dispatch_group_create(); if (!done) dispatch_group_enter(g); uint64_t t0 = clock_gettime_nsec_np(CLOCK_UPTIME_RAW); static int n; void (^k)(long) = ^(long v) { n++; printf("arg=%ld after %.2f s on %s; ", v, (clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - t0) / 1e9, dispatch_queue_get_label(NULL)); };
		R(@"notify(g,q,ns,block) done=%d", done) { G F(void, "FCDispatchGroupNotifyWithTimeout", id, id, uint64_t, id)(g, u, 300000000, k); usleep(700000); if (!done) dispatch_group_leave(g); usleep(300000); printf("n=%d", n); });
		R(@"notify(g,q,time,block) done=%d", done) { G F(void, "FCDispatchGroupNotifyWithTimeout", id, id, uint64_t, id)(g, u, dispatch_time(0, 300000000), k); usleep(700000); if (!done) dispatch_group_leave(g); usleep(300000); printf("n=%d", n); });
		R(@"notify(g,q,block; s) done=%d", done) { G F(void, "FCDispatchGroupNotifyWithTimeout", id, id, id, double)(g, u, k, 0.3); usleep(700000); if (!done) dispatch_group_leave(g); usleep(300000); printf("n=%d", n); });
	}
	R(@"random x4") { for (int i = 0; i < 4; i++) printf("%.17g ", F(double, "FCRandom", void)()); });
	R(@"rand() x4") { for (int i = 0; i < 4; i++) printf("%.17g ", rand() / (double)RAND_MAX); });
	R(@"minimumSize()") { CGSize z = F(CGSize, "FCThumbnailForHeadlineMinimumSize", void)(); printf("%g %g", z.width, z.height); });
	R(@"minimumSize(nil)") { say(F(id, "FCThumbnailForHeadlineMinimumSize", id, CGSize)(nil, (CGSize){ 10, 10 })); });
	R(@"aggregate(nil)") { say(F(id, "FCAggregateFetchResultWithFetchResults", id)(nil)); });
	R(@"aggregate([])") { say(F(id, "FCAggregateFetchResultWithFetchResults", id)(@[])); });
	R(@"clicks(nil)") { printf("%g", F(double, "FCPersonalizationBaselineClicksMultiplerForTagID", id)(nil)); });
	R(@"clicks(nil,x)") { printf("%g", F(double, "FCPersonalizationBaselineClicksMultiplerForTagID", id, id)(nil, @"x")); });
	R(@"clicks({},x)") { printf("%g", F(double, "FCPersonalizationBaselineClicksMultiplerForTagID", id, id)(@{}, @"x")); });
	R(@"clicks(x,{})") { printf("%g", F(double, "FCPersonalizationBaselineClicksMultiplerForTagID", id, id)(@"x", @{})); });
	R(@"documents in the main process, below") { });
	fflush(stdout); say(F(id, "FCURLForContainerizedUserAccountDocumentDirectory", void)()); puts(""); fflush(stdout);
	puts("all done"); return 0;
}
