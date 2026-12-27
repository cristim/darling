// s.m CASE: intervals, cancelling and attribute lists of libsysmon, by calls. The table is empty for this program.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach_time.h>
#include <objc/runtime.h>
static void *S(const char *n) { static void *m; if (!m) m = dlopen("/usr/lib/libsysmon.dylib", RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
static double now(void) { return [NSProcessInfo processInfo].systemUptime; }
#define ADD(r, a) ((void (*)(void *, long))S("sysmon_request_add_attribute"))(r, a)
#define LIST(r, ...) ((void (*)(void *, ...))S("sysmon_request_add_attributes"))(r, __VA_ARGS__)
#define INTERVAL(r, a) ((void (*)(void *, unsigned long))S("sysmon_request_set_interval"))(r, a)
#define GO(r) ((void (*)(void *))S("sysmon_request_execute"))(r)
#define STOP(r) ((void (*)(void *))S("sysmon_request_cancel"))(r)
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); __block int n = 0; __block double t0 = 0;
	void *r = ((void *(*)(long, id))S("sysmon_request_create"))(1, ^(void *a) { if (++n <= 4) printf("answer %d after %.2f s, table %d, main thread %d, queue has a label %d\n", n, now() - t0, a != NULL, [NSThread isMainThread], dispatch_queue_get_label(DISPATCH_CURRENT_QUEUE_LABEL)[0] != 0); });
	if (k == 0) { printf("add 0\n"); ADD(r, 0); puts("fine"); return 0; } if (k == 1) { printf("add 100000\n"); ADD(r, 100000); puts("fine"); return 0; } if (k == 2) { printf("add -1\n"); ADD(r, -1); puts("fine"); return 0; }
	if (k == 3) { printf("list 1 100000 0\n"); LIST(r, 1, 100000, 0); puts("fine"); return 0; } if (k == 4) { printf("list 1 0 100000 0\n"); LIST(r, 1, 0, 100000, 0); puts("fine"); return 0; } if (k == 5) { printf("list 1 2 100000 0 0\n"); LIST(r, 1, 2, 100000, 0, 0); puts("fine"); return 0; }
	if (k >= 20) { long a = k * 10L - 190; printf("largest attribute probe %ld\n", a); ADD(r, a); puts("fine"); return 0; }
	ADD(r, 1); t0 = now(); unsigned long i[] = { 0, 1, 500, 500000, 500000000 };
	if (k >= 6 && k <= 10) { printf("interval %lu\n", i[k - 6]); INTERVAL(r, i[k - 6]); } if (k == 11) puts("no interval");
	if (k == 12) { puts("cancel after 1.2 s, interval 500"); INTERVAL(r, 500); dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1200 * NSEC_PER_MSEC), dispatch_get_global_queue(0, 0), ^{ STOP(r); puts("cancelled"); }); }
	if (k == 13) { puts("execute twice"); GO(r); } if (k == 14) { puts("cancel before execute"); STOP(r); }
	GO(r); printf("execute returned after %.2f s\n", now() - t0);
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2600 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ printf("answers in 2.6 s: %d\n", n); exit(0); }); }
	dispatch_main(); }
