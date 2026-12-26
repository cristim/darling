// Black-box runtime facts about exported names: public dlopen/dlsym, objc runtime and mach_vm API only.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <objc/runtime.h>
int main(int argc, char **argv)
{
    @autoreleasepool {
        if (argc != 4) return 2;
        if (!dlopen(argv[1], RTLD_NOW)) { printf("DLOPEN-FAIL %s\n", dlerror()); return 3; }
        if (!strcmp(argv[2], "class")) {
            Class c = objc_getClass(argv[3]);
            if (!c) { printf("NOCLASS %s\n", argv[3]); return 4; }
            printf("CLASS %s size=%zu chain=", argv[3], class_getInstanceSize(c));
            for (Class s = class_getSuperclass(c); s; s = class_getSuperclass(s)) printf("%s ", class_getName(s));
            printf("\n");
            return 0;
        }
        void *p = dlsym(RTLD_DEFAULT, argv[3]);
        if (!p) { printf("NOSYM %s\n", argv[3]); return 5; }
        mach_vm_address_t a = (mach_vm_address_t)p;
        mach_vm_size_t size = 0;
        vm_region_basic_info_data_64_t info;
        mach_msg_type_number_t n = VM_REGION_BASIC_INFO_COUNT_64;
        mach_port_t obj;
        if (mach_vm_region(mach_task_self(), &a, &size, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&info, &n, &obj)) return 6;
        BOOL code = (info.protection & VM_PROT_EXECUTE) != 0;
        printf("SYM %s kind=%s\n", argv[3], code ? "function" : "data");
        fflush(stdout);
        if (code) return 0;
        id v = *(__unsafe_unretained id *)p;
        printf("VALUE %s isString=%d value=%s\n", argv[3], [v isKindOfClass:[NSString class]], [[v description] UTF8String]);
    }
    return 0;
}
