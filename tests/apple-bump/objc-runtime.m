// CFLAGS: -O1 -fno-objc-arc -fblocks -framework Foundation
// The runtime's core behaviour after an update: +load and constructor order at launch, method caches when a method is
// replaced, forwarding, weak references, associated objects, retain counts across threads, exceptions, @synchronized,
// classes made at run time, and the uniqueness of selectors.
#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>

extern id objc_initWeak(id *location, id value);
extern id objc_loadWeakRetained(id *location);
extern void objc_destroyWeak(id *location);

static int failures;
// volatile, or the compiler runs the constructor at build time
static const char *volatile order[8];
static volatile int orderCount;

static void expect(bool ok, const char *what)
{
	printf("%s: %s\n", ok ? "PASS" : "FAIL", what);
	failures += !ok;
}

__attribute__((constructor)) static void construct(void) { order[orderCount++] = "constructor"; }

@interface Base : NSObject
- (int)value;
- (int)replaced;
@end
@interface Sub : Base
@end
@interface Base (Extra)
- (int)extra;
@end

@implementation Sub
+ (void)load { order[orderCount++] = "Sub"; }
- (int)value { return [super value] + 1; }
@end
@implementation Base (Extra)
+ (void)load { order[orderCount++] = "Base(Extra)"; }
- (int)extra { return 7; }
@end
@implementation Base
+ (void)load { order[orderCount++] = "Base"; }
- (int)value { return 41; }
- (int)replaced { return 1; }
@end

static int deallocated;
@interface Tracked : NSObject
@end
@implementation Tracked
- (void)dealloc
{
	__sync_fetch_and_add(&deallocated, 1);
	[super dealloc];
}
@end

@interface Proxy : NSObject
@end
@implementation Proxy
- (id)forwardingTargetForSelector:(SEL)sel { return sel == @selector(uppercaseString) ? @"fast" : nil; }
- (NSMethodSignature *)methodSignatureForSelector:(SEL)sel
{
	NSMethodSignature *known = [super methodSignatureForSelector:sel];
	return known ? known : [NSMethodSignature signatureWithObjCTypes:"i@:i"];
}
- (void)forwardInvocation:(NSInvocation *)call
{
	int number;
	[call getArgument:&number atIndex:2];
	number *= 3;
	[call setReturnValue:&number];
}
@end

static int at(const char *what)
{
	for (int i = 0; i < orderCount; i++)
		if (strcmp(order[i], what) == 0) return i;
	return -1;
}

static int secondImplementation(id self, SEL _cmd) { return 2; }
static int madeMethod(id self, SEL _cmd, int number) { return number + 100; }

static id shared;
static int counter;
static void *hammer(void *unused)
{
	for (int i = 0; i < 100000; i++) {
		[shared retain];
		[shared release];
	}
	for (int i = 0; i < 5000; i++)
		@synchronized (shared) { counter++; }
	return NULL;
}

static bool throwsAndRunsFinally(void)
{
	bool caught = false, finally = false;
	@try {
		@try {
			[@[] objectAtIndex:3];
		} @finally {
			finally = true;
		}
	} @catch (NSException *e) {
		caught = [[e name] isEqualToString:NSRangeException];
	}
	return caught && finally;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		expect(orderCount == 4 && at("Base") < at("Sub") && at("Base") < at("Base(Extra)") && at("constructor") == 3, "+load and constructor order");

		Sub *sub = [[Sub alloc] init];
		expect([sub value] == 42 && [sub extra] == 7, "super and category methods");

		int before = 0, after = 0;
		for (int i = 0; i < 1000; i++) before += [sub replaced];
		method_setImplementation(class_getInstanceMethod([Base class], @selector(replaced)), (IMP)secondImplementation);
		for (int i = 0; i < 1000; i++) after += [sub replaced];
		expect(before == 1000 && after == 2000, "a replaced method is used at once");

		Proxy *proxy = [[Proxy alloc] init];
		expect([[(id)proxy uppercaseString] isEqualToString:@"FAST"], "forwardingTargetForSelector:");
		expect(((int (*)(id, SEL, int))objc_msgSend)(proxy, sel_registerName("tripled:"), 14) == 42, "forwardInvocation:");

		id weak = nil;
		Tracked *tracked = [[Tracked alloc] init];
		objc_initWeak(&weak, tracked);
		id strong = objc_loadWeakRetained(&weak);
		expect(strong == tracked, "a weak reference loads its object");
		[strong release];
		static char key;
		objc_setAssociatedObject(tracked, &key, [[[Tracked alloc] init] autorelease], OBJC_ASSOCIATION_RETAIN);
		@autoreleasepool { expect(objc_getAssociatedObject(tracked, &key) != nil, "an associated object is found"); }
		[tracked release];
		expect(objc_loadWeakRetained(&weak) == nil, "the weak reference is cleared");
		objc_destroyWeak(&weak);
	}
	expect(deallocated == 2, "the object and its associated object are gone");

	@autoreleasepool {
		shared = [[Tracked alloc] init];
		pthread_t threads[8];
		for (int i = 0; i < 8; i++) pthread_create(&threads[i], NULL, hammer, NULL);
		for (int i = 0; i < 8; i++) pthread_join(threads[i], NULL);
		expect([shared retainCount] == 1, "retain counts across threads");
		expect(counter == 8 * 5000, "@synchronized across threads");
		for (int i = 0; i < 3000; i++) [shared retain];
		expect([shared retainCount] == 3001, "a large retain count");
		for (int i = 0; i < 3000; i++) [shared release];
		[shared release];
		expect(deallocated == 3, "the shared object is gone");

		expect(throwsAndRunsFinally(), "exceptions with @finally");

		Class made = objc_allocateClassPair([Base class], "MadeAtRunTime", 0);
		class_addIvar(made, "number", sizeof(int), 2, "i");
		class_addMethod(made, sel_registerName("made:"), (IMP)madeMethod, "i@:i");
		class_addProtocol(made, @protocol(NSCopying));
		objc_registerClassPair(made);
		id object = [[made alloc] init];
		expect(((int (*)(id, SEL, int))objc_msgSend)(object, sel_registerName("made:"), 5) == 105 && [object value] == 41, "a class made at run time");
		expect([made conformsToProtocol:@protocol(NSCopying)] && class_getInstanceVariable(made, "number") != NULL, "its protocol and instance variable");
		[object release];
		objc_disposeClassPair(made);
		expect(objc_getClass("MadeAtRunTime") == Nil, "the class can be disposed of");

		char name[] = "uppercaseString";
		expect(sel_registerName(name) == @selector(uppercaseString), "selectors are unique");
		expect(dlopen("/System/Library/Frameworks/Security.framework/Security", RTLD_NOW) != NULL && [[[[Sub alloc] init] autorelease] value] == 42, "a framework loaded later");

		unsigned count = 0;
		Class *classes = objc_copyClassList(&count);
		unsigned usable = 0;
		for (unsigned i = 0; i < count; i++) usable += class_getName(classes[i]) != NULL;
		free(classes);
		printf("%u classes\n", count);
		expect(count > 100 && usable == count, "the class list");
	}
	printf("%d failures\n", failures);
	return failures != 0;
}
