// Public runtime API only: which completion policies are kept.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
@interface A : NSObject + (id)attributeWithCompletionPolicy:(NSUInteger)p; - (NSUInteger)policy; @end
int main(void) { @autoreleasepool { dlopen("/System/Library/PrivateFrameworks/RunningBoardServices.framework/RunningBoardServices", RTLD_NOW); Class c = NSClassFromString(@"RBSAcquisitionCompletionAttribute");
	NSUInteger v[] = {0, 1, 2, 3, 4, 5, 8, 100, 255, 256, 257, 1UL << 32, (1UL << 32) + 1, NSUIntegerMax}; int n = sizeof v / sizeof *v;
	id zero = [c attributeWithCompletionPolicy:0], one = [c attributeWithCompletionPolicy:1];
	for (int i = 0; i < n; i++) { id x = [c attributeWithCompletionPolicy:v[i]]; printf("policy(%lu) = %lu hash %lu equal to 0: %d, to 1: %d, %s\n", v[i], [x policy], [x hash], [x isEqual:zero], [x isEqual:one], [x description].UTF8String); }
	printf("isEqual @0 %d nil %d; copy same %d\n", [zero isEqual:@0], [zero isEqual:nil], [zero copy] == zero);
	id p = [[c alloc] init]; printf("init gives %s policy %lu equal to 0: %d\n", object_getClassName(p), [p policy], [p isEqual:zero]);
} }
