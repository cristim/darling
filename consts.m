// Prints only whether JetUI's content size constants equal the strings we chose, else their length.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach-o/getsect.h>

// The address of a named data symbol, NULL when it is missing or is code, which we do not read.
static void *data_symbol(void *h, const char *name)
{
	void *p = h ? dlsym(h, name) : NULL;
	Dl_info info;
	if (!p || !dladdr(p, &info)) {
		printf("SY data %s missing\n", name);
		return NULL;
	}
	unsigned long length = 0;
	uint8_t *text = getsectiondata((const struct mach_header_64 *)info.dli_fbase, "__TEXT", "__text", &length);
	if (text && (uint8_t *)p >= text && (uint8_t *)p < text + length) {
		printf("SY data %s is code\n", name);
		return NULL;
	}
	return p;
}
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
	CGSize *expanded = data_symbol(h, "JUMeasuringSizeExpanded");
	if (expanded)
		printf("SY data JUMeasuringSizeExpanded %.17g %.17g\n", expanded->width, expanded->height);
	double *zero = data_symbol(h, "JUMeasurementsZero");
	if (zero)
		printf("SY data JUMeasurementsZero %s\n", zero[0] == 0 && zero[1] == 0 && zero[2] == 0 && zero[3] == 0
			? "zero" : "not zero");
	return 0;
}
