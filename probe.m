// How NSXPCConnection keeps its delegate: named selectors and behaviour only.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
static int deallocs;
@interface Del : NSObject @end
@implementation Del - (void)dealloc { deallocs++; [super dealloc]; } @end
static void enc(Class c, const char *s) {
    Method m = class_getInstanceMethod(c, sel_registerName(s));
    printf("%s %s: %s\n", class_getName(c), s, m ? method_getTypeEncoding(m) : "absent");
}
int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    printf("macOS %s\n", [[[NSProcessInfo processInfo] operatingSystemVersionString] UTF8String]);
    for (Class c in @[[NSXPCConnection class], [NSXPCListener class]]) {
        enc(c, "delegate"); enc(c, "setDelegate:");
        objc_property_t p = class_getProperty(c, "delegate");
        printf("%s property: %s\n", class_getName(c), p ? property_getAttributes(p) : "none");
    }
    void *(*get)(id, SEL) = (void *(*)(id, SEL))objc_msgSend; void (*set)(id, SEL, id) = (void (*)(id, SEL, id))objc_msgSend;
    NSXPCConnection *x = [[NSXPCConnection alloc] initWithMachServiceName:@"com.example.none" options:0];
    if (![x respondsToSelector:@selector(setDelegate:)]) { printf("no setter\n"); return 0; }
    printf("initial: %s\n", get(x, @selector(delegate)) ? "non-nil" : "nil");
    Del *d;
    @autoreleasepool { d = [Del new]; set(x, @selector(setDelegate:), d); printf("round trip: %d\n", get(x, @selector(delegate)) == (void *)d); }
    @autoreleasepool { [d release]; }
    printf("deallocated after the owner's release: %d\n", deallocs);
    @autoreleasepool { void *g = get(x, @selector(delegate)); printf("then reads: %s\n", !g ? "nil (weak)" : g == (void *)d ? "the old pointer" : "other"); }
    if (deallocs) { set(x, @selector(setDelegate:), nil); printf("set nil: ok\n"); }
    return 0;
}
