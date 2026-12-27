// s.m CASE TYPE: how the functions of libsysmon are called, found by trying. Prints counts, kinds and numbers.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <xpc/xpc.h>
static void *S(const char *n) { static void *m; if (!m) m = dlopen("/usr/lib/libsysmon.dylib", RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
static const char *kind(void *o) { return o ? object_getClassName((id)o) : "nil"; }
static void table(void *t, void *e) {
	printf("handler: first %s, second %s\n", kind(t), kind(e)); if (!t) exit(0);
	if (strstr(kind(t), "error")) { printf("first is an error object\n"); exit(0); }
	printf("count %ld\n", ((long (*)(void *))S("sysmon_table_get_count"))(t));
	__block int rows = 0;
	((void (*)(void *, id))S("sysmon_table_apply"))(t, ^int(void *a, void *b, void *c) { if (rows++ == 0) printf("row block: a %s%ld b?\n", (long)a < 100000 ? "number " : "pointer ", (long)a < 100000 ? (long)a : 0L); return 1; });
	printf("rows applied %d\n", rows); exit(0); }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); long type = atol(v[2]); setbuf(stdout, NULL);
	id h = ^(void *a, void *b, void *d) { table(a, b); };
	dispatch_queue_t q = dispatch_queue_create("darling.test", NULL); void *r = NULL;
	if (k == 0) r = ((void *(*)(long, id))S("sysmon_request_create"))(type, h);
	if (k == 1) r = ((void *(*)(long, id, id))S("sysmon_request_create"))(type, q, h);
	printf("create: %s\n", kind(r)); if (!r) return 0;
	((void (*)(void *, long))S("sysmon_request_add_attribute"))(r, 1); puts("attribute added");
	((void (*)(void *))S("sysmon_request_execute"))(r); puts("executed"); }
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC), dispatch_get_global_queue(0, 0), ^{ puts("no answer in 4 s"); exit(0); }); dispatch_main(); }
