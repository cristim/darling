// Kinds of names. For texts only: equal to the name or to the name without its prefix, and the length. Never a text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/dyld_images.h>
#include <mach/mach.h>
#include <mach-o/getsect.h>
#include <objc/runtime.h>
#include <malloc/malloc.h>
int main(int c, char **v) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0); void *h = dlopen(v[1], RTLD_NOW); printf("opened %d\n", !!h); if (!h) return 1; char n[512]; FILE *f = fopen(v[2], "r");
	while (fgets(n, sizeof(n), f)) { n[strcspn(n, "\n")] = 0; void *p = dlsym(h, n); if (!p) { printf("missing %s\n", n); continue; } NSString *name = @(n);
		BOOL meta = !strncmp(n, "OBJC_METACLASS_$_", 17); if (meta || !strncmp(n, "OBJC_CLASS_$_", 13)) { const char *cn = n + (meta ? 17 : 13); Class self = objc_getClass(cn); printf("%s %s", meta ? "metaclass" : "class", cn); for (Class k = class_getSuperclass(self); k; k = class_getSuperclass(k)) { const char *im = class_getImageName(k); printf(" < %s(%s)", class_getName(k), im ? strrchr(im, '/') + 1 : "?"); } puts(""); continue; }
		Dl_info i; dladdr(p, &i); unsigned long s; uint8_t *t = getsectiondata(i.dli_fbase, "__TEXT", "__text", &s); if (t && (uint8_t *)p >= t && (uint8_t *)p < t + s) { printf("function %s\n", n); continue; }
		uintptr_t w = *(uintptr_t *)p; vm_size_t got = 0; uintptr_t isa = 0; BOOL readable = w && !(w & 7) && !vm_read_overwrite(mach_task_self(), w, 8, (vm_address_t)&isa, &got) && got == 8; id o = nil; if (readable) { Class k = NULL; Class cf = objc_getClass("__NSCFConstantString"); if ((isa & 0x7ffffffffff8UL) == (uintptr_t)cf) k = cf; if (k) o = *(id *)p; }
		if (o) { NSString *x = o; NSUInteger e = 0; NSString *b = [name hasPrefix:@"k"] ? [name substringFromIndex:1] : name, *t = b; for (NSString *w in @[ @"TU", @"TS", @"NE", @"NM", @"NA", @"EG", @"NAP", @"NX", @"NP", @"CNK" ]) if ([b hasPrefix:w]) { t = [b substringFromIndex:w.length]; break; } NSString *q[] = { name, b, t, [t hasSuffix:@"Key"] ? [t substringToIndex:t.length - 3] : t }; for (NSUInteger j = 0; j < 4; j++) if (!e && [x isEqualToString:q[j]]) e = j + 1; printf("text %s length %lu equal %lu\n", n, (unsigned long)x.length, (unsigned long)e); }
		else printf("data %s readable pointer %d zero %d\n", n, readable, !w); }
	return 0; } }
