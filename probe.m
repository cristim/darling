// How NAScheduler of NetAppsUtilities behaves, by name: selectors are the one that Home sends and our best guesses. Prints yes/no and counts only.
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/message.h>
#import <objc/runtime.h>
#define ID(o, s, ...) ((id (*)(id, SEL, ##__VA_ARGS__))objc_msgSend)
static void has(id o, const char *w, const char *s) { printf("%s %s: %d\n", w, s, [o respondsToSelector:sel_registerName(s)]); }
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    printf("load %d\n", dlopen("/System/Library/PrivateFrameworks/NetAppsUtilities.framework/NetAppsUtilities", RTLD_NOW) != NULL);
    Class c = objc_getClass("NAScheduler"); printf("class %d, superclass NSObject %d\n", c != Nil, class_getSuperclass(c) == NSObject.class);
    for (NSString *f in @[@"globalAsyncScheduler", @"mainThreadScheduler", @"immediateScheduler"]) {
        SEL s = NSSelectorFromString(f); has(c, "+", f.UTF8String); if (![c respondsToSelector:s]) continue;
        id a = ((id (*)(id, SEL))objc_msgSend)(c, s), b = ((id (*)(id, SEL))objc_msgSend)(c, s);
        printf("%s: object %d, same each time %d, is an NAScheduler %d\n", f.UTF8String, a != nil, a == b, [a isKindOfClass:c]);
        has(a, "-", "performBlock:"); has(a, "-", "afterDelay:performBlock:"); has(a, "-", "performCancelableBlock:");
        if ([a respondsToSelector:@selector(performBlock:)]) {
            __block int main = -1; __block unsigned qos = 0; __block BOOL ran = NO; dispatch_semaphore_t d = dispatch_semaphore_create(0);
            id r = nil; Method m = class_getInstanceMethod(object_getClass(a), @selector(performBlock:)); char t[8] = ""; if (m) method_getReturnType(m, t, 8);
            void (^k)(void) = ^{ main = NSThread.isMainThread; qos = qos_class_self(); ran = YES; dispatch_semaphore_signal(d); };
            if (t[0] == '@') r = ((id (*)(id, SEL, id))objc_msgSend)(a, @selector(performBlock:), k); else ((void (*)(id, SEL, id))objc_msgSend)(a, @selector(performBlock:), k);
            BOOL at = ran; for (int i = 0; i < 20 && !ran; i++) [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:.05]];
            printf("  performBlock: returns an object %d (value %d, responds to cancel %d), ran before returning %d, ran %d, on main thread %d, qos 0x%x\n", t[0] == '@', r != nil, [r respondsToSelector:@selector(cancel)], at, ran, main, qos);
        }
        SEL dl = sel_registerName("afterDelay:performBlock:");
        if ([a respondsToSelector:dl]) {
            __block double when = -1; __block int main = -1; NSDate *t0 = NSDate.date; Method m = class_getInstanceMethod(object_getClass(a), dl); char t[8] = ""; if (m) method_getReturnType(m, t, 8);
            void (^k)(void) = ^{ main = NSThread.isMainThread; when = -t0.timeIntervalSinceNow; };
            id r = nil; if (t[0] == '@') r = ((id (*)(id, SEL, double, id))objc_msgSend)(a, dl, .3, k); else ((void (*)(id, SEL, double, id))objc_msgSend)(a, dl, .3, k);
            for (int i = 0; i < 20 && when < 0; i++) [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:.05]];
            printf("  afterDelay: returns an object %d (responds to cancel %d), waited at least the delay %d, on main thread %d\n", r != nil, [r respondsToSelector:@selector(cancel)], when >= .3, main);
            if ([r respondsToSelector:@selector(cancel)]) {
                __block BOOL late = NO; id q = ((id (*)(id, SEL, double, id))objc_msgSend)(a, dl, .2, ^{ late = YES; }); [q performSelector:@selector(cancel)];
                [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:.5]]; printf("  a cancelled block ran %d\n", late);
            }
        }
    }
    printf("done\n"); return 0;
} }
