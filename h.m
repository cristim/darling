#import <Foundation/Foundation.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/hidsystem/IOHIDLib.h>
#include <IOKit/hidsystem/IOHIDEventSystemClient.h>
#include <dlfcn.h>
#include <mach/mach_time.h>
#include <objc/runtime.h>
typedef void *C;
#define F(r, n, ...) r (*n)(__VA_ARGS__) = dlsym(RTLD_DEFAULT, #n)
@interface Gone : NSObject @end
@implementation Gone - (void)dealloc { printf("HI   captured object released\n"); } @end
static int calls;
static void old(void *t, void *r, void *s, void *e) { printf("HI   callback %p %p sender %s event %s\n", t, r, s ? object_getClassName((__bridge id)s) : "nil", e ? "set" : "nil"); }
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool {
	F(C, IOHIDEventSystemClientCreateWithType, C, int, C); F(void, IOHIDEventSystemClientRegisterEventBlock, C, id, C, C); F(void, IOHIDEventSystemClientUnregisterEventBlock, C, id, C, C); F(void, IOHIDEventSystemClientRegisterEventCallback, C, C, C, C);
	F(void, IOHIDEventSystemClientScheduleWithDispatchQueue, C, dispatch_queue_t); F(void, IOHIDEventSystemClientUnscheduleFromDispatchQueue, C, dispatch_queue_t); F(void, IOHIDEventSystemClientDispatchEvent, C, C); F(C, IOHIDEventCreateKeyboardEvent, C, uint64_t, uint32_t, uint32_t, Boolean, uint32_t); F(C, IOHIDEventSystemClientCopyServices, C);
	printf("HI names block %d unregister %d unschedule %d dispatch %d\n", !!IOHIDEventSystemClientRegisterEventBlock, !!IOHIDEventSystemClientUnregisterEventBlock, !!IOHIDEventSystemClientUnscheduleFromDispatchQueue, !!IOHIDEventSystemClientDispatchEvent);
	dispatch_queue_t q = dispatch_queue_create("hid", NULL);
	for (int type = 0; type < 5; type++) @autoreleasepool {
		C c = IOHIDEventSystemClientCreateWithType(NULL, type, NULL); printf("HI type %d client %s\n", type, c ? "made" : "nil"); if (!c) continue;
		@autoreleasepool { Gone *g = [Gone new]; void (^b)(C, C, C, C) = ^(C t, C r, C s, C e) { (void)g; calls++; const char *cs = s ? object_getClassName((__bridge id)s) : "nil"; printf("HI   block %p %p %s %s\n", t, r, cs, e ? object_getClassName((__bridge id)e) : "nil"); }; IOHIDEventSystemClientRegisterEventBlock(c, b, (C)0x1111, (C)0x2222); IOHIDEventSystemClientRegisterEventCallback(c, old, (C)0x3333, (C)0x4444); }
		IOHIDEventSystemClientScheduleWithDispatchQueue(c, q); id sv = CFBridgingRelease(IOHIDEventSystemClientCopyServices(c)); printf("HI   services %lu\n", (unsigned long)[sv count]);
		void (^send)(const char *) = ^(const char *w) { int before = calls; for (int d = 1; d >= 0; d--) { C e = IOHIDEventCreateKeyboardEvent(NULL, mach_absolute_time(), 7, 0x68, d, 0); IOHIDEventSystemClientDispatchEvent(c, e); CFRelease(e); } usleep(700000); printf("HI   %s: %d calls\n", w, calls - before); };
		send("scheduled"); IOHIDEventSystemClientUnscheduleFromDispatchQueue(c, q); send("unscheduled"); IOHIDEventSystemClientScheduleWithDispatchQueue(c, q); send("again"); IOHIDEventSystemClientUnscheduleFromDispatchQueue(c, dispatch_get_main_queue()); send("other queue unscheduled"); IOHIDEventSystemClientUnscheduleFromDispatchQueue(c, q); printf("HI   release client\n"); CFRelease(c); usleep(200000); }
	puts("HI end"); } }
