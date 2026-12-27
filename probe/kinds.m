// For each name of list.txt: its kind and, for a class, its superclasses; for data in __DATA that holds a string, the text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>
#include <objc/runtime.h>
int main(void) { @autoreleasepool {
	NSString *s = [NSString stringWithContentsOfFile:@"list.txt" encoding:4 error:NULL], *last = nil; void *lib = NULL;
	for (NSString *l in [s componentsSeparatedByString:@"\n"]) {
		NSArray *f = [l componentsSeparatedByString:@"\t"]; if (f.count < 2) continue;
		if (![f[0] isEqual:last]) { last = f[0]; lib = dlopen([last UTF8String], RTLD_NOW); printf("== %s %s\n", [last UTF8String], lib ? "opened" : dlerror()); fflush(stdout); }
		const char *n = [f[1] UTF8String] + 1; void *p = lib ? dlsym(lib, n) : NULL; Dl_info i = {0}; if (p) dladdr(p, &i);
		const char *where = i.dli_fname ? strrchr(i.dli_fname, '/') + 1 : "-";
		if (!p) { printf("missing %s\n", n); continue; }
		if (!strncmp(n, "OBJC_CLASS_$_", 13)) { printf("class %s", n + 13); for (Class c = class_getSuperclass((Class)p); c; c = class_getSuperclass(c)) printf(" < %s", class_getName(c)); printf(" [%s]\n", where); continue; }
		unsigned long z = 0; const char *t = (const char *)getsegmentdata(i.dli_fbase, "__TEXT", &z); BOOL text = t && (const char *)p >= t && (const char *)p < t + z;
		unsigned long cz = 0; const char *c = (const char *)getsectiondata(i.dli_fbase, "__TEXT", "__const", &cz); BOOL constant = c && (const char *)p >= c && (const char *)p < c + cz;
		printf("%s %s [%s]\n", constant ? "constant" : text ? "function" : "data", n, where); fflush(stdout);
	}
	puts("all done"); return 0; } }
