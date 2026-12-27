#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include "names.h"
static const char *image(const void *p) { Dl_info i; return p && dladdr(p, &i) ? i.dli_fname : "missing"; }
static void all(void *h) {
	for (int i = 0; i < sizeof(classes) / sizeof(*classes); i++) {
		char s[200]; snprintf(s, sizeof s, "OBJC_CLASS_$_%s", classes[i]); Class k = (Class)dlsym(h, s);
		printf("class\t%s\t%s\t%s\n", classes[i], k ? class_getName(class_getSuperclass(k)) : "-", image(k));
	}
	for (int i = 0; i < sizeof(strings) / sizeof(*strings); i++) {
		NSString **v = dlsym(h, strings[i]); printf("string\t%s\t%s\t%s\n", strings[i], v ? [*v UTF8String] : "-", image(v));
	}
}
int main(int argc, char **argv) {
	setvbuf(stdout, NULL, _IOLBF, 0); NSAutoreleasePool *p = [NSAutoreleasePool new];
	void *h = dlopen(argv[1], RTLD_NOW); if (!h) { printf("no: %.200s\n", dlerror()); return 1; }
	printf("loaded %s\n", argv[1]); all(h); return 0;
}
