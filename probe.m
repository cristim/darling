#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <malloc/malloc.h>
#include <stdio.h>
@interface NSObject (Probe)
+ (id)bagForProfile:(id)p profileVersion:(id)v;
+ (id)frozenBagValueWithKey:(id)k value:(id)v valueType:(NSUInteger)t;
- (id)stringForKey:(id)k;
- (void)valueWithCompletion:(void (^)(void *, void *, void *))b;
@end
static void run(const char *w, id v) { dispatch_semaphore_t s = dispatch_semaphore_create(0); __block BOOL sync = YES; __block int calls = 0;
	[v valueWithCompletion:^(void *a, void *b, void *c) { calls++; printf("P %s: %p | second 0x%lx (low byte %d) | third %p heap %zu; before return %d\n", w, a, (unsigned long)b, (int)((unsigned long)b & 0xff), c, c ? malloc_size(c) : 0, sync); if (c && malloc_size(c)) { NSError *e = (__bridge id)c; printf("P   third is %s: %s %ld\n", object_getClassName(e), [e isKindOfClass:[NSError class]] ? e.domain.UTF8String : "-", [e isKindOfClass:[NSError class]] ? (long)e.code : 0); } dispatch_semaphore_signal(s); }];
	sync = NO; dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 10e9)); usleep(500000); printf("P %s: %d calls\n", w, calls); }
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	void *h = dlopen("/System/Library/PrivateFrameworks/AppleMediaServices.framework/AppleMediaServices", RTLD_NOW); id __unsafe_unretained *d = (id __unsafe_unretained *)dlsym(h, "AMSErrorDomain"); printf("P AMSErrorDomain symbol %s\n", d ? [*d UTF8String] : "none");
	Class B = objc_getClass("AMSBag"), V = objc_getClass("AMSBagValue"); id bag = [B bagForProfile:@"darling-no-such-profile" profileVersion:@"1"];
	run("frozen", [V frozenBagValueWithKey:@"k" value:@"x" valueType:4]); run("unavailable", [bag stringForKey:@"some-key"]); }
	return 0; }
