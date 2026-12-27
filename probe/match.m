// MatchPlatformName with variants of the own model; one process for each.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <sys/sysctl.h>
int main(int c, char **v) { @autoreleasepool {
	int (*g)(id) = dlsym(dlopen("/System/Library/PrivateFrameworks/ExpansionSlotSupport.framework/ExpansionSlotSupport", RTLD_NOW), "MatchPlatformName");
	char m[128] = ""; size_t z = sizeof m; sysctlbyname("hw.model", m, &z, NULL, 0); NSString *s = @(m); int k = atoi(v[1]);
	NSArray *a = @[[s lowercaseString], [s uppercaseString], [s stringByAppendingString:@"x"], [s substringToIndex:s.length - 1], [@"x" stringByAppendingString:s], @"", [s componentsSeparatedByCharactersInSet:[NSCharacterSet decimalDigitCharacterSet]][0], @[s], @"*", [NSMutableString stringWithString:s]];
	const char *n[] = { "lower case", "upper case", "one more character", "one character less", "a character in front", "empty", "letters only", "array", "star", "mutable" };
	int r = g(a[k]); printf("match %s: %d (equal to the model: %d)\n", n[k], r, [a[k] isEqual:s]); return 0; } }
