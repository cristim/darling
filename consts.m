// Prints only whether JetUI's content size constants equal the strings we chose, else their length.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void)
{
	void *h = dlopen("/System/Library/PrivateFrameworks/JetUI.framework/JetUI", RTLD_NOW);
	NSString *names[] = {@"ExtraSmall", @"Small", @"Medium", @"Large", @"ExtraLarge", @"ExtraExtraLarge",
		@"ExtraExtraExtraLarge", @"AccessibilityMedium", @"AccessibilityLarge", @"AccessibilityExtraLarge",
		@"AccessibilityExtraExtraLarge", @"AccessibilityExtraExtraExtraLarge"};
	NSString *ours[] = {@"XS", @"S", @"M", @"L", @"XL", @"XXL", @"XXXL", @"AccessibilityM", @"AccessibilityL",
		@"AccessibilityXL", @"AccessibilityXXL", @"AccessibilityXXXL"};
	for (int i = 0; i < 12; i++) {
		NSString *symbol = [@"JUContentSizeCategory" stringByAppendingString:names[i]];
		NSString *__unsafe_unretained *value = h ? (NSString *__unsafe_unretained *)dlsym(h, symbol.UTF8String) : NULL;
		NSString *guess = [@"UICTContentSizeCategory" stringByAppendingString:ours[i]];
		if (!value)
			printf("SY const %s missing\n", symbol.UTF8String);
		else if ([*value isEqualToString:guess])
			printf("SY const %s equal\n", symbol.UTF8String);
		else
			printf("SY const %s differs, length %lu\n", symbol.UTF8String, (unsigned long)(*value).length);
	}
	return 0;
}
