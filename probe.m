// Runtime facts about exported names: objc superclass chains, and NSString values of symbols outside __TEXT.
// A symbol in __TEXT is reported as code or read-only data and is never read.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>
#include <mach-o/loader.h>
#include <objc/runtime.h>
int main(int argc, char **argv)
{
    @autoreleasepool {
        char path[512];
        if (argc != 4) return 2;
        snprintf(path, sizeof path, "/System/Library/PrivateFrameworks/%s.framework/%s", argv[1], argv[1]);
        if (!dlopen(path, RTLD_NOW)) { printf("DLOPEN-FAIL %s\n", argv[1]); return 3; }
        if (!strcmp(argv[2], "class")) {
            Class c = objc_getClass(argv[3]);
            if (!c) { printf("NOCLASS %s\n", argv[3]); return 0; }
            printf("CLASS %s chain=", argv[3]);
            for (Class s = class_getSuperclass(c); s; s = class_getSuperclass(s)) printf("%s ", class_getName(s));
            printf("\n");
            return 0;
        }
        void *p = dlsym(RTLD_DEFAULT, argv[3]);
        Dl_info i;
        if (!p || !dladdr(p, &i)) { printf("NOSYM %s\n", argv[3]); return 0; }
        unsigned long n = 0;
        uint8_t *t = getsegmentdata((const struct mach_header_64 *)i.dli_fbase, "__TEXT", &n);
        BOOL text = !t || ((uint8_t *)p >= t && (uint8_t *)p < t + n);
        printf("SYM %s %s\n", argv[3], text ? "TEXT" : "DATA");
        fflush(stdout);
        if (text) return 0;
        id v = *(__unsafe_unretained id *)p;
        if ([v isKindOfClass:[NSString class]]) printf("STRING %s = %s\n", argv[3], [v UTF8String]);
        else printf("NOTSTRING %s\n", argv[3]);
    }
    return 0;
}
