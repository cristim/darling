// Prints the values of exported, publicly documented constants of macOS libraries, and what DCDevice's two public
// methods do on an unsupported machine. Everything is looked up by name with dlsym(); no Apple code is read.
// usage: constants LIBRARY string|cgfloat NAME...   |   constants LIBRARY dcdevice
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

typedef const void *CFTypeRef;
static void *lib;
static void *need(void *h, const char *name) {
    void *p = dlsym(h, name);
    if (!p) printf("MISSING %s\n", name);
    return p;
}
static void print_string(const char *name, CFTypeRef s) {
    unsigned char (*get)(CFTypeRef, char *, long, unsigned) = need(RTLD_DEFAULT, "CFStringGetCString");
    char text[512];
    if (s && get && get(s, text, sizeof text, 0x08000100)) printf("VALUE %s = \"%s\"\n", name, text);
    else printf("VALUE %s = (unreadable, %p)\n", name, s);
}

static int dcdevice(void) {
    void *(*cls)(const char *) = need(RTLD_DEFAULT, "objc_getClass");
    void *(*sel)(const char *) = need(RTLD_DEFAULT, "sel_registerName");
    void *msg = need(RTLD_DEFAULT, "objc_msgSend");
    void *(*alloc_pool)(void) = need(RTLD_DEFAULT, "objc_autoreleasePoolPush");
    const char *(*label)(void *) = need(RTLD_DEFAULT, "dispatch_queue_get_label");
    void *(*retain)(void *) = need(RTLD_DEFAULT, "objc_retain");
    if (!cls || !sel || !msg || !alloc_pool || !label || !retain) return 2;
    alloc_pool();
    void *c = cls("DCDevice");
    if (!c) { printf("MISSING class DCDevice\n"); return 2; }
    void *device = ((void *(*)(void *, void *))msg)(c, sel("currentDevice"));
    printf("VALUE isSupported = %d\n", ((signed char (*)(void *, void *))msg)(device, sel("isSupported")));
    __block volatile int called = 0;
    __block int inside = 1;
    __block int was_inside = 0;
    __block void *err = NULL;
    __block void *tok = NULL;
    static char queue[128];
    void (^handler)(void *, void *) = ^(void *token, void *error) {
        was_inside = inside;
        tok = token;
        err = error ? retain(error) : NULL;
        const char *l = label(NULL);
        strncpy(queue, l ? l : "(none)", sizeof queue - 1);
        called = 1;
    };
    ((void (*)(void *, void *, void *))msg)(device, sel("generateTokenWithCompletionHandler:"), (void *)handler);
    inside = 0;
    for (int i = 0; i < 200 && !called; i++) usleep(100000);
    if (!called) { printf("VALUE handler = not called within 20 s\n"); return 0; }
    printf("VALUE handler called %s, on queue \"%s\", token %s\n", was_inside ? "before the method returned" : "later", queue,
           tok ? "given" : "nil");
    if (err) {
        print_string("error domain", ((void *(*)(void *, void *))msg)(err, sel("domain")));
        printf("VALUE error code = %ld\n", ((long (*)(void *, void *))msg)(err, sel("code")));
    } else printf("VALUE error = nil\n");
    return 0;
}

int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IOLBF, 0);
    printf("GUESTBATCH-CONSTANTS\n");
    if (argc < 3) return 2;
    lib = dlopen(argv[1], RTLD_NOW);
    if (!lib) { printf("dlopen: %s\n", dlerror()); return 2; }
    for (unsigned i = 0; i < _dyld_image_count(); i++)
        if (!strcmp(_dyld_get_image_name(i), argv[1])) printf("LOADED %s\n", argv[1]);
    int bad = 0;
    if (!strcmp(argv[2], "dcdevice")) bad = dcdevice();
    else
        for (int i = 3; i < argc; i++) {
            void *p = need(lib, argv[i]);
            if (!p) continue;
            if (!strcmp(argv[2], "cgfloat")) printf("VALUE %s = %.17g\n", argv[i], *(double *)p);
            else print_string(argv[i], *(CFTypeRef *)p);
        }
    if (!bad) printf("VALID\n");
    return bad;
}
