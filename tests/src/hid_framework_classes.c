// The private HID framework loads from its install path and defines its five classes
// itself, as direct subclasses of NSObject. A copy from the dyld shared cache has the
// same path, so an image with MH_DYLIB_IN_CACHE fails the test.
#include <dlfcn.h>
#include <mach-o/loader.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>

#define PATH "/System/Library/PrivateFrameworks/HID.framework/Versions/A/HID"

#ifndef MH_DYLIB_IN_CACHE
#define MH_DYLIB_IN_CACHE 0x80000000u
#endif

int main(void)
{
    static const char *const classes[] = {
        "HIDEventSystemClient", "HIDManager", "HIDTimeSync", "HIDUserDevice", "HIDVirtualEventService"
    };
    int failures = 0;

    if (!dlopen(PATH, RTLD_NOW)) {
        fprintf(stderr, "FAIL: %s\n", dlerror());
        return 1;
    }
    for (size_t i = 0; i < sizeof classes / sizeof *classes; i++) {
        Class cls = objc_getClass(classes[i]);
        Class super = cls ? class_getSuperclass(cls) : Nil;
        const char *image = cls ? class_getImageName(cls) : NULL;

        if (!image || !strstr(image, PATH) || !super || strcmp(class_getName(super), "NSObject") != 0) {
            fprintf(stderr, "FAIL: class %s (image %s)\n", classes[i], image ? image : "none");
            failures++;
            continue;
        }

        Dl_info info;

        if (!dladdr((const void *)cls, &info) || (((const struct mach_header *)info.dli_fbase)->flags & MH_DYLIB_IN_CACHE)) {
            fprintf(stderr, "FAIL: class %s comes from the dyld shared cache\n", classes[i]);
            failures++;
        }
    }
    if (failures == 0) {
        puts("PASS");
    }
    return failures ? 1 : 0;
}
