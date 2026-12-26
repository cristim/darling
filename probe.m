// CFLAGS: -fobjc-arc -framework Foundation
// Public API only: every search path directory in every domain, unexpanded and expanded.
#import <Foundation/Foundation.h>
int main(void) { @autoreleasepool {
	printf("home %s\n", NSHomeDirectory().UTF8String);
	NSUInteger masks[] = {1, 2, 4, 8, 0xffff, 1u << 16};
	NSMutableArray *dirs = [NSMutableArray array]; for (int d = 0; d <= 160; d++) [dirs addObject:@(d)]; for (int d = 200; d <= 260; d++) [dirs addObject:@(d)]; for (int d = 990; d <= 1010; d++) [dirs addObject:@(d)];
	for (NSNumber *n in dirs) for (int m = 0; m < 6; m++) { @try {
		NSArray *a = NSSearchPathForDirectoriesInDomains(n.unsignedIntegerValue, masks[m], NO), *b = NSSearchPathForDirectoriesInDomains(n.unsignedIntegerValue, masks[m], YES);
		if (a.count || b.count) printf("dir %d mask %#lx: %s | %s\n", n.intValue, (unsigned long)masks[m], [a componentsJoinedByString:@","].UTF8String, [b componentsJoinedByString:@","].UTF8String);
	} @catch (NSException *e) { printf("dir %d mask %#lx raised %s\n", n.intValue, (unsigned long)masks[m], e.reason.UTF8String); } }
	printf("empty class %s\n", object_getClassName(NSSearchPathForDirectoriesInDomains(9999, 1, YES)));
} return 0; }
