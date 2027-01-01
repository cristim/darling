// Asks one thing about a name that Preview's main executable imports, the variable _NSAppKitGlobalLock of AppKit:
// is it nil before and after [NSApplication sharedApplication], and what kind of lock does it hold. Prints
// results only: no address, no bytes and no class name other than NSRecursiveLock and NSLock.
//
// The value may not be an object, so every question runs in a child, which is this program run again. A child
// that dies by a signal means "not an object". A crash is reliable only for some bad values: "not an object" is
// evidence, and an unexpected "something else" is no proof of an object.
#import <AppKit/AppKit.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <fcntl.h>
#include <mach-o/getsect.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

#define RESULT_FD 3
#define CHILD_SECONDS 15

// The variables of the controls.
static void *ownVariable;

static void tell(char letter) {
    if (write(RESULT_FD, &letter, 1) != 1)
        _exit(2);
}

// The child: "probe before|after target".
static int child(const char *state, const char *target) {
    @autoreleasepool {
        void **variable = &ownVariable;

        if (strcmp(state, "after") == 0) {
            [NSApplication sharedApplication];
            tell('A');
        }
        if (strcmp(target, "real") == 0) {
            void *appkit = dlopen("/System/Library/Frameworks/AppKit.framework/AppKit", RTLD_NOW);
            variable = appkit ? (void **) dlsym(appkit, "_NSAppKitGlobalLock") : NULL;
            if (variable == NULL)
                return 2;
        } else if (strcmp(target, "recursive") == 0) {
            ownVariable = [[NSRecursiveLock alloc] init];
        } else if (strcmp(target, "plain") == 0) {
            ownVariable = [[NSLock alloc] init];
        } else if (strcmp(target, "object") == 0) {
            ownVariable = [[NSObject alloc] init];
        } else if (strcmp(target, "value") == 0) {
            ownVariable = (void *) (uintptr_t) 0x32AAABA7; // what a pthread mutex starts with
        } else {
            return 2;
        }

        void *value = *variable;
        if (value == NULL) {
            tell('N');
            return 0;
        }
        tell('P');

        // Read through the value first: a number that is no address dies here, and is not taken for a tagged
        // pointer by the runtime.
        volatile uintptr_t first = *(volatile uintptr_t *) value;
        (void) first;

        Class cls = object_getClass((id) value);
        BOOL conforms = NO;
        for (Class each = cls; each != Nil && !conforms; each = class_getSuperclass(each))
            conforms = class_conformsToProtocol(each, @protocol(NSLocking));
        tell(conforms ? 'Y' : 'n');
        tell(cls == [NSRecursiveLock class] ? 'R' : cls == [NSLock class] ? 'L' : 'E');
    }
    return 0;
}

// Runs a child and puts what it found into text.
static void ask(const char *program, const char *state, const char *target, char *text, size_t length) {
    int ends[2];
    posix_spawn_file_actions_t actions;
    char *arguments[] = { (char *) program, (char *) state, (char *) target, NULL };
    pid_t pid;
    char letters[8] = "";
    int status = 0;
    int timedOut = 0;

    snprintf(text, length, "no child");
    if (pipe(ends) != 0)
        return;
    posix_spawn_file_actions_init(&actions);
    posix_spawn_file_actions_adddup2(&actions, ends[1], RESULT_FD);
    // A dying child must not write names into the log.
    posix_spawn_file_actions_addopen(&actions, STDOUT_FILENO, "/dev/null", O_WRONLY, 0);
    posix_spawn_file_actions_addopen(&actions, STDERR_FILENO, "/dev/null", O_WRONLY, 0);
    int failed = posix_spawn(&pid, program, &actions, NULL, arguments, environ);
    posix_spawn_file_actions_destroy(&actions);
    close(ends[1]);
    if (failed) {
        close(ends[0]);
        return;
    }
    for (int tick = 0; waitpid(pid, &status, WNOHANG) == 0; tick++) {
        if (tick == CHILD_SECONDS * 10) {
            kill(pid, SIGKILL);
            waitpid(pid, &status, 0);
            timedOut = 1;
            break;
        }
        usleep(100000);
    }
    ssize_t got = read(ends[0], letters, sizeof letters - 1);
    letters[got > 0 ? got : 0] = '\0';
    close(ends[0]);

    const char *answer = letters;
    if (strcmp(state, "after") == 0) {
        if (*answer != 'A') {
            snprintf(text, length, "sharedApplication did not run (%s)",
                     timedOut ? "time limit" : WIFSIGNALED(status) ? "signal" : "exit");
            return;
        }
        answer++;
    }
    if (timedOut)
        snprintf(text, length, "no answer (time limit)");
    else if (answer[0] == 'N' && WIFEXITED(status))
        snprintf(text, length, "nil");
    else if (answer[0] == 'P' && WIFSIGNALED(status))
        snprintf(text, length, "not nil, not an object");
    else if (answer[0] == 'P' && WIFEXITED(status) && WEXITSTATUS(status) == 0 && answer[1] && answer[2])
        snprintf(text, length, "not nil, conforms to NSLocking %s, %s", answer[1] == 'Y' ? "yes" : "no",
                 answer[2] == 'R' ? "NSRecursiveLock" : answer[2] == 'L' ? "NSLock" : "something else");
    else
        snprintf(text, length, "no answer (child failed)");
}

// The place check of the earlier run: outside __TEXT,__text of its image, in a writable region.
static int isWritableData(const void *address) {
    Dl_info image;
    unsigned long size = 0;

    if (dladdr(address, &image) == 0 || image.dli_fbase == NULL)
        return 0;
    const uint8_t *text = getsectiondata((const struct mach_header_64 *) image.dli_fbase, "__TEXT", "__text", &size);
    if (text == NULL || ((const uint8_t *) address >= text && (const uint8_t *) address < text + size))
        return 0;

    mach_vm_address_t start = (mach_vm_address_t) (uintptr_t) address;
    mach_vm_size_t regionSize = 0;
    vm_region_basic_info_data_64_t info;
    mach_msg_type_number_t count = VM_REGION_BASIC_INFO_COUNT_64;
    mach_port_t object = MACH_PORT_NULL;

    return mach_vm_region(mach_task_self(), &start, &regionSize, VM_REGION_BASIC_INFO_64, (vm_region_info_t) &info,
                          &count, &object) == KERN_SUCCESS
        && start <= (mach_vm_address_t) (uintptr_t) address && (info.protection & VM_PROT_WRITE);
}

int main(int argc, char **argv) {
    if (argc == 3)
        return child(argv[1], argv[2]);
    setvbuf(stdout, NULL, _IONBF, 0);

    static const char *const controls[][3] = {
        { "before", "recursive", "not nil, conforms to NSLocking yes, NSRecursiveLock" },
        { "before", "plain", "not nil, conforms to NSLocking yes, NSLock" },
        { "before", "object", "not nil, conforms to NSLocking no, something else" },
        { "before", "value", "not nil, not an object" },
    };
    char text[128];
    int off = 0;

    for (size_t i = 0; i < sizeof controls / sizeof *controls; i++) {
        ask(argv[0], controls[i][0], controls[i][1], text, sizeof text);
        printf("SY control %s: %s\n", controls[i][1], text);
        off |= strcmp(text, controls[i][2]) != 0;
    }
    void *appkit = dlopen("/System/Library/Frameworks/AppKit.framework/AppKit", RTLD_NOW);
    void *variable = appkit ? dlsym(appkit, "_NSAppKitGlobalLock") : NULL;
    int place = variable != NULL && isWritableData(variable);
    printf("SY control place: %s\n", place ? "not in __text, writable" : "off");
    if (off || !place) {
        puts("SY void: a control failed");
        return 1;
    }

    ask(argv[0], "before", "real", text, sizeof text);
    printf("SY _NSAppKitGlobalLock before sharedApplication: %s\n", text);
    ask(argv[0], "after", "real", text, sizeof text);
    printf("SY _NSAppKitGlobalLock after sharedApplication: %s\n", text);
    puts("SY done");
    return 0;
}
