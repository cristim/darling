// Looks up two names that Preview's main executable imports. Prints results only: no text, no bytes, no call.
#import <AppKit/AppKit.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <mach-o/getsect.h>
#include <stdio.h>
#include <string.h>

static const char *regionKind(const void *address) {
    mach_vm_address_t start = (mach_vm_address_t) (uintptr_t) address;
    mach_vm_size_t size = 0;
    vm_region_basic_info_data_64_t info;
    mach_msg_type_number_t count = VM_REGION_BASIC_INFO_COUNT_64;
    mach_port_t object = MACH_PORT_NULL;

    if (mach_vm_region(mach_task_self(), &start, &size, VM_REGION_BASIC_INFO_64, (vm_region_info_t) &info, &count, &object) != KERN_SUCCESS
        || start > (mach_vm_address_t) (uintptr_t) address)
        return "unknown";
    if (info.protection & VM_PROT_EXECUTE)
        return "executable";
    return (info.protection & VM_PROT_WRITE) ? "writable" : "read-only";
}

// Whether an address lies in the __TEXT,__text section of the image that contains it: 1 yes, 0 no, -1 not known.
// The protection of a region does not tell code from constant data in the shared cache.
static int inText(const void *address) {
    Dl_info image;
    unsigned long size = 0;

    if (dladdr(address, &image) == 0 || image.dli_fbase == NULL)
        return -1;
    const uint8_t *text = getsectiondata((const struct mach_header_64 *) image.dli_fbase, "__TEXT", "__text", &size);
    if (text == NULL)
        return -1;
    return (const uint8_t *) address >= text && (const uint8_t *) address < text + size;
}

static const char *kindOf(const void *address) {
    int text = address ? inText(address) : -1;

    if (address == NULL)
        return "not found";
    if (text < 0)
        return "unknown";
    if (text)
        return "in __text";
    return strcmp(regionKind(address), "writable") == 0 ? "not in __text, writable" : "not in __text, other";
}

// For a data symbol that should hold a CFString. Prints whether it does and how it compares with our guess.
static int stringMatches(const char *label, const void *symbol, CFStringRef guess) {
    if (symbol == NULL) {
        printf("SY %s found no\n", label);
        return 0;
    }
    if (inText(symbol) != 0) {
        printf("SY %s found yes, in __text or not known, not read\n", label);
        return 0;
    }
    CFTypeRef value = *(const CFTypeRef *) symbol;
    if (value == NULL || CFGetTypeID(value) != CFStringGetTypeID()) {
        printf("SY %s found yes, CFString no\n", label);
        return 0;
    }
    if (CFEqual(value, guess)) {
        printf("SY %s found yes, CFString yes, equals the guess yes\n", label);
        return 1;
    }
    printf("SY %s found yes, CFString yes, equals the guess no, length %ld\n", label, (long) CFStringGetLength(value));
    return 0;
}

int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);

    void *appkit = dlopen("/System/Library/Frameworks/AppKit.framework/AppKit", RTLD_NOW);
    void *quartz = dlopen("/System/Library/Frameworks/Quartz.framework/Quartz", RTLD_NOW);
    void *foundation = dlopen("/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation", RTLD_NOW);
    if (appkit == NULL || quartz == NULL || foundation == NULL) {
        puts("SY run void: a framework did not load");
        return 1;
    }

    // The two questions have their own controls, so that a failed one does not hide the other answer.
    const char *beep = kindOf(dlsym(appkit, "NSBeep"));
    const char *app = kindOf(dlsym(appkit, "NSApp"));
    const char *version = kindOf(dlsym(appkit, "NSAppKitVersionNumber"));
    printf("SY control NSBeep %s\n", beep);
    printf("SY control NSApp %s\n", app);
    printf("SY control NSAppKitVersionNumber %s\n", version);
    // The lock: NSBeep in __text, NSApp outside it and writable, the version number outside it.
    if (strcmp(beep, "in __text") != 0 || strcmp(app, "not in __text, writable") != 0
        || strncmp(version, "not in __text", strlen("not in __text")) != 0) {
        puts("SY lock void: a control failed");
    } else {
        void *lock = dlsym(appkit, "_NSAppKitGlobalLock");
        printf("SY _NSAppKitGlobalLock found %s", lock ? "yes" : "no");
        if (lock != NULL)
            printf(", %s", kindOf(lock));
        printf("\n");
    }

    // The constant: a public CFString must compare equal.
    if (!stringMatches("control kCFRunLoopDefaultMode", dlsym(foundation, "kCFRunLoopDefaultMode"),
                       CFSTR("kCFRunLoopDefaultMode"))) {
        puts("SY constant void: a control failed");
        puts("SY done");
        return 1;
    }
    stringMatches("kC3DIOSceneSourceTriggerOptionsForRealtimeViewer",
                  dlsym(quartz, "kC3DIOSceneSourceTriggerOptionsForRealtimeViewer"),
                  CFSTR("kC3DIOSceneSourceTriggerOptionsForRealtimeViewer"));
    puts("SY done");
    return 0;
}
