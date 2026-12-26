// more CASE: calls with other argument types, one per process. The types are guesses.
#import <Foundation/Foundation.h>
#import <dlfcn.h>

static NSString *show(id object) { return object ? [NSString stringWithFormat:@"%s: %@", object_getClassName(object), object] : @"nil"; }

int main(int argc, char **argv)
{
	@autoreleasepool {
		void *handle = dlopen("/System/Library/PrivateFrameworks/TelephonyUtilities.framework/TelephonyUtilities", RTLD_NOW);
		NSString *test = @(argv[1]);
		void *dial = dlsym(handle, "TUNumberToDial"), *add = dlsym(handle, "TUAddLocalNSObserver"), *incoming = dlsym(handle, "TUCountryCodeForIncomingCall");
		static void *a[8], *b[8], *c[8];
		if ([test hasPrefix:@"dial-out"]) {
			id result = (__bridge id)((void *(*)(void *, void *, void *, void *))dial)((__bridge void *)@(argv[2]), a, b, c);
			printf("%s\n", show(result).UTF8String);
			printf("written: %d %d %d\n", a[0] != NULL, b[0] != NULL, c[0] != NULL);
		} else if ([test hasPrefix:@"dial-object"]) {
			id object = [[NSClassFromString(@(argv[2])) alloc] init];
			printf("argument %s\n", object ? object_getClassName(object) : "nil"); fflush(stdout);
			printf("%s\n", show((__bridge id)((void *(*)(void *, void *, void *, void *))dial)((__bridge void *)object, a, b, c)).UTF8String);
		} else if ([test isEqual:@"observer-block"]) {
			// (name, object, queue, block), like NSNotificationCenter
			__block int calls = 0;
			id block = ^(NSNotification *note) { calls++; };
			void *r = ((void *(*)(void *, void *, void *, void *))add)((__bridge void *)@"ExampleNote", NULL, NULL, (__bridge void *)block);
			[NSNotificationCenter.defaultCenter postNotificationName:@"ExampleNote" object:nil];
			printf("result %d calls %d\n", r != NULL, calls);
		} else if ([test isEqual:@"observer-selector"]) {
			// (observer, selector, name, object)
			NSMutableArray *observer = [NSMutableArray array];
			((void (*)(void *, SEL, void *, void *))add)((__bridge void *)observer, @selector(addObject:), (__bridge void *)@"ExampleNote", NULL);
			[NSNotificationCenter.defaultCenter postNotificationName:@"ExampleNote" object:nil];
			printf("calls %lu\n", (unsigned long)observer.count);
		} else if ([test isEqual:@"observer-name-second"]) {
			// (observer, name, selector, object)
			NSMutableArray *observer = [NSMutableArray array];
			((void (*)(void *, void *, SEL, void *))add)((__bridge void *)observer, (__bridge void *)@"ExampleNote", @selector(addObject:), NULL);
			[NSNotificationCenter.defaultCenter postNotificationName:@"ExampleNote" object:nil];
			printf("calls %lu\n", (unsigned long)observer.count);
		} else if ([test isEqual:@"incoming"]) {
			id object = [[NSClassFromString(@(argv[2])) alloc] init];
			printf("%s\n", show((__bridge id)((void *(*)(void *))incoming)((__bridge void *)object)).UTF8String);
		}
	}
	return 0;
}
