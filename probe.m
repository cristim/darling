#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <stdio.h>
extern const void *swift_conformsToProtocol(const void *type, const void *protocol);
extern const void *swift_getObjCClassMetadata(const void *cls);
static const char *image(const void *p) { Dl_info i; return p && dladdr(p, &i) ? strrchr(i.dli_fname, '/') + 1 : "-"; }
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	void *h = dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/NewsUI2.framework/NewsUI2", RTLD_NOW); printf("P NewsUI2 %s\n", h ? "loaded" : dlerror());
	const void *p = dlsym(RTLD_DEFAULT, "$s7NewsUI223AMSNotificationCheckingMp"); printf("P protocol %s\n", p ? "found" : "no symbol"); if (!p) return 0;
	unsigned n; Class *all = objc_copyClassList(&n); printf("P %u classes\n", n); int hits = 0;
	for (unsigned i = 0; i < n; i++) { const char *im = image((__bridge void *)all[i]); if (strcmp(im, "NewsUI2") && strncmp(im, "AppleMedia", 10) && strcmp(im, "News") && strncmp(class_getName(all[i]), "AMS", 3)) continue; const void *w = swift_conformsToProtocol(swift_getObjCClassMetadata((__bridge void *)all[i]), p); if (w) { hits++; printf("P conforms: %s from %s, conformance in %s\n", class_getName(all[i]), im, image(w)); unsigned k; Method *m = class_copyMethodList(object_getClass(all[i]), &k); for (unsigned j = 0; j < k; j++) printf("P   +%s %s\n", sel_getName(method_getName(m[j])), method_getTypeEncoding(m[j])); m = class_copyMethodList(all[i], &k); for (unsigned j = 0; j < k; j++) printf("P   -%s %s\n", sel_getName(method_getName(m[j])), method_getTypeEncoding(m[j])); } }
	printf("P hits %d\n", hits); }
	return 0; }
