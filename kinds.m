// For each named symbol: is it a class, a string constant, a number or a function? Reads names.tsv.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <objc/runtime.h>
#include <sys/wait.h>
#include <unistd.h>
static void one(char k, const char *n, const char *path) {
    void *h = dlopen(path, RTLD_NOW); if (!h) { printf("KND %s no library: %.120s\n", n, dlerror()); return; }
    if (k == 'C') { Class c = objc_getClass(n); if (!c) { printf("KND %s class missing\n", n); return; }
        printf("KND %s class size %zu", n, class_getInstanceSize(c)); for (Class s = class_getSuperclass(c); s; s = class_getSuperclass(s)) printf(" < %s", class_getName(s));
        for (NSString *p in @[@"NSCopying", @"NSMutableCopying", @"NSSecureCoding"]) if ([c conformsToProtocol:NSProtocolFromString(p)]) printf(" %s", p.UTF8String); printf("\n"); return; }
    void *p = dlsym(h, n); if (!p) { printf("KND %s missing\n", n); return; }
    mach_vm_address_t a = (mach_vm_address_t)p; vm_region_basic_info_data_64_t i; mach_msg_type_number_t c = VM_REGION_BASIC_INFO_COUNT_64; mach_port_t o; vm_address_t va = (vm_address_t)a; vm_size_t vs = 0;
    vm_region_64(mach_task_self(), &va, &vs, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&i, &c, &o); if (i.protection & VM_PROT_EXECUTE) { printf("KND %s code\n", n); return; }
    unsigned long long v; memcpy(&v, p, 8); double d; memcpy(&d, p, 8); printf("KND %s data %016llx double %g\n", n, v, d); fflush(stdout);
    if (v > 0x100000000ULL && !(v & 7)) { vm_address_t w = (vm_address_t)v; vs = 0; c = VM_REGION_BASIC_INFO_COUNT_64; if (vm_region_64(mach_task_self(), &w, &vs, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&i, &c, &o) || w > v || !(i.protection & VM_PROT_READ)) return; id x = (__bridge id)(void *)v; if ([x isKindOfClass:[NSString class]]) printf("KND %s = \"%s\"\n", n, [x UTF8String]); else printf("KND %s = object %s %s\n", n, object_getClassName(x), [[x description] UTF8String]); }
}
int main(void) { setvbuf(stdout, NULL, _IOLBF, 0); @autoreleasepool {
    NSArray *rows = [[NSString stringWithContentsOfFile:@"names.tsv" encoding:NSUTF8StringEncoding error:NULL] componentsSeparatedByString:@"\n"]; NSMutableDictionary *by = [NSMutableDictionary dictionary];
    for (NSString *r in rows) { NSArray *f = [r componentsSeparatedByString:@"\t"]; if (f.count == 3) { if (!by[f[2]]) by[f[2]] = [NSMutableArray array]; [by[f[2]] addObject:f]; } }
    for (NSString *path in [by.allKeys sortedArrayUsingSelector:@selector(compare:)]) { NSArray *l = by[path]; NSUInteger i = 0; while (i < l.count) { int fd[2]; pipe(fd); fflush(stdout); pid_t p = fork(); // a new process for the rest of a library after a crash
        if (!p) { close(fd[0]); for (NSUInteger j = i; j < l.count; j++) { write(fd[1], "x", 1); alarm(20); one([l[j][0] characterAtIndex:0], [l[j][1] UTF8String], [path fileSystemRepresentation]); fflush(stdout); } _exit(0); }
        close(fd[1]); char b; NSUInteger done = 0; while (read(fd[0], &b, 1) == 1) done++; close(fd[0]); int s; waitpid(p, &s, 0); i += done ?: 1; if (WIFSIGNALED(s)) printf("KND %s signal %d\n", [l[i - 1][1] UTF8String], WTERMSIG(s)); } }
    printf("KND end\n"); } }
