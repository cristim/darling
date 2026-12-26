// Public runtime API only: three private methods that News calls, and how they behave.
#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <dlfcn.h>
static void list(const char *name, const char *match) { Class c = objc_getClass(name); if (!c) { printf("no class %s\n", name); return; } printf("class %s superclass %s\n", name, class_getName(class_getSuperclass(c)));
	for (int meta = 0; meta < 2; meta++) { unsigned k; Method *m = class_copyMethodList(meta ? object_getClass(c) : c, &k); for (unsigned i = 0; i < k; i++) if (!match || strcasestr(sel_getName(method_getName(m[i])), match)) printf("  %c[%s %s] %s\n", meta ? '+' : '-', name, sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i])); }
	unsigned k; objc_property_t *p = class_copyPropertyList(c, &k); if (!match) for (unsigned i = 0; i < k; i++) printf("  @property %s %s\n", property_getName(p[i]), property_getAttributes(p[i])); }
#define TRY(what, ...) @try { __VA_ARGS__; } @catch (NSException *e) { printf("%s raised %s: %s\n", what, e.name.UTF8String, e.reason.UTF8String); }
static id make(NSString *b) { return ((id (*)(id, SEL, id))objc_msgSend)([UNUserNotificationCenter alloc], sel_registerName("initWithBundleIdentifier:"), b); }
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	printf("== notifications\n"); list("UNUserNotificationCenter", "bundle"); list("UNUserNotificationCenter", "init"); 
	__block id one = nil, two = nil;
	TRY("init app", one = make(@"com.apple.news"); two = make(@"com.apple.news"));
	printf("made %s same %d\n", object_getClassName(one), one == two); if ([one respondsToSelector:sel_registerName("bundleIdentifier")]) printf("bundleIdentifier %s\n", [[one valueForKey:@"bundleIdentifier"] UTF8String]);
	TRY("init nil", printf("nil gives %s\n", object_getClassName(make(nil)))); TRY("init unknown", printf("unknown gives %s\n", object_getClassName(make(@"no.such.app"))));
	dispatch_semaphore_t s = dispatch_semaphore_create(0);
	for (NSString *b in @[@"com.apple.news", @"no.such.app"]) { TRY("settings", [make(b) getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *x) { printf("settings %s: status %ld\n", b.UTF8String, (long)x.authorizationStatus); dispatch_semaphore_signal(s); }]; printf("answered %d\n", !dispatch_semaphore_wait(s, dispatch_time(0, 5e9))));
		TRY("pending", [make(b) getPendingNotificationRequestsWithCompletionHandler:^(NSArray *x) { printf("pending %s: %lu\n", b.UTF8String, (unsigned long)x.count); dispatch_semaphore_signal(s); }]; printf("answered %d\n", !dispatch_semaphore_wait(s, dispatch_time(0, 5e9)))); }
	printf("== xpc\n"); list("NSXPCConnection", "init"); list("NSXPCConnection", "transport"); list("NSXPCConnection", "connection");
	TRY("custom transport nil", id c = ((id (*)(id, SEL, id))objc_msgSend)([NSXPCConnection alloc], sel_registerName("_initWithCustomTransport:"), nil); printf("custom transport nil gives %s\n", object_getClassName(c)));
	TRY("custom transport object", id c = ((id (*)(id, SEL, id))objc_msgSend)([NSXPCConnection alloc], sel_registerName("_initWithCustomTransport:"), [NSObject new]); printf("custom transport NSObject gives %s\n", object_getClassName(c)));
	for (int i = 0; i < 2; i++) { unsigned k; Protocol *__unsafe_unretained *p = objc_copyProtocolList(&k); for (unsigned j = 0; j < k; j++) if (strcasestr(protocol_getName(p[j]), "XPC") && strcasestr(protocol_getName(p[j]), "Transport")) { printf("protocol %s\n", protocol_getName(p[j])); for (int r = 0; r < 2; r++) { unsigned q; struct objc_method_description *d = protocol_copyMethodDescriptionList(p[j], r, YES, &q); for (unsigned y = 0; y < q; y++) printf("  %s %s %s\n", r ? "required" : "optional", sel_getName(d[y].name), d[y].types); } } break; }
	printf("== runningboard\n"); dlopen("/System/Library/PrivateFrameworks/RunningBoardServices.framework/RunningBoardServices", RTLD_NOW); list("RBSAcquisitionCompletionAttribute", NULL);
	Class a = objc_getClass("RBSAcquisitionCompletionAttribute"); for (unsigned long v = 0; v < 5; v++) TRY("policy", id x = ((id (*)(id, SEL, unsigned long))objc_msgSend)(a, sel_registerName("attributeWithCompletionPolicy:"), v); id y = ((id (*)(id, SEL, unsigned long))objc_msgSend)(a, sel_registerName("attributeWithCompletionPolicy:"), v); printf("policy %lu: %s | equal %d same %d\n", v, [x description].UTF8String, [x isEqual:y], x == y));
} return 0; }
