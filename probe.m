#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <stdio.h>
@interface NSObject (Probe)
+ (id)bagForProfile:(id)p profileVersion:(id)v;
+ (id)frozenBagValueWithKey:(id)k value:(id)v valueType:(NSUInteger)t;
+ (id)failingBagValueWithKey:(id)k valueType:(NSUInteger)t error:(id)e;
- (id)stringForKey:(id)k; - (id)boolForKey:(id)k; - (id)URLForKey:(id)k;
- (id)valueWithError:(NSError **)e; - (void)valueWithCompletion:(void (^)(id, NSError *))b; - (id)valuePromise;
- (void)createSnapshotWithCompletion:(void (^)(id, NSError *))b; - (void)setDefaultValue:(id)v forKey:(id)k;
- (BOOL)isLoaded; - (BOOL)isExpired; - (id)resultWithTimeout:(double)t error:(NSError **)e;
@end
static NSTimeInterval t0; static double ms(void) { return ([NSDate timeIntervalSinceReferenceDate] - t0) * 1000; }
static void err(const char *w, id v, NSError *e) { printf("P %s: value %s <%s> after %.0f ms\n", w, [v description].UTF8String, v ? object_getClassName(v) : "nil", ms()); for (int i = 0; e && i < 4; i++, e = e.userInfo[NSUnderlyingErrorKey]) printf("P   error %s %ld: %s | %s | keys %s\n", e.domain.UTF8String, (long)e.code, e.localizedDescription.UTF8String, e.localizedFailureReason.UTF8String, [[e.userInfo.allKeys sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@","].UTF8String); }
static void test(const char *w, id bag, NSString *key) {
	NSError *e = nil; t0 = [NSDate timeIntervalSinceReferenceDate]; id value = [bag stringForKey:key]; printf("P == %s: %s loaded %d bag loaded %d expired %d; same value object %d\n", w, value ? object_getClassName(value) : "nil", [value isLoaded], [bag isLoaded], [bag isExpired], value == [bag stringForKey:key]);
	id v = [value valueWithError:&e]; err("valueWithError", v, e);
	dispatch_semaphore_t s = dispatch_semaphore_create(0); __block BOOL sync = YES; t0 = [NSDate timeIntervalSinceReferenceDate];
	[value valueWithCompletion:^(id x, NSError *y) { printf("P completion before return %d, main thread %d\n", sync, [NSThread isMainThread]); err("valueWithCompletion", x, y); dispatch_semaphore_signal(s); }]; sync = NO; if (dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 12e9))) puts("P completion never called in 12 s");
	id p = [value valuePromise]; printf("P promise %s\n", p ? object_getClassName(p) : "nil");
}
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	dlopen("/System/Library/PrivateFrameworks/AppleMediaServices.framework/AppleMediaServices", RTLD_NOW); Class B = objc_getClass("AMSBag"), V = objc_getClass("AMSBagValue");
	id bag = [B bagForProfile:@"darling-no-such-profile" profileVersion:@"1"];
	test("unknown profile", bag, @"some-key");
	[bag setDefaultValue:@"fallback" forKey:@"with-default"]; test("key with a default", bag, @"with-default");
	dispatch_semaphore_t s = dispatch_semaphore_create(0); t0 = [NSDate timeIntervalSinceReferenceDate]; [bag createSnapshotWithCompletion:^(id x, NSError *y) { err("snapshot", x, y); dispatch_semaphore_signal(s); }]; if (dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 12e9))) puts("P snapshot never");
	NSError *e = nil; id f = [V frozenBagValueWithKey:@"k" value:@"x" valueType:4]; printf("P frozen <%s> loaded %d\n", object_getClassName(f), [f isLoaded]); err("frozen", [f valueWithError:&e], e); e = nil; f = [V frozenBagValueWithKey:@"k" value:@3 valueType:4]; err("frozen, wrong type", [f valueWithError:&e], e);
	e = nil; f = [V failingBagValueWithKey:@"k" valueType:4 error:[NSError errorWithDomain:@"D" code:7 userInfo:nil]]; err("failing", [f valueWithError:&e], e);
	@try { id n = [bag stringForKey:nil]; printf("P nil key %s\n", n ? object_getClassName(n) : "nil"); } @catch (NSException *x) { printf("P nil key raised %s: %s\n", x.name.UTF8String, x.reason.UTF8String); }
	id n = [[B alloc] init]; printf("P plain init <%s>\n", n ? object_getClassName(n) : "nil"); }
	return 0; }
