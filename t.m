#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool { dlopen("/System/Library/PrivateFrameworks/CommerceKit.framework/CommerceKit", RTLD_NOW);
	NSString *c[] = { @"CKAccountStore", @"CKStoreClient" }, *s[] = { @"sharedAccountStore", @"sharedInstance" };
	for (int i = 0; i < 2; i++) { Class k = NSClassFromString(c[i]); id a = [k performSelector:NSSelectorFromString(s[i])], b = [k performSelector:NSSelectorFromString(s[i])]; Class q = a ? object_getClass(a) : Nil;
		printf("CS %s class %s super %s is class object %d same %d member %d kind %d\n", c[i].UTF8String, a ? class_getName(q) : "nil", q ? class_getName(class_getSuperclass(q)) : "-", a ? object_isClass(a) : 0, a == b, [a isMemberOfClass:k], [a isKindOfClass:k]);
		id n = [k new]; printf("CS %s new equal to itself %d hash %lu second hash %lu shared equal itself %d\n", c[i].UTF8String, [n isEqual:n], [n hash], [[k new] hash], [a isEqual:a]); }
} return 0; }
