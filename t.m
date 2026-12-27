#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <malloc/malloc.h>
#include <objc/runtime.h>
#include <stdio.h>
static const char *names[] = { "_UIAXAssignFocusToItem", "_UISheetFormSize", "_UIShowContextMenuByBuildingFromView", 0 };
#include <mach-o/getsect.h>
static int isCode(const void *s) { Dl_info i; unsigned long z = 0; if (!dladdr(s, &i)) return 1; uint8_t *c = getsectiondata(i.dli_fbase, "__TEXT", "__text", &z); return c && (const uint8_t *)s >= c && (const uint8_t *)s < c + z; }
static int prot(void *a) { mach_vm_address_t p = (mach_vm_address_t)a; mach_vm_size_t n = 0; vm_region_submap_info_data_64_t i; mach_msg_type_number_t c = VM_REGION_SUBMAP_INFO_COUNT_64; natural_t d = 99; if (mach_vm_region_recurse(mach_task_self(), &p, &n, &d, (vm_region_recurse_info_t)&i, &c) || p > (mach_vm_address_t)a) return -1; return i.protection; }
static int readp(void *a, void *out, size_t n) { vm_size_t g = 0; return vm_read_overwrite(mach_task_self(), (vm_address_t)a, n, (vm_address_t)out, &g) == 0 && g == n; }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); if (!dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/UIKitCore.framework/UIKitCore", RTLD_NOW)) printf("AB no library\n"); void *constant = *(void **)(__bridge void *)@"x";
	for (int i = 0; names[i]; i++) { Class q = (__bridge Class)dlsym(RTLD_DEFAULT, [[@"OBJC_CLASS_$_" stringByAppendingString:@(names[i])] UTF8String]); void *s = dlsym(RTLD_DEFAULT, names[i]);
		if (q) { printf("AB class %s", names[i]); for (Class k = class_getSuperclass(q); k; k = class_getSuperclass(k)) printf(" : %s", class_getName(k)); printf(" |"); Protocol *p[] = { @protocol(NSCopying), @protocol(NSMutableCopying), @protocol(NSSecureCoding), @protocol(NSCoding), @protocol(NSFastEnumeration) }; for (int j = 0; j < 5; j++) if ([q conformsToProtocol:p[j]]) printf(" %s", protocol_getName(p[j])); printf("\n"); }
		if (!q && !s) { printf("AB missing %s\n", names[i]); continue; } if (!s) continue; Dl_info d; dladdr(s, &d); int r = prot(s); if (isCode(s)) { printf("AB function %s\n", names[i]); continue; } unsigned char y[16] = {0}; readp(s, y, 16);
		void *v = NULL, *isa = NULL; readp(s, &v, 8); printf("AB data %s bytes", names[i]); for (int k = 0; k < 16; k++) printf(" %02x", y[k]); if (v && readp(v, &isa, 8) && isa == constant) printf(" string '%s'", [(__bridge NSString *)v UTF8String]); else if (v && prot(v) > 0) { Dl_info e; if (dladdr(v, &e)) printf(" points to %s", e.dli_sname ?: "?"); id o = nil; if (isa && malloc_size(v)) { o = (__bridge id)v; printf(" object %s '%.80s'", object_getClassName(o), [[o description] UTF8String]); } } printf("\n"); }
	printf("AB end\n"); return 0; }
