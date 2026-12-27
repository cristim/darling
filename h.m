#import <Foundation/Foundation.h>
#include <ApplicationServices/ApplicationServices.h>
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
	void (^post)(void) = ^{
		CGEventRef k = CGEventCreateKeyboardEvent(NULL, 0x40, true); CGEventPost(kCGHIDEventTap, k); CFRelease(k); k = CGEventCreateKeyboardEvent(NULL, 0x40, false); CGEventPost(kCGHIDEventTap, k); CFRelease(k); CGWarpMouseCursorPosition(CGPointMake(50, 50));
		io_connect_t con = 0; io_service_t svc = IOServiceGetMatchingService(0, IOServiceMatching("IOHIDSystem")); kern_return_t kr = IOServiceOpen(svc, mach_task_self(), kIOHIDParamConnectType, &con); NXEventData d = {0}; d.key.keyCode = 0x40; IOGPoint pt = {0}; kern_return_t pr = con ? IOHIDPostEvent(con, NX_KEYDOWN, pt, &d, kNXEventDataVersion, 0, 0) : -1; con ? IOHIDPostEvent(con, NX_KEYUP, pt, &d, kNXEventDataVersion, 0, 0) : 0;
		C (*mk)(CFAllocatorRef, CFDictionaryRef) = dlsym(RTLD_DEFAULT, "IOHIDUserDeviceCreate"); int (*rep)(C, const uint8_t *, CFIndex) = dlsym(RTLD_DEFAULT, "IOHIDUserDeviceHandleReport");
		static const uint8_t desc[] = {5,1,9,6,0xa1,1,5,7,0x19,0,0x29,0x73,0x15,0,0x26,0xff,0,0x75,8,0x95,1,0x81,0,0xc0}; C dev = mk ? mk(NULL, (__bridge CFDictionaryRef)@{@"ReportDescriptor": [NSData dataWithBytes:desc length:sizeof desc], @"VendorID": @1, @"ProductID": @2}) : NULL;
		printf("HI   post open %x post %x device %d\n", kr, pr, !!dev); if (dev) { usleep(500000); uint8_t r = 0x68; rep(dev, &r, 1); r = 0; rep(dev, &r, 1); }
	};
	dispatch_queue_t q = dispatch_queue_create("hid", NULL);
	for (int type = 0; type < 5; type++) @autoreleasepool {
		C c = IOHIDEventSystemClientCreateWithType(NULL, type, NULL); printf("HI type %d client %s\n", type, c ? "made" : "nil"); if (!c) continue;
		@autoreleasepool { Gone *g = [Gone new]; void (^b)(C, C, C, C) = ^(C t, C r, C s, C e) { (void)g; calls++; const char *cs = s ? object_getClassName((__bridge id)s) : "nil"; printf("HI   block %p %p %s %s\n", t, r, cs, e ? object_getClassName((__bridge id)e) : "nil"); }; IOHIDEventSystemClientRegisterEventBlock(c, b, (C)0x1111, (C)0x2222); IOHIDEventSystemClientRegisterEventCallback(c, old, (C)0x3333, (C)0x4444); }
		IOHIDEventSystemClientScheduleWithDispatchQueue(c, q); id sv = CFBridgingRelease(IOHIDEventSystemClientCopyServices(c)); printf("HI   services %lu\n", (unsigned long)[sv count]);
		void (^send)(const char *) = ^(const char *w) { int before = calls; for (int d = 1; d >= 0; d--) { C e = IOHIDEventCreateKeyboardEvent(NULL, mach_absolute_time(), 7, 0x68, d, 0); IOHIDEventSystemClientDispatchEvent(c, e); CFRelease(e); } usleep(700000); printf("HI   %s: %d calls\n", w, calls - before); };
		send("scheduled");
		if (post) post(); usleep(700000); printf("HI   posted: %d calls so far\n", calls);
		if (argc > 1) IOHIDEventSystemClientUnscheduleFromDispatchQueue(c, dispatch_get_main_queue()), send("other queue unscheduled"); else IOHIDEventSystemClientUnscheduleFromDispatchQueue(c, q), send("unscheduled"), IOHIDEventSystemClientUnscheduleFromDispatchQueue(c, q), puts("HI   twice is fine");
		printf("HI   release client\n"); CFRelease(c); usleep(200000); }
	{ C c = IOHIDEventSystemClientCreateWithType(NULL, 4, NULL); IOHIDEventSystemClientUnscheduleFromDispatchQueue(c, q); puts("HI unscheduled before a schedule"); CFRelease(c); } puts("HI end"); } }
