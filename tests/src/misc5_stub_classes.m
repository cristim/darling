// Copyright (C) 2026 Darling Team
// _NSPersistenceUtilities (CoreData) exists as an NSObject subclass.
// marker: MISC5_STUB_CLASSES_V1
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <stdio.h>
#include <objc/runtime.h>

static int checkClass(const char *image, const char *name)
{
    if (!dlopen(image, RTLD_LAZY)) {
        fprintf(stderr, "MISC5_STUB_CLASSES_V1: cannot load %s\n", image);
        return 0;
    }
    Class c = objc_getClass(name);
    if (!c) {
        fprintf(stderr, "MISC5_STUB_CLASSES_V1: class %s missing\n", name);
        return 0;
    }
    if (class_getSuperclass(c) != [NSObject class]) {
        fprintf(stderr, "MISC5_STUB_CLASSES_V1: %s superclass is not NSObject\n", name);
        return 0;
    }
    printf("%s ok\n", name);
    return 1;
}

int main(void)
{
    @autoreleasepool {
        int ok = 1;
        ok &= checkClass("/System/Library/Frameworks/CoreData.framework/CoreData", "_NSPersistenceUtilities");
        if (!ok)
            return 1;
        puts("MISC5_STUB_CLASSES_V1 PASS");
    }
    return 0;
}
