// h.m CASE: how the home manager behaves without homes. Selectors, numbers and equality only, never a text.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/message.h>
static double now(void) { return NSProcessInfo.processInfo.systemUptime; } static double t0;
@interface D : NSObject @end
@implementation D
- (BOOL)respondsToSelector:(SEL)s { NSString *n = NSStringFromSelector(s); if ([n hasPrefix:@"homeManager"]) return YES; return [super respondsToSelector:s]; }
- (NSMethodSignature *)methodSignatureForSelector:(SEL)s { NSString *n = NSStringFromSelector(s); NSUInteger c = [[n componentsSeparatedByString:@":"] count] - 1; return [super methodSignatureForSelector:s] ?: [NSMethodSignature signatureWithObjCTypes:c == 1 ? "v@:@" : "v@:@Q"]; }
- (void)forwardInvocation:(NSInvocation *)i { NSString *n = NSStringFromSelector(i.selector); printf("delegate %s after %.2f s main %d\n", [n isEqual:@"homeManagerDidUpdateHomes:"] ? "homes" : [n isEqual:@"homeManager:didUpdateAuthorizationStatus:"] ? "authorization" : "other", now() - t0, NSThread.isMainThread); }
@end
static void spin(double s) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
static void err(const char *w, id o, NSError *e) { printf("%s object %d error %d domain equal %d code %ld main %d after %.2f s\n", w, !!o, !!e, [e.domain isEqual:@"HMErrorDomain"], (long)e.code, NSThread.isMainThread, now() - t0); }
int main(int c, char **v) { @autoreleasepool { setbuf(stdout, NULL); dlopen("/System/iOSSupport/System/Library/Frameworks/HomeKit.framework/HomeKit", RTLD_NOW); int k = atoi(v[1]); t0 = now();
	static const char *const n[] = { "HMAccessory", "HMAccessorySetupCoordinator", "HMActionSet", "HMCameraClip", "HMCameraProfile", "HMCameraSignificantEvent", "HMHome", "HMHomeManager", "HMIncomingHomeInvitation", "HMPerson", "HMRoom", "HMService" };
	if (k < 12) { id o = [[NSClassFromString([NSString stringWithUTF8String:n[k]]) alloc] init]; printf("init %s %d\n", n[k], !!o); return 0; }
	id m = [[NSClassFromString(@"HMHomeManager") alloc] init], d = [[D alloc] init];
	if (k == 12) { [m setValue:d forKey:@"delegate"]; puts("delegate set"); spin(4); printf("delegate kept %d primary %d status %ld\n", [m valueForKey:@"delegate"] == d, !![m valueForKey:@"primaryHome"], (long)[[m valueForKey:@"authorizationStatus"] integerValue]); [m setValue:nil forKey:@"delegate"]; [m setValue:d forKey:@"delegate"]; puts("set again"); spin(3); }
	if (k == 13) { spin(3); [m setValue:d forKey:@"delegate"]; t0 = now(); puts("delegate set late"); spin(4); }
	if (k == 14) { ((void (*)(id, SEL, id, id))objc_msgSend)(m, NSSelectorFromString(@"addHomeWithName:completionHandler:"), @"Test", ^(id h, NSError *e) { err("add", h, e); }); spin(8); puts("end of add"); }
	if (k == 15) { ((void (*)(id, SEL, id, id))objc_msgSend)(m, NSSelectorFromString(@"addHomeWithName:completionHandler:"), @"", ^(id h, NSError *e) { err("add empty", h, e); }); spin(8); puts("end of add"); }
	if (k == 16) { ((void (*)(id, SEL, id, id))objc_msgSend)(m, NSSelectorFromString(@"addHomeWithName:completionHandler:"), nil, ^(id h, NSError *e) { err("add nil", h, e); }); spin(8); puts("end of add"); }
	if (k == 17) { id q = [[NSClassFromString(@"HMAccessorySetupCoordinator") alloc] init]; printf("coordinator %d\n", !!q); }
	return 0; } }
