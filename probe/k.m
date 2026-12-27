// k.m: kinds of names that applications import. Prints kinds, superclasses, lengths and whether a guess is equal, never a text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <mach-o/getsect.h>
#include <objc/runtime.h>
static BOOL safe(const void *a, void *b, size_t n) { mach_vm_size_t got = 0; return mach_vm_read_overwrite(mach_task_self(), (mach_vm_address_t)a, n, (mach_vm_address_t)b, &got) == KERN_SUCCESS && got == n; }
static BOOL in(const void *a, const char *g, const char *s) { Dl_info i; unsigned long z = 0; if (!dladdr(a, &i)) return NO; uint8_t *t = getsectiondata(i.dli_fbase, g, s, &z); return t && (uint8_t *)a >= t && (uint8_t *)a < t + z; }
int main(void) { setbuf(stdout, NULL); @autoreleasepool { NSString *all = [NSString stringWithContentsOfFile:[NSString stringWithUTF8String:getenv("LIST")] encoding:NSUTF8StringEncoding error:NULL], *last = @""; void *m = NULL;
	for (NSString *l in [all componentsSeparatedByString:@"\n"]) { NSArray *p = [l componentsSeparatedByString:@"\t"]; if (p.count < 2) continue; NSString *lib = p[0], *n = [p[1] substringFromIndex:1]; if (![lib isEqual:last]) { m = dlopen(lib.UTF8String, RTLD_NOW); last = lib; printf("== %s %s\n", lib.lastPathComponent.UTF8String, m ? "opened" : "not opened"); } if (!m) continue;
		void *a = dlsym(m, n.UTF8String); if (!a) { printf("missing %s\n", n.UTF8String); continue; } const char *who = lib.lastPathComponent.UTF8String;
		if ([n hasPrefix:@"OBJC_CLASS_$_"]) { Class c = (Class)a; printf("class %s", class_getName(c)); for (Class s = class_getSuperclass(c); s; s = class_getSuperclass(s)) printf(" < %s", class_getName(s)); printf(" [%s]\n", who); continue; }
		if ([n hasPrefix:@"OBJC_"]) { printf("metaclass %s [%s]\n", n.UTF8String, who); continue; }
		if (in(a, "__TEXT", "__text")) { printf("function %s [%s]\n", n.UTF8String, who); continue; } if (in(a, "__TEXT", "__const")) { printf("constant %s [%s]\n", n.UTF8String, who); continue; }
		id o = nil; Dl_info i; BOOL str = safe(a, &o, 8) && o && dladdr((void *)o, &i) && in((void *)o, "__DATA_CONST", "__cfstring") | in((void *)o, "__AUTH_CONST", "__cfstring") | in((void *)o, "__DATA", "__cfstring"); printf("data %s [%s]", n.UTF8String, who); if (str) { printf(" string of length %lu", (unsigned long)[o length]); NSString *k = [n hasPrefix:@"k"] ? [n substringFromIndex:1] : n; NSRange x = [k rangeOfString:@"Key"]; NSString *t = x.length ? [k substringFromIndex:NSMaxRange(x)] : k, *u = [n hasPrefix:@"PODContentDomain"] ? [n substringFromIndex:16] : t; NSString *bundle = [@"com.apple." stringByAppendingString:lib.lastPathComponent];
			NSMutableOrderedSet *g = [NSMutableOrderedSet orderedSetWithObjects:n, k, t, u, bundle, nil]; if (t.length) [g addObject:[[t substringToIndex:1].lowercaseString stringByAppendingString:[t substringFromIndex:1]]]; if (u.length) [g addObject:[[u substringToIndex:1].lowercaseString stringByAppendingString:[u substringFromIndex:1]]]; for (NSString *y in g) if ([o isEqual:y]) printf(" [equal to %s]", y.UTF8String); } puts(""); }
	puts("== end"); return 0; } }
