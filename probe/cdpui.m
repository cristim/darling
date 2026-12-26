/* Named-symbol probe: only the two CoreCDPUI classes Notes imports, and only NSObject-level questions.
   Lists no methods, properties or ivars. One question per process, so a crash answers only its own. */
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>
int main(int argc, char **argv) { @autoreleasepool {
	if (argc != 3) return 64;
	void *h = dlopen("/System/Library/PrivateFrameworks/CoreCDPUI.framework/Versions/A/CoreCDPUI", RTLD_NOW);
	if (!h) { printf("dlopen: %s\n", dlerror()); return 1; }
	Class c = objc_getClass(argv[1]);
	if (!c) { printf("%s: no class\n", argv[1]); return 1; }
	NSString *q = @(argv[2]);
	printf("%s %s: ", argv[1], argv[2]); fflush(stdout);
	if ([q isEqual:@"super"]) printf("%s\n", class_getName(class_getSuperclass(c)));
	else if ([q isEqual:@"protocols"]) printf("NSCopying=%d NSCoding=%d NSSecureCoding=%d\n",
		[c conformsToProtocol:@protocol(NSCopying)], [c conformsToProtocol:@protocol(NSCoding)], [c conformsToProtocol:@protocol(NSSecureCoding)]);
	else if ([q isEqual:@"init"]) { id o = [[c alloc] init]; printf("%s\n", o ? class_getName(object_getClass(o)) : "nil"); }
	else if ([q isEqual:@"new-equal"]) printf("%d\n", [[c new] isEqual:[c new]]);
	else return 64;
	return 0;
} }
