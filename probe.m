// Looks up two names that Preview's main executable imports. Prints results only: no text, no bytes, no call.
#import <AppKit/AppKit.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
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

// For a data symbol that should hold a CFString. Prints whether it does and how it compares with our guess.
static int stringMatches(const char *label, const void *symbol, CFStringRef guess) {
    if (symbol == NULL) {
        printf("SY %s found no\n", label);
        return 0;
    }
    if (strcmp(regionKind(symbol), "executable") == 0) {
        printf("SY %s found yes, in an executable region, not read\n", label);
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

    // Controls: without an executable function, a writable variable and a matching constant the run is void.
    void *beep = dlsym(appkit, "NSBeep");
    void *app = dlsym(appkit, "NSApp");
    const char *beepKind = beep ? regionKind(beep) : "not found";
    const char *appKind = app ? regionKind(app) : "not found";
    printf("SY control NSBeep %s\n", beepKind);
    printf("SY control NSApp %s\n", appKind);
    int constant = stringMatches("control kCFRunLoopDefaultMode", dlsym(foundation, "kCFRunLoopDefaultMode"),
                                 CFSTR("kCFRunLoopDefaultMode"));
    if (strcmp(beepKind, "executable") != 0 || strcmp(appKind, "writable") != 0 || !constant) {
        puts("SY run void: a control failed");
        return 1;
    }

    void *lock = dlsym(appkit, "_NSAppKitGlobalLock");
    printf("SY _NSAppKitGlobalLock found %s", lock ? "yes" : "no");
    if (lock != NULL)
        printf(", %s region", regionKind(lock));
    printf("\n");

    stringMatches("kC3DIOSceneSourceTriggerOptionsForRealtimeViewer",
                  dlsym(quartz, "kC3DIOSceneSourceTriggerOptionsForRealtimeViewer"),
                  CFSTR("kC3DIOSceneSourceTriggerOptionsForRealtimeViewer"));
    puts("SY done");
    return 0;
}
