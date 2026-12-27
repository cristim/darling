// s.m CASE: what the handler of a libsysmon request gets. Prints counts, kinds and numbers, no text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <malloc/malloc.h>
#include <mach/mach_vm.h>
#include <objc/runtime.h>
#include <xpc/xpc.h>
static void *S(const char *n) { static void *m; if (!m) m = dlopen("/usr/lib/libsysmon.dylib", RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
static BOOL readable(void *p) { char b[8]; mach_vm_size_t g = 0; return p && !((uintptr_t)p & 7) && mach_vm_read_overwrite(mach_task_self(), (mach_vm_address_t)p, 8, (mach_vm_address_t)b, &g) == KERN_SUCCESS; }
static void what(const char *n, void *p) { printf("%s: ", n); if (!p) puts("nil"); else if ((uintptr_t)p < 1000000) printf("number %ld\n", (long)p); else if (!readable(p)) puts("not an object"); else if (malloc_size(p) || 1) { Class c = object_getClass((id)p); printf("%s\n", readable((void *)c) && malloc_size(p) ? class_getName(c) : "memory that is no heap object"); } }
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL); long type = k < 4 ? k + 1 : 1;
	void *r = ((void *(*)(long, id))S("sysmon_request_create"))(type, ^(void *a, void *b) {
		what("first", a); what("second", b); if (!a || !malloc_size(a) || !strstr(object_getClassName((id)a), "table")) exit(0);
		printf("count %ld\n", ((long (*)(void *))S("sysmon_table_get_count"))(a)); __block int rows = 0;
		((void (*)(void *, id))S("sysmon_table_apply"))(a, ^int(void *x, void *y, void *z) { if (rows++ == 1) { what("row block first", x); what("row block second", y);
			void *row = malloc_size(x) ? x : y; __block int n = 0; ((void (*)(void *, id))S("sysmon_row_apply"))(row, ^int(void *p, void *q) { if (n++ < 4) { what(" value block first", p); what(" value block second", q); } return 1; }); printf("values %d\n", n);
			for (long i = 0; i < 4; i++) { printf("sysmon_row_get_value(%ld) ", i); what("", ((void *(*)(void *, long))S("sysmon_row_get_value"))(row, i)); } } return 1; });
		printf("rows applied %d\n", rows); exit(0); });
	if (k == 4) ((void (*)(void *, long, long, long, long))S("sysmon_request_add_attributes"))(r, 1, 2, 3, 0); else if (k == 5) for (long i = 1; i < 40; i++) ((void (*)(void *, long))S("sysmon_request_add_attribute"))(r, i); else if (k != 6) ((void (*)(void *, long))S("sysmon_request_add_attribute"))(r, 1);
	((void (*)(void *))S("sysmon_request_execute"))(r); puts("executed"); }
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC), dispatch_get_global_queue(0, 0), ^{ puts("no answer in 4 s"); exit(0); }); dispatch_main(); }
