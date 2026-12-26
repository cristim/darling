#import <CloudKit/CloudKit.h>
#include <dlfcn.h>
#include <sys/qos.h>
#include <spawn.h>
typedef unsigned long R;
static void *f(const char *n) { void *p = dlsym(RTLD_DEFAULT, n); printf("P %s %s\n", n, p ? "found" : "missing"); if (!p) exit(0); return p; }
static NSError *e(NSInteger code) { return [NSError errorWithDomain:CKErrorDomain code:code userInfo:nil]; }
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
	NSMutableString *a = [NSMutableString stringWithString:@"text"], *b = [NSMutableString stringWithString:@"text"];
	NSData *d1 = [NSMutableData dataWithBytes:"ab" length:2], *d2 = [NSMutableData dataWithBytes:"ab" length:2], *d3 = [NSData dataWithBytes:"ac" length:2];
	switch (atoi(v[1])) {
	case 0: { R (*g)(id, id) = f("CKStringsAreBothNilOrEqual"); printf("P equal %#lx, different %#lx, nil nil %#lx, nil text %#lx, text nil %#lx, nil empty %#lx, case %#lx\n", g(a, b), g(a, @"other"), g(nil, nil), g(nil, a), g(a, nil), g(nil, @""), g(a, @"TEXT")); break; }
	case 1: { R (*g)(id, id) = f("CKDatasAreBothNilOrEqual"); printf("P equal %#lx, different %#lx, nil nil %#lx, nil data %#lx, data nil %#lx, nil empty %#lx\n", g(d1, d2), g(d1, d3), g(nil, nil), g(nil, d1), g(d1, nil), g(nil, [NSData data])); break; }
	case 2: { R (*g)(id, id) = f("CKObjectsAreBothNilOrEqual"); printf("P equal %#lx, different %#lx, nil nil %#lx, nil text %#lx, text nil %#lx, numbers %#lx\n", g(a, b), g(a, @1), g(nil, nil), g(nil, a), g(a, nil), g(@1, @1.0)); break; }
	case 3: { R (*g)(int) = f("CKPIDIsStillAlive"); pid_t p; char *n[] = { "/usr/bin/true", NULL }; posix_spawn(&p, n[0], NULL, NULL, n, NULL); int s; waitpid(p, &s, 0); printf("P self %#lx, launchd %#lx, ended %#lx, 0 %#lx, -1 %#lx\n", g(getpid()), g(1), g(p), g(0), g(-1)); break; }
	case 4: { R (*g)(void) = f("CKCurrentQueueIsMainQueue"); printf("P main %#lx\n", g()); dispatch_sync(dispatch_queue_create("q", NULL), ^{ printf("P sync on another queue %#lx\n", g()); }); dispatch_group_t w = dispatch_group_create(); dispatch_group_async(w, dispatch_get_global_queue(0, 0), ^{ printf("P global queue %#lx\n", g()); }); dispatch_group_wait(w, DISPATCH_TIME_FOREVER); break; }
	case 5: { R (*g)(long) = f("CKQoSIsBackground"); printf("P"); for (long q = -1; q < 0x40; q++) { R r = g(q); if (r & 0xff) printf(" %#lx gives %#lx,", q, r); } printf(" others 0\n"); break; }
	case 6: { R (*g)(id, long) = f("CKErrorIsCode"); NSError *p = [NSError errorWithDomain:CKErrorDomain code:CKErrorPartialFailure userInfo:@{ CKPartialErrorsByItemIDKey : @{ @"a" : e(CKErrorZoneNotFound) } }]; printf("P same %#lx, other %#lx, nil %#lx, other domain %#lx, partial %#lx, inside partial %#lx\n", g(e(3), 3), g(e(3), 4), g(nil, 3), g([NSError errorWithDomain:NSCocoaErrorDomain code:3 userInfo:nil], 3), g(p, CKErrorPartialFailure), g(p, CKErrorZoneNotFound)); break; }
	case 7: { R (*g)(id) = f("CKCanRetryForError"); printf("P nil %#lx, can retry:", g(nil)); for (int i = 0; i < 150; i++) if (g(e(i)) & 0xff) printf(" %d(%#lx)", i, g(e(i))); printf("\n"); NSError *r = [NSError errorWithDomain:CKErrorDomain code:6 userInfo:@{ CKErrorRetryAfterKey : @3 }], *n = [NSError errorWithDomain:NSURLErrorDomain code:NSURLErrorNotConnectedToInternet userInfo:nil]; printf("P retry after %#lx, URL error %#lx\n", g(r), g(n)); break; }
	case 8: { R (*g)(id) = f("CKContainerIdentifierIsAppleInternal"); for (NSString *s in @[ @"com.apple.news", @"iCloud.com.apple.news", @"com.example.app", @"iCloud.com.example.app", @"iCloud.com.applesauce", @"" ]) printf("P %s %#lx\n", [s UTF8String], g(s)); printf("P nil %#lx\n", g(nil)); break; }
	case 9: { R (*g)(void) = f("CKMainBundleIsAppleExecutable"); printf("P here %#lx\n", g()); break; }
	case 10: { R (*g)(void) = f("CKCurrentProcessIsDaemon"); printf("P here %#lx\n", g()); break; }
	case 11: { R (*g)(id) = f("CKIsPCSError"); printf("P nil %#lx, is:", g(nil)); for (int i = 0; i < 150; i++) if (g(e(i)) & 0xff) printf(" %d", i); printf("\n"); break; }
	case 12: { R (*g)(void) = f("CKIsRunningInTestHost"); printf("P here %#lx\n", g()); break; }
	} } return 0; }
