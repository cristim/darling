#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <stdio.h>
#define SHOW(e) do { @try { id v_ = (e); printf("P %s = %s <%s>\n", #e, [[v_ description] UTF8String], v_ ? object_getClassName(v_) : "nil"); } @catch (NSException *x) { printf("P %s raised %s: %s\n", #e, x.name.UTF8String, x.reason.UTF8String); } } while (0)
static void list(const char *name) {
	Class c = objc_getClass(name); if (!c) { printf("P no class %s\n", name); return; }
	printf("P class %s : %s\n", name, class_getName(class_getSuperclass(c)));
	unsigned n; Protocol *__unsafe_unretained *p = class_copyProtocolList(c, &n); for (unsigned i = 0; i < n; i++) printf("P   <%s>\n", protocol_getName(p[i]));
	Method *m = class_copyMethodList(object_getClass(c), &n); for (unsigned i = 0; i < n; i++) printf("P   +%s %s\n", sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i]));
	m = class_copyMethodList(c, &n); for (unsigned i = 0; i < n; i++) printf("P   -%s %s\n", sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i]));
	objc_property_t *q = class_copyPropertyList(c, &n); for (unsigned i = 0; i < n; i++) printf("P   property %s %s\n", property_getName(q[i]), property_getAttributes(q[i]));
}
static void proto(const char *name) { Protocol *p = objc_getProtocol(name); printf("P protocol %s %s\n", name, p ? "" : "none"); if (!p) return; for (int r = 0; r < 2; r++) { unsigned n; struct objc_method_description *d = protocol_copyMethodDescriptionList(p, r, YES, &n); for (unsigned i = 0; i < n; i++) printf("P   %s -%s %s\n", r ? "required" : "optional", sel_getName(d[i].name), d[i].types); } }
@interface NSObject (Probe)
+ (id)bagForProfile:(id)p profileVersion:(id)v;
- (id)initWithConfiguration:(id)c bag:(id)b;
- (id)configuration; - (id)bag; - (id)delegate; - (void)setDelegate:(id)d; - (id)enabledParsables; - (id)bagContract;
- (BOOL)shouldHandleNotification:(id)n; - (void)handleNotification:(id)n;
@end
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	dlopen("/System/Library/PrivateFrameworks/AppleMediaServices.framework/AppleMediaServices", RTLD_NOW);
	list("AMSPushHandler"); list("AMSPushConfiguration"); proto("AMSPushHandlerDelegate"); proto("AMSPushParsable"); proto("AMSBagConsumer");
	unsigned n; Class *all = objc_copyClassList(&n); for (unsigned i = 0; i < n; i++) if (!strncmp(class_getName(all[i]), "AMSPush", 7)) printf("P also %s : %s\n", class_getName(all[i]), class_getName(class_getSuperclass(all[i])));
	Class H = objc_getClass("AMSPushHandler"), C = objc_getClass("AMSPushConfiguration"); id bag = [objc_getClass("AMSBag") bagForProfile:@"darling-no-such-profile" profileVersion:@"1"], c = [[C alloc] init], h = nil;
	SHOW(c); @try { h = [[H alloc] initWithConfiguration:c bag:bag]; } @catch (NSException *x) { printf("P init raised %s\n", x.reason.UTF8String); }
	SHOW(h); printf("P same config %d same bag %d\n", [h configuration] == c, [h bag] == bag); SHOW([h delegate]); SHOW([h enabledParsables]); SHOW([h bagContract]);
	SHOW([[H alloc] initWithConfiguration:nil bag:bag]); SHOW([[H alloc] initWithConfiguration:c bag:nil]); SHOW([[H alloc] init]);
	SHOW(@([h shouldHandleNotification:nil])); SHOW(@([h shouldHandleNotification:@{}])); SHOW(@([h shouldHandleNotification:@{ @"aps" : @{ @"alert" : @"x" } }])); for (int i = 0; i < 12; i++) { @try { NSString *k = [@[ @"aa", @"a", @"0", @"ams", @"_ams", @"actionType", @"type", @"adamId", @"dl", @"url", @"dsid", @"_ab" ] objectAtIndex:i]; printf("P should handle %s: %d\n", k.UTF8String, [h shouldHandleNotification:@{ k : @1 }]); } @catch (NSException *x) { printf("P raised %s\n", x.reason.UTF8String); } }
	@try { [h handleNotification:@{}]; puts("P handled"); } @catch (NSException *x) { printf("P handle raised %s\n", x.reason.UTF8String); } }
	return 0; }
